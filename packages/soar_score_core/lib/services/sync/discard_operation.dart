import '../../enums/authority.dart';
import '../../enums/mutation_outcome.dart';
import '../../enums/conflict_resolution.dart';
import '../../enums/sync_reason_code.dart';
import '../../errors/contest_state_error.dart';
import '../../errors/entity_not_found_error.dart';
import '../../models/id.dart';
import '../../models/sync/conflict_record.dart';
import '../../models/shared/versioned_payload.dart';
import '../../models/sync/mutation_record.dart';
import '../../repositories/mutation_metadata.dart';
import '../../repositories/recorded_score.dart';
import '../../repositories/repository.dart';
import '../../repositories/stale_revision_error.dart';
import '../../repositories/sync_acceptor_store.dart';
import '../../repositories/sync_scope_key.dart';
import '../../sync/sync_protocol.dart';
import '../matrix/assignment_move_service.dart';
import 'exchange_context.dart';
import 'json_equality.dart';
import 'mutation_result.dart';
import 'mutation_payloads.dart';
import 'sync_log.dart';
import 'sync_mutation.dart';

/// Decides an installation's request without changing its local score first.
class DiscardOperation {
  DiscardOperation(this._store, this._repository, this._log);

  final SyncAcceptorStore _store;
  final Repository _repository;
  final SyncLog _log;

  /// Decides [m], the receipt of a director's `discard_score`, and answers
  /// it.
  ///
  /// A decided receipt is answered from its record: a retry with the same
  /// payload is replayed, and one with another payload is refused as
  /// `operation_mismatch`. The discard applies by moving the assignment to a
  /// fresh one under the contest's score gate, a still-pending score write
  /// turns it into a conflict the director reviews, and a request that names
  /// that conflict recovers from it and closes it.
  Future<MutationResult> decide(ExchangeContext ctx, SyncMutation m) async {
    final scope = ctx.scope;
    if (scope is! ContestScopeKey) {
      return _reject(
        ctx,
        m,
        SyncReasonCode.invalidPayload,
        'A discard belongs to a contest.',
      );
    }
    return _repository.officialScoreRepository.withContestGate(
      scope.contestId,
      () async {
        final previous = await _store.transaction((tx) async {
          final byRequest = await tx.findMutation(scope, m.clientMutationId);
          return [
                ?byRequest,
                for (final record in await tx.decidedMutationsFor(
                  scope,
                  discardReceiptEntityType,
                  m.entityId,
                ))
                  if (record.id != byRequest?.id) record,
              ]
              .where((record) => record.outcome != MutationOutcome.pending)
              .toList();
        });
        if (previous.any((record) => !jsonEquals(record.payload, m.payload))) {
          return MutationResult(
            clientMutationId: m.clientMutationId,
            outcome: MutationOutcome.rejected,
            reasonCode: SyncReasonCode.operationMismatch.code,
          );
        }
        if (previous.isNotEmpty) {
          final prior = previous.first;
          return MutationResult(
            clientMutationId: m.clientMutationId,
            outcome: prior.outcome,
            reasonCode: prior.reasonCode,
            sequence: prior.sequence,
            replayed: true,
          );
        }
        final Map<String, Object?> data;
        late final Id assignmentId;
        late final Id replacementId;
        late final int revision;
        List<String>? cancellation;
        Id? recoveryConflictId;
        try {
          final payload = VersionedPayload.fromJson(m.payload);
          data = payload.data;
          if (payload.version != 1 ||
              data['operation'] != SyncCapabilities.discardScore ||
              data['operation_version'] != 1) {
            return await _reject(
              ctx,
              m,
              SyncReasonCode.unsupportedOperation,
              'Unknown discard operation version.',
            );
          }
          assignmentId = Id.parse(data['assignment_id']! as String);
          replacementId = Id.parse(
            data['replacement_assignment_id']! as String,
          );
          revision = data['expected_score_revision']! as int;
          final requestedCancellation = data['cancel_pending_score_write_ids'];
          if (requestedCancellation != null) {
            cancellation = List<String>.from(requestedCancellation as List);
          }
          final recovery = data['recovery_conflict_id'];
          if (recovery != null) {
            recoveryConflictId = Id.parse(recovery as String);
          }
          if (revision < 1) {
            throw const FormatException('A score must be entered.');
          }
        } on Object {
          return _reject(
            ctx,
            m,
            SyncReasonCode.invalidPayload,
            'Invalid discard request.',
          );
        }
        if (m.authority != Authority.director || ctx.installationId == null) {
          return _reject(
            ctx,
            m,
            SyncReasonCode.unauthorized,
            'Only a director may discard a score.',
          );
        }
        final authorized = await _store.transaction((tx) async {
          final installation = await tx.findInstallationForUpdate(
            ctx.installationId!,
          );
          if (installation == null || installation.revokedAt != null) {
            return false;
          }
          return (await tx.listActivations(scope.contestId))
              .any((a) => a.isOpen && a.installationId == ctx.installationId);
        });
        if (!authorized) {
          return _reject(
            ctx,
            m,
            SyncReasonCode.inactiveInstallation,
            'This installation does not administer the contest.',
          );
        }
        try {
          // A recovery from a Sync-page conflict names the conflict and the
          // writes it cancels, and must match that conflict's snapshot; only
          // then is the conflict closed. A direct recovery (the Scoring page
          // confirms the pending writes it just read, with no conflict yet)
          // is checked below against the writes pending now.
          if (recoveryConflictId != null && cancellation == null) {
            return await _reject(
              ctx,
              m,
              SyncReasonCode.invalidPayload,
              'A recovery names the score writes it cancels.',
            );
          }
          if (recoveryConflictId != null) {
            final conflict = await _store.transaction(
              (tx) => tx.findConflict(recoveryConflictId!),
            );
            if (!_recovers(
              conflict,
              scope,
              assignmentId,
              revision,
              cancellation!,
            )) {
              return await _reject(
                ctx,
                m,
                SyncReasonCode.staleSource,
                'The unfinished score write changed. Refresh and review it again.',
              );
            }
          }
          if (await _repository.matrixAssignmentRepository.findById(
                replacementId,
              ) !=
              null) {
            return await _reject(
              ctx,
              m,
              SyncReasonCode.operationMismatch,
              'The replacement assignment already exists.',
            );
          }
          final source = await _repository.matrixAssignmentRepository.findById(
            assignmentId,
          );
          if (source == null || source.contestId != scope.contestId) {
            throw EntityNotFoundError(
              entityType: 'MatrixAssignment',
              entityId: assignmentId,
            );
          }
          final placeholder = await _repository.scorePlaceholderRepository
              .findForAssignment(assignmentId);
          if (placeholder != null) {
            final attempts = await _repository.scoreAttemptRepository
                .listForPlaceholder(placeholder.id);
            final officials = await _repository.officialScoreRepository
                .listForPlaceholder(placeholder.id);
            final pending = <String>{
              for (final attempt in attempts)
                if (attempt.baseScoreRevision >= placeholder.scoreRevision)
                  'attempt:${attempt.id.value}',
              for (final score in officials)
                if (score.scoreRevision > placeholder.scoreRevision)
                  'official:${score.id.value}',
            };
            final confirmed = cancellation?.toSet();
            if ((confirmed == null && pending.isNotEmpty) ||
                (confirmed != null &&
                    (confirmed.length != pending.length ||
                        !confirmed.containsAll(pending)))) {
              return await _store.transaction(
                (tx) => _log.conflict(
                  tx,
                  ctx,
                  m,
                  reasonCode: SyncReasonCode.staleSource.code,
                  message: 'A score write is still in progress. Review it before discarding.',
                  competing: MutationPayload.save(data),
                  accepted: {
                    'pending_score_write_ids': pending.toList()..sort(),
                    'assignment_id': assignmentId.value,
                    'expected_score_revision': revision,
                  },
                ),
              );
            }
          }
          await AssignmentMoveService(_repository).move(
            scope.contestId,
            assignmentId,
            id: replacementId,
            group: source.group,
            lane: source.lane,
            reason: discardScoreReason,
            expectedScoreRevision: revision,
            cancelPendingScoreWriteIds: cancellation,
            actorId: ctx.accountId,
            metadata: MutationMetadata(
              clientMutationId: '${m.clientMutationId}/discard',
              authority: Authority.director,
              clientTime: m.clientTime,
              actorId: ctx.accountId,
              sourceInstallationId: ctx.installationId,
            ).inAggregate(m.entityId),
          );
          return await _store.transaction((tx) async {
            if (recoveryConflictId != null) {
              // Checked again: close it only if it is still the pending
              // conflict this request recovered.
              final conflict = await tx.findConflict(recoveryConflictId);
              if (conflict != null &&
                  _recovers(
                    conflict,
                    scope,
                    assignmentId,
                    revision,
                    cancellation!,
                  )) {
                await _log.closeAutomatically(tx, ctx, conflict);
              }
            }
            final sequence = await tx.highestSequence(scope) + 1;
            await tx.recordMutation(
              MutationRecord(
                id: ctx.newId(),
                contestId: scope.contestId,
                sequence: sequence,
                entityType: discardReceiptEntityType,
                entityId: m.entityId,
                clientMutationId: m.clientMutationId,
                actorId: ctx.accountId,
                authority: m.authority,
                sourceInstallationId: ctx.installationId,
                clientTime: m.clientTime,
                serverAcceptanceTime: ctx.clock(),
                payload: m.payload,
                outcome: MutationOutcome.accepted,
                aggregateId: m.entityId,
              ),
            );
            return MutationResult(
              clientMutationId: m.clientMutationId,
              outcome: MutationOutcome.accepted,
              sequence: sequence,
            );
          });
        } on StaleRevisionError {
          return _reject(
            ctx,
            m,
            SyncReasonCode.staleSource,
            'The score changed. Refresh and discard it again.',
          );
        } on ContestStateError catch (error) {
          return _store.transaction(
            (tx) => _log.reject(tx, ctx, m, error.code, error.message),
          );
        } on EntityNotFoundError catch (error) {
          return _reject(ctx, m, SyncReasonCode.invalidPayload, '$error');
        } on ArgumentError catch (error) {
          return _reject(ctx, m, SyncReasonCode.invalidPayload, '$error');
        }
      },
    );
  }

  /// Whether [conflict] is the pending discard conflict of [assignmentId] at
  /// [revision] in [scope] whose unfinished writes are exactly
  /// [cancellation].
  static bool _recovers(
    ConflictRecord? conflict,
    ContestScopeKey scope,
    Id assignmentId,
    int revision,
    List<String> cancellation,
  ) {
    final snapshot = conflict?.acceptedPayload;
    final ids = (snapshot?['pending_score_write_ids'] as List?)
        ?.cast<String>()
        .toSet();
    final confirmed = cancellation.toSet();
    return conflict != null &&
        conflict.contestId == scope.contestId &&
        conflict.entityType == discardReceiptEntityType &&
        conflict.resolution == ConflictResolution.pending &&
        snapshot?['assignment_id'] == assignmentId.value &&
        snapshot?['expected_score_revision'] == revision &&
        ids != null &&
        ids.length == confirmed.length &&
        ids.containsAll(confirmed);
  }

  Future<MutationResult> _reject(
    ExchangeContext ctx,
    SyncMutation m,
    SyncReasonCode reason,
    String message,
  ) =>
      _store.transaction((tx) => _log.reject(tx, ctx, m, reason.code, message));
}

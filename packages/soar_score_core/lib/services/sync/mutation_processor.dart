import 'dart:convert';

import '../../enums/activation_kind.dart';
import '../../enums/audit_outcome.dart';
import '../../enums/review_request_state.dart';
import '../../models/scores/review_request.dart';
import '../../models/sync/audit_event.dart';
import '../../enums/audit_action.dart';
import '../../enums/authority.dart';
import '../../enums/tombstone_status.dart';
import '../../enums/mutation_outcome.dart';
import '../../errors/pilot_limit_error.dart';
import '../../errors/sync_constraint_error.dart';
import '../../errors/sync_payload_error.dart';
import '../../models/id.dart';
import '../../models/shared/sync_scope.dart';
import '../../models/sync/installation_activation.dart';
import '../../models/sync/mutation_record.dart';
import '../../models/sync/tombstone.dart';
import '../../enums/sync_reason_code.dart';
import '../../repositories/recorded_score.dart';
import '../../repositories/sync_acceptor_store.dart';
import '../../repositories/sync_scope_key.dart';
import '../../time/contest_time_zones.dart';
import '../review_supersession.dart';
import '../scores_service.dart' show supersededByOfficialSelectionReason;
import 'exchange_context.dart';
import 'sync_exchange.dart';
import 'field_merge.dart';
import 'json_equality.dart';
import 'mutation_payloads.dart';
import 'mutation_replay.dart';
import 'mutation_result.dart';
import 'pilot_link_collisions.dart';
import 'round_task_sync_rules.dart';
import 'promotion_operation.dart';
import 'discard_operation.dart';
import '../round_task_rules.dart';
import '../publication/public_update_service.dart'
    show PublicUpdateService, publicContestChanged;
import 'sync_entity_catalog.dart';
import 'sync_log.dart';
import 'sync_mutation.dart';
import 'sync_scope_guard.dart';
import 'sync_scope_ids.dart';

/// How far past the activation a client clock may read for a mutation to
/// still count as history of the upload (the client and the service differ).
const firstUploadClockSkew = Duration(minutes: 10);

/// Decides one mutation: applies it, rejects it, or turns it into a conflict.
///
/// Each mutation commits or fails alone, so a rejection never rolls back its
/// valid siblings. The decision is recorded, so a retry of the same
/// `client_mutation_id` returns it unchanged and applies nothing twice.
class MutationProcessor {
  MutationProcessor(this._store, {SyncLog? log, this.promotion, this.discard})
    : _log = log ?? SyncLog(),
      _links = PilotLinkCollisions(log ?? SyncLog());

  final SyncAcceptorStore _store;
  final SyncLog _log;

  /// Decides `ScorePromotion` intents; without it they are refused as an
  /// operation this service does not implement.
  final PromotionOperation? promotion;

  /// Decides `DiscardScore` receipts; without it they are refused as an
  /// operation this service does not implement.
  final DiscardOperation? discard;
  final PilotLinkCollisions _links;

  /// Authorities a director's installation may send. A participant's
  /// submissions and the service's own changes never arrive in an exchange.
  static const _senders = {Authority.director, Authority.helper};

  /// Entity types where the director's decision beats a participant's change
  /// made after the director's base revision.
  static const _directorPrecedence = {'ScorePlaceholder', 'OfficialScore'};

  static final _contestStatesOpenToMerge = {'Created', 'Configuring'};

  /// Decides the mutations of one operation (they share an aggregate id) as a
  /// unit: all are accepted in one transaction, or none is.
  ///
  /// The first mutation that is not accepted rolls the others back. It is
  /// recorded as rejected, with its own reason, and so is every other member
  /// (`dependency_failed`), so a retry of the request is answered the same
  /// way and no member stays pending to be sent again as a smaller operation.
  /// Nothing of a refused operation is ever visible to a pull, a
  /// recalculation or a publication. [group] is in request order.
  Future<List<MutationResult>> processAggregate(
    ExchangeContext ctx,
    List<SyncMutation> group,
  ) async {
    if (group.length == 1) return [await process(ctx, group.single)];
    final pointers = ctx.conflicts.length;
    final publicChange = ctx.publicContestChange;
    final results = <MutationResult>[];
    int? failedAt;
    try {
      await _store.transaction((tx) async {
        // Before any member records a mutation: a director's participant
        // list is locked first, then the scope's log, as every other writer.
        if (group.any((m) => m.entityType == 'ParticipantProfile')) {
          await _lockParticipants(tx, ctx);
        }
        for (final m in group) {
          final result = await process(ctx, m);
          results.add(result);
          if (result.outcome != MutationOutcome.accepted) {
            failedAt = results.length - 1;
            throw const _OperationRefused();
          }
        }
      });
      return results;
    } on _OperationRefused {
      // Rolled back: forget what the members did to the request's state.
      ctx.conflicts.length = pointers;
      ctx.publicContestChange = publicChange;
    }
    final at = failedAt!;
    final failure = results[at];
    final culprit = group[at];
    final culpritCode = failure.outcome == MutationOutcome.skipped
        ? SyncReasonCode.dependencyFailed.code
        : failure.reasonCode ?? SyncReasonCode.invalidPayload.code;
    // Every record of the operation is refused and recorded, so none of them
    // stays pending on the client to be sent again as a smaller operation. A
    // retry meets the refusals recorded the first time and keeps them.
    final decided = await _store.transaction((tx) async {
      final refused = <MutationResult>[];
      for (var i = 0; i < group.length; i++) {
        final m = group[i];
        final prior = await tx.findMutation(ctx.scope, m.clientMutationId);
        if (prior != null) {
          refused.add(
            MutationResult(
              clientMutationId: m.clientMutationId,
              outcome: prior.outcome,
              reasonCode: prior.reasonCode,
            ),
          );
          continue;
        }
        refused.add(
          await _log.reject(
            tx,
            ctx,
            m,
            i == at ? culpritCode : SyncReasonCode.dependencyFailed.code,
            i == at
                ? 'Refused with the rest of its operation: it was not '
                      'accepted, so none of it was.'
                : 'Refused because ${culprit.clientMutationId}, part of the '
                      'same operation, was not accepted.',
          ),
        );
      }
      return refused;
    });
    for (var i = 0; i < group.length; i++) {
      ctx.decided[group[i].id] = decided[i];
    }
    return decided;
  }

  /// Decides [m] alone. A mutation whose dependency failed is skipped
  /// without deciding it, and a promotion or discard receipt goes to its own
  /// operation, which never takes the generic director-wins path.
  Future<MutationResult> process(ExchangeContext ctx, SyncMutation m) async {
    final dependency = ctx.decided[m.dependsOnMutationId];
    if (dependency != null && dependency.failed) {
      final result = MutationResult(
        clientMutationId: m.clientMutationId,
        outcome: MutationOutcome.skipped,
        reasonCode: SyncReasonCode.dependencyFailed.code,
        dependsOn: dependency.clientMutationId,
      );
      ctx.decided[m.id] = result;
      return result;
    }

    if (m.entityType == promotionReceiptEntityType ||
        m.entityType == discardReceiptEntityType) {
      // An operation, not an entity: it never takes the generic path, so no
      // director-wins merge can decide it.
      final operation = m.entityType == promotionReceiptEntityType
          ? promotion?.decide
          : discard?.decide;
      final result = operation != null
          ? await operation(ctx, m)
          : await _store.transaction(
              (tx) => _log.reject(
                tx,
                ctx,
                m,
                SyncReasonCode.unsupportedOperation.code,
                'This service does not implement ${m.entityType}.',
              ),
            );
      ctx.decided[m.id] = result;
      return result;
    }

    final pointers = ctx.conflicts.length;
    MutationResult result;
    try {
      result = await _store.transaction((tx) => _decide(tx, ctx, m));
    } on SyncPayloadError catch (e) {
      ctx.conflicts.length = pointers;
      result = await _store.transaction(
        (tx) => _log.reject(
          tx,
          ctx,
          m,
          SyncReasonCode.invalidPayload.code,
          e.message,
        ),
      );
    } on SyncConstraintError catch (e) {
      ctx.conflicts.length = pointers;
      result = await _store.transaction((tx) => _constraint(tx, ctx, m, e));
    }
    ctx.decided[m.id] = result;
    return result;
  }

  /// The live assignment holding the lane [entity] would take, or null when
  /// its lane is free. Rows superseded by a move (including the one
  /// [supersedes] names) and rows of a cancelled re-flight hold no lane.
  Future<Map<String, Object?>?> _laneProblem(
    SyncAcceptorTransaction tx,
    Id id,
    Map<String, Object?> entity, {
    String? supersedes,
  }) async {
    Future<bool> cancelled(Object? reFlightId) async {
      if (reFlightId is! String) return false;
      final reFlight = await tx.findEntity('ReFlight', Id.parse(reFlightId));
      return reFlight?['status'] == 'Cancelled';
    }

    if (await cancelled(entity['re_flight_id'])) return null;
    final round = entity['scheduled_round_id'];
    if (round is! String) return null;
    for (final other in await tx.findEntitiesWhere(
      'MatrixAssignment',
      'scheduled_round_id',
      Id.parse(round),
    )) {
      if (other['id'] == id.value ||
          other['id'] == supersedes ||
          other['group'] != entity['group'] ||
          other['lane'] != entity['lane'] ||
          other['superseded_by_assignment_id'] != null ||
          await cancelled(other['re_flight_id'])) {
        continue;
      }
      return other;
    }
    return null;
  }

  Future<void> _lockParticipants(
    SyncAcceptorTransaction tx,
    ExchangeContext ctx,
  ) async {
    final owner = ctx.scope.ownerAccountIdOrNull;
    if (owner != null) await tx.lockParticipantOwner(owner);
  }

  Future<MutationResult> _decide(
    SyncAcceptorTransaction tx,
    ExchangeContext ctx,
    SyncMutation m,
  ) async {
    // A participant write takes the director's participant-list lock before
    // anything is counted or compared, and keeps it to the commit, so an
    // import or another sync cannot slip a profile in between the pilot-limit
    // count and this write.
    if (m.entityType == 'ParticipantProfile') await _lockParticipants(tx, ctx);
    final prior = await tx.findMutation(ctx.scope, m.clientMutationId);
    if (prior != null && prior.outcome != MutationOutcome.pending) {
      return replayDecision(tx, prior);
    }

    Future<MutationResult> reject(SyncReasonCode reason, String message) =>
        _log.reject(tx, ctx, m, reason.code, message);

    final kind = SyncEntityCatalog.of(m.entityType);
    if (kind == null) {
      return reject(
        SyncReasonCode.invalidPayload,
        '${m.entityType} is not accepted as a mutation: derived values are '
        'recomputed and system data only comes down.',
      );
    }
    if (kind.scope != _scopeKind(ctx.scope)) {
      return reject(
        SyncReasonCode.invalidPayload,
        '${m.entityType} does not belong to this scope.',
      );
    }
    if (!_senders.contains(m.authority)) {
      return reject(
        SyncReasonCode.unauthorized,
        'Mutations of authority ${m.authority.name} cannot be accepted here '
        '(accepted: ${_senders.map((a) => a.name).join(', ')}).',
      );
    }
    final MutationPayload payload;
    try {
      payload = MutationPayload.parse(m.payload);
    } on FormatException catch (e) {
      return reject(SyncReasonCode.invalidPayload, e.message);
    }
    var stored = await tx.findEntity(m.entityType, m.entityId);

    final problem = SyncScopeGuard.ownershipProblem(
      ctx,
      kind,
      m.entityId,
      payload.isDelete ? null : payload.entity,
      stored,
    );
    if (problem != null) return reject(problem.$1, problem.$2);

    var bootstrap = false;
    var continuingUpload = false;
    final scope = ctx.scope;
    if (scope is ContestScopeKey) {
      final activations = await tx.listActivations(scope.contestId);
      final holds = activations.any(
        (a) => a.isOpen && a.installationId == ctx.installationId,
      );
      // A later batch of a first upload: the contest was created by an earlier
      // exchange of the same upload, so its history is still exempt from the
      // lock and completed rules. The exemption is bounded by what it covers, not
      // by time, so an interrupted upload can always be finished: the upload
      // must be open (saved on the contest's one `Initial` activation until
      // the client finishes it), held by the sending installation, and the
      // mutation must be history, made no later than the upload began (with
      // [firstUploadClockSkew] to spare). The history is fixed when the upload
      // begins, so the set of exempt changes is finite; a change made after
      // that falls under the ordinary rules.
      if (holds && ctx.firstUpload != null) {
        final current = activations.where((a) => a.isOpen).single;
        continuingUpload =
            current.uploadOpen &&
            current.kind == ActivationKind.initial &&
            !m.clientTime.isAfter(
              current.activatedAt.add(firstUploadClockSkew),
            );
      }
      if (!holds) {
        final firstUpload =
            activations.isEmpty &&
            m.entityType == 'Contest' &&
            !payload.isDelete &&
            stored == null;
        if (!firstUpload) {
          return reject(
            SyncReasonCode.inactiveInstallation,
            'This installation does not administer the contest. Reactivate '
            'it as the primary installation first.',
          );
        }
        bootstrap = true;
        ctx.createdContestId = scope.contestId;
      }
    }

    if (await tx.findTombstone(m.entityType, m.entityId) != null) {
      if (payload.isDelete && PilotLinkCollisions.handles(ctx, m.entityType)) {
        // The link already went with its participant: the same wish twice.
        return _log.accept(tx, ctx, m, MutationPayload.delete);
      }
      return reject(
        SyncReasonCode.entityDeleted,
        'The ${m.entityType} was deleted.',
      );
    }

    // A synced contest carries the zone rule of a created one: its timezone
    // must name a zone the service knows. A contest stored before zones were
    // validated keeps its old zone while a change leaves it as it is, so such
    // a contest never stops synchronizing, and a change to any other field of
    // it is still accepted.
    if (m.entityType == 'Contest' && !payload.isDelete) {
      final zone = payload.entity['timezone'];
      if ((zone is! String || !ContestTimeZones.isValid(zone)) &&
          (stored == null || stored['timezone'] != zone)) {
        return reject(
          SyncReasonCode.invalidPayload,
          zone is String
              ? 'The timezone "$zone" is not a known IANA time zone.'
              : 'The contest carries no timezone; send a known IANA time '
                    'zone id such as "UTC".',
        );
      }
    }

    Map<String, Object?>? contest;
    if (scope is ContestScopeKey) {
      contest = m.entityType == 'Contest'
          ? stored
          : await tx.findEntity('Contest', scope.contestId);
      if (m.entityType != 'Contest' &&
          contest != null &&
          ctx.createdContestId != scope.contestId &&
          !continuingUpload &&
          (contest['admin_lock'] == 'Locked' ||
              contest['lifecycle_state'] == 'Completed')) {
        return reject(
          SyncReasonCode.locked,
          contest['admin_lock'] == 'Locked'
              ? 'The contest is locked. Unlock it to change this.'
              : 'The contest is completed and no longer accepts changes.',
        );
      }
    }

    // Rows it refers to are only looked up once the installation is known to
    // administer the contest and the contest accepts changes, and before
    // anything is read from them, written or reported in a conflict.
    if (!payload.isDelete) {
      final foreign = await SyncScopeGuard.referenceProblem(
        tx,
        ctx,
        m.entityType,
        payload.entity,
        supersedes: payload.supersedes,
      );
      if (foreign != null) return reject(foreign.$1, foreign.$2);
    }

    if (!payload.isDelete &&
        (m.entityType == 'ScoreAttempt' || m.entityType == 'OfficialScore')) {
      final refused = await _scoreReferenceProblem(tx, m, payload.entity);
      if (refused != null) return reject(refused.$1, refused.$2);
    }

    final links = PilotLinkCollisions.handles(ctx, m.entityType);
    if (links) {
      final writer = await _links.writerProblem(tx, ctx, m);
      if (writer != null) return reject(writer.$1, writer.$2);
    }
    if (links && !payload.isDelete) {
      final problem = await _links.targetProblem(tx, ctx, payload.entity);
      if (problem != null) return reject(problem.$1, problem.$2);
    }

    if (!payload.isDelete &&
        m.entityType == 'MatrixAssignment' &&
        payload.entity['lane'] != null &&
        payload.entity['superseded_by_assignment_id'] == null &&
        scope is ContestScopeKey &&
        !continuingUpload &&
        ctx.createdContestId != scope.contestId) {
      // No unique index covers a re-flight's lane (a cancelled re-flight gives
      // its lane back, and its status is on another row), so a live
      // assignment that takes a lane, of any type, is checked here against
      // the re-flight rows too, under the contest's database-backed gate,
      // which every re-flight writer takes: concurrent servers cannot both
      // take a lane.
      await tx.lockContestScores(scope.contestId);
      final taken = await _laneProblem(
        tx,
        m.entityId,
        payload.entity,
        supersedes: payload.supersedes,
      );
      if (taken != null) {
        final message =
            'Lane ${payload.entity['lane']} of group '
            '${payload.entity['group']} is taken by another pilot.';
        if (payload.entity['assignment_type'] == 'Reflight' ||
            taken['assignment_type'] == 'Reflight') {
          return reject(SyncReasonCode.uniqueViolation, message);
        }
        // An ordinary move into a taken lane is a conflict, not a reject: the
        // accepted side keeps the lane, and the director decides which move
        // the service keeps, so the losing move stays visible instead of
        // vanishing as refused.
        return _log.conflict(
          tx,
          ctx,
          m,
          reasonCode: SyncReasonCode.uniqueViolation.code,
          message: message,
          competing: payload,
          accepted: taken,
          currentRevision: taken['revision'] as int?,
        );
      }
    }

    final scoreWrite = const {
      'ScorePlaceholder',
      'ScoreAttempt',
      'OfficialScore',
    }.contains(m.entityType);
    final scoreReset =
        !payload.isDelete &&
        m.entityType == 'MatrixAssignment' &&
        payload.entity['reset_score_revision'] != null;
    if (scope is ContestScopeKey &&
        !scoreWrite &&
        !scoreReset &&
        (m.entityType == 'Contest' ||
            PublicUpdateService.contestLevelTypes.contains(m.entityType))) {
      // A write the public site may show takes the contest's gate before it
      // stores and marks, as the gated publish does: a publish that read the
      // old data cannot clear the marker of a change it did not read (#1206).
      await tx.lockContestScores(scope.contestId);
      stored = await tx.findEntity(m.entityType, m.entityId);
    }
    if ((scoreWrite || scoreReset) && scope is ContestScopeKey) {
      await tx.lockContestScores(scope.contestId);
      // Another gated writer may have committed while this transaction waited.
      stored = await tx.findEntity(m.entityType, m.entityId);
      if (!payload.isDelete &&
          (m.entityType == 'ScoreAttempt' || m.entityType == 'OfficialScore')) {
        final refused = await _scoreReferenceProblem(tx, m, payload.entity);
        if (refused != null) return reject(refused.$1, refused.$2);
      }
      if (!payload.isDelete &&
          scoreWrite &&
          !continuingUpload &&
          ctx.createdContestId != scope.contestId) {
        final placeholder = m.entityType == 'ScorePlaceholder'
            ? payload.entity
            : await tx.findEntity(
                'ScorePlaceholder',
                Id.parse(payload.entity['score_placeholder_id']! as String),
              );
        final assignmentId = placeholder?['assignment_id'];
        if (assignmentId is String) {
          final assignment = await tx.findEntity(
            'MatrixAssignment',
            Id.parse(assignmentId),
          );
          if (m.entityType == 'ScoreAttempt' &&
              assignment != null &&
              assignment['superseded_by_assignment_id'] == null) {
            final latest = _highest(
              await tx.findEntitiesWhere(
                'ContestConfigurationRevision',
                'contest_id',
                scope.contestId,
              ),
              'revision_number',
            );
            final problem = latest == null
                ? null
                : await RoundTaskSyncRules.attemptProblem(
                    tx,
                    latest,
                    payload.entity,
                    assignment,
                  );
            if (problem != null) {
              return reject(SyncReasonCode.staleSource, problem);
            }
          }
          if (assignment?['superseded_by_assignment_id'] != null) {
            final replacement = await tx.findEntity(
              'MatrixAssignment',
              Id.parse(assignment!['superseded_by_assignment_id'] as String),
            );
            // A same-slot score reset replaces the assignment without moving
            // the flight. Its reset metadata, rather than free-form reason
            // text, identifies the operation that cleared this score.
            if (replacement != null &&
                replacement['reset_score_revision'] != null &&
                replacement['scheduled_round_id'] ==
                    assignment['scheduled_round_id'] &&
                replacement['group'] == assignment['group'] &&
                replacement['lane'] == assignment['lane']) {
              return _log.conflict(
                tx,
                ctx,
                m,
                reasonCode: SyncReasonCode.staleSource.code,
                message: 'This score write arrived after the director discarded the score.',
                competing: payload,
                accepted: assignment,
                requiresAction: true,
              );
            }
            return reject(
              SyncReasonCode.staleSource,
              'The assignment was replaced after this score was entered.',
            );
          }
        }
      }
    }
    final step = _Step(
      tx,
      ctx,
      m,
      kind,
      payload,
      stored,
      contest,
      continuingUpload || ctx.createdContestId == scope.contestIdOrNull,
    );
    final result = payload.isDelete
        ? await _delete(step)
        : kind.shape == SyncEntityShape.revisioned
        ? await _saveRevisioned(step)
        : await _saveImmutable(step);

    if (result.outcome == MutationOutcome.accepted) {
      var publicContestWrite = false;
      Map<String, Object?>? acceptedContest;
      if (m.entityType == 'Contest' && !payload.isDelete && stored != null) {
        final after = await tx.findEntity('Contest', m.entityId);
        if (after != null && publicContestChanged(stored, after)) {
          ctx.publicContestChange = true;
          publicContestWrite = true;
          acceptedContest = after;
        }
      }
      // A score reset that keeps the slot marks its round below instead (the
      // draw the public site shows is unchanged); one that moves the pilot to
      // another group or lane changes the draw too.
      var keepsSlot = false;
      if (scoreReset && payload.supersedes != null) {
        final source = await tx.findEntity(
          'MatrixAssignment',
          Id.parse(payload.supersedes!),
        );
        keepsSlot =
            source != null &&
            source['group'] == payload.entity['group'] &&
            source['lane'] == payload.entity['lane'] &&
            source['scheduled_round_id'] ==
                payload.entity['scheduled_round_id'];
      }
      if (scope is ContestScopeKey &&
          (publicContestWrite ||
              (PublicUpdateService.contestLevelTypes.contains(m.entityType) &&
                  !(scoreReset && keepsSlot)))) {
        // A change the public site shows, other than a score: the public
        // results are behind from this commit on, so mark the contest in the
        // transaction that stored it (#1206). A replay stores nothing and
        // never reaches this point, so a retry marks nothing.
        await tx.markContestPublicationPending(
          scope.contestId,
          ctx.clock(),
          identity: publicContestWrite,
          identityContest: acceptedContest,
        );
      }
      final slot = payload.entity['score_placeholder_id'];
      if (m.entityType == 'OfficialScore' &&
          !payload.isDelete &&
          stored == null &&
          scope is ContestScopeKey &&
          slot is String) {
        // The public results are behind from this commit on (#1193): mark the
        // round in the transaction that wrote the score, so a failed publish
        // after the exchange is recovered. Only a score this write stored
        // counts: a resend of a stored one marks nothing.
        await tx.markPublicationPending(Id.parse(slot), ctx.clock());
      }
      if (m.entityType == 'MatrixAssignment' &&
          !payload.isDelete &&
          stored == null &&
          scope is ContestScopeKey &&
          payload.entity['reset_score_revision'] != null) {
        // A native discard resets the score of a slot by replacing its
        // assignment: the public results keep the old score until a publish
        // shows the reset, so mark the round in this transaction (#1193).
        final source = payload.supersedes;
        if (source != null) {
          await tx.markPublicationPendingForAssignment(
            Id.parse(source),
            ctx.clock(),
          );
        }
        await tx.markPublicationPendingForAssignment(m.entityId, ctx.clock());
      }
      if (links) {
        // A change to the stored link ends the reviews that compared it.
        await _links.storedLinkChanged(tx, ctx, m.entityId);
      } else if (payload.isDelete && m.entityType == 'ParticipantProfile') {
        await _links.participantDeleted(tx, ctx, m, m.entityId);
      }
    }

    if (bootstrap && result.outcome == MutationOutcome.accepted) {
      await _openInitialActivation(tx, ctx, scope as ContestScopeKey);
    }
    return result;
  }

  // Saving a revisioned entity ------------------------------------------

  Future<MutationResult> _saveRevisioned(_Step s) async {
    final entity = s.payload.entity;
    final stored = s.stored;
    final base = s.m.baseRevision;

    if (s.m.entityType == 'ReviewRequest') {
      final refusal = _reviewRequestRefusal(
        entity,
        stored,
        initialUploadHistory: s.initialUploadHistory,
      );
      if (refusal != null) {
        return _log.reject(
          s.tx,
          s.ctx,
          s.m,
          SyncReasonCode.unsupportedOperation.code,
          refusal,
          currentRevision: stored?['revision'] as int?,
        );
      }
      // An installation's copy of the supersession is never stored: the
      // service closes an open review itself when it accepts the move or
      // correction that replaced the score, and closes it once. The copy is
      // answered with the stored row, whichever state that is in.
      if (stored != null &&
          !s.initialUploadHistory &&
          (isSameReviewSupersession(stored, entity) ||
              (stored['state'] == 'Submitted' &&
                  entity['state'] == 'Superseded'))) {
        return _acceptStored(s, stored);
      }
    }

    if (stored == null) {
      if (base != null) {
        return _log.reject(
          s.tx,
          s.ctx,
          s.m,
          SyncReasonCode.staleBase.code,
          'The ${s.m.entityType} is not stored, so revision $base is unknown.',
        );
      }
      if (s.m.entityType == 'ParticipantProfile') {
        final owner = entity['owner_account_id'];
        if (owner is String) {
          final held = await s.tx.findEntitiesWhere(
            'ParticipantProfile',
            'owner_account_id',
            Id.parse(owner),
          );
          if (held.length >= maxPilotsPerDirector) {
            return _log.reject(
              s.tx,
              s.ctx,
              s.m,
              SyncReasonCode.pilotLimitReached.code,
              pilotLimitMessage,
            );
          }
        }
      }
      final created = {...entity, 'revision': entity['revision'] ?? 1};
      return _store_(s, created);
    }

    final current = stored['revision'] as int;
    if (base == null) {
      if (jsonEquals(_comparable(stored), _comparable(entity))) {
        return _acceptStored(s, stored);
      }
      return _conflict(
        s,
        SyncReasonCode.staleBase,
        'The ${s.m.entityType} already exists with different content.',
        current,
      );
    }
    if (base == current) {
      return _store_(s, {...entity, 'revision': current + 1});
    }
    if (base > current) {
      return _log.reject(
        s.tx,
        s.ctx,
        s.m,
        SyncReasonCode.staleBase.code,
        'Revision $base is ahead of the stored revision $current.',
        currentRevision: current,
      );
    }

    // The change was made on an older revision than the one stored.
    //
    // The server closed the review itself when it accepted the move or the
    // correction that replaced its score; the installation's own copy of the
    // same transition follows in the aggregate on the revision before.
    if (s.m.entityType == 'ReviewRequest' &&
        _isEquivalentSupersession(entity, stored)) {
      return _acceptStored(s, stored);
    }
    final latest = await _latestAccepted(s, stored);
    if (_directorPrecedence.contains(s.m.entityType) &&
        s.m.authority == Authority.director &&
        latest != null &&
        _byParticipant(latest)) {
      final replaced = MutationPayload.parse(latest.payload).entity;
      final recordId = s.ctx.newId();
      final result = await _store_(s, {
        ...entity,
        'revision': current + 1,
      }, recordId: recordId);
      await _log.silentRecord(
        s.tx,
        s.ctx,
        s.m,
        acceptedMutationId: recordId,
        competingMutationId: latest.id,
        accepted: {...entity, 'revision': current + 1},
        competing: replaced,
        currentRevision: current,
      );
      return result;
    }

    // The server finalized a re-flight whose last score it had just accepted,
    // and the client's own finalization (made on the revision before) now
    // arrives, perhaps in a later batch. They are the same transition: the
    // stored row already says it, so the client's copy is answered with it.
    if (s.m.entityType == 'ReFlight' &&
        _isEquivalentFinalization(entity, stored)) {
      return _acceptStored(s, stored);
    }

    final snapshot = await _snapshotAt(s, base);
    if (snapshot != null && _mayMerge(s)) {
      final merged = FieldMerge.merge(
        base: snapshot,
        current: stored,
        submitted: entity,
      );
      if (merged != null) {
        return _store_(s, {...merged, 'revision': current + 1});
      }
    }
    return _conflict(
      s,
      SyncReasonCode.staleBase,
      'The ${s.m.entityType} changed on revision $current after the revision '
      '$base this change was based on.',
      current,
      acceptedMutation: latest,
    );
  }

  /// Whether [submitted] closes a review as the stored row already says (see
  /// [isSameReviewSupersession]).
  static const _reviewDecisionFields = [
    'state',
    'decision_actor_id',
    'decision_time',
    'decision_message',
    'resulting_attempt_id',
  ];

  /// Why a synced [ReviewRequest] write is refused, or null when it may go on.
  ///
  /// Decisions (approve, reject) are made only by the hosted decision service,
  /// which stores the resulting score in the same transaction. A synced write
  /// may not make or change one, and may not open a request. An installation's
  /// own supersession of a review is answered with the stored row, never
  /// stored (see [_saveRevisioned]). Who asked, and through which invitation,
  /// never changes after the request is stored.
  String? _reviewRequestRefusal(
    Map<String, Object?> submitted,
    Map<String, Object?>? stored, {
    required bool initialUploadHistory,
  }) {
    // A contest's first upload carries its whole history, decisions the hosted
    // service never made included (demo and imported contests).
    if (initialUploadHistory) return null;
    if (stored == null) {
      // Requests are opened only by the hosted participant-review service,
      // which checks who asks and through which invitation. A synced write
      // could name any slot, requester or invitation.
      return 'Review requests are opened only through the hosted review '
          'service.';
    }
    // Everything the participant wrote, and who asked, is fixed once stored.
    for (final field in {...stored.keys, ...submitted.keys}) {
      if (field == 'revision' || _reviewDecisionFields.contains(field)) {
        continue;
      }
      if (!jsonEquals(submitted[field], stored[field])) {
        return 'The $field of a stored review request never changes.';
      }
    }
    final decisionChanged = _reviewDecisionFields.any(
      (f) => submitted[f] != stored[f],
    );
    if (!decisionChanged) return null;
    // Both supersession forms are answered with the stored row, not stored.
    if (isSameReviewSupersession(stored, submitted) ||
        (stored['state'] == 'Submitted' &&
            submitted['state'] == 'Superseded' &&
            submitted['resulting_attempt_id'] == null)) {
      return null;
    }
    return 'Review decisions are made only through the hosted decision '
        'service.';
  }

  bool _isEquivalentSupersession(
    Map<String, Object?> submitted,
    Map<String, Object?> stored,
  ) => isSameReviewSupersession(stored, submitted);

  bool _mayMerge(_Step s) {
    if (!SyncEntityCatalog.fixedAfterConfiguration.contains(s.m.entityType)) {
      return true;
    }
    final contest = s.contest;
    if (s.ctx.scope is! ContestScopeKey || contest == null) return true;
    return _contestStatesOpenToMerge.contains(contest['lifecycle_state']);
  }

  // Saving an entity that never changes ---------------------------------

  Future<MutationResult> _saveImmutable(_Step s) async {
    final entity = s.payload.entity;
    final stored = s.stored;
    if (stored != null) {
      if (jsonEquals(_comparable(stored), _comparable(entity))) {
        return _acceptStored(s, stored);
      }
      return _log.reject(
        s.tx,
        s.ctx,
        s.m,
        SyncReasonCode.locked.code,
        'The ${s.m.entityType} is stored and never changes.',
      );
    }

    switch (s.m.entityType) {
      case 'ContestConfigurationRevision':
        final held = await s.tx.findEntitiesWhere(
          'ContestConfigurationRevision',
          'contest_id',
          (s.ctx.scope as ContestScopeKey).contestId,
        );
        final latest = _highest(held, 'revision_number');
        final number = entity['revision_number'];
        final newest = latest?['revision_number'] as int? ?? 0;
        final problem = await RoundTaskSyncRules.configurationProblem(
          s.tx,
          entity,
        );
        if (problem != null) {
          return _log.reject(
            s.tx,
            s.ctx,
            s.m,
            SyncReasonCode.invalidPayload.code,
            problem,
          );
        }
        if (number != newest + 1) {
          return _conflict(
            s,
            SyncReasonCode.configRevisionConflict,
            'The configuration changed after the revision this one followed.',
            latest == null ? null : newest,
            acceptedEntity: latest,
          );
        }
        if (latest != null && !s.initialUploadHistory) {
          final fixed = await RoundTaskSyncRules.fixedRoundsChanged(
            s.tx,
            (s.ctx.scope as ContestScopeKey).contestId,
            latest,
            entity,
          );
          if (fixed.isNotEmpty) {
            return _conflict(
              s,
              SyncReasonCode.locked,
              RoundTaskRules.fixedMessage(fixed),
              newest,
              acceptedEntity: latest,
            );
          }
        }
      case 'OfficialScore':
        final held = await s.tx.findEntitiesWhere(
          'OfficialScore',
          'score_placeholder_id',
          Id.parse(entity['score_placeholder_id']! as String),
        );
        final latest = _highest(held, 'score_revision');
        final number = entity['score_revision'] as int? ?? 0;
        final newest = latest?['score_revision'] as int? ?? 0;
        if (number <= newest) {
          return _officialScoreCollision(s, latest!, newest);
        }
        await _closeReviewsOfDirectorScore(s, entity);
      case 'MatrixAssignment':
        final supersedes = s.payload.supersedes;
        if (supersedes != null) {
          final sourceId = Id.parse(supersedes);
          final source = await s.tx.findEntity('MatrixAssignment', sourceId);
          if (source == null) {
            return _log.reject(
              s.tx,
              s.ctx,
              s.m,
              SyncReasonCode.invalidPayload.code,
              'The assignment to move is not stored.',
            );
          }
          if (source['superseded_by_assignment_id'] != null) {
            return _conflict(
              s,
              SyncReasonCode.uniqueViolation,
              'The assignment was already moved.',
              null,
              acceptedEntity: source,
            );
          }
          // A flight of a closed re-flight is immutable, whatever the client
          // thought when it made the move.
          if (source['assignment_type'] == 'Reflight') {
            final reFlight = await s.tx.findEntity(
              'ReFlight',
              Id.parse(source['re_flight_id']! as String),
            );
            final status = reFlight?['status'];
            if (status == 'Finalized' || status == 'Cancelled') {
              return _conflict(
                s,
                SyncReasonCode.locked,
                'The re-flight of this flight is ${status.toString().toLowerCase()} '
                'and can no longer change.',
                null,
                acceptedEntity: source,
              );
            }
          }
          final expectedScoreRevision = entity['reset_score_revision'] as int?;
          if (!s.initialUploadHistory) {
            final placeholders = await s.tx.findEntitiesWhere(
              'ScorePlaceholder',
              'assignment_id',
              sourceId,
            );
            // A scored assignment is replaced only by an explicit reset that
            // records the revision it clears; any other move of it would
            // silently reinterpret its scores.
            final scored =
                placeholders.isNotEmpty &&
                placeholders.single['state'] != 'NotEntered';
            if (scored && expectedScoreRevision == null) {
              return _log.reject(
                s.tx,
                s.ctx,
                s.m,
                SyncReasonCode.scoredAssignment.code,
                'The assignment already has scores. A move can clear them '
                'only as an explicit reset that records the score revision '
                'it clears.',
              );
            }
            if (expectedScoreRevision != null) {
              final current = placeholders.isEmpty
                  ? null
                  : placeholders.single['score_revision'] as int?;
              if (current != expectedScoreRevision) {
                return _conflict(
                  s,
                  SyncReasonCode.staleBase,
                  'The score changed after this reset was confirmed. Refresh '
                  'and discard it again if it is still needed.',
                  current,
                );
              }
            }
          }
          await s.tx.markSuperseded(
            sourceId,
            s.m.entityId,
            (s.ctx.scope as ContestScopeKey).contestId,
          );
          await _supersedeReviewsOfMovedSlot(s, sourceId);
        }
    }
    return _store_(s, entity);
  }

  /// Closes the open reviews of the score a synced move replaces.
  ///
  /// The installation may have queued the move before it pulled a review the
  /// server accepted, and a review changes no score revision, so the move
  /// passes every other check. Each review is closed in this transaction, in
  /// the move's aggregate, with an audit event, as a director's move on the
  /// server does.
  Future<void> _supersedeReviewsOfMovedSlot(_Step s, Id sourceId) async {
    final placeholders = await s.tx.findEntitiesWhere(
      'ScorePlaceholder',
      'assignment_id',
      sourceId,
    );
    if (placeholders.isEmpty) return;
    await _closeOpenReviews(
      s,
      Id.parse(placeholders.single['id']! as String),
      'superseded_by_move',
    );
  }

  /// Closes the open reviews of [placeholderId] as `Superseded` for [code],
  /// each with a sync change (in the aggregate of the mutation being decided)
  /// and an audit event. The installation's own copy of the same transition
  /// arrives later in the aggregate and is answered with this one
  /// ([_isEquivalentSupersession]).
  Future<void> _closeOpenReviews(
    _Step s,
    Id placeholderId,
    String code, {
    Map<String, Object?> detail = const {},
  }) async {
    final now = s.ctx.clock();
    for (final stored in await s.tx.findEntitiesWhere(
      'ReviewRequest',
      'score_placeholder_id',
      placeholderId,
    )) {
      final review = ReviewRequest.fromJson(stored);
      if (!review.isOpen) continue;
      final closed = ReviewRequest(
        id: review.id,
        contestId: review.contestId,
        scorePlaceholderId: review.scorePlaceholderId,
        proposedComponents: review.proposedComponents,
        participantMessage: review.participantMessage,
        requesterId: review.requesterId,
        requesterKind: review.requesterKind,
        invitationId: review.invitationId,
        clientMutationId: review.clientMutationId,
        baseScoreRevision: review.baseScoreRevision,
        requestedAt: review.requestedAt,
        state: ReviewRequestState.superseded,
        decisionActorId: s.ctx.accountId,
        decisionTime: now,
        decisionMessage: code,
        revision: review.revision + 1,
      );
      final json = closed.toJson();
      await s.tx.writeEntity('ReviewRequest', json);
      final sequence = await s.tx.highestSequence(s.ctx.scope) + 1;
      await s.tx.recordMutation(
        MutationRecord(
          id: s.ctx.newId(),
          contestId: s.ctx.scope.contestIdOrNull,
          sequence: sequence,
          entityType: 'ReviewRequest',
          entityId: review.id,
          baseRevision: review.revision,
          clientMutationId: 'server:${s.ctx.newId().value}',
          actorId: s.ctx.accountId,
          authority: Authority.system,
          clientTime: now,
          serverAcceptanceTime: now,
          payload: MutationPayload.save(json).toJson(),
          outcome: MutationOutcome.accepted,
          aggregateId: s.m.aggregateId,
        ),
      );
      await s.tx.appendAudit(
        AuditEvent(
          id: s.ctx.newId(),
          entityType: 'ReviewRequest',
          entityId: review.id,
          contestId: s.ctx.scope.contestIdOrNull,
          action: AuditAction.scoreReview,
          actorId: s.ctx.accountId,
          authority: s.m.authority,
          installationId: s.ctx.installationId,
          baseRevision: review.revision,
          resultingRevision: closed.revision,
          serverTimestamp: now,
          clientTimestamp: s.m.clientTime,
          reason: jsonEncode({'v': 1, 'code': code, ...detail}),
          outcome: AuditOutcome.success,
        ),
      );
    }
  }

  /// A slot a director's installation advances to a newer score revision
  /// replaces the score any open review was made on, whichever way the
  /// installation sent it: an outbox written before corrections were grouped
  /// sends the official score and the slot in separate exchanges, and a
  /// review can open in between.
  Future<void> _closeReviewsOfAdvancedSlot(
    _Step s,
    Map<String, Object?> entity,
  ) async {
    if (s.m.entityType != 'ScorePlaceholder' ||
        s.m.authority == Authority.participant ||
        s.initialUploadHistory) {
      return;
    }
    final before = s.stored?['score_revision'] as int? ?? 0;
    final after = entity['score_revision'] as int? ?? 0;
    if (after <= before) return;
    await _closeOpenReviews(
      s,
      s.m.entityId,
      supersededByOfficialSelectionReason,
      detail: {'score_revision': after},
    );
  }

  /// A director's new official score (a correction or an entry, single or
  /// bulk) replaces the score any open review was made on. The installation
  /// cannot know of a review opened after its last pull, and opening one
  /// changes no score revision, so the server closes them here.
  ///
  /// Not for a first upload, which carries the contest's history as it was.
  Future<void> _closeReviewsOfDirectorScore(
    _Step s,
    Map<String, Object?> score,
  ) async {
    if (s.m.authority != Authority.director || s.initialUploadHistory) return;
    await _closeOpenReviews(
      s,
      Id.parse(score['score_placeholder_id']! as String),
      supersededByOfficialSelectionReason,
      detail: {'official_score_id': score['id']},
    );
  }

  /// A director's official score collides with one stored for the same
  /// score revision. If the stored one came from a participant or the
  /// service, the director's wins and the other is kept as a silent record.
  Future<MutationResult> _officialScoreCollision(
    _Step s,
    Map<String, Object?> latest,
    int newest,
  ) async {
    final scope = s.ctx.scope;
    final decided = await s.tx.acceptedMutationsFor(
      scope,
      'OfficialScore',
      Id.parse(latest['id']! as String),
    );
    final by = decided.isEmpty ? null : decided.last;
    if (s.m.authority == Authority.director &&
        by != null &&
        _byParticipant(by)) {
      final renumbered = {...s.payload.entity, 'score_revision': newest + 1};
      await _closeReviewsOfDirectorScore(s, renumbered);
      final recordId = s.ctx.newId();
      final result = await _store_(s, renumbered, recordId: recordId);
      await _log.silentRecord(
        s.tx,
        s.ctx,
        s.m,
        acceptedMutationId: recordId,
        competingMutationId: by.id,
        accepted: renumbered,
        competing: latest,
        currentRevision: newest,
      );
      return result;
    }
    return _conflict(
      s,
      SyncReasonCode.staleBase,
      'The score changed after the revision this decision followed.',
      newest,
      acceptedEntity: latest,
      acceptedMutation: by,
    );
  }

  // Deleting ------------------------------------------------------------

  Future<MutationResult> _delete(_Step s) async {
    final stored = s.stored;
    if (s.m.entityType == 'ReviewRequest' && !s.initialUploadHistory) {
      // A deleted request would leave its slot InReview. Reviews close by
      // decision or supersession, never by deletion.
      return _log.reject(
        s.tx,
        s.ctx,
        s.m,
        SyncReasonCode.unsupportedOperation.code,
        'A review request is never deleted.',
        currentRevision: stored?['revision'] as int?,
      );
    }
    if (s.kind.shape == SyncEntityShape.appendOnly) {
      // The one append-only deletion: the matrix row of a pilot with no
      // scores who left the contest or stopped flying after the draw.
      if (s.m.entityType != 'MatrixAssignment') {
        return _log.reject(
          s.tx,
          s.ctx,
          s.m,
          SyncReasonCode.locked.code,
          'The ${s.m.entityType} is immutable and cannot be deleted.',
        );
      }
      final refusal = await _assignmentDeletionRefusal(s);
      if (refusal != null) {
        return _log.reject(
          s.tx,
          s.ctx,
          s.m,
          SyncReasonCode.locked.code,
          refusal,
        );
      }
    }
    if (stored != null && s.kind.shape == SyncEntityShape.revisioned) {
      final current = stored['revision'] as int;
      final base = s.m.baseRevision;
      if (base != null && base > current) {
        return _log.reject(
          s.tx,
          s.ctx,
          s.m,
          SyncReasonCode.staleBase.code,
          'Revision $base is ahead of the stored revision $current.',
          currentRevision: current,
        );
      }
      if (base != null && base < current) {
        return _conflict(
          s,
          SyncReasonCode.staleBase,
          'The ${s.m.entityType} changed after the revision this deletion '
          'was based on.',
          current,
          acceptedMutation: await _latestAccepted(s, stored),
        );
      }
    }
    if (stored != null) await s.tx.removeEntity(s.m.entityType, s.m.entityId);
    final now = s.ctx.clock();
    await s.tx.saveTombstone(
      Tombstone(
        id: s.ctx.newId(),
        contestId: s.ctx.scope.contestIdOrNull,
        ownerAccountId: s.ctx.scope.ownerAccountIdOrNull,
        entityType: s.m.entityType,
        entityId: s.m.entityId,
        status: TombstoneStatus.acknowledged,
        deletedAt: s.m.clientTime,
        acknowledgedAt: now,
        purgeAfter: now.add(Tombstone.retention),
      ),
    );
    return _log.accept(
      s.tx,
      s.ctx,
      s.m,
      MutationPayload.delete,
      audit: AuditAction.deletion,
    );
  }

  /// Why the deletion of a matrix assignment is refused, or null. Only a
  /// director removes one, and only after its score slot is gone: the slot's
  /// own deletion cannot happen while attempts, official scores or review
  /// requests refer to it, so a row that was ever scored stays.
  Future<String?> _assignmentDeletionRefusal(_Step s) async {
    if (s.m.authority != Authority.director) {
      return 'Only a director removes a matrix assignment.';
    }
    if (s.stored == null) return null;
    final slots = await s.tx.findEntitiesWhere(
      'ScorePlaceholder',
      'assignment_id',
      s.m.entityId,
    );
    if (slots.isNotEmpty) {
      return 'The assignment still has a score slot; remove the empty slot '
          'first.';
    }
    return null;
  }

  // Shared steps --------------------------------------------------------

  Future<MutationResult> _store_(
    _Step s,
    Map<String, Object?> entity, {
    Id? recordId,
  }) async {
    await _closeReviewsOfAdvancedSlot(s, entity);
    await s.tx.writeEntity(s.m.entityType, entity);
    final audit = switch (s.m.entityType) {
      'ScoreAttempt' => AuditAction.scoreAttempt,
      'OfficialScore' => AuditAction.scoreReview,
      _ => null,
    };
    return _log.accept(
      s.tx,
      s.ctx,
      s.m,
      MutationPayload.save(entity, supersedes: s.payload.supersedes),
      revision: entity['revision'] as int?,
      audit: audit,
      recordId: recordId,
    );
  }

  /// Accepts a mutation whose entity is already stored exactly as sent, so a
  /// client that lost its answer still gets a sequence for it.
  Future<MutationResult> _acceptStored(_Step s, Map<String, Object?> stored) =>
      _log.accept(
        s.tx,
        s.ctx,
        s.m,
        MutationPayload.save(stored, supersedes: s.payload.supersedes),
        revision: stored['revision'] as int?,
      );

  Future<MutationResult> _conflict(
    _Step s,
    SyncReasonCode reason,
    String message,
    int? currentRevision, {
    MutationRecord? acceptedMutation,
    Map<String, Object?>? acceptedEntity,
  }) => _log.conflict(
    s.tx,
    s.ctx,
    s.m,
    reasonCode: reason.code,
    message: message,
    competing: s.payload,
    acceptedMutationId: acceptedMutation?.id,
    accepted: acceptedEntity ?? s.stored,
    currentRevision: currentRevision,
  );

  Future<MutationRecord?> _latestAccepted(
    _Step s,
    Map<String, Object?> stored,
  ) async {
    final history = await s.tx.acceptedMutationsFor(
      s.ctx.scope,
      s.m.entityType,
      s.m.entityId,
    );
    return history.isEmpty ? null : history.last;
  }

  Future<Map<String, Object?>?> _snapshotAt(_Step s, int revision) async {
    final history = await s.tx.acceptedMutationsFor(
      s.ctx.scope,
      s.m.entityType,
      s.m.entityId,
    );
    for (final record in history.reversed) {
      final payload = MutationPayload.parse(record.payload);
      if (!payload.isDelete && payload.entity['revision'] == revision) {
        return payload.entity;
      }
    }
    return null;
  }

  Future<void> _openInitialActivation(
    SyncAcceptorTransaction tx,
    ExchangeContext ctx,
    ContestScopeKey scope,
  ) async {
    final now = ctx.clock();
    await tx.saveActivation(
      InstallationActivation(
        id: ctx.newId(),
        contestId: scope.contestId,
        installationId: ctx.installationId!,
        activatedBy: ctx.accountId,
        kind: ActivationKind.initial,
        activatedAt: now,
        uploadOpen: ctx.firstUpload == FirstUploadPhase.open,
      ),
    );
  }

  Future<MutationResult> _constraint(
    SyncAcceptorTransaction tx,
    ExchangeContext ctx,
    SyncMutation m,
    SyncConstraintError error,
  ) async {
    if (error.kind == SyncConstraintKind.unique) {
      final stored = await tx.findEntity(m.entityType, m.entityId);
      return _log.conflict(
        tx,
        ctx,
        m,
        reasonCode: SyncReasonCode.uniqueViolation.code,
        message: 'The change collides with another one: ${error.message}',
        competing: MutationPayload.parse(m.payload),
        accepted: stored,
        currentRevision: stored?['revision'] as int?,
      );
    }
    return _log.reject(
      tx,
      ctx,
      m,
      SyncReasonCode.invalidPayload.code,
      'The change refers to something the service does not have: '
      '${error.message}',
    );
  }

  // Checks --------------------------------------------------------------

  Future<_Refusal?> _scoreReferenceProblem(
    SyncAcceptorTransaction tx,
    SyncMutation m,
    Map<String, Object?> entity,
  ) async {
    final placeholderId = entity['score_placeholder_id'];
    final placeholder = placeholderId is String
        ? await tx.findEntity('ScorePlaceholder', Id.parse(placeholderId))
        : null;
    if (placeholder == null) {
      return (
        SyncReasonCode.unknownFlightGroup,
        'The score refers to a flight group the service does not have yet.',
      );
    }
    // Score, group and round locks (#151) do not refuse a director's change:
    // the contest app's screens block it, and a restored or offline contest
    // uploads its locked rounds before their scores.
    if (m.authority != Authority.director) {
      if (placeholder['locked_by'] != null) {
        return (
          SyncReasonCode.locked,
          'The score is locked. Unlock it to change it.',
        );
      }
      // A locked round or group blocks every score in it, whatever the slot's
      // own flag says.
      final containerLock = await _containerLockProblem(tx, placeholder);
      if (containerLock != null) return containerLock;
    }
    if (m.entityType == 'OfficialScore') {
      final attemptId = entity['score_attempt_id'];
      if (attemptId is! String ||
          await tx.findEntity('ScoreAttempt', Id.parse(attemptId)) == null) {
        return (
          SyncReasonCode.invalidPayload,
          'The official score refers to a score attempt the service does not '
              'have: ${attemptId ?? 'none given'}.',
        );
      }
    }
    final matrixId = entity['matrix_revision_id'];
    if (m.entityType == 'ScoreAttempt' &&
        (matrixId is! String ||
            await tx.findEntity('MatrixRevision', Id.parse(matrixId)) ==
                null)) {
      return (
        SyncReasonCode.unknownMatrixRevision,
        'The score refers to a matrix revision the service does not have yet.',
      );
    }
    return null;
  }

  Future<_Refusal?> _containerLockProblem(
    SyncAcceptorTransaction tx,
    Map<String, Object?> placeholder,
  ) async {
    final assignmentId = placeholder['assignment_id'];
    if (assignmentId is! String) return null;
    final assignment = await tx.findEntity(
      'MatrixAssignment',
      Id.parse(assignmentId),
    );
    final roundId = assignment?['scheduled_round_id'];
    if (assignment == null || roundId is! String) return null;
    final round = await tx.findEntity('Round', Id.parse(roundId));
    if (round?['status'] == 'Locked') {
      return (
        SyncReasonCode.locked,
        'The round is locked. Unlock it to change its scores.',
      );
    }
    final groups = await tx.findEntitiesWhere(
      'RoundGroup',
      'round_id',
      Id.parse(roundId),
    );
    for (final group in groups) {
      if (group['group_number'] == assignment['group'] &&
          group['status'] == 'Locked') {
        return (
          SyncReasonCode.locked,
          'The flight group is locked. Unlock it to change its scores.',
        );
      }
    }
    return null;
  }

  // Small helpers -------------------------------------------------------

  SyncScope _scopeKind(SyncScopeKey scope) => switch (scope) {
    ContestScopeKey() => SyncScope.contest,
    _ => SyncScope.director,
  };

  bool _byParticipant(MutationRecord record) =>
      record.authority == Authority.participant ||
      record.authority == Authority.helper ||
      record.authority == Authority.system;

  Map<String, Object?>? _highest(
    List<Map<String, Object?>> rows,
    String field,
  ) {
    Map<String, Object?>? best;
    for (final row in rows) {
      if (best == null || (row[field]! as int) > (best[field]! as int)) {
        best = row;
      }
    }
    return best;
  }

  /// [entity] without what the service stores differently from what a client
  /// sends: a landing table travels with its entries, which are separate rows.
  /// Whether [submitted] is a re-flight finalization that [stored] already
  /// holds: both are `Finalized` and differ in nothing but who finalized it,
  /// when, and the revision. Any other difference is a real change and takes
  /// the ordinary merge.
  bool _isEquivalentFinalization(
    Map<String, Object?> submitted,
    Map<String, Object?> stored,
  ) {
    if (submitted['status'] != 'Finalized' || stored['status'] != 'Finalized') {
      return false;
    }
    const finalizedOnly = {'revision', 'finalized_by', 'finalized_at'};
    Map<String, Object?> rest(Map<String, Object?> e) => {
      for (final entry in e.entries)
        if (!finalizedOnly.contains(entry.key)) entry.key: entry.value,
    };
    return jsonEquals(rest(submitted), rest(stored));
  }

  Map<String, Object?> _comparable(Map<String, Object?> entity) => {
    for (final e in entity.entries)
      if (e.key != 'results') e.key: e.value,
  };
}

/// Why a mutation is refused before it is looked at in detail.
typedef _Refusal = ScopeRefusal;

/// The state of one mutation while it is decided.
class _Step {
  _Step(
    this.tx,
    this.ctx,
    this.m,
    this.kind,
    this.payload,
    this.stored,
    this.contest,
    this.initialUploadHistory,
  );

  final SyncAcceptorTransaction tx;
  final ExchangeContext ctx;
  final SyncMutation m;
  final SyncEntityKind kind;
  final MutationPayload payload;
  final Map<String, Object?>? stored;
  final Map<String, Object?>? contest;
  final bool initialUploadHistory;
}

/// Thrown inside an operation's transaction to roll it back.
class _OperationRefused implements Exception {
  const _OperationRefused();
}

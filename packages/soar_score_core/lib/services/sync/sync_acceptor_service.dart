import 'dart:convert';

import 'package:logging/logging.dart';

import '../../enums/conflict_resolution_choice.dart';
import '../../enums/audit_action.dart';
import '../../enums/audit_outcome.dart';
import '../../enums/authority.dart';
import '../../enums/sync_reason_code.dart';
import '../../errors/contest_state_error.dart';
import '../../errors/entity_not_found_error.dart';
import '../submission_review.dart';
import '../../enums/mutation_outcome.dart';
import '../../errors/forbidden_error.dart';
import '../../errors/sync_constraint_error.dart';
import '../../errors/sync_refusal.dart';
import '../../models/id.dart';
import '../../models/shared/versioned_payload.dart';
import '../../repositories/recorded_score.dart';
import '../../models/sync/conflict_record.dart';
import '../../models/sync/installation.dart';
import '../../models/sync/mutation_record.dart';
import '../../models/sync/sync_cursor.dart';
import '../../models/sync/system_seed.dart';
import '../../repositories/mutation_metadata.dart';
import '../../repositories/repository.dart';
import '../../repositories/sync_acceptor_store.dart';
import '../../repositories/sync_scope_key.dart';
import '../../sync/sync_protocol.dart';
import 'accepted_change.dart';
import 'conflict_resolver.dart';
import 'exchange_context.dart';
import 'first_upload.dart';
import 'keyed_lock.dart';
import 'mutation_payloads.dart';
import 'mutation_processor.dart';
import '../publication/public_update_service.dart';
import '../recalculation/recalculation_service.dart';
import '../results_service.dart';
import 'mutation_result.dart';
import 'promotion_operation.dart';
import '../matrix/re_flight_service.dart';
import 'discard_operation.dart';
import '../scores_service.dart';
import 'sync_log.dart';
import 'sync_entity_catalog.dart';
import 'sync_exchange.dart';
import 'sync_mutation.dart';
import 'sync_scope_ids.dart';
import 'sync_versions.dart';

final _logger = Logger('SyncAcceptor');

/// The records read at a time to finish an aggregate a page ends in.
const _aggregateBatch = 1000;

/// The server side of the sync protocol: takes an installation's unsent
/// mutations, decides each, and answers with what changed since its cursor.
///
/// Specified in `plan/architecture-requirements/sync-protocol.md`. The
/// service is domain logic; the routes only translate to and from the wire.
class SyncAcceptorService {
  SyncAcceptorService(
    this._repository, {
    required this.versions,
    DateTime Function()? clock,
    Id Function()? newId,
    this.pageSize = SyncProtocol.defaultPageSize,
    this.recalculation,
    this.publicUpdates,
  }) : _clock = clock ?? (() => DateTime.now().toUtc()),
       _newId = newId ?? Id.create;

  /// The protocol and schema ranges accepted.
  final SyncVersions versions;

  /// The most changes one response carries; a longer pull is paged.
  final int pageSize;

  /// Rebuilds a contest's results after an exchange accepted changes to it.
  /// Results are derived data that never sync, so without this the service
  /// holds a synced contest's scores and no standings, and publishing refuses
  /// it as stale. Null (the default) recalculates nothing.
  final RecalculationService? recalculation;

  /// Republishes a contest's public projection after an exchange changed what
  /// the public site shows, as its update mode calls for. Without it a synced
  /// change (a score, a configuration such as dropped rounds, completing the
  /// contest) only reaches the public site at the next manual publish. Null
  /// (the default) publishes nothing; the hosted routes wire it when
  /// publishing is enabled.
  final PublicUpdateService? publicUpdates;

  final Repository _repository;
  final DateTime Function() _clock;
  final Id Function() _newId;

  // Built on first use, so building the service does not touch the store.
  late final SyncAcceptorStore _store = _repository.syncAcceptorStore;
  late final SyncLog _log = SyncLog();
  late final MutationProcessor _processor = MutationProcessor(
    _store,
    log: _log,
    promotion: PromotionOperation(
      _store,
      ScoresService(_repository, clock: _clock, newId: _newId),
      _log,
      _repository,
    ),
    discard: DiscardOperation(_store, _repository, _log),
  );
  late final ConflictResolver _resolver = ConflictResolver(
    _store,
    _clock,
    _newId,
  );
  final KeyedLock _locks = KeyedLock();

  /// The optional operations this service implements, for `GET /sync/info`.
  List<String> get capabilities => const [
    SyncCapabilities.promoteScore,
    SyncCapabilities.discardScore,
    SyncCapabilities.firstUpload,
  ];

  /// The service's clock, for `GET /sync/info`.
  DateTime get serverTime => _clock();

  /// The highest sequence of [scope]'s log, for a client that only wants to
  /// know whether anything changed (`GET /sync/revision`). Reads nothing else.
  ///
  /// Throws a [ForbiddenError] for a scope the account does not own.
  Future<int> revision({required Id accountId, required SyncScopeKey scope}) {
    if (scope is SystemScopeKey) {
      throw ArgumentError.value(
        'system',
        'scope',
        'system data has its own stream',
      );
    }
    return _store.transaction((tx) async {
      await _requireScopeAccess(tx, scope, accountId);
      return tx.highestSequence(scope);
    });
  }

  /// Handles one `POST /sync/exchange`.
  ///
  /// Version negotiation comes first and refuses a client outside the range
  /// before any mutation is looked at. The mutations are then decided one by
  /// one, each in its own transaction, and the changes after the cursor are
  /// read last, so the response includes what the request just accepted.
  ///
  /// Throws a [SyncRefusal] for a version outside the range, a revoked
  /// installation or an expired page token, and a [ForbiddenError] for an
  /// installation or scope the account does not own.
  Future<SyncExchangeOutput> exchange({
    required Id accountId,
    required SyncExchangeInput input,
  }) async {
    versions.require(
      protocolVersion: input.protocolVersion,
      schemaVersion: input.schemaVersion,
    );
    final scope = input.scope;
    if (scope is SystemScopeKey) {
      throw ArgumentError.value(
        'system',
        'scope',
        'system data has its own stream, not an exchange',
      );
    }
    final position = input.pageToken == null
        ? null
        : _readToken(input.pageToken!, input);
    if (position != null && input.mutations.isNotEmpty) {
      throw ArgumentError.value(
        input.mutations.length,
        'mutations',
        'a continuation request carries none',
      );
    }

    await _store.transaction((tx) async {
      await _requireInstallation(tx, accountId, input.installationId);
      await _requireScopeAccess(tx, scope, accountId);
    });

    return _locks.run(scope, () async {
      final ctx = ExchangeContext(
        scope: scope,
        accountId: accountId,
        installationId: input.installationId,
        firstUpload: input.firstUpload,
        clock: _clock,
        newId: _newId,
      );
      final results = <MutationResult>[];
      if (position == null) {
        results.addAll(await _decideAll(ctx, input));
        final firstUpload = _isFirstUpload(scope, input);
        // A first upload arrives in batches, and the client's own finalization
        // of a re-flight may come in a later one: finalizing here would leave
        // it a stale base. The history is finalized by the client; the next
        // ordinary exchange looks again.
        if (!firstUpload) await _finalizeReFlightsAfter(scope, results);
        final resultsCurrent = await _recalculateAfter(
          scope,
          results,
          firstUpload,
        );
        if (!firstUpload) {
          await _publishAfter(
            scope,
            results,
            input.mutations,
            ctx.publicContestChange,
            resultsCurrent,
          );
        }
      }
      final after = position ?? input.lastAcknowledgedSequence;
      return _store.transaction((tx) => _pull(tx, ctx, input, results, after));
    });
  }

  /// Handles `POST /sync/first-upload`: stores a contest the service has never
  /// seen, with its whole history, or nothing at all (see [FirstUpload]).
  ///
  /// A repeat after a lost answer returns the first one. Results are
  /// recalculated afterwards as after a first upload by exchanges: no score
  /// becomes official and nothing is published.
  ///
  /// Throws what [exchange] throws for a version, an installation or a scope,
  /// and a [SyncRefusal] when the upload cannot be stored.
  Future<FirstUploadOutput> firstUpload({
    required Id accountId,
    required FirstUploadInput input,
  }) {
    versions.require(
      protocolVersion: input.protocolVersion,
      schemaVersion: input.schemaVersion,
    );
    final scope = ContestScopeKey(input.contestId);
    return _locks.run(scope, () async {
      final ctx = ExchangeContext(
        scope: scope,
        accountId: accountId,
        installationId: input.installationId,
        clock: _clock,
        newId: _newId,
      );
      final FirstUploadOutput output;
      try {
        output = await _store.transaction((tx) async {
          await _requireInstallation(tx, accountId, input.installationId);
          // The gate, then the log, as every writer of the contest; only then
          // is it known whether the contest is stored.
          await tx.lockContestScores(input.contestId);
          await tx.highestSequence(scope);
          await _requireScopeAccess(tx, scope, accountId);
          return FirstUpload(_store, _log).run(tx, ctx, input.mutations);
        });
      } on SyncConstraintError catch (error) {
        _logger.warning(
          'First upload of contest ${input.contestId.value} refused by a '
          '${error.kind.name} rule: ${error.message}',
        );
        throw SyncRefusal(
          SyncReasonCode.firstUploadRefused.code,
          422,
          'Nothing of the contest was stored: '
          '${error.kind == SyncConstraintKind.unique ? 'two records collide' : 'a record refers to something the service does not have'}.',
        );
      }
      await _recalculateAfter(scope, output.results, true);
      return output;
    });
  }

  /// Checks that [accountId] may decide the conflict [conflictId], so a
  /// route can refuse a foreign or unknown id before it reads a body.
  ///
  /// Throws an [EntityNotFoundError] for an unknown conflict and a
  /// [ForbiddenError] unless the account directs the conflict's scope.
  /// [resolveConflict] repeats the check inside the decision.
  Future<void> requireConflictDecider({
    required Id accountId,
    required Id conflictId,
  }) async {
    await _resolver.find(conflictId, accountId: accountId);
  }

  /// The silent conflict records of [contestId] (a participant's submission
  /// that lost to the director's score and was kept), oldest first. With
  /// [pendingOnly] the acknowledged ones are left out.
  ///
  /// Throws a [ForbiddenError] unless [accountId] directs the contest.
  Future<List<SubmissionConflict>> submissionConflicts({
    required Id accountId,
    required Id contestId,
    bool pendingOnly = false,
  }) async {
    final conflicts = await _store.transaction((tx) async {
      await _requireScopeAccess(tx, ContestScopeKey(contestId), accountId);
      return SubmissionReview(_repository).conflicts(
        tx,
        contestId,
        reasonCode: SyncReasonCode.directorOverParticipant.code,
      );
    });
    return [
      for (final c in conflicts)
        if (!pendingOnly || !c.record.isAcknowledged) c,
    ];
  }

  /// Marks the silent record [conflictId] of [contestId] reviewed by
  /// [accountId]. The record is kept; the change reaches every installation
  /// of the contest as a new version of it, and the decision is audited as a
  /// `ConflictRejected` event (the director let the accepted value stand)
  /// with the reason prefix `acknowledge:`.
  ///
  /// Repeating it changes nothing and audits nothing more. Throws an
  /// [EntityNotFoundError] for an unknown record or one of another contest,
  /// a [ForbiddenError] unless [accountId] directs the contest, and a
  /// [ContestStateError] (`not_acknowledgeable`) for a record that is not a
  /// silent submission record.
  Future<ConflictRecord> acknowledgeConflict({
    required Id accountId,
    required Id contestId,
    required Id conflictId,
  }) {
    final scope = ContestScopeKey(contestId);
    return _locks.run(
      scope,
      () => _store.transaction((tx) async {
        await _requireScopeAccess(tx, scope, accountId);
        // The in-memory lock covers this instance only. Take the scope's
        // database lock first (the order an exchange takes them in), then
        // the row, so a retry on another replica waits and then sees the
        // acknowledgement instead of writing its own.
        await tx.highestSequence(scope);
        final conflict = await tx.findConflictForUpdate(conflictId);
        if (conflict == null || conflict.contestId != contestId) {
          throw EntityNotFoundError(
            entityType: 'ConflictRecord',
            entityId: conflictId,
          );
        }
        if (conflict.requiresAction ||
            conflict.reasonCode !=
                SyncReasonCode.directorOverParticipant.code) {
          throw ContestStateError(
            'not_acknowledgeable',
            'only a kept participant submission is acknowledged; a conflict '
                'that needs a decision is resolved',
          );
        }
        if (conflict.isAcknowledged) return conflict;
        final now = _clock();
        final acknowledged = conflict.acknowledged(by: accountId, at: now);
        final ctx = ExchangeContext(
          scope: scope,
          accountId: accountId,
          clock: _clock,
          newId: _newId,
        );
        await tx.saveConflict(acknowledged);
        await _log.emit(tx, ctx, acknowledged);
        await _log.appendAudit(
          tx,
          ctx,
          SyncMutation(
            id: _newId(),
            clientMutationId: 'acknowledge:${conflict.id.value}',
            entityType: conflict.entityType,
            entityId: conflict.entityId,
            baseRevision: conflict.entityRevision,
            authority: Authority.director,
            clientTime: now,
            payload: const {},
          ),
          AuditAction.conflictRejected,
          AuditOutcome.success,
          reason: 'acknowledge: ${conflict.reasonCode}',
        );
        return acknowledged;
      }),
    );
  }

  /// Ends the open first upload of [scope], when [installationId] holds it:
  /// the contest's history is then under the ordinary lock rules.
  Future<void> _closeFirstUpload(ContestScopeKey scope, Id installationId) =>
      _store.transaction((tx) async {
        for (final activation in await tx.listActivations(scope.contestId)) {
          if (activation.isOpen &&
              activation.installationId == installationId &&
              activation.uploadOpen) {
            await tx.saveActivation(activation.withUploadOpen(false));
          }
        }
      });

  /// Handles `POST /sync/conflicts/{id}/resolve`.
  Future<MutationResult> resolveConflict({
    required Id accountId,
    required Id conflictId,
    required String clientMutationId,
    required ConflictResolutionChoice choice,
    Map<String, Object?>? payload,
  }) async {
    final conflict = await _resolver.find(conflictId, accountId: accountId);
    final scope = conflict.contestId != null
        ? ContestScopeKey(conflict.contestId!) as SyncScopeKey
        : DirectorScopeKey(conflict.ownerAccountId!);
    return _locks.run(
      scope,
      () => _resolver.resolve(
        accountId: accountId,
        conflictId: conflictId,
        clientMutationId: clientMutationId,
        choice: choice,
        payload: payload,
      ),
    );
  }

  /// Handles `GET /sync/system-data`.
  ///
  /// The app ships the system data it needs (`SystemSeed.sequence` is the
  /// version of that set), so the stream holds nothing above an
  /// installation's own seed yet: it answers an empty page at the later of
  /// [afterSequence] and the seed's sequence. A release that changes a
  /// shipped profile raises the seed's sequence and adds the changes here
  /// without a protocol change.
  ({List<AcceptedChange> changes, int systemDataSeq}) systemData({
    required int afterSequence,
  }) => (
    changes: const <AcceptedChange>[],
    systemDataSeq: afterSequence > SystemSeed.sequence
        ? afterSequence
        : SystemSeed.sequence,
  );

  /// Decides the mutations and returns the results in request order.
  ///
  /// The mutation that creates the contest is decided first wherever it sits
  /// in the batch, because the first upload of a contest becomes the
  /// installation's activation and everything else in the batch needs it.
  Future<List<MutationResult>> _decideAll(
    ExchangeContext ctx,
    SyncExchangeInput input,
  ) async {
    final scope = ctx.scope;
    final order = [for (var i = 0; i < input.mutations.length; i++) i];
    if (scope is ContestScopeKey) {
      final creation = order.indexWhere(
        (i) =>
            input.mutations[i].entityType == 'Contest' &&
            input.mutations[i].entityId == scope.contestId,
      );
      if (creation > 0) order.insert(0, order.removeAt(creation));
    }
    final decided = <int, MutationResult>{};
    for (final i in order) {
      final aggregate = input.mutations[i].aggregateId;
      if (aggregate == null) {
        decided[i] = await _processor.process(ctx, input.mutations[i]);
        continue;
      }
      // The mutations of one operation are decided together: all accepted
      // or none, wherever they sit in the request. They are decided where the
      // last of them sits, so everything the operation refers to, which the
      // client sent before its last record, has been decided by then.
      final members = [
        for (final j in order)
          if (input.mutations[j].aggregateId == aggregate) j,
      ];
      if (i != members.last) continue;
      final results = await _processor.processAggregate(ctx, [
        for (final j in members) input.mutations[j],
      ]);
      for (var k = 0; k < members.length; k++) {
        decided[members[k]] = results[k];
      }
    }
    if (scope is ContestScopeKey &&
        input.firstUpload == FirstUploadPhase.finish) {
      await _closeFirstUpload(scope, input.installationId);
    }
    return [for (var i = 0; i < input.mutations.length; i++) decided[i]!];
  }

  /// Whether [input] belongs to the first upload of its contest: it says so,
  /// or it carries the mutation that creates the contest (a contest sent in
  /// one exchange has no phase).
  bool _isFirstUpload(SyncScopeKey scope, SyncExchangeInput input) =>
      input.firstUpload != null ||
      (scope is ContestScopeKey &&
          input.mutations.any(
            (m) =>
                m.entityType == 'Contest' &&
                m.entityId == scope.contestId &&
                m.baseRevision == null,
          ));

  /// Finalizes the re-flights of the contest in [scope] whose flights all
  /// have an official score once [results] accepted a change to it.
  ///
  /// Scores reach the server officially in several ways (a generic score
  /// mutation, a promotion, an automatic acceptance), and the service cannot
  /// know which of them completed a re-flight, so it looks at the stored
  /// state after the exchange. The automatic officialization finalizes too;
  /// this step is the one that does not depend on it, so it also covers a
  /// service built without it. It is not run for a first upload. Finalizing
  /// accepts no score and is safe to repeat. A failure is logged only: the
  /// changes are committed and the next exchange looks again.
  Future<void> _finalizeReFlightsAfter(
    SyncScopeKey scope,
    List<MutationResult> results,
  ) async {
    if (scope is! ContestScopeKey) return;
    if (!results.any((r) => r.outcome == MutationOutcome.accepted)) return;
    try {
      await ReFlightService(
        _repository,
        clock: _clock,
        newId: _newId,
      ).finalizeCompleted(
        scope.contestId,
        metadata: MutationMetadata(
          clientMutationId: 'sync-re-flights/${_newId().value}',
          authority: Authority.system,
          clientTime: _clock(),
        ),
      );
    } on Object catch (error, stackTrace) {
      _logger.warning(
        'Finalizing the re-flights of contest ${scope.contestId} after a '
        'sync failed; the next exchange looks again',
        error,
        stackTrace,
      );
    }
  }

  /// Recalculates the results of the contest in [scope] when [results]
  /// accepted a change to it. The changes are already committed, so a failure
  /// is reported by [RecalculationService] in the log and leaves the results
  /// stale; it never fails the exchange. Returns whether the results are
  /// current afterwards (false: the recalculation failed).
  ///
  /// An exchange that only answers replays changed nothing, so it rewrites
  /// no results, unless an earlier attempt left them stale: its retry then
  /// recalculates, so the retry can finish what the first attempt could not.
  ///
  /// The exchanges of a contest's first upload never accept scores: an
  /// imported contest keeps its pending scores pending, and only a later
  /// trigger (a director action, a new submission, a change of the setting)
  /// evaluates it.
  Future<bool> _recalculateAfter(
    SyncScopeKey scope,
    List<MutationResult> results,
    bool firstUpload,
  ) async {
    final recalculation = this.recalculation;
    if (recalculation == null || scope is! ContestScopeKey) return true;
    final accepted = results.where(
      (r) => r.outcome == MutationOutcome.accepted,
    );
    if (accepted.isEmpty) return true;
    if (accepted.every((r) => r.replayed) &&
        !(await ResultsService(_repository).read(scope.contestId)).isStale) {
      return true;
    }
    final warning = firstUpload
        ? await recalculation.recalculateWithoutOfficialization(
            scope.contestId,
            cause: 'a sync',
          )
        : await recalculation.recalculateAfterEntry(
            scope.contestId,
            cause: 'a sync',
          );
    return warning == null;
  }

  /// Republishes the contest in [scope] when [results] accepted a change the
  /// public site shows, as its public update mode calls for. Runs after the
  /// recalculation, so the projection carries the new results. A failure is
  /// logged only: the changes are committed and the last projection stays
  /// public.
  Future<void> _publishAfter(
    SyncScopeKey scope,
    List<MutationResult> results,
    List<SyncMutation> mutations,
    bool publicContestChanged,
    bool resultsCurrent,
  ) async {
    final publicUpdates = this.publicUpdates;
    if (publicUpdates == null || scope is! ContestScopeKey) return;
    if (!resultsCurrent) {
      // The projection would be refused as stale. The accepted changes
      // publish when the exchange is retried: its replay recalculates, then
      // publishes under the same key.
      _logger.warning(
        'Public update after a sync of contest ${scope.contestId} skipped: '
        'the results are stale',
      );
      return;
    }
    // The results are in the order of the mutations sent, so pair them by
    // position: two mutations may carry the same client mutation id.
    final fresh = <SyncMutation>[];
    final replays = <SyncMutation>[];
    for (var i = 0; i < results.length && i < mutations.length; i++) {
      if (results[i].outcome != MutationOutcome.accepted) continue;
      (results[i].replayed ? replays : fresh).add(mutations[i]);
    }
    // Nothing of the exchange is judged here: its writes marked what is
    // public and behind when they were stored, and a replay publishes what
    // is still pending (#1206).
    if (!results.any((r) => r.outcome == MutationOutcome.accepted)) return;
    final accepted = [
      for (var i = 0; i < results.length && i < mutations.length; i++)
        if (results[i].outcome == MutationOutcome.accepted) mutations[i],
    ];
    try {
      await publicUpdates.afterSync(
        scope.contestId,
        exchangeMutationId: accepted.last.clientMutationId,
      );
    } on Object catch (error, stackTrace) {
      _logger.warning(
        'Public update after a sync of contest ${scope.contestId} failed; '
        'the last projection stays public',
        error,
        stackTrace,
      );
    }
  }

  Future<SyncExchangeOutput> _pull(
    SyncAcceptorTransaction tx,
    ExchangeContext ctx,
    SyncExchangeInput input,
    List<MutationResult> results,
    int after,
  ) async {
    final records = await tx.acceptedAfter(
      ctx.scope,
      after,
      limit: pageSize + 1,
    );
    var more = records.length > pageSize;
    var page = more ? records.sublist(0, pageSize) : records;
    final tail = page.isEmpty ? null : page.last.aggregateId;
    if (more && tail != null) {
      // Never split an aggregate: its records all belong to this page, which
      // may then run past the page size. Read on in batches until the
      // aggregate ends, and report more only when a record follows it.
      var last = page.last.sequence!;
      var reading = true;
      while (reading) {
        final rest = await tx.acceptedAfter(
          ctx.scope,
          last,
          limit: _aggregateBatch + 1,
        );
        final same = rest.takeWhile((r) => r.aggregateId == tail).toList();
        page = [...page, ...same];
        if (same.length < rest.length) {
          // A record of another operation follows.
          more = true;
          reading = false;
        } else if (rest.length > _aggregateBatch) {
          // Every record read belongs to the aggregate and the read was
          // full: the last one is not known to be its end.
          last = same[_aggregateBatch - 1].sequence!;
          page = page.sublist(0, page.length - 1);
        } else {
          more = false;
          reading = false;
        }
      }
    }
    final changes = [for (final record in page) _change(record)];

    final conflicts = [...ctx.conflicts];
    for (final record in page) {
      if (record.entityType != SyncEntityCatalog.conflictRecordType) continue;
      final entity = MutationPayload.parse(record.payload).entity;
      final pointer = SyncConflictPointer(
        id: record.entityId,
        requiresAction:
            entity['requires_action'] == true &&
            entity['resolution'] == 'Pending',
      );
      // A conflict can change more than once in a page (a review replaced by
      // a later edit, then closed): the last record is the one that counts.
      final known = conflicts.indexWhere((c) => c.id == record.entityId);
      if (known >= 0) {
        conflicts[known] = pointer;
      } else {
        conflicts.add(pointer);
      }
    }

    await _noteProgress(tx, ctx, input, finished: !more);
    return SyncExchangeOutput(
      results: results,
      changes: changes,
      conflicts: conflicts,
      nextPageToken: more ? _token(ctx, input, page.last.sequence!) : null,
      serverSequence: await tx.highestSequence(ctx.scope),
    );
  }

  /// Records how far the installation says it has synchronized.
  Future<void> _noteProgress(
    SyncAcceptorTransaction tx,
    ExchangeContext ctx,
    SyncExchangeInput input, {
    required bool finished,
  }) async {
    final now = _clock();
    final installation = await tx.findInstallation(input.installationId);
    if (installation != null) {
      await tx.saveInstallation(
        _copy(installation, seen: now, synced: finished ? now : null),
      );
    }
    final cursor = await tx.findCursor(input.installationId, ctx.scope);
    final held = cursor?.lastSyncedSequence ?? 0;
    if (cursor == null || input.lastAcknowledgedSequence > held) {
      await tx.saveCursor(
        SyncCursor(
          id: cursor?.id ?? _newId(),
          installationId: input.installationId,
          contestId: ctx.scope.contestIdOrNull,
          ownerAccountId: ctx.scope.ownerAccountIdOrNull,
          lastSyncedSequence: input.lastAcknowledgedSequence > held
              ? input.lastAcknowledgedSequence
              : held,
          lastSyncedAt: now,
          updatedAt: now,
        ),
      );
    }
  }

  AcceptedChange _change(MutationRecord record) {
    if (record.entityType == promotionReceiptEntityType ||
        record.entityType == discardReceiptEntityType) {
      return AcceptedChange(
        sequence: record.sequence!,
        entityType: record.entityType,
        entityId: record.entityId,
        revision: 0,
        payload: VersionedPayload.fromJson(record.payload).data,
        aggregateId: record.aggregateId,
      );
    }
    final payload = MutationPayload.parse(record.payload);
    return AcceptedChange(
      sequence: record.sequence!,
      entityType: record.entityType,
      entityId: record.entityId,
      revision: payload.isDelete ? 0 : payload.entity['revision'] as int? ?? 0,
      payload: payload.isDelete
          ? const {'deleted': true}
          : {...payload.entity, 'supersedes': ?payload.supersedes},
      aggregateId: record.aggregateId,
    );
  }

  Future<Installation> _requireInstallation(
    SyncAcceptorTransaction tx,
    Id accountId,
    Id installationId,
  ) async {
    final installation = await tx.findInstallation(installationId);
    if (installation == null || installation.ownerAccountId != accountId) {
      throw ForbiddenError(
        'unknown_installation',
        'Register this installation before it synchronizes.',
      );
    }
    if (installation.revokedAt != null) {
      throw SyncRefusal(
        'inactive_installation',
        403,
        'This installation was revoked and cannot synchronize.',
      );
    }
    return installation;
  }

  Future<void> _requireScopeAccess(
    SyncAcceptorTransaction tx,
    SyncScopeKey scope,
    Id accountId,
  ) async {
    switch (scope) {
      case ContestScopeKey(:final contestId):
        final contest = await tx.findEntity('Contest', contestId);
        if (contest != null && contest['owner_account_id'] != accountId.value) {
          throw ForbiddenError(
            'not_director',
            'only the contest director synchronizes the contest',
          );
        }
      case DirectorScopeKey(:final ownerAccountId):
        if (ownerAccountId != accountId) {
          throw ForbiddenError(
            'not_owner',
            'a director synchronizes only their own data',
          );
        }
      case SystemScopeKey():
        break;
    }
  }

  Installation _copy(
    Installation i, {
    int? systemDataSeq,
    DateTime? seen,
    DateTime? synced,
  }) => Installation(
    id: i.id,
    ownerAccountId: i.ownerAccountId,
    label: i.label,
    platform: i.platform,
    createdAt: i.createdAt,
    lastSeenAt: seen ?? i.lastSeenAt,
    lastSyncAt: synced ?? i.lastSyncAt,
    systemDataSeq: systemDataSeq ?? i.systemDataSeq,
    revokedAt: i.revokedAt,
  );

  /// An opaque token for the next page: the scope, the installation and where
  /// to continue.
  String _token(ExchangeContext ctx, SyncExchangeInput input, int after) =>
      base64Url.encode(
        utf8.encode(
          jsonEncode({
            'scope': _scopeName(ctx.scope),
            'installation': input.installationId.value,
            'after': after,
          }),
        ),
      );

  int _readToken(String token, SyncExchangeInput input) {
    try {
      final data = jsonDecode(
        utf8.decode(base64Url.decode(token)),
      ) as Map<String, Object?>;
      if (data['scope'] == _scopeName(input.scope) &&
          data['installation'] == input.installationId.value &&
          data['after'] is int) {
        return data['after']! as int;
      }
    } on Object {
      // Falls through to the refusal below.
    }
    throw SyncRefusal(
      'page_token_expired',
      410,
      'The page token is no longer valid. Restart the pull from the stored '
          'cursor.',
    );
  }

  String _scopeName(SyncScopeKey scope) => switch (scope) {
    ContestScopeKey(:final contestId) => 'contest:${contestId.value}',
    DirectorScopeKey(:final ownerAccountId) => 'owner:${ownerAccountId.value}',
    SystemScopeKey() => 'system',
  };
}

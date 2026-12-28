import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../../support/acceptor_harness.dart';
import '../../support/backends.dart';

void main() => forEachBackend(_tests);

/// Runs [onGate] right after the contest score gate is taken, as a lock that
/// landed while the exchange waited for it would.
class _GatedStore implements core.SyncAcceptorStore {
  _GatedStore(this.inner);

  final core.SyncAcceptorStore inner;
  Future<void> Function(core.SyncAcceptorTransaction tx)? onGate;

  @override
  Future<T> bufferedTransaction<T>(
    Map<String, Set<core.Id>> rows,
    Future<T> Function(core.SyncAcceptorTransaction tx) body,
  ) => inner.bufferedTransaction(rows, body);

  @override
  Future<T> transaction<T>(
    Future<T> Function(core.SyncAcceptorTransaction tx) body,
  ) => inner.transaction((tx) => body(_GatedTransaction(tx, this)));

  @override
  Future<core.ContestArchiveBuild> buildContestArchive(
    core.Id contestId, {
    required bool full,
  }) => inner.buildContestArchive(contestId, full: full);

  @override
  Future<core.ContestImportReceipt> importContestArchive(
    core.ContestArchiveImport archive,
  ) => inner.importContestArchive(archive);
}

class _GatedTransaction implements core.SyncAcceptorTransaction {
  _GatedTransaction(this.inner, this.store);

  final core.SyncAcceptorTransaction inner;
  final _GatedStore store;

  @override
  Future<void> lockContestScores(core.Id contestId) async {
    await inner.lockContestScores(contestId);
    final hook = store.onGate;
    store.onGate = null;
    await hook?.call(inner);
  }

  @override
  Future<void> markPublicationPending(core.Id placeholderId, DateTime at) =>
      inner.markPublicationPending(placeholderId, at);

  @override
  Future<void> markContestPublicationPending(
    core.Id contestId,
    DateTime at, {
    bool identity = false,
    Map<String, Object?>? identityContest,
  }) => inner.markContestPublicationPending(
    contestId,
    at,
    identity: identity,
    identityContest: identityContest,
  );

  @override
  Future<void> markPublicationPendingForAssignment(
    core.Id assignmentId,
    DateTime at,
  ) => inner.markPublicationPendingForAssignment(assignmentId, at);

  @override
  Future<void> lockParticipantOwner(core.Id ownerAccountId) =>
      inner.lockParticipantOwner(ownerAccountId);

  @override
  Future<core.Installation?> findInstallation(core.Id id) =>
      inner.findInstallation(id);

  @override
  Future<core.Installation?> findInstallationForUpdate(core.Id id) =>
      inner.findInstallationForUpdate(id);

  @override
  Future<List<core.Installation>> listInstallations(core.Id ownerAccountId) =>
      inner.listInstallations(ownerAccountId);

  @override
  Future<core.Installation> saveInstallation(core.Installation installation) =>
      inner.saveInstallation(installation);

  @override
  Future<List<core.InstallationActivation>> listActivations(
    core.Id contestId,
  ) => inner.listActivations(contestId);

  @override
  Future<core.InstallationActivation> saveActivation(
    core.InstallationActivation activation,
  ) => inner.saveActivation(activation);

  @override
  Future<core.SyncCursor?> findCursor(
    core.Id installationId,
    core.SyncScopeKey scope,
  ) => inner.findCursor(installationId, scope);

  @override
  Future<core.SyncCursor> saveCursor(core.SyncCursor cursor) =>
      inner.saveCursor(cursor);

  @override
  Future<Map<String, Object?>?> findEntity(String entityType, core.Id id) =>
      inner.findEntity(entityType, id);

  @override
  Future<List<Map<String, Object?>>> findEntitiesWhere(
    String entityType,
    String field,
    core.Id value,
  ) => inner.findEntitiesWhere(entityType, field, value);

  @override
  Future<void> writeEntity(String entityType, Map<String, Object?> json) =>
      inner.writeEntity(entityType, json);

  @override
  Future<void> removeEntity(String entityType, core.Id id) =>
      inner.removeEntity(entityType, id);

  @override
  Future<void> markSuperseded(
    core.Id sourceId,
    core.Id movedId,
    core.Id contestId,
  ) => inner.markSuperseded(sourceId, movedId, contestId);

  @override
  Future<core.MutationRecord?> findMutation(
    core.SyncScopeKey scope,
    String clientMutationId,
  ) => inner.findMutation(scope, clientMutationId);

  @override
  Future<List<core.MutationRecord>> decidedMutationsFor(
    core.SyncScopeKey scope,
    String entityType,
    core.Id entityId,
  ) => inner.decidedMutationsFor(scope, entityType, entityId);

  @override
  Future<List<core.MutationRecord>> acceptedMutationsFor(
    core.SyncScopeKey scope,
    String entityType,
    core.Id entityId,
  ) => inner.acceptedMutationsFor(scope, entityType, entityId);

  @override
  Future<int> highestSequence(core.SyncScopeKey scope) =>
      inner.highestSequence(scope);

  @override
  Future<void> recordMutation(core.MutationRecord record) =>
      inner.recordMutation(record);

  @override
  Future<List<core.MutationRecord>> acceptedAfter(
    core.SyncScopeKey scope,
    int afterSequence, {
    required int limit,
  }) => inner.acceptedAfter(scope, afterSequence, limit: limit);

  @override
  Future<core.Tombstone?> findTombstone(String entityType, core.Id entityId) =>
      inner.findTombstone(entityType, entityId);

  @override
  Future<void> saveTombstone(core.Tombstone tombstone) =>
      inner.saveTombstone(tombstone);

  @override
  Future<core.ConflictRecord?> findConflict(core.Id id) =>
      inner.findConflict(id);

  @override
  Future<core.ConflictRecord?> findConflictForUpdate(core.Id id) =>
      inner.findConflictForUpdate(id);

  @override
  Future<void> saveConflict(core.ConflictRecord conflict) =>
      inner.saveConflict(conflict);

  @override
  Future<List<core.ConflictRecord>> conflictsNeedingAction(
    core.SyncScopeKey scope,
  ) => inner.conflictsNeedingAction(scope);

  @override
  Future<List<core.ConflictRecord>> silentConflicts(
    core.SyncScopeKey scope, {
    required String reasonCode,
  }) => inner.silentConflicts(scope, reasonCode: reasonCode);

  @override
  Future<void> appendAudit(core.AuditEvent event) => inner.appendAudit(event);
}

class _GatedRepository extends Repository {
  _GatedRepository(super.database) : gated = null;

  _GatedStore? gated;

  @override
  core.SyncAcceptorStore get syncAcceptorStore =>
      gated ??= _GatedStore(super.syncAcceptorStore);
}

/// A locked round or group refuses a helper's synced scores (#151), whether
/// the lock is there before the contest gate or lands behind it. A director's
/// are taken: the contest app's screens are what hold those back.
void _tests(Backend backend) {
  late AcceptorHarness harness;
  late core.Id contestId;
  late core.ContestScopeKey scope;
  late core.Id slot;
  late _GatedRepository repository;
  late SyncAcceptorService service;
  late Map<String, Object?> round;
  late core.MatrixAssignment assignment;

  setUp(() async {
    harness = await AcceptorHarness.open(backend);
    contestId = await harness.drawContestOnClient();
    scope = core.ContestScopeKey(contestId);
    await harness.uploadAll(contestId);
    final matrix = await MatrixService(harness.clientRepository)
        .current(contestId);
    final first = matrix.rounds.firstWhere((r) => r.ordinal == 1);
    assignment = matrix.assignments.firstWhere(
      (a) => a.scheduledRoundId == first.id,
    );
    slot = assignment.id;
    round = (await harness.stored('Round', first.id))!;
    await ScoresService(harness.clientRepository).enterOfficialScore(
      contestId,
      slot,
      clientMutationId: 'entry-1',
      baseScoreRevision: 0,
      components: const {
        'time_flown': 540,
        'launch_height': 200,
        'landing': 'points_50',
      },
      actorId: harness.account,
      metadata: core.MutationMetadata(
        clientMutationId: 'entry-1',
        authority: core.Authority.director,
        clientTime: DateTime.utc(2026, 10, 14),
        actorId: harness.account,
      ),
    );
    await harness.exchange(scope, mutations: await harness.outbox(scope));
    repository = _GatedRepository(harness.server.db);
    service = SyncAcceptorService(
      repository,
      versions: const SyncVersions.exactly(1),
    );
  });
  tearDown(() => harness.close());

  Future<void> lockRound(core.SyncAcceptorTransaction? tx) async {
    final json = {...round, 'status': 'Locked'};
    if (tx != null) {
      await tx.writeEntity('Round', json);
    } else {
      await harness.server.stores.of('Round').upsertJson(json);
    }
  }

  Future<Map<String, Object?>> lockedGroup() async {
    final stored = (await harness.server.stores.of('RoundGroup').all())
        .cast<core.RoundGroup>()
        .where(
          (g) =>
              g.roundId == assignment.scheduledRoundId &&
              g.groupNumber == assignment.group,
        )
        .toList();
    return core.RoundGroup(
      id: stored.isEmpty ? core.Id.create() : stored.single.id,
      contestId: contestId,
      roundId: assignment.scheduledRoundId,
      groupNumber: assignment.group,
      status: core.GroupStatus.locked,
      lockedBy: harness.account,
      lockedAt: DateTime.utc(2026, 10, 14),
      revision: stored.isEmpty ? 1 : stored.single.revision + 1,
    ).toJson();
  }

  Future<void> lockGroup(core.SyncAcceptorTransaction? tx) async {
    if (tx != null) {
      await tx.writeEntity('RoundGroup', await lockedGroup());
    } else {
      await harness.server.stores
          .of('RoundGroup')
          .upsertJson(await lockedGroup());
    }
  }

  Future<SyncMutation> changeTo(
    String type, {
    core.Authority authority = core.Authority.helper,
  }) async {
    final stored =
        (await harness.server.stores.of(type).all()).single as dynamic;
    return harness.save(type, {
      ...(stored.toJson() as Map<String, Object?>),
      'id': core.Id.create().value,
    }, authority: authority);
  }

  Future<SyncExchangeOutput> send(SyncMutation mutation) => service.exchange(
    accountId: harness.account,
    input: SyncExchangeInput(
      protocolVersion: 1,
      schemaVersion: 1,
      installationId: harness.installationA,
      scope: scope,
      lastAcknowledgedSequence: 0,
      mutations: [mutation],
    ),
  );

  for (final type in ['ScoreAttempt', 'OfficialScore']) {
    for (final (name, lock) in [('round', lockRound), ('group', lockGroup)]) {
      test('a $name lock before the gate refuses a $type', () async {
        await lock(null);

        final out = await send(await changeTo(type));

        expect(out.results.single.reasonCode, 'locked');
        expect(out.results.single.outcome, core.MutationOutcome.rejected);
        expect(out.results.single.reasonCode, 'locked');
      });

      test('a $name lock behind the gate refuses a $type', () async {
        final mutation = await changeTo(type);
        repository.syncAcceptorStore;
        repository.gated!.onGate = lock;

        final out = await send(mutation);

        expect(out.results.single.reasonCode, 'locked');
        expect(out.results.single.outcome, core.MutationOutcome.rejected);
        expect(out.results.single.reasonCode, 'locked');
      });

      test('a $name lock does not refuse a director\'s $type', () async {
        await lock(null);

        final out = await send(
          await changeTo(type, authority: core.Authority.director),
        );

        expect(out.results.single.reasonCode, isNot('locked'));
      });
    }
  }

  test('an unlocked round and group do not refuse a score as locked', () async {
    final out = await send(await changeTo('ScoreAttempt'));

    expect(out.results.single.reasonCode, isNot('locked'));
  });
}

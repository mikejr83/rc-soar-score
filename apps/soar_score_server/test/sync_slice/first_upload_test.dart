import 'package:drift/drift.dart' show Variable;
import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:soar_score_sync/soar_score_sync.dart';
import 'package:test/test.dart';

import 'restored_competition.dart';
import 'sync_slice_support.dart';

/// An imported contest goes up in one request, through the real engine, API
/// and database.
void main() => forEachSyncSliceBackend(_tests);

void _tests(SyncSliceBackend backend) {
  late SyncSliceServer server;
  late SyncSliceInstallation laptop;

  setUp(() async {
    server = await SyncSliceServer.open(backend);
    laptop = await server.openInstallation();
  });
  tearDown(() async {
    await laptop.close();
    await server.close();
  });

  Iterable<BridgedExchange> contestPushes() => server.bridge.exchanges.where(
    (e) => e.scope == 'contest' && e.mutationCount > 0,
  );

  /// Whether an import would refuse to replace the contest as synced.
  Future<bool> countsAsSynced(core.RestoreIdentity identity) async =>
      (await ContestImportRepository(laptop.database).restoreTarget(
        core.ImportOwner(signedInAccountId: server.director),
        identity,
      )).synced;

  /// Renames the contest on [laptop], as the director does.
  Future<void> rename(core.Id contestId, String name) async {
    final contests = laptop.repository.contestRepository;
    final contest = (await contests.findById(contestId))!;
    await contests.save(
      core.Contest.fromJson({...contest.toJson(), 'name': name}),
      metadata: core.MutationMetadata(
        clientMutationId: 'rename-$name',
        authority: core.Authority.director,
        clientTime: DateTime.now().toUtc(),
        actorId: server.director,
      ),
    );
  }

  Future<String> serverName(core.Id contestId) async =>
      (await server.repository.contestRepository.findById(contestId))!.name;

  /// Makes the service refuse one record of the outbox.
  Future<void> spoil(core.Id contestId, {required bool spoiled}) =>
      laptop.database.customUpdate(
        'UPDATE mutation_records SET authority = ? '
        "WHERE contest_id = ? AND entity_type = 'Round'",
        variables: [
          Variable<String>(spoiled ? 'Helper' : 'Director'),
          Variable<String>(contestId.value),
        ],
      );

  test('the director data and then the contest, in one request', () async {
    final (:contestId, :flights, identity: _) = await restoreCompetition(
      laptop,
    );
    final scope = core.ContestScopeKey(contestId);
    await rename(contestId, 'Before');
    final records = await laptop.pendingCount(scope);

    expect(await laptop.sync(scope), isNull);

    expect(server.bridge.firstUploads.single, hasLength(records));
    expect(contestPushes(), isEmpty);
    expect(
      await laptop.pendingCount(core.DirectorScopeKey(server.director)),
      0,
    );
    expect(await laptop.pendingCount(scope), 0);
    expect(await laptop.rejectedMutations(scope), isEmpty);
    expect(await laptop.syncStore.readCursor(scope), records);
    expect(await server.count('official_scores'), flights);
    expect(await serverName(contestId), 'Before');
    final local = await ResultsService(laptop.repository).read(contestId);
    final remote = await ResultsService(server.repository).read(contestId);
    expect(
      [
        for (final s in remote.standings)
          (s.contestParticipationId, s.place, s.overallScore),
      ],
      [
        for (final s in local.standings)
          (s.contestParticipationId, s.place, s.overallScore),
      ],
    );

    // A second device of the director receives all of it.
    final tablet = await server.openInstallation(label: 'Tablet');
    addTearDown(tablet.close);
    expect(await tablet.sync(core.DirectorScopeKey(server.director)), isNull);
    expect(await tablet.sync(scope), isNull);
    for (final table in ['matrix_assignments', 'official_scores', 'rounds']) {
      expect(await tablet.count(table), await laptop.count(table));
    }
  });

  test('a lost answer: the retry stores and downloads nothing', () async {
    final (:contestId, flights: _, :identity) = await restoreCompetition(
      laptop,
    );
    final scope = core.ContestScopeKey(contestId);
    final records = await laptop.pendingCount(scope);
    expect(await countsAsSynced(identity), isFalse);
    server.bridge.failNextFirstUploadAfterCommit();

    expect(await laptop.sync(scope), SyncFailureKind.offline);

    expect(await laptop.pendingCount(scope), records);
    // The service may hold it, so an import must not replace it.
    expect(await countsAsSynced(identity), isTrue);
    final stored = await server.count('mutation_records');
    await rename(contestId, 'After');
    server.bridge.exchanges.clear();

    expect(await laptop.sync(scope), isNull);

    expect(server.bridge.firstUploads, hasLength(2));
    // Only the edit made since went up as a change, and the pull before it
    // started after the whole upload.
    expect(contestPushes().single.clientMutationIds, ['rename-After']);
    expect(
      server.bridge.exchanges.firstWhere((e) => e.scope == 'contest').cursor,
      records,
    );
    expect(await server.count('mutation_records'), stored + 1);
    expect(await laptop.pendingCount(scope), 0);
    expect(await serverName(contestId), 'After');
  });

  test('an edit during the upload stays pending and goes up next', () async {
    final (:contestId, flights: _, identity: _) = await restoreCompetition(
      laptop,
    );
    final scope = core.ContestScopeKey(contestId);
    final pendingDuring = <int>[];
    server.bridge.duringFirstUpload = () async {
      await rename(contestId, 'During');
      pendingDuring.add(await laptop.pendingCount(scope));
    };

    expect(await laptop.sync(scope), isNull);

    expect(server.bridge.firstUploads.single, isNot(contains('rename-During')));
    expect(pendingDuring.single, server.bridge.firstUploads.single.length + 1);
    expect(contestPushes().single.clientMutationIds, ['rename-During']);
    expect(contestPushes().single.firstUpload, isNull);
    expect(await serverName(contestId), 'During');
    expect(await laptop.pendingCount(scope), 0);
  });

  test('a refusal keeps all of it local and is not repeated', () async {
    final (:contestId, flights: _, :identity) = await restoreCompetition(
      laptop,
    );
    final scope = core.ContestScopeKey(contestId);
    final records = await laptop.pendingCount(scope);
    await spoil(contestId, spoiled: true);

    expect(await laptop.sync(scope), SyncFailureKind.firstUploadRefused);

    expect(await laptop.pendingCount(scope), records);
    expect(await server.count('contests'), 0);
    expect(await server.count('installation_activations'), 0);
    expect(await countsAsSynced(identity), isFalse);

    expect(await laptop.sync(scope), SyncFailureKind.firstUploadRefused);
    expect(server.bridge.firstUploads, hasLength(1));

    await spoil(contestId, spoiled: false);
    expect(await laptop.engine.syncScope(scope, manual: true), isNull);
    expect(server.bridge.firstUploads, hasLength(2));
    expect(await laptop.pendingCount(scope), 0);
  });

  test('a changed contest is sent again after a refusal', () async {
    final (:contestId, flights: _, identity: _) = await restoreCompetition(
      laptop,
    );
    final scope = core.ContestScopeKey(contestId);
    await spoil(contestId, spoiled: true);
    await laptop.sync(scope);
    await spoil(contestId, spoiled: false);
    await rename(contestId, 'Corrected');

    expect(await laptop.sync(scope), isNull);
    expect(await serverName(contestId), 'Corrected');
  });

  test('without a connection nothing is marked', () async {
    final (:contestId, flights: _, :identity) = await restoreCompetition(
      laptop,
    );
    server.bridge.goOffline();

    expect(
      await laptop.sync(core.ContestScopeKey(contestId)),
      SyncFailureKind.offline,
    );
    expect(await countsAsSynced(identity), isFalse);
  });

  for (final (limit, maxMutations, maxBytes) in [
    ('mutations', 10, 1 << 24),
    ('bytes', 10000, 20000),
  ]) {
    test('an import over the limit of $limit stays replaceable until it is '
        'sent', () async {
      final (:contestId, flights: _, :identity) = await restoreCompetition(
        laptop,
      );
      final scope = core.ContestScopeKey(contestId);
      final engine = SyncEngine(
        store: laptop.syncStore,
        applier: laptop.applier,
        gateway: ApiClientSyncGateway(server.bridge.clientFor(server.director)),
        config: SyncEngineConfig(
          installationId: laptop.installationId,
          label: 'Small requests',
          platform: core.Platform.windows,
          schemaVersion: laptop.database.schemaVersion,
          maxExchangeMutations: maxMutations,
          maxExchangeBytes: maxBytes,
        ),
      );
      addTearDown(engine.dispose);
      server.bridge.contestUnreachable = true;

      expect(await engine.syncScope(scope), SyncFailureKind.offline);

      expect(server.bridge.firstUploads, isEmpty);
      expect(contestPushes(), isEmpty);
      expect(await countsAsSynced(identity), isFalse);

      // A mark an earlier unanswered upload left is kept.
      await laptop.syncStore.beginFirstUpload(contestId, fits: (_) => true);
      expect(await engine.syncScope(scope), SyncFailureKind.offline);
      expect(await countsAsSynced(identity), isTrue);
    });
  }

  test('an older service gets the contest in exchanges', () async {
    server.bridge.withoutFirstUpload = true;
    final (:contestId, :flights, identity: _) = await restoreCompetition(
      laptop,
    );
    final scope = core.ContestScopeKey(contestId);
    await laptop.sync(core.DirectorScopeKey(server.director));

    expect(await laptop.sync(scope), isNull);

    expect(server.bridge.firstUploads, isEmpty);
    expect(contestPushes(), isNotEmpty);
    expect(await server.count('official_scores'), flights);
    expect(await laptop.pendingCount(scope), 0);
  });

  test('a contest made in the app keeps using exchanges', () async {
    final contestId = await drawContest(laptop.repository, server.director);
    final scope = core.ContestScopeKey(contestId);
    await laptop.sync(core.DirectorScopeKey(server.director));

    expect(await laptop.sync(scope), isNull);

    expect(server.bridge.firstUploads, isEmpty);
    expect(contestPushes(), isNotEmpty);
  });
}

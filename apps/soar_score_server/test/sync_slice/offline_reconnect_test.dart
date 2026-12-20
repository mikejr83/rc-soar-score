import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_sync/soar_score_sync.dart' show SyncFailureKind;
import 'package:test/test.dart';

import 'sync_slice_support.dart';

/// Scenario 2 (ticket 037, issue #91): "Offline edits followed by reconnect:
/// pull first, then push, with no duplicates after a retried request."
///
/// The director edits a score while the installation is away from the service,
/// and the service itself moves on meanwhile. The reconnect pulls the hosted
/// change before it pushes the edit, and an edit whose answer is lost after
/// the service committed it is retried under the same client mutation ids
/// without storing anything twice.
void main() {
  forEachSyncSliceBackend((backend) {
    late SyncSliceServer server;
    late SyncSliceInstallation laptop;
    late core.Id contestId;
    late core.ContestScopeKey scope;

    setUp(() async {
      server = await SyncSliceServer.open(backend);
      laptop = await server.openInstallation(label: 'Field laptop');
      contestId = await drawContest(laptop.repository, server.director);
      scope = core.ContestScopeKey(contestId);
      // The contest is on the service before the offline phase begins.
      expect(await laptop.sync(core.DirectorScopeKey(server.director)), isNull);
      expect(await laptop.sync(scope), isNull);
      expect(await laptop.pendingCount(scope), 0);
    });

    tearDown(() async {
      await laptop.close();
      await server.close();
    });

    test(
      'the reconnect pulls first, then pushes, and a retried request '
      'duplicates nothing',
      () async {
        final slots = await firstRoundSlots(laptop.repository, contestId);

        // The director enters a score while the laptop is away from the
        // service: it is stored locally and waits in the outbox.
        await enterOfficial(
          laptop,
          contestId,
          slots.first,
          clientMutationId: 'entry-1',
        );
        expect(await laptop.pendingCount(scope), greaterThan(0));

        // The service moves on while the laptop is offline: a write the
        // service makes itself.
        server.bridge.goOffline();
        final repository = server.repository.contestRepository;
        final contest = (await repository.findById(contestId))!;
        await repository.save(
          contest.copyWithState(
            lifecycleState: core.LifecycleState.running,
            updatedAt: DateTime.utc(2026, 10, 20),
          ),
          metadata: core.MutationMetadata(
            clientMutationId: 'hosted-1',
            authority: core.Authority.participant,
            clientTime: DateTime.utc(2026, 10, 20),
          ),
        );

        // The offline sync fails as unreachable, and the edit stays pending.
        expect(await laptop.sync(scope), SyncFailureKind.offline);
        expect(await laptop.pendingCount(scope), greaterThan(0));

        // Back online, the sync pulls first, then pushes.
        final before = server.bridge.exchanges.length;
        server.bridge.goOnline();
        expect(await laptop.sync(scope), isNull);

        final carried = server.bridge.exchanges.sublist(before);
        expect(
          carried.first.mutationCount,
          0,
          reason: 'the reconnect pulls before it pushes',
        );
        final push = carried.firstWhere((e) => e.mutationCount > 0);
        expect(push.clientMutationIds, contains('entry-1'));

        // The hosted change arrived, and the offline edit reached the
        // service exactly once.
        final stored = await laptop.stores.of('Contest').findJson(contestId);
        expect(stored!['lifecycle_state'], 'Running');
        expect(await server.count('official_scores'), 1);
        expect(await server.count('score_attempts'), 1);
        expect(await laptop.pendingCount(scope), 0);
        expect(await laptop.rejectedMutations(scope), isEmpty);

        // A second edit whose answer is lost after the service committed it:
        // the retry repeats the same client mutation ids, and the service
        // stores the edit once.
        await enterOfficial(
          laptop,
          contestId,
          slots[1],
          clientMutationId: 'entry-2',
        );
        server.bridge.failNextMutationExchangeAfterCommit();
        expect(await laptop.sync(scope), isNotNull);
        expect(await server.count('official_scores'), 2);
        expect(await laptop.pendingCount(scope), greaterThan(0));

        expect(await laptop.sync(scope), isNull);
        expect(await server.count('official_scores'), 2);
        expect(await laptop.pendingCount(scope), 0);
        expect(await laptop.rejectedMutations(scope), isEmpty);

        final pushes = server.bridge.exchanges
            .where((e) => e.mutationCount > 0)
            .toList();
        expect(
          pushes.last.clientMutationIds,
          pushes[pushes.length - 2].clientMutationIds,
          reason: 'the retry repeated the same client mutation ids',
        );
      },
    );
  });
}
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_sync/soar_score_sync.dart' show SyncFailureKind;
import 'package:test/test.dart';

import 'sync_slice_support.dart';

/// Scenario 3 (ticket 037, issue #91): "A timeout after the server committed:
/// the retry returns the original outcome and creates nothing new."
///
/// The bridge loses the answer of one mutation-carrying exchange after the
/// handler has committed it, as a timeout would. The score is stored once,
/// the retry sends the same client mutation ids again, and the service answers
/// with the original outcome without storing anything a second time.
void main() {
  forEachSyncSliceBackend((backend) {
    late SyncSliceServer server;
    late SyncSliceInstallation laptop;

    setUp(() async {
      server = await SyncSliceServer.open(backend);
      laptop = await server.openInstallation(label: 'Field laptop');
    });

    tearDown(() async {
      await laptop.close();
      await server.close();
    });

    test(
      'a retry after a lost answer commits the score exactly once',
      () async {
        final contestId = await drawContest(laptop.repository, server.director);
        final scope = core.ContestScopeKey(contestId);
        expect(
          await laptop.sync(core.DirectorScopeKey(server.director)),
          isNull,
        );
        expect(await laptop.sync(scope), isNull);

        final slots = await firstRoundSlots(laptop.repository, contestId);
        await enterOfficial(
          laptop,
          contestId,
          slots.first,
          clientMutationId: 'entry-timeout',
        );
        expect(await laptop.pendingCount(scope), greaterThan(0));

        // The next mutation-carrying exchange commits on the service and then
        // loses its answer, as a timeout after the commit would.
        server.bridge.failNextMutationExchangeAfterCommit();
        expect(await laptop.sync(scope), SyncFailureKind.offline);

        // The service committed the score although the laptop never saw it.
        expect(await server.count('official_scores'), 1);
        expect(await server.count('score_attempts'), 1);
        final committedRecords =
            (await server.database
                    .customSelect('SELECT COUNT(*) AS n FROM mutation_records')
                    .getSingle())
                .read<int>('n');

        // The lost exchange carried the score's mutations...
        final lost = server.bridge.exchanges.last;
        expect(lost.mutationCount, greaterThan(0));

        // ...and the retry sends them again under the same client mutation ids.
        expect(await laptop.sync(scope), isNull);
        final retry = server.bridge.exchanges.last;
        expect(retry.mutationCount, greaterThan(0));
        expect(retry.clientMutationIds, lost.clientMutationIds);

        // The retry answered with the original outcome and created nothing new:
        // the score is stored once and the mutation log grew by no row.
        expect(await server.count('official_scores'), 1);
        expect(await server.count('score_attempts'), 1);
        final recordsAfterRetry =
            (await server.database
                    .customSelect('SELECT COUNT(*) AS n FROM mutation_records')
                    .getSingle())
                .read<int>('n');
        expect(recordsAfterRetry, committedRecords);

        // The laptop holds the outcome: nothing pending, nothing rejected.
        expect(await laptop.pendingCount(scope), 0);
        expect(await laptop.rejectedMutations(scope), isEmpty);
        final placeholder = (await server.stores.of('ScorePlaceholder').all())
            .cast<core.ScorePlaceholder>()
            .firstWhere((p) => p.assignmentId == slots.first);
        expect(placeholder.state, core.ScorePlaceholderState.official);
      },
    );
  });
}

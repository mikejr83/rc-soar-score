import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:test/test.dart';

import 'sync_slice_support.dart';

/// Scenario 1 (ticket 037, issue #91): "Initial sync of a new installation,
/// then write-through of a score edit."
///
/// The first test is the pull half: a new installation's first syncs receive
/// what the service already holds. The second is the write-through half: an
/// installation's first sync carries its own contest up, and a score edit it
/// makes afterwards is stored by the service.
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
      'a new installation receives what the service holds on its first sync',
      () async {
        // Another installation made the contest earlier and pushed it, so
        // the service holds the whole contest before this installation has
        // ever synced.
        final office = await server.openInstallation(label: 'Office');
        addTearDown(office.close);
        final contestId = await drawContest(office.repository, server.director);
        expect(
          await office.sync(core.DirectorScopeKey(server.director)),
          isNull,
        );
        expect(await office.sync(core.ContestScopeKey(contestId)), isNull);

        // This installation's first syncs receive the contest scope and the
        // director's profiles.
        expect(
          await laptop.sync(core.DirectorScopeKey(server.director)),
          isNull,
        );
        final scope = core.ContestScopeKey(contestId);
        expect(await laptop.sync(scope), isNull);

        // It holds the contest, the draw and the director's profiles.
        expect(
          await laptop.repository.contestRepository.findById(contestId),
          isNotNull,
        );
        final stored = await laptop.stores.of('Contest').findJson(contestId);
        expect(stored!['lifecycle_state'], 'Ready');
        final officeMatrix = await MatrixService(office.repository)
            .current(contestId);
        final laptopMatrix = await MatrixService(laptop.repository)
            .current(contestId);
        expect(
          laptopMatrix.assignments.map((a) => a.id),
          officeMatrix.assignments.map((a) => a.id),
        );
        expect(laptopMatrix.rounds.length, 2);
        expect((await laptop.stores.of('ParticipantProfile').all()).length, 4);
        expect(await laptop.pendingCount(scope), 0);
        expect(await laptop.rejectedMutations(scope), isEmpty);
      },
    );

    test('a score edit is written through to the service', () async {
      // This installation made the contest while away from the service: its
      // first sync carries the whole contest up.
      final contestId = await drawContest(laptop.repository, server.director);
      final scope = core.ContestScopeKey(contestId);
      expect(await laptop.sync(core.DirectorScopeKey(server.director)), isNull);
      expect(await laptop.sync(scope), isNull);
      expect(
        await server.repository.contestRepository.findById(contestId),
        isNotNull,
      );
      expect(await laptop.pendingCount(scope), 0);

      // The director enters a score: it is stored locally first, then the
      // sync writes it through.
      final slots = await firstRoundSlots(laptop.repository, contestId);
      await enterOfficial(
        laptop,
        contestId,
        slots.first,
        clientMutationId: 'entry-1',
      );
      expect(await laptop.pendingCount(scope), greaterThan(0));

      expect(await laptop.sync(scope), isNull);

      // The edit reached the service, and the installation holds nothing
      // pending or rejected.
      expect(await server.count('official_scores'), 1);
      expect(await server.count('score_attempts'), 1);
      final placeholder = (await server.stores.of('ScorePlaceholder').all())
          .cast<core.ScorePlaceholder>()
          .firstWhere((p) => p.assignmentId == slots.first);
      expect(placeholder.state, core.ScorePlaceholderState.official);
      expect(placeholder.scoreRevision, 1);
      final stored = await server.stores.of('Contest').findJson(contestId);
      expect(stored!['lifecycle_state'], 'Running');
      expect(await laptop.pendingCount(scope), 0);
      expect(await laptop.rejectedMutations(scope), isEmpty);
    });
  });
}

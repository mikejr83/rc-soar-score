import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:test/test.dart';

import 'sync_slice_support.dart';

/// Scenario 4 (ticket 037, issue #91): "Batch with one rejected mutation:
/// siblings commit and only the failed one remains in the outbox."
///
/// Two score entries go up in one batch while the first slot's placeholder is
/// locked on the service in the meantime. The free slot's mutations commit;
/// the locked slot's are rejected and stay in the outbox as rejected, and
/// nothing of the free slot is rejected.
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

    test('a rejected mutation leaves its siblings committed', () async {
      final contestId = await drawContest(laptop.repository, server.director);
      final scope = core.ContestScopeKey(contestId);
      expect(await laptop.sync(core.DirectorScopeKey(server.director)), isNull);
      expect(await laptop.sync(scope), isNull);

      final slots = await firstRoundSlots(laptop.repository, contestId);
      // Both entries wait in the outbox; one batch carries them up.
      await enterOfficial(
        laptop,
        contestId,
        slots[0],
        clientMutationId: 'entry-locked',
      );
      await enterOfficial(
        laptop,
        contestId,
        slots[1],
        clientMutationId: 'entry-free',
      );

      // The service locks the first slot's placeholder before the batch
      // arrives: its mutations are refused, the other slot's are not.
      await server.stores.of('ScorePlaceholder').upsertJson({
        ...(await server.stores
                .of('ScorePlaceholder')
                .all())
            .cast<core.ScorePlaceholder>()
            .firstWhere((p) => p.assignmentId == slots[0])
            .toJson(),
        'locked_by': server.director.value,
        'locked_at': '2026-10-14T00:00:00Z',
      });

      expect(await laptop.sync(scope), isNull);

      // The sibling committed: the free slot's score is stored once, the
      // locked slot's is not.
      expect(await server.count('official_scores'), 1);
      expect(await server.count('score_attempts'), 1);
      final storedFree = (await server.stores
              .of('ScorePlaceholder')
              .all())
          .cast<core.ScorePlaceholder>()
          .firstWhere((p) => p.assignmentId == slots[1]);
      expect(storedFree.state, core.ScorePlaceholderState.official);
      final storedLocked = (await server.stores
              .of('ScorePlaceholder')
              .all())
          .cast<core.ScorePlaceholder>()
          .firstWhere((p) => p.assignmentId == slots[0]);
      expect(storedLocked.state, isNot(core.ScorePlaceholderState.official));

      // Only the failed score's mutations remain in the outbox, as rejected;
      // the siblings left the outbox as accepted. The failed entry's contest
      // transition to Running failed with it (dependency_failed).
      final lockedPlaceholder =
          (await laptop.repository.scorePlaceholderRepository
              .findForAssignment(slots[0]))!;
      final lockedAttempt = (await laptop.repository.scoreAttemptRepository
          .listForPlaceholder(lockedPlaceholder.id)).single;
      final lockedOfficials = await laptop.repository.officialScoreRepository
          .listForPlaceholder(lockedPlaceholder.id);
      final freePlaceholder =
          (await laptop.repository.scorePlaceholderRepository
              .findForAssignment(slots[1]))!;
      final freeAttempt = (await laptop.repository.scoreAttemptRepository
          .listForPlaceholder(freePlaceholder.id)).single;
      final freeOfficials = await laptop.repository.officialScoreRepository
          .listForPlaceholder(freePlaceholder.id);
      final failedChain = {
        lockedPlaceholder.id.value,
        lockedAttempt.id.value,
        for (final official in lockedOfficials) official.id.value,
        contestId.value,
      };
      final freeChain = {
        freePlaceholder.id.value,
        freeAttempt.id.value,
        for (final official in freeOfficials) official.id.value,
      };
      final rejected = await laptop.rejectedMutations(scope);
      expect(rejected, isNotEmpty);
      expect(
        rejected.every((m) => failedChain.contains(m.entityId.value)),
        isTrue,
      );
      expect(
        rejected.any((m) => freeChain.contains(m.entityId.value)),
        isFalse,
      );
      final refusedAttempt = rejected.firstWhere(
        (m) => m.entityType == 'ScoreAttempt',
      );
      expect(refusedAttempt.entityId, lockedAttempt.id);
      expect(refusedAttempt.reasonCode, 'locked');

      // Every mutation reached an outcome: nothing waits to be sent again.
      expect(await laptop.pendingCount(scope), 0);
    });
  });
}
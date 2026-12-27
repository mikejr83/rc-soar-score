import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:test/test.dart';

import 'sync_slice_support.dart';

/// Scenario 4 (ticket 037, issue #91): "Batch with one rejected mutation:
/// siblings commit and only the failed one remains in the outbox."
///
/// Two score entries go up in one batch while the first slot's assignment is
/// replaced on the service in the meantime. The other slot's mutations commit;
/// the replaced slot's are rejected and stay in the outbox as rejected, and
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
        clientMutationId: 'entry-replaced',
      );
      await enterOfficial(
        laptop,
        contestId,
        slots[1],
        clientMutationId: 'entry-free',
      );

      // The service replaces the first slot's assignment before the batch
      // arrives: its mutations are refused, the other slot's are not.
      final first = (await server.stores.of('MatrixAssignment').all())
          .cast<core.MatrixAssignment>()
          .firstWhere((a) => a.id == slots[0]);
      await server.stores.of('MatrixAssignment').upsertJson({
        ...first.toJson(),
        'superseded_by_assignment_id': slots[1].value,
      });

      expect(await laptop.sync(scope), isNull);

      // The sibling committed: the free slot's score is stored once, the
      // locked slot's is not.
      expect(await server.count('official_scores'), 1);
      expect(await server.count('score_attempts'), 1);
      final storedFree = (await server.stores.of('ScorePlaceholder').all())
          .cast<core.ScorePlaceholder>()
          .firstWhere((p) => p.assignmentId == slots[1]);
      expect(storedFree.state, core.ScorePlaceholderState.official);
      final storedReplaced = (await server.stores.of('ScorePlaceholder').all())
          .cast<core.ScorePlaceholder>()
          .firstWhere((p) => p.assignmentId == slots[0]);
      expect(storedReplaced.state, isNot(core.ScorePlaceholderState.official));

      // Only the failed score's mutations remain in the outbox, as rejected;
      // the siblings left the outbox as accepted. The failed entry's contest
      // transition to Running failed with it (dependency_failed).
      final replacedPlaceholder = (await laptop
          .repository
          .scorePlaceholderRepository
          .findForAssignment(slots[0]))!;
      final replacedAttempt =
          (await laptop.repository.scoreAttemptRepository.listForPlaceholder(
            replacedPlaceholder.id,
          )).single;
      final replacedOfficials = await laptop.repository.officialScoreRepository
          .listForPlaceholder(replacedPlaceholder.id);
      final freePlaceholder = (await laptop
          .repository
          .scorePlaceholderRepository
          .findForAssignment(slots[1]))!;
      final freeAttempt =
          (await laptop.repository.scoreAttemptRepository.listForPlaceholder(
            freePlaceholder.id,
          )).single;
      final freeOfficials = await laptop.repository.officialScoreRepository
          .listForPlaceholder(freePlaceholder.id);
      final failedChain = {
        replacedPlaceholder.id.value,
        replacedAttempt.id.value,
        for (final official in replacedOfficials) official.id.value,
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
      expect(refusedAttempt.entityId, replacedAttempt.id);
      expect(refusedAttempt.reasonCode, 'stale_source');

      // Every mutation reached an outcome: nothing waits to be sent again.
      expect(await laptop.pendingCount(scope), 0);
    });
  });
}

import 'package:soar_score_api/soar_score_api.dart'
    show ContestActionRequest, LockRequest;
import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:test/test.dart';

import 'sync_slice_support.dart';

/// Scenario 14 (ticket 037, issue #91): "Locked score and locked-state
/// rejections carry actionable reasons."
///
/// A contest that is locked refuses a synced score entry through the real
/// handler and engine with the sync protocol's `locked` reason code — which is
/// in the actionable set — on both the client's record and the server's
/// mutation record, and the rest of the entry operation is refused with it
/// (`dependency_failed`), so none of it is applied. Score, group and round
/// locks refuse nothing a director syncs: the contest app's screens hold those
/// back. The locks are applied through the product's own routes (`POST
/// /contests/{id}/locks` and the contest `lock` action).
///
/// An entry is one operation — attempt, official score, placeholder and the
/// contest transition share an aggregate and are decided as a unit — so the
/// refused operation's records carry the operation-level refusal message,
/// while the level-specific text is emitted to the server log.
void main() {
  forEachSyncSliceBackend((backend) {
    late SyncSliceServer server;
    late SyncSliceInstallation laptop;
    late core.Id contestId;
    late core.ContestScopeKey scope;

    setUp(() async {
      server = await SyncSliceServer.open(backend);
      laptop = await server.openInstallation(label: 'Field laptop');
      // Two groups per round, so a group lock and a round lock can be told
      // apart by what they refuse.
      contestId = await drawContest(
        laptop.repository,
        server.director,
        groupsPerRound: 2,
      );
      scope = core.ContestScopeKey(contestId);
      expect(await laptop.sync(core.DirectorScopeKey(server.director)), isNull);
      expect(await laptop.sync(scope), isNull);
    });

    tearDown(() async {
      await laptop.close();
      await server.close();
    });

    /// The slots of round [ordinal] and group [group], as drawn.
    Future<List<core.Id>> slotsIn(int ordinal, int group) async {
      final matrix = await MatrixService(laptop.repository).current(contestId);
      final roundId = matrix.rounds.firstWhere((r) => r.ordinal == ordinal).id;
      return [
        for (final assignment in matrix.assignments)
          if (assignment.scheduledRoundId == roundId &&
              assignment.group == group)
            assignment.id,
      ];
    }

    Future<core.MutationRecord> serverRecordOf(String clientMutationId) async {
      final record = await server.repository.syncAcceptorStore.transaction(
        (tx) async => await tx.findMutation(scope, clientMutationId),
      );
      expect(record, isNotNull);
      return record!;
    }

    Future<LockOutcome> lock(
      String scopeName, {
      core.Id? roundId,
      int? group,
      core.Id? slot,
    }) => server.bridge
        .clientFor(server.director)
        .changeLock(
          contestId,
          LockRequest(
            action: 'lock',
            scope: scopeName,
            roundId: roundId?.value,
            group: group,
            assignmentId: slot?.value,
          ),
        );

    /// The client store's refused ScoreAttempt of the entry operation — the
    /// culprit of its group — with the server's record of the same refusal,
    /// and the sibling records. Asserts the refusal is the actionable
    /// `locked` code on both sides and the rest of the operation failed with
    /// it.
    Future<
      ({
        core.MutationRecord client,
        core.MutationRecord server,
        List<core.MutationRecord> siblings,
      })
    >
    refusedEntry() async {
      final rejected = await laptop.rejectedMutations(scope);
      final client = rejected.firstWhere((m) => m.entityType == 'ScoreAttempt');
      expect(client.reasonCode, 'locked');
      // The code is in the actionable set: the director can clear the lock.
      expect(core.SyncReasonCode.isActionableCode(client.reasonCode), isTrue);
      final record = await serverRecordOf(client.clientMutationId);
      expect(record.reasonCode, 'locked');
      final siblings = [
        for (final m in rejected)
          if (m.clientMutationId != client.clientMutationId)
            await serverRecordOf(m.clientMutationId),
      ];
      expect(siblings, isNotEmpty);
      for (final sibling in siblings) {
        expect(sibling.reasonCode, 'dependency_failed');
      }
      return (client: client, server: record, siblings: siblings);
    }

    for (final level in ['score', 'group', 'round']) {
      test('a $level lock does not refuse the director\'s entry', () async {
        final slot = (await slotsIn(1, 1)).first;
        await enterOfficial(
          laptop,
          contestId,
          slot,
          clientMutationId: 'entry-under-lock',
        );
        final matrix = await MatrixService(laptop.repository)
            .current(contestId);
        final round1 = matrix.rounds.firstWhere((r) => r.ordinal == 1);

        final outcome = await lock(
          level,
          slot: level == 'score' ? slot : null,
          roundId: level == 'score' ? null : round1.id,
          group: level == 'group' ? 1 : null,
        );
        expect(outcome.changed, isTrue);

        expect(await laptop.sync(scope), isNull);

        expect(await server.count('official_scores'), 1);
        expect(await laptop.rejectedMutations(scope), isEmpty);
        expect(await laptop.pendingCount(scope), 0);
      });
    }

    test('a locked contest refuses changes with the contest reason', () async {
      final slot = (await slotsIn(1, 1)).first;
      await enterOfficial(
        laptop,
        contestId,
        slot,
        clientMutationId: 'entry-locked-contest',
      );

      // The director locks the whole contest through its action route.
      final stored = await server.repository.contestRepository.findById(
        contestId,
      );
      await server.bridge
          .clientFor(server.director)
          .applyContestAction(
            contestId,
            ContestActionRequest(
              action: core.ContestAction.lock,
              baseRevision: stored!.revision,
            ),
          );

      expect(await laptop.sync(scope), isNull);

      expect(await server.count('official_scores'), 0);
      await refusedEntry();
      expect(await laptop.pendingCount(scope), 0);
    });
  });
}

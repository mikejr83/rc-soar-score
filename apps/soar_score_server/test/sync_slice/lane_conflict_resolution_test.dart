import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart' show EntityStores;
import 'package:test/test.dart';

import 'sync_slice_support.dart';

/// The director's decisions for the #1239 lane-collision conflict, end to
/// end over the real handler and engine: the conflict holds both moves as
/// submitted, taking the competing move is refused while the accepted one
/// holds the lane, a merged decision needs its payload, a retried decision
/// replays its first answer, and resolution moves no score.
///
/// Every test starts from the scenario-8 setup of
/// `two_moves_one_lane_test.dart`: the office moves a pilot into a free lane
/// and syncs, the laptop takes over the administration and — still holding
/// the office's move unseen — moves another pilot into the same free lane,
/// and its sync answers the move as a conflict. What each test then adds is
/// one decision the director could make about it.
void main() {
  forEachSyncSliceBackend((backend) {
    late SyncSliceServer server;
    late SyncSliceInstallation office;
    late SyncSliceInstallation laptop;

    setUp(() async {
      server = await SyncSliceServer.open(backend);
      office = await server.openInstallation(label: 'Office desktop');
      laptop = await server.openInstallation(label: 'Field laptop');
    });

    tearDown(() async {
      await office.close();
      await laptop.close();
      await server.close();
    });

    /// The scenario-8 setup up to the recorded conflict, with an official
    /// score on the office's moved flight so the tests can show a decision
    /// moving none. Returns the ids the tests assert on.
    Future<
      ({
        core.Id contestId,
        core.ContestScopeKey scope,
        ({core.Id roundId, int group, int lane}) free,
        core.Id moveOffice,
        core.Id moveLaptop,
        core.ConflictRecord conflict,
      })
    >
    competingMoves() async {
      // Five pilots in two groups leave the smaller group's top lane free.
      final contestId = await drawContest(
        office.repository,
        server.director,
        rounds: 1,
        pilots: 5,
        groupsPerRound: 2,
        coreOptions: const {'lane_mode': 'Random'},
      );
      final scope = core.ContestScopeKey(contestId);

      core.MutationMetadata meta(String id) => core.MutationMetadata(
        clientMutationId: id,
        authority: core.Authority.director,
        clientTime: DateTime.utc(2026, 10, 14),
        actorId: server.director,
      );

      // The office draws and syncs first, opening the contest's activation.
      expect(await office.sync(core.DirectorScopeKey(server.director)), isNull);
      expect(await office.sync(scope), isNull);
      // The laptop pulls the drawn matrix.
      expect(await laptop.sync(core.DirectorScopeKey(server.director)), isNull);
      expect(await laptop.sync(scope), isNull);

      // The lane the draw left free, and two pilots of another group to move
      // into it.
      final free = await findFreeLaneSlot(office.repository, contestId);
      final drawn = await MatrixService(office.repository).current(contestId);
      final movable = [
        for (final assignment in drawn.assignments)
          if (assignment.scheduledRoundId == free.roundId &&
              assignment.group != free.group)
            assignment,
      ];
      expect(
        movable.length,
        greaterThanOrEqualTo(2),
        reason: 'the draw must leave two pilots outside the free lane group',
      );

      // The office moves its pilot into the free lane, scores the flight and
      // syncs; the service accepts both, the lane being free there.
      final moveOffice = core.Id.create();
      await AssignmentMoveService(office.repository).move(
        contestId,
        movable[0].id,
        id: moveOffice,
        group: free.group,
        lane: free.lane,
        reason: 'The office moves a pilot into the free lane.',
        actorId: server.director,
        metadata: meta('move-office-1'),
      );
      await enterOfficial(
        office,
        contestId,
        moveOffice,
        clientMutationId: 'score-office-1',
      );
      expect(await office.sync(scope), isNull);
      expect(
        await server.count('official_scores'),
        greaterThan(0),
        reason: "the office's score must reach the service before the conflict",
      );

      // The laptop takes over the administration, so the move it is about to
      // make is one the service may answer rather than refuse as inactive.
      // The takeover closes the office's activation, yet the office still
      // decides the conflict below: resolution follows the account, not the
      // activation.
      await InstallationSyncService(server.repository).activate(
        accountId: server.director,
        contestId: contestId,
        installationId: laptop.installationId,
        kind: core.ActivationKind.replacement,
      );

      // The laptop, still holding the office's move unseen, moves another
      // pilot into the same free lane. The move succeeds locally: the lane is
      // free in the laptop's view.
      final moveLaptop = core.Id.create();
      await AssignmentMoveService(laptop.repository).move(
        contestId,
        movable[1].id,
        id: moveLaptop,
        group: free.group,
        lane: free.lane,
        reason: 'The laptop moves a pilot into the same free lane.',
        actorId: server.director,
        metadata: meta('move-laptop-1'),
      );

      // The laptop's sync pulls the office's move into the lane its own
      // pending move holds — the #1239 moment — and the push answers the
      // laptop's move as a conflict. The office pulls the conflict record.
      expect(await laptop.sync(scope), isNull);
      expect(await office.sync(scope), isNull);
      final conflicts = await office.syncStore.conflictsNeedingAction(scope);
      expect(conflicts, hasLength(1));

      return (
        contestId: contestId,
        scope: scope,
        free: free,
        moveOffice: moveOffice,
        moveLaptop: moveLaptop,
        conflict: conflicts.single,
      );
    }

    test('the losing move cannot take the lane back: taking it is refused and '
        'keeping the accepted one converges', () async {
      final s = await competingMoves();

      // The conflict holds both moves as submitted: the accepted side is
      // the office's move, the competing side the laptop's, and the reason
      // names the contested slot the director sees beside them.
      expect(s.conflict.acceptedPayload?['id'], s.moveOffice.value);
      expect(s.conflict.acceptedPayload?['lane'], s.free.lane);
      expect(s.conflict.competingPayload?['id'], s.moveLaptop.value);
      expect(
        s.conflict.competingPayload?['reason'],
        'The laptop moves a pilot into the same free lane.',
      );
      expect(
        s.conflict.reason,
        'Lane ${s.free.lane} of group ${s.free.group} '
        'is taken by another pilot.',
      );

      final officialBefore = await server.count('official_scores');
      final attemptsBefore = await server.count('score_attempts');

      // Taking the competing move is refused: the accepted move holds the
      // lane (and the laptop's source still flies its credited round), so
      // the decision's write breaks a live index and rolls back.
      final taken = await office.engine.resolveConflict(
        s.scope,
        s.conflict.id,
        clientMutationId: 'resolve-take',
        choice: core.ConflictResolutionChoice.tookCompeting,
      );
      expect(taken.failure, isNull);
      expect(taken.result?.outcome, core.MutationOutcome.rejected);
      expect(taken.result?.reasonCode, 'unique_violation');

      // The refused decision wrote nothing: the conflict stays open, the
      // laptop's move never entered the service's matrix, and no score
      // moved.
      expect(
        await office.syncStore.conflictsNeedingAction(s.scope),
        hasLength(1),
      );
      expect(await server.count('official_scores'), officialBefore);
      expect(await server.count('score_attempts'), attemptsBefore);
      final serverLive = await liveAssignmentIds(server.stores, s.contestId);
      expect(serverLive, contains(s.moveOffice));
      expect(serverLive, isNot(contains(s.moveLaptop)));

      // Keeping the accepted move resolves: the laptop's move loses, and
      // still no score moved.
      final kept = await office.engine.resolveConflict(
        s.scope,
        s.conflict.id,
        clientMutationId: 'resolve-kept',
        choice: core.ConflictResolutionChoice.keptAccepted,
      );
      expect(kept.failure, isNull);
      expect(kept.accepted, isTrue);
      expect(await server.count('official_scores'), officialBefore);
      expect(await server.count('score_attempts'), attemptsBefore);
      expect(await office.syncStore.conflictsNeedingAction(s.scope), isEmpty);

      // Both devices converge on the service's matrix.
      expect(await office.sync(s.scope), isNull);
      expect(await laptop.sync(s.scope), isNull);
      final converged = await liveAssignmentIds(server.stores, s.contestId);
      expect(await liveAssignmentIds(office.stores, s.contestId), converged);
      expect(await liveAssignmentIds(laptop.stores, s.contestId), converged);
    });

    test('a merged decision without its payload is refused and the conflict '
        'stays open', () async {
      final s = await competingMoves();

      final merged = await office.engine.resolveConflict(
        s.scope,
        s.conflict.id,
        clientMutationId: 'resolve-merge',
        choice: core.ConflictResolutionChoice.merged,
      );
      expect(merged.failure, isNull);
      expect(merged.result?.outcome, core.MutationOutcome.rejected);
      expect(merged.result?.reasonCode, 'invalid_payload');

      // Nothing was decided or written: the conflict waits, and the
      // laptop's move never entered the service's matrix.
      expect(
        await office.syncStore.conflictsNeedingAction(s.scope),
        hasLength(1),
      );
      expect(
        await liveAssignmentIds(server.stores, s.contestId),
        isNot(contains(s.moveLaptop)),
      );
    });

    test(
      'a retried decision replays its first answer and a later one is stale',
      () async {
        final s = await competingMoves();

        final first = await office.engine.resolveConflict(
          s.scope,
          s.conflict.id,
          clientMutationId: 'resolve-r1',
          choice: core.ConflictResolutionChoice.keptAccepted,
        );
        expect(first.failure, isNull);
        expect(first.accepted, isTrue);
        expect(first.result?.replayed, isNot(true));

        // The same decision retried answers from its record: nothing is
        // decided or written twice.
        final retry = await office.engine.resolveConflict(
          s.scope,
          s.conflict.id,
          clientMutationId: 'resolve-r1',
          choice: core.ConflictResolutionChoice.keptAccepted,
        );
        expect(retry.failure, isNull);
        expect(retry.accepted, isTrue);
        expect(retry.result?.replayed, isTrue);
        expect(retry.result?.sequence, first.result?.sequence);

        // A decision after the conflict is resolved is stale.
        final later = await office.engine.resolveConflict(
          s.scope,
          s.conflict.id,
          clientMutationId: 'resolve-r2',
          choice: core.ConflictResolutionChoice.keptAccepted,
        );
        expect(later.failure, isNull);
        expect(later.result?.outcome, core.MutationOutcome.rejected);
        expect(later.result?.reasonCode, 'stale_base');

        expect(await office.syncStore.conflictsNeedingAction(s.scope), isEmpty);
        expect(
          await liveAssignmentIds(server.stores, s.contestId),
          contains(s.moveOffice),
        );
      },
    );
  });
}

/// The ids of the contest's live (not superseded) assignments in [stores].
Future<Set<core.Id>> liveAssignmentIds(
  EntityStores stores,
  core.Id contestId,
) async {
  final assignments = (await stores.of('MatrixAssignment').all())
      .cast<core.MatrixAssignment>();
  return {
    for (final assignment in assignments)
      if (assignment.contestId == contestId && !assignment.isSuperseded)
        assignment.id,
  };
}

import 'package:soar_score_api/soar_score_api.dart' show ContestActionRequest;
import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart' show EntityStores;
import 'package:test/test.dart';

import 'sync_slice_support.dart';

/// The #1239 lane-collision recovery under a locked contest — the D.12 angle.
///
/// Two boundaries are pinned here, both read off the server's own ordering:
///
/// 1. The conflict resolver answers a decision about a locked contest only on
///    the `keptAccepted` path. `ConflictResolver._resolve` saves a
///    `keptAccepted` decision before it looks at the contest, but refuses
///    `tookCompeting` and `merged` with the `locked` reason once the contest is
///    `Locked` or `Completed` (`conflict_resolver.dart`: the gate sits after the
///    `keptAccepted` branch). A director therefore cannot sneak a losing move
///    back into a closed contest, but can always clear a conflict by keeping the
///    accepted move.
///
/// 2. A move pushed into a locked contest is refused `locked` by the contest
///    lock check, which runs before the lane pre-check that would otherwise turn
///    the collision into a `unique_violation` conflict (`mutation_processor.dart`:
///    the lock gate precedes the lane gate). So the laptop's colliding move in
///    the reproducer ends as a plain `locked` refusal — no conflict is recorded —
///    while its row still yields on the pull so the accepted move lands.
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

    core.MutationMetadata meta(String id) => core.MutationMetadata(
      clientMutationId: id,
      authority: core.Authority.director,
      clientTime: DateTime.utc(2026, 10, 14),
      actorId: server.director,
    );

    /// The reproducer's setup up to the moment the laptop has a pending move
    /// into the contested lane but has not synced it yet: the office draws and
    /// syncs (opening its activation), the laptop pulls, the office moves a
    /// pilot into the lane the draw left free and syncs (accepted), the laptop
    /// takes over the activation, and the laptop — still holding the office's
    /// move unseen — moves another pilot into the same lane. The laptop's move
    /// is pending; whether it syncs, and whether the contest is locked first,
    /// is up to the caller.
    Future<
      ({
        core.Id contestId,
        core.ContestScopeKey scope,
        ({core.Id roundId, int group, int lane}) free,
        core.Id moveOffice,
        core.Id moveLaptop,
      })
    >
    pendingCollision() async {
      final contestId = await drawContest(
        office.repository,
        server.director,
        rounds: 1,
        pilots: 5,
        groupsPerRound: 2,
        coreOptions: const {'lane_mode': 'Random'},
      );
      final scope = core.ContestScopeKey(contestId);
      expect(await office.sync(core.DirectorScopeKey(server.director)), isNull);
      expect(await office.sync(scope), isNull);
      expect(
        await laptop.sync(core.DirectorScopeKey(server.director)),
        isNull,
      );
      expect(await laptop.sync(scope), isNull);

      final free = await findFreeLaneSlot(office.repository, contestId);
      final drawn = await MatrixService(office.repository).current(contestId);
      final movable = [
        for (final a in drawn.assignments)
          if (a.scheduledRoundId == free.roundId && a.group != free.group) a,
      ];
      expect(movable.length, greaterThanOrEqualTo(2));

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
      expect(await office.sync(scope), isNull);

      await InstallationSyncService(server.repository).activate(
        accountId: server.director,
        contestId: contestId,
        installationId: laptop.installationId,
        kind: core.ActivationKind.replacement,
      );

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
      return (
        contestId: contestId,
        scope: scope,
        free: free,
        moveOffice: moveOffice,
        moveLaptop: moveLaptop,
      );
    }

    /// The director locks the whole contest through its own action route, as
    /// the contest app does.
    Future<void> lockContest(core.Id contestId) async {
      final stored = await server.repository.contestRepository.findById(
        contestId,
      );
      await server.bridge.clientFor(server.director).applyContestAction(
        contestId,
        ContestActionRequest(
          action: core.ContestAction.lock,
          baseRevision: stored!.revision,
        ),
      );
    }

    Future<core.MutationRecord> recordOf(
      SyncSliceInstallation installation,
      String entityType,
      core.Id entityId,
    ) async {
      final records = (await installation.stores
              .of('MutationRecord')
              .all())
          .cast<core.MutationRecord>()
          .where(
            (r) => r.entityType == entityType && r.entityId == entityId,
          )
          .toList();
      expect(records, hasLength(1), reason: 'one record for $entityType');
      return records.single;
    }

    test(
      'a locked contest refuses tookCompeting and merged decisions but answers '
      'keptAccepted',
      () async {
        final s = await pendingCollision();

        // The laptop syncs its colliding move: it yields its row to the office's
        // accepted move on the pull, and the service answers the move with a
        // unique_violation conflict (the contest is still open here).
        expect(await laptop.sync(s.scope), isNull);
        expect(await office.sync(s.scope), isNull);
        final conflicts = await office.syncStore.conflictsNeedingAction(s.scope);
        expect(conflicts, hasLength(1));
        final conflict = conflicts.single;
        expect(conflict.reasonCode, 'unique_violation');
        expect(conflict.resolution, core.ConflictResolution.pending);

        // The director locks the contest while the conflict waits.
        await lockContest(s.contestId);

        // tookCompeting would write the losing move into a closed contest: the
        // resolver refuses it with the locked reason and the conflict stays open.
        final took = await office.engine.resolveConflict(
          s.scope,
          conflict.id,
          clientMutationId: 'resolve-locked-took',
          choice: core.ConflictResolutionChoice.tookCompeting,
        );
        expect(took.failure, isNull);
        expect(took.result?.outcome, core.MutationOutcome.rejected);
        expect(took.result?.reasonCode, 'locked');
        expect(await office.syncStore.conflictsNeedingAction(s.scope),
            hasLength(1));

        // merged is refused the same way. The payload only stands in for the
        // resolver's non-null merged check; the lock gate answers before the
        // payload is ever applied.
        final merged = await office.engine.resolveConflict(
          s.scope,
          conflict.id,
          clientMutationId: 'resolve-locked-merged',
          choice: core.ConflictResolutionChoice.merged,
          payload: conflict.competingPayload,
        );
        expect(merged.failure, isNull);
        expect(merged.result?.outcome, core.MutationOutcome.rejected);
        expect(merged.result?.reasonCode, 'locked');
        expect(await office.syncStore.conflictsNeedingAction(s.scope),
            hasLength(1));

        // keptAccepted is answered even against a locked contest: the resolver
        // saves that decision before it reads the contest's lock.
        final kept = await office.engine.resolveConflict(
          s.scope,
          conflict.id,
          clientMutationId: 'resolve-locked-kept',
          choice: core.ConflictResolutionChoice.keptAccepted,
        );
        expect(kept.failure, isNull);
        expect(kept.result?.outcome, core.MutationOutcome.accepted);
        expect(await office.syncStore.conflictsNeedingAction(s.scope), isEmpty);

        // Both devices converge on the service's matrix: the accepted move kept,
        // the competing one gone.
        expect(await office.sync(s.scope), isNull);
        expect(await laptop.sync(s.scope), isNull);
        final serviceLive = await liveAssignmentIds(server.stores, s.contestId);
        expect(serviceLive, contains(s.moveOffice));
        expect(serviceLive, isNot(contains(s.moveLaptop)));
        expect(
          await liveAssignmentIds(office.stores, s.contestId),
          serviceLive,
        );
        expect(
          await liveAssignmentIds(laptop.stores, s.contestId),
          serviceLive,
        );
      },
    );

    test(
      'a move pushed into a locked contest is refused locked before the lane '
      'check can turn it into a conflict',
      () async {
        final s = await pendingCollision();

        // The director locks the contest before the laptop syncs its colliding
        // move.
        await lockContest(s.contestId);

        // The laptop syncs. On the pull it yields its pending row to the office's
        // accepted move so that move lands without the #1239 crash. On the push
        // the service's contest lock check runs before the lane pre-check, so the
        // collision is refused `locked` — it never becomes a conflict.
        expect(await laptop.sync(s.scope), isNull);

        final moveRecord = await recordOf(
          laptop,
          'MatrixAssignment',
          s.moveLaptop,
        );
        expect(moveRecord.outcome, core.MutationOutcome.rejected);
        expect(moveRecord.reasonCode, 'locked');
        expect(core.SyncReasonCode.isActionableCode(moveRecord.reasonCode),
            isTrue);

        // No conflict was recorded for the locked refusal.
        expect(await office.sync(s.scope), isNull);
        expect(await office.syncStore.conflictsNeedingAction(s.scope), isEmpty);
        expect(await server.count('conflict_records'), 0);

        // The office's accepted move landed on the laptop (the yield made room
        // for it), and the refused move is not on the service.
        expect(await storedAssignment(laptop, s.moveOffice), isNotNull);
        final serviceLive = await liveAssignmentIds(server.stores, s.contestId);
        expect(serviceLive, contains(s.moveOffice));
        expect(serviceLive, isNot(contains(s.moveLaptop)));
      },
    );
  });
}

Future<core.MatrixAssignment?> storedAssignment(
  SyncSliceInstallation installation,
  core.Id id,
) async {
  final json = await installation.stores.of('MatrixAssignment').findJson(id);
  return json == null ? null : core.MatrixAssignment.fromJson(json);
}

Future<Set<core.Id>> liveAssignmentIds(
  EntityStores stores,
  core.Id contestId,
) async {
  final assignments = (await stores.of('MatrixAssignment').all())
      .cast<core.MatrixAssignment>();
  return {
    for (final a in assignments)
      if (a.contestId == contestId && !a.isSuperseded) a.id,
  };
}
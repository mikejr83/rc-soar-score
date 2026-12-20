import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart' show EntityStores;
import 'package:soar_score_sync/soar_score_sync.dart' show SyncFailureKind;
import 'package:test/test.dart';

import 'sync_slice_support.dart';

/// The durability of the #1239 lane-collision conflict across the boundaries
/// a real app crosses: an relaunch over the persisted database, a lost
/// answer after the service committed, repeated syncs, and a connectivity
/// loss.
///
/// The laptop installation is backed by a SQLite file, so [SyncSliceInstallation.restart]
/// can close the engine and the database and reopen them over the same
/// persisted state and the same installation id, the way an app relaunch does.
/// The office installation stays in memory.
///
/// Every test starts from the scenario-8 setup of `two_moves_one_lane_test.dart`:
/// the office moves a pilot into a free lane and syncs, the laptop takes over
/// the administration and — still holding the office's move unseen — moves
/// another pilot into the same free lane. What each test then adds is the
/// boundary the conflict has to survive.
void main() {
  forEachSyncSliceBackend((backend) {
    late SyncSliceServer server;
    late SyncSliceInstallation office;
    late SyncSliceInstallation laptop;
    late Directory tempDir;

    setUp(() async {
      server = await SyncSliceServer.open(backend);
      office = await server.openInstallation(label: 'Office desktop');
      tempDir = await Directory.systemTemp.createTemp('lane_durability_');
      laptop = await server.openInstallation(
        label: 'Field laptop',
        databaseFile: File(
          '${tempDir.path}${Platform.pathSeparator}laptop.sqlite',
        ),
      );
    });

    tearDown(() async {
      await office.close();
      await laptop.close();
      await server.close();
      await tempDir.delete(recursive: true);
    });

    /// The scenario-8 setup: the office's move accepted and synced, the
    /// laptop's competing move made locally and still pending. Returns the
    /// ids the tests assert on.
    Future<
      ({core.Id contestId, core.ContestScopeKey scope, core.Id moveLaptop})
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

      // The office moves its pilot into the free lane and syncs; the service
      // accepts it, the lane being free there.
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

      // The laptop takes over the administration, so the move it is about to
      // make is one the service may answer rather than refuse as inactive.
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

      return (contestId: contestId, scope: scope, moveLaptop: moveLaptop);
    }

    /// The director resolves the one conflict and both devices converge on
    /// the service's matrix.
    Future<void> resolveAndConverge(
      core.ContestScopeKey scope,
      core.Id contestId,
    ) async {
      expect(await office.sync(scope), isNull);
      final conflicts = await office.syncStore.conflictsNeedingAction(scope);
      expect(conflicts, hasLength(1));
      final outcome = await office.engine.resolveConflict(
        scope,
        conflicts.single.id,
        clientMutationId: 'resolve-lane-durability',
        choice: core.ConflictResolutionChoice.keptAccepted,
      );
      expect(outcome.failure, isNull);
      expect(outcome.result?.outcome, core.MutationOutcome.accepted);
      expect(await office.syncStore.conflictsNeedingAction(scope), isEmpty);

      expect(await office.sync(scope), isNull);
      expect(await laptop.sync(scope), isNull);
      final serviceLive = await liveAssignmentIds(server.stores, contestId);
      expect(await liveAssignmentIds(office.stores, contestId), serviceLive);
      expect(await liveAssignmentIds(laptop.stores, contestId), serviceLive);
    }

    test(
      'a move made before a restart still conflicts and settles after it',
      () async {
        final s = await competingMoves();
        expect(await laptop.pendingCount(s.scope), 2);

        // The app relaunches before the laptop ever syncs: the engine and
        // the database close, and a fresh one opens over the same persisted
        // file and the same installation id. The pending mutations survive.
        laptop = await laptop.restart();
        expect(await laptop.pendingCount(s.scope), 2);

        // The sync after the restart behaves like any other: the pull
        // applies the office's move — the laptop's own yielded row leaves the
        // lane — and the push answers the laptop's move as a conflict and its
        // companion placeholder as a rejection.
        expect(await laptop.sync(s.scope), isNull);

        expect(
          await outboxOutcome(laptop, 'MatrixAssignment', s.moveLaptop),
          'Conflict',
        );
        expect(await placeholderOutcomes(laptop), ['Rejected']);
        expect(await server.count('conflict_records'), 1);
        expect(await conflictAuditCount(server), 1);
        expect(await laptop.pendingCount(s.scope), 0);

        await resolveAndConverge(s.scope, s.contestId);
      },
    );

    test(
      'repeated syncs and a restart neither duplicate nor lose the conflict',
      () async {
        final s = await competingMoves();

        expect(await laptop.sync(s.scope), isNull);
        expect(await server.count('conflict_records'), 1);
        expect(await conflictAuditCount(server), 1);
        final rowCount = await laptop.count('matrix_assignments');
        expect(await laptop.pendingCount(s.scope), 0);

        // More syncs change nothing: the conflict is not recorded twice, the
        // audit is not written twice, and the matrix does not grow.
        expect(await laptop.sync(s.scope), isNull);
        expect(await laptop.sync(s.scope), isNull);
        expect(await server.count('conflict_records'), 1);
        expect(await conflictAuditCount(server), 1);
        expect(await laptop.count('matrix_assignments'), rowCount);

        // The conflict waits for the director on the laptop too.
        expect(
          await laptop.syncStore.conflictsNeedingAction(s.scope),
          hasLength(1),
        );

        // A restart while the conflict waits changes nothing either.
        laptop = await laptop.restart();
        expect(await laptop.sync(s.scope), isNull);
        expect(await server.count('conflict_records'), 1);
        expect(await conflictAuditCount(server), 1);
        expect(await laptop.count('matrix_assignments'), rowCount);
        expect(await laptop.pendingCount(s.scope), 0);

        await resolveAndConverge(s.scope, s.contestId);
      },
    );

    test(
      'a conflict whose answer was lost survives a restart and settles once',
      () async {
        final s = await competingMoves();
        expect(await laptop.pendingCount(s.scope), 2);

        // The push commits on the service — the conflict is recorded there —
        // and then loses its answer, as a timeout after the commit would.
        // The pull before it already applied the office's move, so the
        // laptop's own yield is on disk too.
        server.bridge.failNextMutationExchangeAfterCommit();
        expect(await laptop.sync(s.scope), SyncFailureKind.offline);

        // The service holds the conflict although the laptop never saw the
        // answer, and the laptop still waits on both of its mutations.
        expect(await server.count('conflict_records'), 1);
        expect(await conflictAuditCount(server), 1);
        expect(await laptop.pendingCount(s.scope), 2);
        final lost = server.bridge.exchanges.last;
        expect(lost.mutationCount, 2);

        // The app relaunches, and the sync retries the push under the same
        // client mutation ids. The service replays its decisions: the
        // conflict is not recorded twice, and the laptop finally holds both
        // outcomes.
        laptop = await laptop.restart();
        expect(await laptop.pendingCount(s.scope), 2);
        expect(await laptop.sync(s.scope), isNull);

        final retry = server.bridge.exchanges.last;
        expect(retry.mutationCount, 2);
        expect(retry.clientMutationIds, lost.clientMutationIds);
        expect(await server.count('conflict_records'), 1);
        expect(await conflictAuditCount(server), 1);
        expect(
          await outboxOutcome(laptop, 'MatrixAssignment', s.moveLaptop),
          'Conflict',
        );
        expect(await placeholderOutcomes(laptop), ['Rejected']);
        expect(await laptop.pendingCount(s.scope), 0);
        expect(
          await laptop.syncStore.conflictsNeedingAction(s.scope),
          hasLength(1),
        );

        await resolveAndConverge(s.scope, s.contestId);
      },
    );

    test(
      'a conflict reached while offline settles when the connection returns',
      () async {
        final s = await competingMoves();

        // With no network the sync cannot reach the service at all: the
        // laptop's move keeps waiting in its outbox.
        server.bridge.goOffline();
        expect(await laptop.sync(s.scope), SyncFailureKind.offline);
        expect(await laptop.pendingCount(s.scope), 2);

        // The connection returns: the sync pushes, the service answers the
        // conflict, and the laptop settles as after any other sync.
        server.bridge.goOnline();
        expect(await laptop.sync(s.scope), isNull);
        expect(
          await outboxOutcome(laptop, 'MatrixAssignment', s.moveLaptop),
          'Conflict',
        );
        expect(await placeholderOutcomes(laptop), ['Rejected']);
        expect(await server.count('conflict_records'), 1);
        expect(await conflictAuditCount(server), 1);
        expect(await laptop.pendingCount(s.scope), 0);

        await resolveAndConverge(s.scope, s.contestId);
      },
    );
  });
}

/// The outcome the service last gave the [entityType]/[entityId] mutation in
/// [installation]'s outbox, as stored text.
Future<String> outboxOutcome(
  SyncSliceInstallation installation,
  String entityType,
  core.Id entityId,
) async {
  final rows = await installation.database
      .customSelect(
        'SELECT outcome FROM mutation_records '
        'WHERE entity_type = ? AND entity_id = ?',
        variables: [
          Variable<String>(entityType),
          Variable<String>(entityId.value),
        ],
      )
      .get();
  expect(rows, hasLength(1), reason: 'one outbox record for $entityType');
  return rows.single.read<String>('outcome');
}

/// The outcomes of the [installation]'s `ScorePlaceholder` outbox records.
/// The move's companion placeholder has a service-generated id, so its
/// records are found by type rather than by id.
Future<List<String>> placeholderOutcomes(
  SyncSliceInstallation installation,
) async {
  final rows = await installation.database
      .customSelect(
        "SELECT outcome FROM mutation_records WHERE entity_type = 'ScorePlaceholder'",
      )
      .get();
  return [for (final row in rows) row.read<String>('outcome')];
}

/// The number of `Conflict` audit events on [server]: one per recorded
/// conflict, never re-written by a replay or a repeated sync.
Future<int> conflictAuditCount(SyncSliceServer server) async =>
    (await server.database
            .customSelect(
              "SELECT COUNT(*) AS n FROM audit_events WHERE action = 'Conflict'",
            )
            .getSingle())
        .read<int>('n');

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

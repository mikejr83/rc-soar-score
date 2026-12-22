import 'package:drift/drift.dart' show Variable;
import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart' show EntityStores;
import 'package:test/test.dart';

import 'sync_slice_support.dart';

/// Scenario 8 (ticket 037; the #91 end-to-end list, defect filed as #1239):
/// "Two offline moves to the same lane: `unique_violation` conflict."
///
/// The office holds the contest's open activation and moves a pilot into a
/// lane the draw left free, then syncs. The laptop takes over the
/// administration and — still holding the office's move unseen — moves another
/// pilot into the same free lane. When the laptop syncs it pulls the office's
/// move into the lane its own pending move already holds: the client applier
/// upserts the second live row into the unique index on live assignments
/// (`matrix_assignments_live_lane`), and the constraint violation escapes
/// `SyncEngine.syncScope` — the crash issue #1239 reports.
///
/// The losing move must end as a conflict, not a crash and not a silent
/// reject: the service answers the laptop's move with a `unique_violation`
/// conflict holding both moves, the director keeps the accepted one, and both
/// devices converge on the service's matrix.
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

    test(
      'two offline moves into one lane end as a conflict, not a crash',
      () async {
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
        expect(
          await office.sync(core.DirectorScopeKey(server.director)),
          isNull,
        );
        expect(await office.sync(scope), isNull);
        // The laptop pulls the drawn matrix.
        expect(
          await laptop.sync(core.DirectorScopeKey(server.director)),
          isNull,
        );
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

        // The defect moment. The laptop syncs and pulls the office's move into
        // the lane its own pending move holds. On the unfixed engine the
        // applier's constraint violation escapes syncScope here, so this line
        // throws instead of returning.
        await laptop.sync(scope);

        // From here the fixed engine continues: the laptop's losing move is
        // answered as a conflict, not a crash.

        // The laptop's own move carries the conflict outcome in its outbox.
        expect(
          await outboxOutcome(laptop, 'MatrixAssignment', moveLaptop),
          'Conflict',
        );

        // The conflict is held by the service and waits for the director.
        expect(await office.sync(scope), isNull);
        final conflicts = await office.syncStore.conflictsNeedingAction(scope);
        expect(conflicts, hasLength(1));
        final conflict = conflicts.single;
        expect(conflict.entityType, 'MatrixAssignment');
        expect(conflict.entityId, moveLaptop);
        expect(conflict.reasonCode, 'unique_violation');
        expect(conflict.requiresAction, isTrue);
        expect(conflict.resolution, core.ConflictResolution.pending);
        expect(conflict.competingPayload?['id'], moveLaptop.value);

        // The director keeps the accepted move; the laptop's competing move
        // loses.
        final outcome = await office.engine.resolveConflict(
          scope,
          conflict.id,
          clientMutationId: 'resolve-lane-1',
          choice: core.ConflictResolutionChoice.keptAccepted,
        );
        expect(outcome.failure, isNull);
        expect(outcome.result?.outcome, core.MutationOutcome.accepted);
        expect(await office.syncStore.conflictsNeedingAction(scope), isEmpty);

        // Both devices converge on the service's matrix.
        expect(await office.sync(scope), isNull);
        expect(await laptop.sync(scope), isNull);
        final serviceLive = await liveAssignmentIds(server.stores, contestId);
        expect(await liveAssignmentIds(office.stores, contestId), serviceLive);
        expect(await liveAssignmentIds(laptop.stores, contestId), serviceLive);
      },
    );

    test('a refused two-hop move chain is unwound by the real push, with no '
        'later change into its final lane', () async {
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
      expect(await office.sync(core.DirectorScopeKey(server.director)), isNull);
      expect(await office.sync(scope), isNull);
      expect(await laptop.sync(core.DirectorScopeKey(server.director)), isNull);
      expect(await laptop.sync(scope), isNull);

      final free = await findFreeLaneSlot(office.repository, contestId);
      final drawn = await MatrixService(office.repository).current(contestId);
      final movable = [
        for (final assignment in drawn.assignments)
          if (assignment.scheduledRoundId == free.roundId &&
              assignment.group != free.group)
            assignment,
      ];
      final a = movable[0];
      final b = movable[1];

      // The office moves B into the free lane and syncs: accepted.
      final moveB = core.Id.create();
      await AssignmentMoveService(office.repository).move(
        contestId,
        b.id,
        id: moveB,
        group: free.group,
        lane: free.lane,
        reason: 'The office moves B into the free lane.',
        actorId: server.director,
        metadata: meta('chain-office-1'),
      );
      expect(await office.sync(scope), isNull);
      await InstallationSyncService(server.repository).activate(
        accountId: server.director,
        contestId: contestId,
        installationId: laptop.installationId,
        kind: core.ActivationKind.replacement,
      );

      // The laptop, unaware, moves A into the free lane and then back to
      // the lane A left: a two-hop chain whose first hop the service
      // refuses and whose second hop therefore cannot apply.
      final hop1 = core.Id.create();
      await AssignmentMoveService(laptop.repository).move(
        contestId,
        a.id,
        id: hop1,
        group: free.group,
        lane: free.lane,
        reason: 'The laptop moves A into the free lane.',
        actorId: server.director,
        metadata: meta('chain-laptop-1'),
      );
      final hop2 = core.Id.create();
      await AssignmentMoveService(laptop.repository).move(
        contestId,
        hop1,
        id: hop2,
        group: a.group,
        lane: a.lane,
        reason: 'The laptop moves A back.',
        actorId: server.director,
        metadata: meta('chain-laptop-2'),
      );

      // The real push and pull. Nothing moves into hop2's lane afterwards.
      expect(await laptop.sync(scope), isNull);
      expect(await laptop.sync(scope), isNull);
      expect(await outboxOutcome(laptop, 'MatrixAssignment', hop1), 'Conflict');

      // A is live in its drawn lane, B holds the free lane, and the
      // refused chain and its placeholders are gone.
      final serviceLive = await liveAssignmentIds(server.stores, contestId);
      expect(serviceLive, contains(a.id));
      expect(serviceLive, contains(moveB));
      expect(await liveAssignmentIds(laptop.stores, contestId), serviceLive);
      for (final id in [hop1, hop2]) {
        expect(await laptop.stores.of('MatrixAssignment').findJson(id), isNull);
        expect(
          await laptop.stores
              .of('ScorePlaceholder')
              .whereId('assignment_id', id),
          isEmpty,
        );
      }
      expect(
        await laptop.stores
            .of('ScorePlaceholder')
            .whereId('assignment_id', a.id),
        isNotEmpty,
      );
    });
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

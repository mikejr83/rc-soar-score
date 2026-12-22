import 'package:drift/drift.dart' show Variable;
import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart' show EntityStores;
import 'package:test/test.dart';

import 'sync_slice_support.dart';

/// The #1239 lane-collision yield from the yielding installation's side of
/// the authority boundary: which device administers the contest decides
/// whether its colliding push is answered as a conflict or refused as
/// inactive, while its local row yields either way.
///
/// The reproducer (`two_moves_one_lane_test.dart`) has the laptop take over
/// the activation and then yield its own move to a conflict, because the
/// yielding device holds the activation and the service can answer its move.
/// The symmetric "mirror" — the office yields its own move to a conflict —
/// needs the office to hold the activation at push time. A contest has one
/// open activation, and the office can take it back two ways:
///
/// - `Reclaim` needs the office to have pulled the contest's current sequence
///   and to have no conflict waiting
///   (`installation_sync_service.dart`: `reclaim_requires_sync`). Pulling the
///   laptop's accepted move is exactly the sync that yields the office's
///   pending row, and the office's pushed move is decided in that same sync,
///   before any reclaim can run — so a device that only reclaims is refused
///   `inactive_installation` rather than conflicted. The first two tests pin
///   that boundary: the office's pending move is refused `inactive_installation`
///   (not conflicted), its row still yields so the accepted move lands without
///   the #1239 crash, no conflict is recorded, the office's outbox settles, and
///   a later reclaim does not resurrect the refused move.
/// - `Replacement` has no sync precondition — the same unconditional takeover
///   the reproducer's laptop used. The office can take the administration back
///   while its pending move waits, and its next sync yields its row on the
///   pull and is answered with the conflict on the push. The third test pins
///   the mirror direction end to end: the conflict carries the laptop's
///   accepted move as the accepted side and the office's move as the competing
///   side, and both devices converge on keeping it.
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

    /// The scenario-8 setup: the office draws and syncs (opening its Initial
    /// activation), the laptop pulls, the laptop takes over the activation, the
    /// laptop moves a pilot into the free lane and syncs (accepted), and the
    /// office — still holding the laptop's move unseen — moves another pilot
    /// into the same free lane. Returns the ids and the contested slot.
    Future<
      ({
        core.Id contestId,
        core.ContestScopeKey scope,
        ({core.Id roundId, int group, int lane}) free,
        core.Id moveLaptop,
        core.Id moveOffice,
      })
    >
    laptopAcceptedOfficePending() async {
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
      expect(await laptop.sync(core.DirectorScopeKey(server.director)), isNull);
      expect(await laptop.sync(scope), isNull);

      final free = await findFreeLaneSlot(office.repository, contestId);
      final drawn = await MatrixService(office.repository).current(contestId);
      final movable = [
        for (final a in drawn.assignments)
          if (a.scheduledRoundId == free.roundId && a.group != free.group) a,
      ];
      expect(movable.length, greaterThanOrEqualTo(2));

      // The laptop takes over, moves into the free lane and syncs: accepted,
      // the laptop holding the activation.
      await InstallationSyncService(server.repository).activate(
        accountId: server.director,
        contestId: contestId,
        installationId: laptop.installationId,
        kind: core.ActivationKind.replacement,
      );
      final moveLaptop = core.Id.create();
      await AssignmentMoveService(laptop.repository).move(
        contestId,
        movable[0].id,
        id: moveLaptop,
        scheduledRoundId: free.roundId,
        group: free.group,
        lane: free.lane,
        reason: 'The laptop moves a pilot into the free lane.',
        actorId: server.director,
        metadata: meta('move-laptop-1'),
      );
      expect(await laptop.sync(scope), isNull);
      expect(
        await liveAssignmentIds(server.stores, contestId),
        contains(moveLaptop),
        reason: "the laptop's move must be accepted on the service",
      );

      // The office, still holding the laptop's move unseen, moves another
      // pilot into the same free lane. The move succeeds locally: the lane is
      // free in the office's view.
      final moveOffice = core.Id.create();
      await AssignmentMoveService(office.repository).move(
        contestId,
        movable[1].id,
        id: moveOffice,
        scheduledRoundId: free.roundId,
        group: free.group,
        lane: free.lane,
        reason: 'The office moves a pilot into the same free lane.',
        actorId: server.director,
        metadata: meta('move-office-1'),
      );
      return (
        contestId: contestId,
        scope: scope,
        free: free,
        moveLaptop: moveLaptop,
        moveOffice: moveOffice,
      );
    }

    test(
      'the office that no longer administers is refused inactive_installation, '
      'not conflicted, and its row still yields so the accepted move lands',
      () async {
        final s = await laptopAcceptedOfficePending();
        expect(await office.pendingCount(s.scope), 2);

        // The office syncs. It pulls the laptop's accepted move into the lane
        // its own pending move holds — the yield removes the office's row so
        // the accepted move lands without the #1239 crash — and pushes its own
        // move in the same sync.
        expect(await office.sync(s.scope), isNull);

        // The office no longer holds the activation (the laptop's takeover
        // closed it, and the office has not reclaimed), so the service refuses
        // the office's move as inactive — it is not turned into a conflict,
        // because the conflict path only answers a device that administers the
        // contest.
        final officeMoveRecord = await officeRejectedRecord(
          office,
          'MatrixAssignment',
          s.moveOffice,
        );
        expect(officeMoveRecord.reasonCode, 'inactive_installation');

        // No conflict is recorded for the office's move: the conflict path was
        // never reached.
        expect(await server.count('conflict_records'), 0);
        expect(await office.syncStore.conflictsNeedingAction(s.scope), isEmpty);

        // The office's pending row yielded so the accepted move could land:
        // the office's move row is gone, its source is live again, and the
        // laptop's accepted move is stored on the office. The outbox settled
        // (the refusal is terminal) and the office is not stuck.
        expect(await office.pendingCount(s.scope), 0);
        expect(
          await storedAssignment(office, s.moveOffice),
          isNull,
          reason: 'the office yielded row must be gone',
        );
        expect(await storedAssignment(office, s.moveLaptop), isNotNull);

        // The service's matrix holds the laptop's accepted move, not the
        // office's refused one; the office converges on it.
        final serviceLive = await liveAssignmentIds(server.stores, s.contestId);
        expect(serviceLive, contains(s.moveLaptop));
        expect(serviceLive, isNot(contains(s.moveOffice)));
        expect(
          await liveAssignmentIds(office.stores, s.contestId),
          serviceLive,
        );
      },
    );

    test(
      'a reclaim after the refusal lets the office administer again, but the '
      'refused move is not resurrected',
      () async {
        final s = await laptopAcceptedOfficePending();

        // The office syncs: its move is refused inactive and its row yields.
        expect(await office.sync(s.scope), isNull);
        expect(await server.count('conflict_records'), 0);

        // The office must pull the contest's current sequence before it can
        // reclaim; the first sync above already pulled the laptop's move, so a
        // second acknowledging exchange advances the reported cursor the
        // reclaim's behind-check reads.
        expect(await office.sync(s.scope), isNull);
        await InstallationSyncService(server.repository).activate(
          accountId: server.director,
          contestId: s.contestId,
          installationId: office.installationId,
          kind: core.ActivationKind.reclaim,
        );

        // The office administers again, but the refused move stays refused:
        // Rejected is terminal and is never re-sent, and its row is already
        // gone. No conflict appears and the matrix is unchanged.
        expect(await office.sync(s.scope), isNull);
        expect(await server.count('conflict_records'), 0);
        expect(await office.pendingCount(s.scope), 0);
        expect(await storedAssignment(office, s.moveOffice), isNull);
        final serviceLive = await liveAssignmentIds(server.stores, s.contestId);
        expect(serviceLive, contains(s.moveLaptop));
        expect(serviceLive, isNot(contains(s.moveOffice)));
        expect(
          await liveAssignmentIds(office.stores, s.contestId),
          serviceLive,
        );
      },
    );

    test('the mirror direction: the office that replaces the activation before '
        'syncing is answered with the conflict for its own move, and both '
        'devices converge on keeping the accepted side', () async {
      final s = await laptopAcceptedOfficePending();
      expect(await office.pendingCount(s.scope), 2);

      // The office takes the administration back with a replacement — the
      // same unconditional takeover the reproducer's laptop used; unlike
      // `reclaim` it has no sync precondition, so the office administers the
      // contest while its pending move still waits in its outbox.
      await InstallationSyncService(server.repository).activate(
        accountId: server.director,
        contestId: s.contestId,
        installationId: office.installationId,
        kind: core.ActivationKind.replacement,
      );

      // The office syncs. The pull yields its own pending row into the lane
      // the laptop's accepted move holds, and the push — now answered by a
      // device that administers the contest — settles its move as a conflict
      // and its placeholder as a rejection.
      expect(await office.sync(s.scope), isNull);

      expect(
        await outboxOutcome(office, 'MatrixAssignment', s.moveOffice),
        'Conflict',
      );
      // The five placeholders the draw created were accepted when the
      // office first synced; the placeholder of the office's move is
      // rejected because its assignment never landed.
      final placeholders = await placeholderOutcomes(office);
      expect(
        placeholders.where((o) => o == 'Rejected'),
        hasLength(1),
        reason: 'the placeholder of the office move must be rejected',
      );
      expect(
        placeholders.where((o) => o == 'Accepted'),
        hasLength(5),
        reason: 'the five drawn placeholders were accepted earlier',
      );
      expect(await office.pendingCount(s.scope), 0);
      expect(
        await storedAssignment(office, s.moveOffice),
        isNull,
        reason: 'the office yielded row must be gone',
      );

      // The conflict holds both moves: the laptop's accepted move is the
      // accepted side and the office's move the competing side.
      expect(await server.count('conflict_records'), 1);
      final conflicts = await office.syncStore.conflictsNeedingAction(s.scope);
      expect(conflicts, hasLength(1));
      expect(conflicts.single.entityId, s.moveOffice);
      expect(conflicts.single.acceptedPayload?['id'], s.moveLaptop.value);
      expect(conflicts.single.competingPayload?['id'], s.moveOffice.value);
      expect(conflicts.single.reasonCode, 'unique_violation');

      // The office's view already holds the accepted side: the yielded row
      // is gone and the laptop's move landed on the office.
      expect(await storedAssignment(office, s.moveLaptop), isNotNull);
      final serviceLive = await liveAssignmentIds(server.stores, s.contestId);
      expect(serviceLive, contains(s.moveLaptop));
      expect(serviceLive, isNot(contains(s.moveOffice)));

      // The office keeps the accepted side and both devices converge.
      final outcome = await office.engine.resolveConflict(
        s.scope,
        conflicts.single.id,
        clientMutationId: 'resolve-mirror-1',
        choice: core.ConflictResolutionChoice.keptAccepted,
      );
      expect(outcome.failure, isNull);
      expect(outcome.result?.outcome, core.MutationOutcome.accepted);
      expect(await office.sync(s.scope), isNull);
      expect(await laptop.sync(s.scope), isNull);
      expect(await liveAssignmentIds(office.stores, s.contestId), serviceLive);
      expect(await liveAssignmentIds(laptop.stores, s.contestId), serviceLive);
    });
  });
}

Future<core.MatrixAssignment?> storedAssignment(
  SyncSliceInstallation installation,
  core.Id id,
) async {
  final json = await installation.stores.of('MatrixAssignment').findJson(id);
  return json == null ? null : core.MatrixAssignment.fromJson(json);
}

Future<core.MutationRecord> officeRejectedRecord(
  SyncSliceInstallation installation,
  String entityType,
  core.Id entityId,
) async {
  final records = (await installation.stores.of('MutationRecord').all())
      .cast<core.MutationRecord>()
      .where(
        (r) =>
            r.entityType == entityType &&
            r.entityId == entityId &&
            r.outcome == core.MutationOutcome.rejected,
      )
      .toList();
  expect(records, hasLength(1), reason: 'one rejected record for $entityType');
  return records.single;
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

Future<List<String>> placeholderOutcomes(
  SyncSliceInstallation installation,
) async {
  final rows = await installation.database
      .customSelect(
        "SELECT outcome FROM mutation_records "
        "WHERE entity_type = 'ScorePlaceholder'",
      )
      .get();
  return [for (final row in rows) row.read<String>('outcome')];
}

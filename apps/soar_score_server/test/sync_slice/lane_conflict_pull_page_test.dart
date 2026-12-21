import 'dart:math';

import 'package:drift/drift.dart' show Variable;
import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart' show EntityStores;
import 'package:test/test.dart';

import 'sync_slice_support.dart';

/// The #1239 lane-collision yield under pull-page pressure: the office
/// accepts several moves while the laptop stays offline, the laptop holds one
/// competing pending move, and the laptop's single sync pulls the whole page.
///
/// Before the fix, the colliding pulled change threw the live-lane constraint
/// violation out of `_applyOrdered`, which aborted the whole page: no change
/// on it was stored and the cursor never moved, so the laptop re-hit the same
/// violation on every sync. The yield removes the local colliding row instead,
/// so every change of the page applies, the cursor advances once past the
/// whole page, and the laptop's pushed move gets its server answer (the
/// conflict).
///
/// Two variants place the collision at the FIRST and the LAST assignment of
/// the page, so a yield that aborts its aggregate is caught from both sides:
/// changes that come after the colliding one still apply (first variant), and
/// changes that came before it are not lost (last variant). A third test holds
/// two competing laptop moves and shows only the colliding one yields.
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

    /// Draws a 1-round contest with enough pilots and groups that the draw
    /// leaves at least [need] free lane slots, syncs it to the office and the
    /// laptop, and returns the free slots and the drawn assignments.
    Future<
      ({
        core.Id contestId,
        core.ContestScopeKey scope,
        List<({core.Id roundId, int group, int lane})> slots,
        List<core.MatrixAssignment> drawn,
      })
    >
    drawnContestWithFreeSlots(int need) async {
      final contestId = await drawContest(
        office.repository,
        server.director,
        rounds: 1,
        pilots: 13,
        groupsPerRound: 4,
        coreOptions: const {'lane_mode': 'Random'},
      );
      final scope = core.ContestScopeKey(contestId);
      expect(
        await office.sync(core.DirectorScopeKey(server.director)),
        isNull,
      );
      expect(await office.sync(scope), isNull);
      expect(
        await laptop.sync(core.DirectorScopeKey(server.director)),
        isNull,
      );
      expect(await laptop.sync(scope), isNull);

      final slots = await freeLaneSlots(office.repository, contestId, need);
      expect(
        slots,
        hasLength(need),
        reason: 'the draw must leave $need free lane slots to move into',
      );
      final drawn = (await MatrixService(office.repository).current(contestId))
          .assignments;
      return (contestId: contestId, scope: scope, slots: slots, drawn: drawn);
    }

    /// Moves the pilot of [sourceId] into [slot] on [installation], returning
    /// the new assignment's id.
    Future<core.Id> moveInto(
      SyncSliceInstallation installation,
      core.Id contestId,
      core.Id sourceId,
      ({core.Id roundId, int group, int lane}) slot,
      String reason,
      String clientMutationId,
    ) async {
      final id = core.Id.create();
      await AssignmentMoveService(installation.repository).move(
        contestId,
        sourceId,
        id: id,
        scheduledRoundId: slot.roundId,
        group: slot.group,
        lane: slot.lane,
        reason: reason,
        actorId: server.director,
        metadata: meta(clientMutationId),
      );
      return id;
    }

    Future<void> laptopTakesOver(core.Id contestId) =>
        InstallationSyncService(server.repository).activate(
          accountId: server.director,
          contestId: contestId,
          installationId: laptop.installationId,
          kind: core.ActivationKind.replacement,
        );

    /// Keeps the accepted side of the one conflict and converges both devices.
    Future<void> resolveAndConverge(
      core.ContestScopeKey scope,
      core.Id contestId,
      String clientMutationId,
    ) async {
      expect(await office.sync(scope), isNull);
      final conflicts = await office.syncStore.conflictsNeedingAction(scope);
      expect(conflicts, hasLength(1));
      final outcome = await office.engine.resolveConflict(
        scope,
        conflicts.single.id,
        clientMutationId: clientMutationId,
        choice: core.ConflictResolutionChoice.keptAccepted,
      );
      expect(outcome.failure, isNull);
      expect(await office.sync(scope), isNull);
      expect(await laptop.sync(scope), isNull);
      final serviceLive = await liveAssignmentIds(server.stores, contestId);
      expect(await liveAssignmentIds(office.stores, contestId), serviceLive);
      expect(await liveAssignmentIds(laptop.stores, contestId), serviceLive);
    }

    test(
      'a collision at the first change of a multi-move page still applies '
      'the whole page',
      () async {
        final d = await drawnContestWithFreeSlots(3);
        final used = <core.Id>{};
        final officeMoves = <
          ({({core.Id roundId, int group, int lane}) slot, core.Id source})
        >[];
        for (final slot in d.slots) {
          officeMoves.add((slot: slot, source: pilotForSlot(d.drawn, slot, used).id));
        }

        for (var i = 0; i < officeMoves.length; i++) {
          final m = officeMoves[i];
          await moveInto(
            office,
            d.contestId,
            m.source,
            m.slot,
            'The office moves a pilot into a free lane.',
            'move-office-$i',
          );
        }
        expect(await office.sync(d.scope), isNull);

        await laptopTakesOver(d.contestId);

        // The laptop moves into the FIRST free slot — the slot the office's
        // first move took — so the collision lands on the first assignment of
        // the page.
        final firstSlot = d.slots.first;
        final laptopSource = pilotForSlot(d.drawn, firstSlot, used);
        final moveLaptop = await moveInto(
          laptop,
          d.contestId,
          laptopSource.id,
          firstSlot,
          'The laptop moves a pilot into the first free lane.',
          'move-laptop-1',
        );
        expect(await laptop.pendingCount(d.scope), 2);

        final cursorBefore = await laptop.syncStore.readCursor(d.scope);

        // The defect moment. The laptop's single sync pulls the whole page of
        // three office moves; the first collides with the laptop's pending
        // move. On the unfixed applier the violation escapes here and aborts
        // the page; the yield removes the laptop's colliding row instead.
        expect(await laptop.sync(d.scope), isNull);

        // Every office move of the page applied, including the two that come
        // after the colliding one.
        final laptopLive = await liveAssignments(laptop.stores, d.contestId);
        for (final m in officeMoves) {
          expect(
            laptopLive.values.any(
              (a) =>
                  a.group == m.slot.group &&
                  a.lane == m.slot.lane &&
              a.scheduledRoundId == m.slot.roundId,
            ),
            isTrue,
            reason:
                'the office move into group ${m.slot.group} '
                'lane ${m.slot.lane} must apply despite the collision '
                'elsewhere on the page',
          );
        }

        // The cursor advanced once, past the whole page.
        final cursorAfter = await laptop.syncStore.readCursor(d.scope);
        expect(cursorAfter, greaterThan(cursorBefore));

        // The laptop's competing move lost the lane: its row yielded and the
        // push settled it as a conflict, its placeholder as a rejection.
        expect(
          await outboxOutcome(laptop, 'MatrixAssignment', moveLaptop),
          'Conflict',
        );
        expect(await placeholderOutcomes(laptop), ['Rejected']);
        expect(await laptop.pendingCount(d.scope), 0);
        expect(
          await storedAssignment(laptop, moveLaptop),
          isNull,
          reason: 'the laptop yielded row must be gone',
        );
        expect(
          (await storedAssignment(laptop, laptopSource.id))!
              .supersededByAssignmentId,
          isNull,
          reason: 'the yielded move source must be un-superseded',
        );

        await resolveAndConverge(d.scope, d.contestId, 'resolve-page-first');
      },
    );

    test(
      'a collision at the last change of a multi-move page keeps the changes '
      'before it',
      () async {
        final d = await drawnContestWithFreeSlots(3);
        final used = <core.Id>{};
        final officeMoves = <
          ({({core.Id roundId, int group, int lane}) slot, core.Id source})
        >[];
        for (final slot in d.slots) {
          officeMoves.add((slot: slot, source: pilotForSlot(d.drawn, slot, used).id));
        }

        for (var i = 0; i < officeMoves.length; i++) {
          final m = officeMoves[i];
          await moveInto(
            office,
            d.contestId,
            m.source,
            m.slot,
            'The office moves a pilot into a free lane.',
            'move-office-$i',
          );
        }
        expect(await office.sync(d.scope), isNull);

        await laptopTakesOver(d.contestId);

        // The laptop moves into the LAST free slot — the slot the office's
        // last move took — so the collision lands on the last assignment of
        // the page, after the other two office moves already applied.
        final lastSlot = d.slots.last;
        final laptopSource = pilotForSlot(d.drawn, lastSlot, used);
        final moveLaptop = await moveInto(
          laptop,
          d.contestId,
          laptopSource.id,
          lastSlot,
          'The laptop moves a pilot into the last free lane.',
          'move-laptop-1',
        );

        expect(await laptop.sync(d.scope), isNull);

        // The two office moves that came BEFORE the colliding one applied and
        // are still there; the colliding last one applied too.
        final laptopLive = await liveAssignments(laptop.stores, d.contestId);
        for (final m in officeMoves) {
          expect(
            laptopLive.values.any(
              (a) =>
                  a.group == m.slot.group &&
                  a.lane == m.slot.lane &&
              a.scheduledRoundId == m.slot.roundId,
            ),
            isTrue,
            reason:
                'the office move into group ${m.slot.group} '
                'lane ${m.slot.lane} must survive the collision at the end '
                'of the page',
          );
        }

        expect(
          await outboxOutcome(laptop, 'MatrixAssignment', moveLaptop),
          'Conflict',
        );
        expect(await placeholderOutcomes(laptop), ['Rejected']);
        expect(await laptop.pendingCount(d.scope), 0);

        await resolveAndConverge(d.scope, d.contestId, 'resolve-page-last');
      },
    );

    test(
      'two competing laptop moves: only the colliding one yields and conflicts',
      () async {
        final d = await drawnContestWithFreeSlots(2);
        final used = <core.Id>{};

        // The office moves one pilot into the first free slot and syncs; the
        // service accepts it.
        final firstSlot = d.slots.first;
        await moveInto(
          office,
          d.contestId,
          pilotForSlot(d.drawn, firstSlot, used).id,
          firstSlot,
          'The office moves a pilot into a free lane.',
          'move-office-1',
        );
        expect(await office.sync(d.scope), isNull);

        await laptopTakesOver(d.contestId);

        // The laptop holds TWO pending moves: one into the slot the office
        // took (colliding), one into the second free slot (free on the service
        // too).
        final secondSlot = d.slots[1];
        final collidingSource = pilotForSlot(d.drawn, firstSlot, used);
        final otherSource = pilotForSlot(d.drawn, secondSlot, used);
        final moveColliding = await moveInto(
          laptop,
          d.contestId,
          collidingSource.id,
          firstSlot,
          'The laptop moves into the taken lane.',
          'move-laptop-collide',
        );
        final moveOther = await moveInto(
          laptop,
          d.contestId,
          otherSource.id,
          secondSlot,
          'The laptop moves into the other free lane.',
          'move-laptop-other',
        );
        expect(await laptop.pendingCount(d.scope), 4);

        expect(await laptop.sync(d.scope), isNull);

        // The colliding move yielded and settled as a conflict ...
        expect(
          await outboxOutcome(laptop, 'MatrixAssignment', moveColliding),
          'Conflict',
        );
        // ... while the other move was accepted and settled normally, and its
        // row is live on the laptop.
        expect(
          await outboxOutcome(laptop, 'MatrixAssignment', moveOther),
          'Accepted',
        );
        expect(await storedAssignment(laptop, moveOther), isNotNull);
        // The colliding row is gone; the other move's source is still
        // superseded by its own accepted move (untouched by the yield).
        expect(await storedAssignment(laptop, moveColliding), isNull);
        expect(
          (await storedAssignment(laptop, collidingSource.id))!
              .supersededByAssignmentId,
          isNull,
        );
        expect(
          (await storedAssignment(laptop, otherSource.id))!
              .supersededByAssignmentId,
          moveOther,
        );
        expect(await laptop.pendingCount(d.scope), 0);

        // The conflict is the colliding move's; keeping the accepted move
        // converges both devices.
        expect(await office.sync(d.scope), isNull);
        final conflicts = await office.syncStore.conflictsNeedingAction(
          d.scope,
        );
        expect(conflicts, hasLength(1));
        expect(conflicts.single.entityId, moveColliding);
        await resolveAndConverge(d.scope, d.contestId, 'resolve-two-moves');
      },
    );
  });
}

/// The first [count] free (round, group, lane) slots of [contestId]: slots no
/// live assignment holds, across the current rounds. Mirrors
/// [findFreeLaneSlot] but returns several, so a scenario that needs multiple
/// moves into free lanes can stage them. Returns fewer than [count] when the
/// draw leaves fewer free slots, so the caller can assert and fail loudly.
Future<List<({core.Id roundId, int group, int lane})>> freeLaneSlots(
  core.Repository repository,
  core.Id contestId,
  int count,
) async {
  final matrix = await MatrixService(repository).current(contestId);
  final slots = <({core.Id roundId, int group, int lane})>[];
  for (final round in matrix.rounds) {
    final inRound = [
      for (final assignment in matrix.assignments)
        if (assignment.scheduledRoundId == round.id) assignment,
    ];
    final groupSizes = <int, int>{};
    for (final assignment in inRound) {
      groupSizes.update(
        assignment.group,
        (n) => n + 1,
        ifAbsent: () => 1,
      );
    }
    final capacity = groupSizes.values.fold<int>(1, max);
    for (var group = 1; group <= round.groupCount; group++) {
      for (var lane = 1; lane <= capacity; lane++) {
        final taken = inRound.any(
          (assignment) =>
              assignment.group == group && assignment.lane == lane,
        );
        if (!taken) {
          slots.add((roundId: round.id, group: group, lane: lane));
          if (slots.length == count) return slots;
        }
      }
    }
  }
  return slots;
}

/// A pilot of [drawn] in the same round as [slot] but a different group, whose
/// source is not in [used]; adds its id to [used]. Throws [StateError] when no
/// such pilot is left, so a scenario that runs out of movable pilots fails
/// loudly.
core.MatrixAssignment pilotForSlot(
  List<core.MatrixAssignment> drawn,
  ({core.Id roundId, int group, int lane}) slot,
  Set<core.Id> used,
) {
  for (final a in drawn) {
    if (a.scheduledRoundId == slot.roundId &&
        a.group != slot.group &&
        !used.contains(a.id)) {
      used.add(a.id);
      return a;
    }
  }
  throw StateError(
    'no movable pilot left for group ${slot.group} lane ${slot.lane}',
  );
}

Future<core.MatrixAssignment?> storedAssignment(
  SyncSliceInstallation installation,
  core.Id id,
) async {
  final json = await installation.stores
      .of('MatrixAssignment')
      .findJson(id);
  return json == null ? null : core.MatrixAssignment.fromJson(json);
}

Future<Map<core.Id, core.MatrixAssignment>> liveAssignments(
  EntityStores stores,
  core.Id contestId,
) async {
  final assignments = (await stores.of('MatrixAssignment').all())
      .cast<core.MatrixAssignment>();
  return {
    for (final a in assignments)
      if (a.contestId == contestId && !a.isSuperseded) a.id: a,
  };
}

Future<String> outboxOutcome(
  SyncSliceInstallation installation,
  String entityType,
  core.Id entityId,
) async {
  final rows = await installation.database.customSelect(
    'SELECT outcome FROM mutation_records '
    'WHERE entity_type = ? AND entity_id = ?',
    variables: [
      Variable<String>(entityType),
      Variable<String>(entityId.value),
    ],
  ).get();
  expect(rows, hasLength(1), reason: 'one outbox record for $entityType');
  return rows.single.read<String>('outcome');
}

Future<List<String>> placeholderOutcomes(
  SyncSliceInstallation installation,
) async {
  final rows = await installation.database.customSelect(
    "SELECT outcome FROM mutation_records "
    "WHERE entity_type = 'ScorePlaceholder'",
  ).get();
  return [for (final row in rows) row.read<String>('outcome')];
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
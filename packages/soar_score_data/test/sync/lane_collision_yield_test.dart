import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:test/test.dart';

import 'package:soar_score_data/soar_score_data.dart';

import '../support/backends.dart';
import '../support/example_entities.dart';
import '../support/example_rows.dart';
import '../support/fixtures.dart';

void main() => forEachBackend(_tests);

/// The lane-collision yield of a pulled `MatrixAssignment` change (#1239):
/// when an already-accepted change would enter the live-lane unique index and
/// a local live row holds the slot, the local row yields so the change lands.
void _tests(Backend backend) {
  late Installation inst;
  late core.MatrixAssignment source;

  setUp(() async {
    inst = await Installation.open(backend, profile: DatabaseProfile.server);
    await loadExamples(inst);
    source = core.MatrixAssignment.fromJson(
      exampleRows('matrix_assignment').first,
    );
  });
  tearDown(() => inst.close());

  Future<core.MatrixAssignment?> storedAssignment(core.Id id) async {
    final json = await inst.stores.of('MatrixAssignment').findJson(id);
    return json == null ? null : core.MatrixAssignment.fromJson(json);
  }

  Future<bool> placeholderFor(core.Id assignmentId) async =>
      (await inst.stores
              .of('ScorePlaceholder')
              .whereId('assignment_id', assignmentId))
          .isNotEmpty;

  /// A `Moved` row of [from] at [lane], as a move writes it.
  core.MatrixAssignment movedRow(core.MatrixAssignment from, {int lane = 1}) =>
      core.MatrixAssignment.fromJson({
        ...from.toJson(),
        'id': core.Id.create().value,
        'assignment_type': 'Moved',
        'source_assignment_id': from.id.value,
        'reason': 'Moved by the laptop',
        'lane': lane,
        'created_at': '2026-10-17T16:00:00Z',
      });

  /// The local pending move of [from]: the moved row superseding it, its
  /// companion score placeholder, and the two outbox mutations a move writes.
  Future<({core.MatrixAssignment moved, core.Id placeholderId})> pendingMove(
    core.MatrixAssignment from, {
    int lane = 1,
  }) async {
    final moved = movedRow(from, lane: lane);
    final placeholderId = core.Id.create();
    await inst.db.transaction(() async {
      // The write-side discipline: the source leaves the live indexes first,
      // and the deferred self-reference is checked when the transaction ends.
      await inst.stores.of('MatrixAssignment').upsertJson({
        ...from.toJson(),
        'superseded_by_assignment_id': moved.id.value,
      });
      await inst.stores.of('MatrixAssignment').upsertJson(moved.toJson());
      await inst.stores.of('ScorePlaceholder').upsertJson({
        'id': placeholderId.value,
        'contest_id': from.contestId.value,
        'contest_participation_id': from.contestParticipationId.value,
        'assignment_id': moved.id.value,
        'state': 'NotEntered',
        'score_revision': 0,
        'revision': 1,
      });
    });
    for (final (entityType, entityId) in [
      ('MatrixAssignment', moved.id),
      ('ScorePlaceholder', placeholderId),
    ]) {
      await inst.stores
          .of('MutationRecord')
          .upsertJson(
            core.MutationRecord(
              id: core.Id.create(),
              contestId: from.contestId,
              entityType: entityType,
              entityId: entityId,
              clientMutationId: 'pending-$entityType-${entityId.value}',
              authority: core.Authority.director,
              clientTime: DateTime.utc(2026, 10, 17),
              serverAcceptanceTime: DateTime.utc(2026, 10, 17),
              payload: const {'entity': <String, Object?>{}},
            ).toJson(),
          );
    }
    return (moved: moved, placeholderId: placeholderId);
  }

  /// The service's accepted move of [from] into [lane], as a pulled change.
  core.ReplicatedChange changeFor(
    core.MatrixAssignment moved, {
    required String supersedes,
  }) => core.ReplicatedChange(
    scope: core.ContestScopeKey(moved.contestId),
    sequence: 1,
    entityType: 'MatrixAssignment',
    entityId: moved.id,
    revision: 1,
    payload: {...moved.toJson(), 'supersedes': supersedes},
  );

  /// The companion score placeholder of a move, as the service replicates it
  /// in the same aggregate as the move.
  core.ReplicatedChange placeholderChangeFor(
    core.MatrixAssignment moved, {
    required core.Id placeholderId,
  }) => core.ReplicatedChange(
    scope: core.ContestScopeKey(moved.contestId),
    sequence: 2,
    entityType: 'ScorePlaceholder',
    entityId: placeholderId,
    revision: 1,
    payload: {
      'id': placeholderId.value,
      'contest_id': moved.contestId.value,
      'contest_participation_id': moved.contestParticipationId.value,
      'assignment_id': moved.id.value,
      'state': 'NotEntered',
      'score_revision': 0,
      'revision': 1,
    },
  );

  /// The push-settlement mirror: settles the `MatrixAssignment` record of
  /// [entityId] through the real sync store — the write path the engine's
  /// `_recordResults` drives. No `sequence` is passed (only `accepted`
  /// requires one). Only `MatrixAssignment` records settle here: the unwind
  /// decision reads only those; a real push also settles the companion
  /// placeholder records (to `Rejected`), which does not affect the decision.
  Future<void> settleOutcome(
    core.Id entityId, {
    required core.MutationOutcome outcome,
    required String reasonCode,
  }) async {
    final records = (await inst.stores.of('MutationRecord').all())
        .cast<core.MutationRecord>()
        .where(
          (r) => r.entityType == 'MatrixAssignment' && r.entityId == entityId,
        )
        .toList();
    expect(records, hasLength(1));
    await inst.syncStore.recordOutcome(
      mutationId: records.single.id,
      outcome: outcome,
      serverRejectionTime: DateTime.utc(2026, 10, 17, 12, 30),
      reasonCode: reasonCode,
    );
  }

  test('a colliding local move yields to the incoming change', () async {
    // The laptop's pending move of another pilot's source into the lane.
    final other = core.MatrixAssignment.fromJson(
      exampleRows('matrix_assignment')[1],
    );
    final pending = await pendingMove(other);

    // The office's accepted move of the drawn pilot's source into the same
    // lane, pulled into the laptop.
    final incoming = movedRow(source);
    final changed = await inst.applier.apply(
      changeFor(incoming, supersedes: source.id.value),
    );

    expect(changed, isTrue);
    // The yielded row and its companion placeholder are gone.
    expect(await storedAssignment(pending.moved.id), isNull);
    expect(await placeholderFor(pending.moved.id), isFalse);
    // The source the yielded row had superseded is live again.
    expect(
      (await storedAssignment(other.id))!.supersededByAssignmentId,
      isNull,
    );
    // The incoming change applied and marked its own source.
    expect(await storedAssignment(incoming.id), isNotNull);
    expect(
      (await storedAssignment(source.id))!.supersededByAssignmentId,
      incoming.id,
    );
  });

  test(
    'a pulled winning move yields the dependent move holding the source lane',
    () async {
      source = core.MatrixAssignment.fromJson({...source.toJson(), 'lane': 1});
      final moveA = await pendingMove(source, lane: 3);
      final other = core.MatrixAssignment.fromJson({
        ...exampleRows('matrix_assignment')[1],
        'lane': 2,
      });
      final moveB = await pendingMove(other, lane: 1);

      final incoming = movedRow(source, lane: 3);
      final changed = await inst.applier.apply(
        changeFor(incoming, supersedes: source.id.value),
      );

      expect(changed, isTrue);
      expect(await storedAssignment(moveA.moved.id), isNull);
      expect(await placeholderFor(moveA.moved.id), isFalse);
      expect(await storedAssignment(moveB.moved.id), isNull);
      expect(await placeholderFor(moveB.moved.id), isFalse);
      final restoredB = (await storedAssignment(other.id))!;
      expect(restoredB.supersededByAssignmentId, isNull);
      expect(restoredB.lane, 2);
      expect(
        (await storedAssignment(source.id))!.supersededByAssignmentId,
        incoming.id,
      );
      expect(await storedAssignment(incoming.id), isNotNull);

      final records = (await inst.stores.of('MutationRecord').all())
          .cast<core.MutationRecord>()
          .where(
            (r) =>
                r.entityId == moveA.moved.id ||
                r.entityId == moveA.placeholderId ||
                r.entityId == moveB.moved.id ||
                r.entityId == moveB.placeholderId,
          )
          .toList();
      expect(records, hasLength(4));
      expect(
        records.every((r) => r.outcome == core.MutationOutcome.pending),
        isTrue,
      );
    },
  );

  test('a pulled winning move unwinds a pending multi-hop chain and restores the original assignment', () async {
    // A moves lane 1 -> 3 -> 4 as two pending hops (A0 -> A1 -> A2), then
    // the service's accepted moves pull in: B into lane 3 — A1 is superseded
    // by A2, so it is not live and B lands without a yield — then C into
    // lane 4, which collides with the live A2 and triggers the recursive
    // recovery. The recovery must unwind the pending chain — A0 back live in
    // lane 1 — and preserve the accepted B and C. C's source is a separate
    // row D, not A's original assignment.
    source = core.MatrixAssignment.fromJson({...source.toJson(), 'lane': 1});
    final hop1 = await pendingMove(source, lane: 3);
    final hop2 = await pendingMove(hop1.moved, lane: 4);

    // B's source: a different pilot, left at its loaded (null) lane.
    final other = core.MatrixAssignment.fromJson(
      exampleRows('matrix_assignment')[1],
    );
    // C's separate source D, stored live in lane 2: a third pilot, same
    // round and group as A, so C's move into lane 4 collides with A2.
    final d = core.MatrixAssignment.fromJson({
      ...exampleRows('matrix_assignment')[2],
      'lane': 2,
    });
    await inst.stores.of('MatrixAssignment').upsertJson(d.toJson());

    // The pulled moves and their companion placeholder ids.
    final b = movedRow(other, lane: 3);
    final c = movedRow(d, lane: 4);
    final phB = core.Id.create();
    final phC = core.Id.create();

    // Sync 1 — pull B: A1 is superseded by A2, so B lands in lane 3 and
    // marks its own source; the A chain is untouched.
    final pulledB = await inst.applier.applyAggregate([
      changeFor(b, supersedes: other.id.value),
      placeholderChangeFor(b, placeholderId: phB),
    ]);
    expect(pulledB, isTrue);
    expect((await storedAssignment(b.id))!.lane, 3);
    expect((await storedAssignment(b.id))!.supersededByAssignmentId, isNull);
    expect(await placeholderFor(b.id), isTrue);
    expect((await storedAssignment(other.id))!.supersededByAssignmentId, b.id);
    expect(
      (await storedAssignment(source.id))!.supersededByAssignmentId,
      hop1.moved.id,
    );
    expect(
      (await storedAssignment(hop1.moved.id))!.supersededByAssignmentId,
      hop2.moved.id,
    );
    expect((await storedAssignment(hop2.moved.id))!.lane, 4);
    expect(
      (await storedAssignment(hop2.moved.id))!.supersededByAssignmentId,
      isNull,
    );
    expect(await placeholderFor(hop1.moved.id), isTrue);
    expect(await placeholderFor(hop2.moved.id), isTrue);

    // Sync 2 — pull C into lane 4 with its separate source D: the collision
    // with the live A2 unwinds the pending chain and restores A0.
    final pulledC = await inst.applier.applyAggregate([
      changeFor(c, supersedes: d.id.value),
      placeholderChangeFor(c, placeholderId: phC),
    ]);
    expect(pulledC, isTrue);
    // The full live matrix: A in 1, B in 3, C in 4.
    final keptA = (await storedAssignment(source.id))!;
    expect(keptA.lane, 1);
    expect(keptA.supersededByAssignmentId, isNull);
    expect(await placeholderFor(source.id), isTrue);
    // The intermediate hops and their companion placeholders are gone.
    expect(await storedAssignment(hop1.moved.id), isNull);
    expect(await placeholderFor(hop1.moved.id), isFalse);
    expect(await storedAssignment(hop2.moved.id), isNull);
    expect(await placeholderFor(hop2.moved.id), isFalse);
    // B and C are preserved in their lanes, with their placeholders.
    final keptB = (await storedAssignment(b.id))!;
    expect(keptB.lane, 3);
    expect(keptB.supersededByAssignmentId, isNull);
    expect(await placeholderFor(b.id), isTrue);
    final keptC = (await storedAssignment(c.id))!;
    expect(keptC.lane, 4);
    expect(keptC.supersededByAssignmentId, isNull);
    expect(await placeholderFor(c.id), isTrue);
    // The sources are marked by the moves that supersede them.
    expect((await storedAssignment(other.id))!.supersededByAssignmentId, b.id);
    expect((await storedAssignment(d.id))!.supersededByAssignmentId, c.id);

    // The replay: both aggregates are no-ops and the matrix stays put —
    // no later sync is needed to restore A.
    expect(
      await inst.applier.applyAggregate([
        changeFor(b, supersedes: other.id.value),
        placeholderChangeFor(b, placeholderId: phB),
      ]),
      isFalse,
    );
    expect(
      await inst.applier.applyAggregate([
        changeFor(c, supersedes: d.id.value),
        placeholderChangeFor(c, placeholderId: phC),
      ]),
      isFalse,
    );
    final stableA = (await storedAssignment(source.id))!;
    expect(stableA.lane, 1);
    expect(stableA.supersededByAssignmentId, isNull);
    expect((await storedAssignment(b.id))!.lane, 3);
    expect((await storedAssignment(c.id))!.lane, 4);
    expect(await storedAssignment(hop1.moved.id), isNull);
    expect(await storedAssignment(hop2.moved.id), isNull);
    expect(await placeholderFor(b.id), isTrue);
    expect(await placeholderFor(c.id), isTrue);
  });

  test('a later sync cycle unwinds through a hop the push settled as failed and restores the original assignment', () async {
    // Same two-hop setup as the pending-chain test — A moves lane 1 -> 3 ->
    // 4 as two hops (A0 -> A1 -> A2) — but the intervening sync's push
    // settles hop1 as Conflict and hop2 as Rejected before C is pulled in a
    // later cycle. The settled-but-failed hops are this installation's own
    // moves the server never accepted, so the pull of C must still unwind
    // through them and restore A0 live in lane 1.
    source = core.MatrixAssignment.fromJson({...source.toJson(), 'lane': 1});
    final hop1 = await pendingMove(source, lane: 3);
    final hop2 = await pendingMove(hop1.moved, lane: 4);

    // B's source: a different pilot, left at its loaded (null) lane.
    final other = core.MatrixAssignment.fromJson(
      exampleRows('matrix_assignment')[1],
    );
    // C's separate source D, stored live in lane 2: a third pilot, same
    // round and group as A, so C's move into lane 4 collides with A2.
    final d = core.MatrixAssignment.fromJson({
      ...exampleRows('matrix_assignment')[2],
      'lane': 2,
    });
    await inst.stores.of('MatrixAssignment').upsertJson(d.toJson());

    // The pulled moves and their companion placeholder ids.
    final b = movedRow(other, lane: 3);
    final c = movedRow(d, lane: 4);
    final phB = core.Id.create();
    final phC = core.Id.create();

    // Sync cycle 1 — pull B: A1 is superseded by A2, so B lands in lane 3
    // and marks its own source; the A chain is untouched.
    final pulledB = await inst.applier.applyAggregate([
      changeFor(b, supersedes: other.id.value),
      placeholderChangeFor(b, placeholderId: phB),
    ]);
    expect(pulledB, isTrue);
    expect((await storedAssignment(b.id))!.lane, 3);
    expect((await storedAssignment(b.id))!.supersededByAssignmentId, isNull);
    expect(await placeholderFor(b.id), isTrue);
    expect((await storedAssignment(other.id))!.supersededByAssignmentId, b.id);
    expect(
      (await storedAssignment(source.id))!.supersededByAssignmentId,
      hop1.moved.id,
    );
    expect(
      (await storedAssignment(hop1.moved.id))!.supersededByAssignmentId,
      hop2.moved.id,
    );
    expect((await storedAssignment(hop2.moved.id))!.lane, 4);
    expect(
      (await storedAssignment(hop2.moved.id))!.supersededByAssignmentId,
      isNull,
    );
    expect(await placeholderFor(hop1.moved.id), isTrue);
    expect(await placeholderFor(hop2.moved.id), isTrue);

    // The intervening push settles the hops. The engine persists the
    // service's decision per mutation (`sync_engine.dart` `_recordResults`
    // -> `mutation_processor.dart`): a losing ordinary move into a taken
    // lane is a `unique_violation` conflict (the accepted side is the
    // occupant), and the second hop is rejected because its supersede
    // source was never stored server-side.
    await settleOutcome(
      hop1.moved.id,
      outcome: core.MutationOutcome.conflict,
      reasonCode: 'unique_violation',
    );
    await settleOutcome(
      hop2.moved.id,
      outcome: core.MutationOutcome.rejected,
      reasonCode: 'invalid_payload',
    );

    // The first move's status after the push: Conflict/unique_violation,
    // with the second hop Rejected — the records are kept settled.
    final settledRecords = (await inst.stores.of('MutationRecord').all())
        .cast<core.MutationRecord>()
        .where(
          (r) =>
              r.entityType == 'MatrixAssignment' &&
              (r.entityId == hop1.moved.id || r.entityId == hop2.moved.id),
        )
        .toList();
    expect(settledRecords, hasLength(2));
    final settledHop1 = settledRecords.singleWhere(
      (r) => r.entityId == hop1.moved.id,
    );
    expect(settledHop1.outcome, core.MutationOutcome.conflict);
    expect(settledHop1.reasonCode, 'unique_violation');
    final settledHop2 = settledRecords.singleWhere(
      (r) => r.entityId == hop2.moved.id,
    );
    expect(settledHop2.outcome, core.MutationOutcome.rejected);
    expect(settledHop2.reasonCode, 'invalid_payload');

    // Sync cycle 2 — pull C into lane 4 with its separate source D: the
    // collision with the live A2 unwinds through the settled-failed hops
    // and restores A0. Under the old predicate this is where A vanished
    // (A1 parked under B, A0 left superseded).
    final pulledC = await inst.applier.applyAggregate([
      changeFor(c, supersedes: d.id.value),
      placeholderChangeFor(c, placeholderId: phC),
    ]);
    expect(pulledC, isTrue);
    // The full live matrix: A in 1, B in 3, C in 4.
    final keptA = (await storedAssignment(source.id))!;
    expect(keptA.lane, 1);
    expect(keptA.supersededByAssignmentId, isNull);
    expect(await placeholderFor(source.id), isTrue);
    // The intermediate hops and their companion placeholders are gone.
    expect(await storedAssignment(hop1.moved.id), isNull);
    expect(await placeholderFor(hop1.moved.id), isFalse);
    expect(await storedAssignment(hop2.moved.id), isNull);
    expect(await placeholderFor(hop2.moved.id), isFalse);
    // B and C are preserved in their lanes, with their placeholders.
    final keptB = (await storedAssignment(b.id))!;
    expect(keptB.lane, 3);
    expect(keptB.supersededByAssignmentId, isNull);
    expect(await placeholderFor(b.id), isTrue);
    final keptC = (await storedAssignment(c.id))!;
    expect(keptC.lane, 4);
    expect(keptC.supersededByAssignmentId, isNull);
    expect(await placeholderFor(c.id), isTrue);
    // The sources are marked by the moves that supersede them.
    expect((await storedAssignment(other.id))!.supersededByAssignmentId, b.id);
    expect((await storedAssignment(d.id))!.supersededByAssignmentId, c.id);

    // The settled hop records survive the unwind: the yield removes rows
    // and placeholders, never outbox records, and settled records are
    // terminal — the engine only re-sends `Pending` — so nothing is
    // re-pushed.
    final survivingRecords = (await inst.stores.of('MutationRecord').all())
        .cast<core.MutationRecord>()
        .where(
          (r) =>
              r.entityType == 'MatrixAssignment' &&
              (r.entityId == hop1.moved.id || r.entityId == hop2.moved.id),
        )
        .toList();
    expect(survivingRecords, hasLength(2));
    final survivingHop1 = survivingRecords.singleWhere(
      (r) => r.entityId == hop1.moved.id,
    );
    expect(survivingHop1.outcome, core.MutationOutcome.conflict);
    final survivingHop2 = survivingRecords.singleWhere(
      (r) => r.entityId == hop2.moved.id,
    );
    expect(survivingHop2.outcome, core.MutationOutcome.rejected);

    // The replay: both aggregates are no-ops and the matrix stays put —
    // no later sync is needed to restore A.
    expect(
      await inst.applier.applyAggregate([
        changeFor(b, supersedes: other.id.value),
        placeholderChangeFor(b, placeholderId: phB),
      ]),
      isFalse,
    );
    expect(
      await inst.applier.applyAggregate([
        changeFor(c, supersedes: d.id.value),
        placeholderChangeFor(c, placeholderId: phC),
      ]),
      isFalse,
    );
    final stableA = (await storedAssignment(source.id))!;
    expect(stableA.lane, 1);
    expect(stableA.supersededByAssignmentId, isNull);
    expect((await storedAssignment(b.id))!.lane, 3);
    expect((await storedAssignment(c.id))!.lane, 4);
    expect(await storedAssignment(hop1.moved.id), isNull);
    expect(await storedAssignment(hop2.moved.id), isNull);
    expect(await placeholderFor(b.id), isTrue);
    expect(await placeholderFor(c.id), isTrue);
  });

  /// Pulls B into lane 3 (A's first hop's lane) and settles both hops as the
  /// service would, in [order]; no change targets lane 4.
  Future<void> failedChainScenario({required bool firstHopFirst}) async {
    source = core.MatrixAssignment.fromJson({...source.toJson(), 'lane': 1});
    final hop1 = await pendingMove(source, lane: 3);
    final hop2 = await pendingMove(hop1.moved, lane: 4);
    final other = core.MatrixAssignment.fromJson(
      exampleRows('matrix_assignment')[1],
    );
    final b = movedRow(other, lane: 3);
    final phB = core.Id.create();
    await inst.applier.applyAggregate([
      changeFor(b, supersedes: other.id.value),
      placeholderChangeFor(b, placeholderId: phB),
    ]);
    // Nothing collides, so the pull leaves A's chain as it is.
    expect(await storedAssignment(hop2.moved.id), isNotNull);

    final settlements = [
      (hop1.moved.id, core.MutationOutcome.conflict, 'unique_violation'),
      (hop2.moved.id, core.MutationOutcome.rejected, 'invalid_payload'),
    ];
    for (final (id, outcome, reason)
        in firstHopFirst ? settlements : settlements.reversed) {
      await settleOutcome(id, outcome: outcome, reasonCode: reason);
    }

    // Settling is enough: no later pulled change is needed. A is live in
    // lane 1 and the refused chain and its placeholders are gone.
    final keptA = (await storedAssignment(source.id))!;
    expect(keptA.lane, 1);
    expect(keptA.supersededByAssignmentId, isNull);
    expect(await placeholderFor(source.id), isTrue);
    expect(await storedAssignment(hop1.moved.id), isNull);
    expect(await storedAssignment(hop2.moved.id), isNull);
    expect(await placeholderFor(hop1.moved.id), isFalse);
    expect(await placeholderFor(hop2.moved.id), isFalse);
    // B stays in lane 3.
    expect((await storedAssignment(b.id))!.lane, 3);
    expect((await storedAssignment(b.id))!.supersededByAssignmentId, isNull);
    expect(await placeholderFor(b.id), isTrue);

    // Repeated syncs change nothing.
    expect(
      await inst.applier.applyAggregate([
        changeFor(b, supersedes: other.id.value),
        placeholderChangeFor(b, placeholderId: phB),
      ]),
      isFalse,
    );
    expect((await storedAssignment(source.id))!.lane, 1);
    expect(await storedAssignment(hop2.moved.id), isNull);
  }

  test(
    'a rejected move chain is unwound when the push settles, with no later '
    'change to the final lane',
    () => failedChainScenario(firstHopFirst: true),
  );

  test(
    'a rejected move chain is unwound whichever hop the push settles first',
    () => failedChainScenario(firstHopFirst: false),
  );

  test('a move made after its predecessor was rejected is unwound when it is '
      'rejected too', () async {
    source = core.MatrixAssignment.fromJson({...source.toJson(), 'lane': 1});
    final hop1 = await pendingMove(source, lane: 3);
    // The first move is refused alone: it stays live for the director.
    await settleOutcome(
      hop1.moved.id,
      outcome: core.MutationOutcome.rejected,
      reasonCode: 'inactive_installation',
    );
    expect(await storedAssignment(hop1.moved.id), isNotNull);

    // Between sync cycles the operator moves A again, from the live row.
    final hop2 = await pendingMove(hop1.moved, lane: 4);
    await settleOutcome(
      hop2.moved.id,
      outcome: core.MutationOutcome.rejected,
      reasonCode: 'invalid_payload',
    );

    final keptA = (await storedAssignment(source.id))!;
    expect(keptA.lane, 1);
    expect(keptA.supersededByAssignmentId, isNull);
    expect(await placeholderFor(source.id), isTrue);
    for (final id in [hop1.moved.id, hop2.moved.id]) {
      expect(await storedAssignment(id), isNull);
      expect(await placeholderFor(id), isFalse);
    }
  });

  test('a score on a dependent move blocks the cleanup but not the recorded '
      'refusal', () async {
    source = core.MatrixAssignment.fromJson({...source.toJson(), 'lane': 1});
    final hop1 = await pendingMove(source, lane: 3);
    final hop2 = await pendingMove(hop1.moved, lane: 4);
    // B moves into the lane A's chain left, and the director scores it.
    final d = core.MatrixAssignment.fromJson({
      ...exampleRows('matrix_assignment')[2],
      'lane': 2,
    });
    await inst.stores.of('MatrixAssignment').upsertJson(d.toJson());
    final b = await pendingMove(d, lane: 1);
    final attemptId = core.Id.create();
    await inst.stores.of('ScoreAttempt').upsertJson({
      ...exampleRows('score_attempt').first,
      'id': attemptId.value,
      'client_mutation_id': 'scored-dependent-move',
      'score_placeholder_id': b.placeholderId.value,
    });

    await settleOutcome(
      hop1.moved.id,
      outcome: core.MutationOutcome.conflict,
      reasonCode: 'unique_violation',
    );
    await settleOutcome(
      hop2.moved.id,
      outcome: core.MutationOutcome.rejected,
      reasonCode: 'invalid_payload',
    );

    // Both refusals are recorded and B's score survives; the chain is left
    // as it was.
    final records = (await inst.stores.of('MutationRecord').all())
        .cast<core.MutationRecord>();
    Iterable<core.MutationOutcome> outcomes(core.Id id) => [
      for (final r in records)
        if (r.entityType == 'MatrixAssignment' && r.entityId == id) r.outcome,
    ];
    expect(outcomes(hop1.moved.id), [core.MutationOutcome.conflict]);
    expect(outcomes(hop2.moved.id), [core.MutationOutcome.rejected]);
    expect(await inst.stores.of('ScoreAttempt').findJson(attemptId), isNotNull);
    expect(await storedAssignment(b.moved.id), isNotNull);
    expect(await placeholderFor(b.moved.id), isTrue);
    expect(await storedAssignment(hop2.moved.id), isNotNull);
  });

  test('a single failed move with no later move stays live', () async {
    source = core.MatrixAssignment.fromJson({...source.toJson(), 'lane': 1});
    final hop = await pendingMove(source, lane: 3);
    await settleOutcome(
      hop.moved.id,
      outcome: core.MutationOutcome.rejected,
      reasonCode: 'invalid_payload',
    );
    expect(await storedAssignment(hop.moved.id), isNotNull);
    expect(await placeholderFor(hop.moved.id), isTrue);
    expect(
      (await storedAssignment(source.id))!.supersededByAssignmentId,
      hop.moved.id,
    );
  });

  test('a failed apply leaves no partial yield', () async {
    // The laptop's pending move of another pilot's source into the lane, and
    // a second local move of the incoming change's own source into another
    // lane. The change's upsert then breaks the live-participation index —
    // the local move already flies that pilot's credited round — after the
    // yield has already removed the colliding row, so the whole apply fails.
    final other = core.MatrixAssignment.fromJson(
      exampleRows('matrix_assignment')[1],
    );
    final pending = await pendingMove(other, lane: 1);
    final otherMove = await pendingMove(source, lane: 2);

    // The office's accepted move of the drawn pilot's source into lane 1.
    final incoming = movedRow(source, lane: 1);
    await expectLater(
      inst.applier.apply(changeFor(incoming, supersedes: source.id.value)),
      throwsA(anything),
    );

    // The failed apply left no partial yield: the colliding row and its
    // companion placeholder are still stored, its source is still superseded
    // by it, the other local move is untouched, and the incoming change is
    // absent.
    expect(await storedAssignment(pending.moved.id), isNotNull);
    expect(await placeholderFor(pending.moved.id), isTrue);
    expect(
      (await storedAssignment(other.id))!.supersededByAssignmentId,
      pending.moved.id,
    );
    expect(await storedAssignment(otherMove.moved.id), isNotNull);
    expect(
      (await storedAssignment(source.id))!.supersededByAssignmentId,
      otherMove.moved.id,
    );
    expect(await storedAssignment(incoming.id), isNull);
  });

  test('re-applying the change after the yield is a no-op', () async {
    final other = core.MatrixAssignment.fromJson(
      exampleRows('matrix_assignment')[1],
    );
    final pending = await pendingMove(other);
    final incoming = movedRow(source);
    final change = changeFor(incoming, supersedes: source.id.value);

    expect(await inst.applier.apply(change), isTrue);
    expect(await inst.applier.apply(change), isFalse);

    // Nothing was yielded twice: the incoming row is still stored, its source
    // still superseded by it, and the yielded row is still gone.
    expect(await storedAssignment(incoming.id), isNotNull);
    expect(
      (await storedAssignment(source.id))!.supersededByAssignmentId,
      incoming.id,
    );
    expect(await storedAssignment(pending.moved.id), isNull);
  });

  test(
    'a change with no colliding local row applies without a yield',
    () async {
      // A local move at another lane does not collide with the incoming one.
      final other = core.MatrixAssignment.fromJson(
        exampleRows('matrix_assignment')[1],
      );
      final elsewhere = await pendingMove(other, lane: 2);

      final incoming = movedRow(source);
      final changed = await inst.applier.apply(
        changeFor(incoming, supersedes: source.id.value),
      );

      expect(changed, isTrue);
      expect(await storedAssignment(incoming.id), isNotNull);
      // The local row at the other lane is untouched.
      expect(await storedAssignment(elsewhere.moved.id), isNotNull);
      expect(
        (await storedAssignment(other.id))!.supersededByAssignmentId,
        elsewhere.moved.id,
      );
    },
  );

  test('a same-slot reset does not yield its supersedes target', () async {
    // The source still holds the contested lane until the marking marks it.
    await inst.stores.of('MatrixAssignment').upsertJson({
      ...source.toJson(),
      'lane': 1,
    });

    final incoming = movedRow(source);
    final changed = await inst.applier.apply(
      changeFor(incoming, supersedes: source.id.value),
    );

    expect(changed, isTrue);
    // The source was not yielded: it is superseded by the incoming row, and
    // it and its placeholder are still stored.
    expect(await storedAssignment(source.id), isNotNull);
    expect(
      (await storedAssignment(source.id))!.supersededByAssignmentId,
      incoming.id,
    );
    expect(await placeholderFor(source.id), isTrue);
    expect(await storedAssignment(incoming.id), isNotNull);
  });

  test('a change never yields the row of its own id', () async {
    // The row the change is about is already stored at the slot.
    final own = movedRow(source);
    await inst.db.transaction(() async {
      await inst.stores.of('MatrixAssignment').upsertJson({
        ...source.toJson(),
        'superseded_by_assignment_id': own.id.value,
      });
      await inst.stores.of('MatrixAssignment').upsertJson(own.toJson());
    });
    final placeholderId = core.Id.create();
    await inst.stores.of('ScorePlaceholder').upsertJson({
      'id': placeholderId.value,
      'contest_id': source.contestId.value,
      'contest_participation_id': source.contestParticipationId.value,
      'assignment_id': own.id.value,
      'state': 'NotEntered',
      'score_revision': 0,
      'revision': 1,
    });

    final changed = await inst.applier.apply(
      changeFor(own, supersedes: source.id.value),
    );

    expect(changed, isFalse);
    // The row of the change's own id was not yielded: it and its placeholder
    // are still stored, and the source is still superseded by it.
    expect(await storedAssignment(own.id), isNotNull);
    expect(await placeholderFor(own.id), isTrue);
    expect(
      (await storedAssignment(source.id))!.supersededByAssignmentId,
      own.id,
    );
  });

  test('the same pilot moved on both installations converges', () async {
    // The laptop's pending move of the office pilot's own source into the
    // lane, and the office's accepted move of the same source into it.
    final pending = await pendingMove(source);
    final incoming = movedRow(source);

    final changed = await inst.applier.apply(
      changeFor(incoming, supersedes: source.id.value),
    );

    expect(changed, isTrue);
    // The yielded row is gone and its source is live again ...
    expect(await storedAssignment(pending.moved.id), isNull);
    expect(await placeholderFor(pending.moved.id), isFalse);
    // ... and the marking then supersedes the source by the incoming row, so
    // the participation index stays clean (one live row per participation).
    expect(
      (await storedAssignment(source.id))!.supersededByAssignmentId,
      incoming.id,
    );
    expect(await storedAssignment(incoming.id), isNotNull);
  });

  test('the yielded row keeps its outbox mutations pending', () async {
    final other = core.MatrixAssignment.fromJson(
      exampleRows('matrix_assignment')[1],
    );
    final pending = await pendingMove(other);
    final incoming = movedRow(source);

    await inst.applier.apply(changeFor(incoming, supersedes: source.id.value));

    final records = (await inst.stores.of('MutationRecord').all())
        .cast<core.MutationRecord>()
        .where(
          (r) =>
              r.entityId == pending.moved.id ||
              r.entityId == pending.placeholderId,
        )
        .toList();
    expect(records, hasLength(2));
    expect(
      records.every((r) => r.outcome == core.MutationOutcome.pending),
      isTrue,
    );
  });

  test('a scored companion placeholder is not yielded: the collision fails as before', () async {
    // The laptop's pending move of another pilot's source into the lane,
    // and a score the director already entered on the move's flight: the
    // yielded row's companion placeholder is the attempt's foreign key.
    final other = core.MatrixAssignment.fromJson(
      exampleRows('matrix_assignment')[1],
    );
    final pending = await pendingMove(other);
    final attemptId = core.Id.create();
    await inst.stores.of('ScoreAttempt').upsertJson({
      ...exampleRows('score_attempt').first,
      'id': attemptId.value,
      // The example row's client mutation id is taken by the loaded
      // attempt; the unique index is on (contest, client mutation).
      'client_mutation_id': 'scored-companion-attempt',
      'score_placeholder_id': pending.placeholderId.value,
    });

    // The office's accepted move of the drawn pilot's source into the same
    // lane, pulled into the laptop.
    final incoming = movedRow(source);
    await expectLater(
      inst.applier.apply(changeFor(incoming, supersedes: source.id.value)),
      throwsA(anything),
    );

    // The failed apply left everything: the colliding row, its scored
    // companion placeholder and the attempt on it are still stored, the
    // source is still superseded by the colliding row, and the incoming
    // change is absent.
    expect(await storedAssignment(pending.moved.id), isNotNull);
    expect(await placeholderFor(pending.moved.id), isTrue);
    expect(await inst.stores.of('ScoreAttempt').findJson(attemptId), isNotNull);
    expect(
      (await storedAssignment(other.id))!.supersededByAssignmentId,
      pending.moved.id,
    );
    expect(await storedAssignment(incoming.id), isNull);
  });

  test(
    'an incoming ordinary change does not yield a local re-flight row',
    () async {
      // A local re-flight flight at the contested slot: round 3, group 3,
      // lane 1.
      final reflight = core.MatrixAssignment.fromJson(
        exampleRows('matrix_assignment')[10],
      );
      await inst.stores.of('MatrixAssignment').upsertJson({
        ...reflight.toJson(),
        'lane': 1,
      });

      // The service's accepted ordinary move into the same slot, as a pulled
      // change. A re-flight row leaves the live-lane index out — and the
      // yield excludes it — so the move lands beside the re-flight row
      // instead of yielding it; the service's gated check answers
      // re-flight-involving collisions as rejects.
      final incoming = core.MatrixAssignment.fromJson({
        ...reflight.toJson(),
        'id': core.Id.create().value,
        'assignment_type': 'Moved',
        're_flight_id': null,
        'lane': 1,
      });
      final changed = await inst.applier.apply(
        core.ReplicatedChange(
          scope: core.ContestScopeKey(reflight.contestId),
          sequence: 1,
          entityType: 'MatrixAssignment',
          entityId: incoming.id,
          revision: 1,
          payload: incoming.toJson(),
        ),
      );

      expect(changed, isTrue);
      // The incoming move is stored beside the untouched re-flight row: both
      // hold the slot, which the live-lane index allows because it leaves
      // re-flight flights out.
      expect(await storedAssignment(incoming.id), isNotNull);
      final kept = (await storedAssignment(reflight.id))!;
      expect(kept.lane, 1);
      expect(kept.supersededByAssignmentId, isNull);
      expect(kept.assignmentType, core.AssignmentType.reflight);
    },
  );

  test('an incoming re-flight does not yield a local ordinary move', () async {
    final pending = await pendingMove(source);
    final reflight = core.MatrixAssignment.fromJson(
      exampleRows('matrix_assignment')[10],
    );
    final incoming = core.MatrixAssignment.fromJson({
      ...reflight.toJson(),
      'id': core.Id.create().value,
      'scheduled_round_id': source.scheduledRoundId.value,
      'group': source.group,
      'lane': 1,
    });

    final changed = await inst.applier.apply(
      core.ReplicatedChange(
        scope: core.ContestScopeKey(reflight.contestId),
        sequence: 1,
        entityType: 'MatrixAssignment',
        entityId: incoming.id,
        revision: 1,
        payload: incoming.toJson(),
      ),
    );

    expect(changed, isTrue);
    expect(await storedAssignment(incoming.id), isNotNull);
    expect(await storedAssignment(pending.moved.id), isNotNull);
    expect(await placeholderFor(pending.moved.id), isTrue);
    expect(
      (await storedAssignment(source.id))!.supersededByAssignmentId,
      pending.moved.id,
    );

    final records = (await inst.stores.of('MutationRecord').all())
        .cast<core.MutationRecord>()
        .where(
          (r) =>
              r.entityId == pending.moved.id ||
              r.entityId == pending.placeholderId,
        )
        .toList();
    expect(records, hasLength(2));
    expect(
      records.every((r) => r.outcome == core.MutationOutcome.pending),
      isTrue,
    );
  });

  test('a colliding local move yields inside a pulled aggregate, which applies whole', () async {
    // The laptop's pending move of another pilot's source into the lane.
    final other = core.MatrixAssignment.fromJson(
      exampleRows('matrix_assignment')[1],
    );
    final pending = await pendingMove(other);

    // The office's accepted move of the drawn pilot's source, as the service
    // replicates it: the move row and its companion placeholder, grouped as
    // one aggregate and applied in a single transaction.
    final incoming = movedRow(source);
    final placeholderId = core.Id.create();

    final changed = await inst.applier.applyAggregate([
      changeFor(incoming, supersedes: source.id.value),
      placeholderChangeFor(incoming, placeholderId: placeholderId),
    ]);

    expect(changed, isTrue);
    // The colliding local row and its companion placeholder yielded.
    expect(await storedAssignment(pending.moved.id), isNull);
    expect(await placeholderFor(pending.moved.id), isFalse);
    // The source the yielded row had superseded is live again.
    expect(
      (await storedAssignment(other.id))!.supersededByAssignmentId,
      isNull,
    );
    // The whole aggregate applied: the incoming move is stored and marked
    // its own source, and the incoming companion placeholder is stored.
    expect(await storedAssignment(incoming.id), isNotNull);
    expect(
      (await storedAssignment(source.id))!.supersededByAssignmentId,
      incoming.id,
    );
    expect(await placeholderFor(incoming.id), isTrue);
  });

  test(
    'a failing aggregate member rolls back a prior member\'s yield',
    () async {
      // The laptop's pending move of another pilot's source into the lane.
      final other = core.MatrixAssignment.fromJson(
        exampleRows('matrix_assignment')[1],
      );
      final pending = await pendingMove(other);

      // The first member is the office's accepted move, which yields the
      // colliding local row. The second is a derived entity the service never
      // replicates; the applier refuses it, and — because the members share
      // one transaction — the whole aggregate, the first member's yield
      // included, rolls back.
      final incoming = movedRow(source);
      final derived = core.ReplicatedChange(
        scope: core.ContestScopeKey(source.contestId),
        sequence: 2,
        entityType: 'FlightResult',
        entityId: core.Id.create(),
        revision: 1,
        payload: const {'id': 'x'},
      );

      await expectLater(
        inst.applier.applyAggregate([
          changeFor(incoming, supersedes: source.id.value),
          derived,
        ]),
        throwsA(isA<core.UnsupportedEntityTypeError>()),
      );

      // Nothing partial: the colliding row and its placeholder are still
      // stored, its source is still superseded by it, and the incoming change
      // is absent.
      expect(await storedAssignment(pending.moved.id), isNotNull);
      expect(await placeholderFor(pending.moved.id), isTrue);
      expect(
        (await storedAssignment(other.id))!.supersededByAssignmentId,
        pending.moved.id,
      );
      expect(await storedAssignment(incoming.id), isNull);
    },
  );
}

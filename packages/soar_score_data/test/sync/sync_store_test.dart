import 'package:drift/drift.dart' show Variable;
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart' show portableSql;
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/fixtures.dart';

void main() => forEachBackend(_tests);

void _tests(Backend backend) {
  late Installation inst;
  setUp(() async => inst = await Installation.open(backend));
  tearDown(() => inst.close());

  late core.Contest a;
  late core.Contest b;
  setUp(() async {
    a = await inst.unitOfWork.run(
      (c) => c.save(contest(), metadata: metadata()),
    );
    b = await inst.unitOfWork.run(
      (c) => c.save(contest(), metadata: metadata()),
    );
  });

  group('outbox', () {
    test(
      'lists only the pending mutations of the scope, oldest first',
      () async {
        await inst.unitOfWork.run((c) => c.save(a, metadata: metadata()));
        final pending = await inst.syncStore.pendingMutations(
          core.ContestScopeKey(a.id),
        );
        expect(pending, hasLength(2));
        expect(pending.every((m) => m.contestId == a.id), isTrue);
        expect(
          pending.map((m) => m.id.value),
          orderedEquals([...pending.map((m) => m.id.value)]..sort()),
        );
      },
    );

    test('keeps the order of changes within one millisecond', () async {
      // Dart writes ...00.584Z for a zero microsecond part and ...00.584005Z
      // otherwise; as plain text the earlier instant would sort last.
      final first = DateTime.utc(2026, 5, 1, 12, 0, 0, 584);
      final second = DateTime.utc(2026, 5, 1, 12, 0, 0, 584, 5);
      final saved = await inst.unitOfWork.run(
        (c) => c.save(a, metadata: metadata(clientTime: first)),
      );
      await inst.unitOfWork.run(
        (c) => c.save(saved, metadata: metadata(clientTime: second)),
      );
      final pending = await inst.syncStore.pendingMutations(
        core.ContestScopeKey(a.id),
      );
      expect(pending.map((m) => m.clientTime).toList().reversed.take(2), [
        second,
        first,
      ]);
    });

    test('records an accepted outcome with its sequence', () async {
      final scope = core.ContestScopeKey(a.id);
      final mutation = (await inst.syncStore.pendingMutations(scope)).single;
      await inst.syncStore.recordOutcome(
        mutationId: mutation.id,
        outcome: core.MutationOutcome.accepted,
        sequence: 7,
        serverAcceptanceTime: DateTime.utc(2026, 5, 1, 13),
      );
      expect(await inst.syncStore.pendingMutations(scope), isEmpty);
    });

    test('a rejected outcome is listed and counted, not pending', () async {
      final scope = core.ContestScopeKey(a.id);
      final mutation = (await inst.syncStore.pendingMutations(scope)).single;
      await inst.syncStore.recordOutcome(
        mutationId: mutation.id,
        outcome: core.MutationOutcome.rejected,
        serverRejectionTime: DateTime.utc(2026, 5, 1, 13),
        reasonCode: 'locked',
        errorMessage: 'The contest is locked',
      );

      final rejected = await inst.syncStore.rejectedMutations(scope);
      expect(rejected.single.id, mutation.id);
      expect(rejected.single.reasonCode, 'locked');
      expect(await inst.syncStore.pendingMutations(scope), isEmpty);
      if (_clientOnly(backend) == false) {
        // status() reads the client-only sync position table.
        expect((await inst.syncStore.status(scope)).rejectedMutations, 1);
      }
    });

    test('a rejection stops blocking once the entity is corrected', () async {
      final scope = core.ContestScopeKey(a.id);
      await inst.unitOfWork.run((c) => c.save(a, metadata: metadata()));
      final pending = await inst.syncStore.pendingMutations(scope);
      expect(pending, hasLength(2));
      await inst.syncStore.recordOutcome(
        mutationId: pending.first.id,
        outcome: core.MutationOutcome.rejected,
        reasonCode: 'invalid_payload',
      );
      expect(await inst.syncStore.refusedMutationIds(scope), {
        pending.first.id,
      });

      await inst.syncStore.recordOutcome(
        mutationId: pending.last.id,
        outcome: core.MutationOutcome.accepted,
        sequence: 9,
        serverAcceptanceTime: DateTime.utc(2026, 5, 1, 13),
      );

      expect(await inst.syncStore.refusedMutationIds(scope), isEmpty);
    });

    test('a conflict blocks dependents only until it is resolved', () async {
      final scope = core.ContestScopeKey(a.id);
      final mutation = (await inst.syncStore.pendingMutations(scope)).single;
      await inst.syncStore.recordOutcome(
        mutationId: mutation.id,
        outcome: core.MutationOutcome.conflict,
        reasonCode: 'stale_base',
      );
      expect(await inst.syncStore.refusedMutationIds(scope), {mutation.id});

      core.ConflictRecord record(core.ConflictResolution resolution) =>
          core.ConflictRecord(
            id: core.Id.parse('019c0000-0000-7000-8000-0000000000c4'),
            contestId: a.id,
            entityType: mutation.entityType,
            entityId: mutation.entityId,
            competingMutationId: mutation.id,
            reasonCode: 'stale_base',
            requiresAction: true,
            resolution: resolution,
            resolutionChoice: resolution == core.ConflictResolution.pending
                ? null
                : core.ConflictResolutionChoice.keptAccepted,
            createdAt: DateTime.utc(2026, 5, 1, 13),
            resolvedAt: resolution == core.ConflictResolution.pending
                ? null
                : DateTime.utc(2026, 5, 1, 14),
          );
      core.ReplicatedChange change(core.ConflictRecord r, int sequence) =>
          core.ReplicatedChange(
            scope: scope,
            sequence: sequence,
            entityType: 'ConflictRecord',
            entityId: r.id,
            revision: 0,
            payload: r.toJson(),
          );

      await inst.applier.apply(
        change(record(core.ConflictResolution.pending), 1),
      );
      expect(await inst.syncStore.refusedMutationIds(scope), {mutation.id});

      await inst.applier.apply(
        change(record(core.ConflictResolution.manual), 2),
      );
      expect(await inst.syncStore.refusedMutationIds(scope), isEmpty);
    });

    test('an accepted outcome needs a sequence', () async {
      final mutation = (await inst.syncStore.pendingMutations(
        core.ContestScopeKey(a.id),
      )).single;
      await expectLater(
        inst.syncStore.recordOutcome(
          mutationId: mutation.id,
          outcome: core.MutationOutcome.accepted,
        ),
        throwsArgumentError,
      );
    });

    test(
      'recording the same outcome again is harmless, a different one is not',
      () async {
        final mutation = (await inst.syncStore.pendingMutations(
          core.ContestScopeKey(a.id),
        )).single;
        Future<void> accept(int sequence) => inst.syncStore.recordOutcome(
          mutationId: mutation.id,
          outcome: core.MutationOutcome.accepted,
          sequence: sequence,
        );
        await accept(7);
        await accept(7);
        await expectLater(accept(8), throwsStateError);
        await expectLater(
          inst.syncStore.recordOutcome(
            mutationId: mutation.id,
            outcome: core.MutationOutcome.rejected,
            reasonCode: 'x',
          ),
          throwsStateError,
        );
      },
    );

    test('refuses a mutation that is not in the outbox', () async {
      await expectLater(
        inst.syncStore.recordOutcome(
          mutationId: core.Id.create(),
          outcome: core.MutationOutcome.rejected,
        ),
        throwsArgumentError,
      );
    });
  });

  group('cursor', skip: _clientOnly(backend), () {
    test('starts at zero and keeps what was written', () async {
      final scope = core.ContestScopeKey(a.id);
      expect(await inst.syncStore.readCursor(scope), 0);
      await inst.syncStore.writeCursor(
        scope,
        5,
        syncedAt: DateTime.utc(2026, 5, 1, 14),
      );
      expect(await inst.syncStore.readCursor(scope), 5);
      expect(await inst.syncStore.readCursor(core.ContestScopeKey(b.id)), 0);
    });

    test('never moves back', () async {
      final scope = core.ContestScopeKey(a.id);
      await inst.syncStore.writeCursor(scope, 5);
      await inst.syncStore.writeCursor(scope, 5);
      await inst.syncStore.writeCursor(scope, 9);
      await expectLater(
        inst.syncStore.writeCursor(scope, 8),
        throwsArgumentError,
      );
      expect(await inst.syncStore.readCursor(scope), 9);
    });

    test('keeps the system data position apart from every other', () async {
      const system = core.SystemScopeKey();
      expect(await inst.syncStore.readCursor(system), 0);
      await inst.syncStore.writeCursor(system, 2);

      expect(await inst.syncStore.readCursor(system), 2);
      expect(await inst.syncStore.readCursor(core.ContestScopeKey(a.id)), 0);
      expect(await inst.syncStore.pendingMutations(system), isEmpty);
      expect(await inst.syncStore.conflictsNeedingAction(system), isEmpty);
      expect((await inst.syncStore.status(system)).pendingMutations, 0);
    });

    test('keeps a director scope apart from a contest scope', () async {
      final director = core.DirectorScopeKey(core.Id.create());
      await inst.syncStore.writeCursor(director, 3);
      expect(await inst.syncStore.readCursor(director), 3);
      expect(await inst.syncStore.readCursor(core.ContestScopeKey(a.id)), 0);
    });
  });

  group('refusals (#499)', () {
    late core.Contest latest;
    // Two refused changes: one the director can act on, one that is final.
    Future<(core.ContestScopeKey, core.Id, core.Id)> twoRefused() async {
      final scope = core.ContestScopeKey(a.id);
      latest = await inst.unitOfWork.run(
        (c) => c.save(a, metadata: metadata()),
      );
      final pending = await inst.syncStore.pendingMutations(scope);
      expect(pending, hasLength(2));
      await inst.syncStore.recordOutcome(
        mutationId: pending.first.id,
        outcome: core.MutationOutcome.rejected,
        reasonCode: 'locked',
      );
      await inst.syncStore.recordOutcome(
        mutationId: pending.last.id,
        outcome: core.MutationOutcome.rejected,
        reasonCode: 'unauthorized',
      );
      return (scope, pending.first.id, pending.last.id);
    }

    test('counts final refusals apart from actionable ones', () async {
      final (scope, _, _) = await twoRefused();
      final status = await inst.syncStore.status(scope);
      expect(status.rejectedMutations, 1);
      expect(status.refusedFinalMutations, 1);
      final refusals = await inst.syncStore.refusals(scope);
      expect(refusals.map((r) => r.actionable), [true, false]);
      expect(refusals.every((r) => r.open), isTrue);
    });

    test('a dismissed refusal leaves the counts and stays listed', () async {
      final (scope, actionable, _) = await twoRefused();
      final at = DateTime.utc(2026, 5, 2, 9);

      await inst.syncStore.acknowledgeRefusals(scope, {actionable}, at: at);

      final status = await inst.syncStore.status(scope);
      expect(status.rejectedMutations, 0);
      expect(status.refusedFinalMutations, 1);
      final refusals = await inst.syncStore.refusals(scope);
      expect(refusals, hasLength(2));
      expect(
        refusals.firstWhere((r) => r.mutation.id == actionable).acknowledgedAt,
        at,
      );
      // The mutation itself still counts as refused for dependents.
      expect(await inst.syncStore.rejectedMutations(scope), hasLength(2));
    });

    test('dismissing again keeps the first time; dismiss all clears', () async {
      final (scope, actionable, finalOne) = await twoRefused();
      await inst.syncStore.acknowledgeRefusals(scope, {
        actionable,
      }, at: DateTime.utc(2026, 5, 2, 9));
      await inst.syncStore.acknowledgeRefusals(scope, {
        actionable,
        finalOne,
      }, at: DateTime.utc(2026, 5, 3, 9));
      final refusals = await inst.syncStore.refusals(scope);
      expect(refusals.map((r) => r.acknowledgedAt), [
        DateTime.utc(2026, 5, 2, 9),
        DateTime.utc(2026, 5, 3, 9),
      ]);
      final status = await inst.syncStore.status(scope);
      expect(status.rejectedMutations, 0);
      expect(status.refusedFinalMutations, 0);
    });

    test('ignores ids of another scope and of accepted mutations', () async {
      final (scope, actionable, _) = await twoRefused();
      await inst.syncStore.acknowledgeRefusals(core.ContestScopeKey(b.id), {
        actionable,
      }, at: DateTime.utc(2026, 5, 2));
      expect(
        (await inst.syncStore.refusals(scope)).every((r) => r.open),
        isTrue,
      );
    });

    test(
      'a later accepted change to the entity makes a refusal moot',
      () async {
        final (scope, _, _) = await twoRefused();
        await inst.unitOfWork.run((c) => c.save(latest, metadata: metadata()));
        final fresh = (await inst.syncStore.pendingMutations(scope)).single;
        await inst.syncStore.recordOutcome(
          mutationId: fresh.id,
          outcome: core.MutationOutcome.accepted,
          sequence: 5,
          serverAcceptanceTime: DateTime.utc(2026, 5, 1, 13),
        );

        final refusals = await inst.syncStore.refusals(scope);
        expect(refusals.every((r) => r.moot && !r.open), isTrue);
        final status = await inst.syncStore.status(scope);
        expect(status.rejectedMutations, 0);
        expect(status.refusedFinalMutations, 0);
      },
    );

    test('a new refusal after a dismissal counts as new', () async {
      final (scope, actionable, finalOne) = await twoRefused();
      await inst.syncStore.acknowledgeRefusals(scope, {
        actionable,
        finalOne,
      }, at: DateTime.utc(2026, 5, 2));
      await inst.unitOfWork.run((c) => c.save(latest, metadata: metadata()));
      final fresh = (await inst.syncStore.pendingMutations(scope)).single;
      await inst.syncStore.recordOutcome(
        mutationId: fresh.id,
        outcome: core.MutationOutcome.rejected,
        reasonCode: 'locked',
      );
      expect((await inst.syncStore.status(scope)).rejectedMutations, 1);
    });
  });

  group('status', skip: _clientOnly(backend), () {
    test('counts the outbox, conflicts and the position', () async {
      final scope = core.ContestScopeKey(a.id);
      await inst.syncStore.writeCursor(
        scope,
        4,
        syncedAt: DateTime.utc(2026, 5, 1, 14),
      );
      final competing = core.Id.create();
      await _conflict(inst, a.id, competing, requiresAction: true);
      await _conflict(inst, a.id, core.Id.create(), requiresAction: false);

      final status = await inst.syncStore.status(scope);
      expect(status.pendingMutations, 1);
      expect(status.conflictsNeedingAction, 1);
      expect(status.lastSyncedSequence, 4);
      expect(status.lastSyncedAt, DateTime.utc(2026, 5, 1, 14));

      final conflicts = await inst.syncStore.conflictsNeedingAction(scope);
      expect(conflicts.single.competingMutationId, competing);
      expect(
        await inst.syncStore.conflictsNeedingAction(core.ContestScopeKey(b.id)),
        isEmpty,
      );
    });
  });
}

Future<void> _conflict(
  Installation inst,
  core.Id contestId,
  core.Id competing, {
  required bool requiresAction,
}) => inst.db.customInsert(
  portableSql(
    inst.db,
    'INSERT INTO conflict_records (id, contest_id, entity_type, entity_id, '
    'competing_mutation_id, reason_code, requires_action, resolution, created_at) '
    "VALUES (?, ?, 'Contest', ?, ?, 'stale', ?, ?, '2026-05-01T10:00:00Z')",
  ),
  variables: [
    Variable(core.Id.create().value),
    Variable(contestId.value),
    Variable(contestId.value),
    Variable(competing.value),
    Variable(requiresAction),
    Variable(requiresAction ? 'Pending' : 'Automatic'),
  ],
);

/// The sync position table exists only on an installation; the server keeps a
/// `SyncCursor` per installation instead.
Object _clientOnly(Backend backend) => backend == Backend.postgres
    ? 'client-only table, not on the server'
    : false;

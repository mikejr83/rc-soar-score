import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:test/test.dart';

import '../../support/acceptor_harness.dart';
import '../../support/backends.dart';

void main() => forEachBackend(_tests);

/// The director's decisions for the ordinary-vs-ordinary lane conflict of
/// #1239 (`acceptor_lane_conflict_test.dart` records the conflict itself):
/// keeping the accepted move resolves it and replicates its record, taking
/// the competing move is refused while the accepted one holds the lane, a
/// merged decision needs its payload, a retried decision replays its first
/// answer, and an installation that does not administer the contest never
/// reaches the conflict.
void _tests(Backend backend) {
  late AcceptorHarness harness;
  late core.Id contestId;
  late core.ContestScopeKey scope;
  late core.Id conflictId;
  late core.Id firstId;
  late core.Id secondId;
  late Map<String, Object?> firstJson;
  late Map<String, Object?> secondJson;

  SyncMutation send(Map<String, Object?> json, String id) => SyncMutation(
    id: core.Id.create(),
    clientMutationId: id,
    entityType: 'MatrixAssignment',
    entityId: core.Id.parse(json['id']! as String),
    authority: core.Authority.director,
    clientTime: DateTime.utc(2026, 10, 15),
    payload: MutationPayload.save(json).toJson(),
  );

  Future<core.ConflictRecord> reload() => harness
      .serverRepository
      .syncAcceptorStore
      .transaction((tx) => tx.findConflict(conflictId))
      .then((conflict) => conflict!);

  /// The two competing moves of the drawn contest into the same free lane,
  /// as two installations could send them: one move of the drawn pilot into
  /// lane 1, and another of the same pilot into the same lane.
  Future<void> buildCompetingMoves() async {
    final matrix = await MatrixService(harness.clientRepository)
        .current(contestId);
    final round = matrix.rounds.firstWhere((r) => r.ordinal == 1);
    final held = matrix.assignments.firstWhere(
      (a) => a.scheduledRoundId == round.id,
    );
    Map<String, Object?> row(String reason, int sequence) => held.toJson()
      ..['id'] = core.Id.create().value
      ..['revision'] = 0
      ..['lane'] = 1
      ..['assignment_type'] = 'Moved'
      ..['source_assignment_id'] = held.id.value
      ..['reason'] = reason
      ..['flight_sequence'] = sequence;
    firstJson = row('Moved by the office', 20);
    secondJson = row('Moved by the laptop', 21);
    firstId = core.Id.parse(firstJson['id']! as String);
    secondId = core.Id.parse(secondJson['id']! as String);
  }

  /// Sends both moves: the first accepted, the second held as a conflict.
  Future<void> firstAcceptedSecondConflicted() async {
    await buildCompetingMoves();
    final first = await harness.exchange(
      scope,
      mutations: [send(firstJson, 'lane-a')],
    );
    expect(first.results.single.outcome, core.MutationOutcome.accepted);
    final second = await harness.exchange(
      scope,
      mutations: [send(secondJson, 'lane-b')],
    );
    expect(second.results.single.outcome, core.MutationOutcome.conflict);
    expect(second.results.single.reasonCode, 'unique_violation');
    conflictId = second.conflicts.single.id;
  }

  setUp(() async {
    harness = await AcceptorHarness.open(backend);
    contestId = await harness.drawContestOnClient();
    scope = core.ContestScopeKey(contestId);
    await harness.uploadAll(contestId);
  });

  tearDown(() => harness.close());

  test(
    'keeping the accepted move resolves the conflict and replicates its record',
    () async {
      await firstAcceptedSecondConflicted();

      final result = await harness.service.resolveConflict(
        accountId: harness.account,
        conflictId: conflictId,
        clientMutationId: 'decide-kept',
        choice: core.ConflictResolutionChoice.keptAccepted,
      );
      expect(result.outcome, core.MutationOutcome.accepted);

      final resolved = await reload();
      expect(resolved.resolution, core.ConflictResolution.manual);
      expect(
        resolved.resolutionChoice,
        core.ConflictResolutionChoice.keptAccepted,
      );
      expect(resolved.resolvedBy, harness.account);
      expect(resolved.resolvedAt, isNotNull);

      // The decision writes no entity: the lane keeps its occupant and the
      // competing move is never stored.
      expect(await harness.stored('MatrixAssignment', secondId), isNull);
      expect(await harness.stored('MatrixAssignment', firstId), isNotNull);

      // The resolved record travels to the installations as a change of its
      // own, so every device sees the decision.
      final pulled = await harness.exchange(scope);
      expect(
        pulled.changes.any(
          (c) => c.entityType == 'ConflictRecord' && c.entityId == conflictId,
        ),
        isTrue,
      );
    },
  );

  test('taking the competing move is refused while the accepted move holds the lane', () async {
    await firstAcceptedSecondConflicted();

    // The decision writes the competing row, which breaks the live-lane
    // index the accepted move holds: the write rolls back and the service
    // answers the decision with the same reason it recorded.
    final taken = await harness.service.resolveConflict(
      accountId: harness.account,
      conflictId: conflictId,
      clientMutationId: 'decide-take',
      choice: core.ConflictResolutionChoice.tookCompeting,
    );
    expect(taken.outcome, core.MutationOutcome.rejected);
    expect(taken.reasonCode, 'unique_violation');

    // The refused decision wrote nothing and left the conflict open.
    expect((await reload()).resolution, core.ConflictResolution.pending);
    expect(await harness.stored('MatrixAssignment', secondId), isNull);
    expect(await harness.stored('MatrixAssignment', firstId), isNotNull);

    // The lane keeps its occupant: keeping the accepted move still
    // resolves the conflict.
    final kept = await harness.service.resolveConflict(
      accountId: harness.account,
      conflictId: conflictId,
      clientMutationId: 'decide-kept',
      choice: core.ConflictResolutionChoice.keptAccepted,
    );
    expect(kept.outcome, core.MutationOutcome.accepted);
    expect((await reload()).resolution, core.ConflictResolution.manual);
  });

  test(
    'a merged decision without a payload is refused and writes nothing',
    () async {
      await firstAcceptedSecondConflicted();

      final merged = await harness.service.resolveConflict(
        accountId: harness.account,
        conflictId: conflictId,
        clientMutationId: 'decide-merge',
        choice: core.ConflictResolutionChoice.merged,
      );
      expect(merged.outcome, core.MutationOutcome.rejected);
      expect(merged.reasonCode, 'invalid_payload');

      expect((await reload()).resolution, core.ConflictResolution.pending);
      expect(await harness.stored('MatrixAssignment', secondId), isNull);
      expect(await harness.stored('MatrixAssignment', firstId), isNotNull);
    },
  );

  test(
    'a retried decision replays its first answer and a later one is stale',
    () async {
      await firstAcceptedSecondConflicted();

      final first = await harness.service.resolveConflict(
        accountId: harness.account,
        conflictId: conflictId,
        clientMutationId: 'decide-r1',
        choice: core.ConflictResolutionChoice.keptAccepted,
      );
      expect(first.outcome, core.MutationOutcome.accepted);
      expect(first.replayed, isFalse);

      // The same decision retried answers from its record: nothing is
      // decided or written twice.
      final retry = await harness.service.resolveConflict(
        accountId: harness.account,
        conflictId: conflictId,
        clientMutationId: 'decide-r1',
        choice: core.ConflictResolutionChoice.keptAccepted,
      );
      expect(retry.outcome, core.MutationOutcome.accepted);
      expect(retry.replayed, isTrue);
      expect(retry.sequence, first.sequence);

      // A decision after the conflict is resolved is stale.
      final later = await harness.service.resolveConflict(
        accountId: harness.account,
        conflictId: conflictId,
        clientMutationId: 'decide-r2',
        choice: core.ConflictResolutionChoice.keptAccepted,
      );
      expect(later.outcome, core.MutationOutcome.rejected);
      expect(later.reasonCode, 'stale_base');

      // The replay wrote nothing twice: the lane keeps one occupant.
      expect(await harness.stored('MatrixAssignment', secondId), isNull);
      expect(await harness.stored('MatrixAssignment', firstId), isNotNull);
    },
  );

  test('a move from an installation that does not administer the contest is '
      'refused before any conflict', () async {
    await harness.register(harness.installationB, 'Tablet');
    await buildCompetingMoves();

    final first = await harness.exchange(
      scope,
      mutations: [send(firstJson, 'lane-a')],
    );
    expect(first.results.single.outcome, core.MutationOutcome.accepted);

    // The tablet does not hold the contest's activation, so its competing
    // move is refused at the authority gate — before the lane check — and
    // no conflict is recorded for it.
    final second = await harness.exchange(
      scope,
      installation: harness.installationB,
      mutations: [send(secondJson, 'lane-b')],
    );
    expect(second.results.single.outcome, core.MutationOutcome.rejected);
    expect(second.results.single.reasonCode, 'inactive_installation');
    expect(second.conflicts, isEmpty);
    expect(await harness.server.count('conflict_records'), 0);
    expect(await harness.stored('MatrixAssignment', secondId), isNull);
    expect(await harness.stored('MatrixAssignment', firstId), isNotNull);
  });
}

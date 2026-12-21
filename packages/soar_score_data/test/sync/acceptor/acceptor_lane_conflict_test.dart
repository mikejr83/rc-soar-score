import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:test/test.dart';

import '../../support/acceptor_harness.dart';
import '../../support/backends.dart';

void main() => forEachBackend(_tests);

/// Two installations moving different pilots into the same free lane (#1239):
/// the ordinary-vs-ordinary collision is an actionable conflict carrying both
/// sides, while a re-flight-involving collision stays a reject.
void _tests(Backend backend) {
  late AcceptorHarness harness;
  late core.Id contestId;
  late core.ContestScopeKey scope;
  var counter = 0;

  core.MutationMetadata meta() => core.MutationMetadata(
    clientMutationId: 'client-${counter++}',
    authority: core.Authority.director,
    clientTime: DateTime.utc(2026, 10, 14),
    actorId: harness.account,
  );

  Future<core.ReFlight> reflyOnClient() async {
    final matrix = await MatrixService(harness.clientRepository)
        .current(contestId);
    final round = matrix.rounds.firstWhere((r) => r.ordinal == 1);
    final first = matrix.assignments.firstWhere(
      (a) => a.scheduledRoundId == round.id,
    );
    return ReFlightService(harness.clientRepository).reflyGroup(
      contestId,
      id: core.Id.create(),
      roundId: round.id,
      group: first.group,
      awardedParticipationIds: {first.contestParticipationId},
      reason: 'Re-fly whole group',
      actorId: harness.account,
      metadata: meta(),
    );
  }

  Future<void> officialOnClient(core.MatrixAssignment flight) =>
      ScoresService(harness.clientRepository)
          .enterOfficialScore(
            contestId,
            flight.id,
            clientMutationId: 'score-${counter++}',
            baseScoreRevision: 0,
            components: const {
              'time_flown': 540,
              'launch_height': 200,
              'landing': 'points_50',
            },
            actorId: harness.account,
            metadata: meta(),
          )
          .then((_) {});

  Future<void> syncAll() async {
    final sent = await harness.outbox(scope);
    final out = await harness.exchange(scope, mutations: sent);
    await harness.acknowledge(sent, out.results);
  }

  SyncMutation send(Map<String, Object?> json, String id) => SyncMutation(
    id: core.Id.create(),
    clientMutationId: id,
    entityType: 'MatrixAssignment',
    entityId: core.Id.parse(json['id']! as String),
    authority: core.Authority.director,
    clientTime: DateTime.utc(2026, 10, 15),
    payload: MutationPayload.save(json).toJson(),
  );

  setUp(() async {
    harness = await AcceptorHarness.open(backend, recalculates: true);
    contestId = await harness.drawContestOnClient();
    scope = core.ContestScopeKey(contestId);
    await harness.uploadAll(contestId);
  });

  tearDown(() => harness.close());

  test('an ordinary move into a lane another ordinary move holds is a conflict '
      'carrying both sides', () async {
    final matrix = await MatrixService(harness.clientRepository)
        .current(contestId);
    final round = matrix.rounds.firstWhere((r) => r.ordinal == 1);
    final held = matrix.assignments.firstWhere(
      (a) => a.scheduledRoundId == round.id,
    );

    // The drawn contest has no lanes: two moves of different pilots into
    // one free lane, as two installations could send.
    final firstJson = held.toJson()
      ..['id'] = core.Id.create().value
      ..['revision'] = 0
      ..['lane'] = 1
      ..['assignment_type'] = 'Moved'
      ..['source_assignment_id'] = held.id.value
      ..['reason'] = 'Moved by the director'
      ..['flight_sequence'] = 20;
    final secondJson = held.toJson()
      ..['id'] = core.Id.create().value
      ..['revision'] = 0
      ..['lane'] = 1
      ..['assignment_type'] = 'Moved'
      ..['source_assignment_id'] = held.id.value
      ..['reason'] = 'Moved by the director'
      ..['flight_sequence'] = 21;
    final firstId = core.Id.parse(firstJson['id']! as String);
    final secondId = core.Id.parse(secondJson['id']! as String);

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
    expect(second.conflicts.single.requiresAction, isTrue);

    final conflict = await harness.serverRepository.syncAcceptorStore
        .transaction((tx) => tx.findConflict(second.conflicts.single.id));
    expect(conflict!.entityType, 'MatrixAssignment');
    expect(conflict.entityId, secondId);
    expect(conflict.reasonCode, 'unique_violation');
    expect(conflict.requiresAction, isTrue);
    expect(conflict.resolution, core.ConflictResolution.pending);
    // The accepted side is the lane's occupant; the competing side is the
    // incoming move, as submitted.
    expect(conflict.acceptedPayload?['id'], firstId.value);
    expect(conflict.competingPayload?['id'], secondId.value);

    // The conflict path writes no entity: the incoming row is not stored,
    // and the accepted side stays as it was.
    expect(await harness.stored('MatrixAssignment', secondId), isNull);
    expect(await harness.stored('MatrixAssignment', firstId), isNotNull);
  });

  test(
    'a re-flight flight cannot take a lane an ordinary move holds',
    () async {
      final matrix = await MatrixService(harness.clientRepository)
          .current(contestId);
      final round = matrix.rounds.firstWhere((r) => r.ordinal == 1);
      final held = matrix.assignments.firstWhere(
        (a) => a.scheduledRoundId == round.id,
      );
      // The group re-flown here has flown.
      await officialOnClient(held);
      await syncAll();
      final reFlight = await reflyOnClient();
      await syncAll();

      // An ordinary moved row of the drawn round and group, at lane 1.
      final ordinary = held.toJson()
        ..['id'] = core.Id.create().value
        ..['revision'] = 0
        ..['lane'] = 1
        ..['assignment_type'] = 'Moved'
        ..['source_assignment_id'] = held.id.value
        ..['reason'] = 'Moved by the director'
        ..['flight_sequence'] = 20;
      // A re-flight flight row of the same round and group, at the same lane.
      final reflightRow = held.toJson()
        ..['id'] = core.Id.create().value
        ..['revision'] = 0
        ..['lane'] = 1
        ..['assignment_type'] = 'Reflight'
        ..['re_flight_id'] = reFlight.id.value
        ..['source_assignment_id'] = held.id.value
        ..['reason'] = 'Re-flight of the group'
        ..['flight_sequence'] = 21;

      final first = await harness.exchange(
        scope,
        mutations: [send(ordinary, 'lane-ordinary')],
      );
      expect(first.results.single.outcome, core.MutationOutcome.accepted);

      // A re-flight-involving collision stays a reject: the re-flight rows
      // leave the unique index out, so only the gated check sees them.
      final second = await harness.exchange(
        scope,
        mutations: [send(reflightRow, 'lane-reflight')],
      );
      expect(second.results.single.outcome, core.MutationOutcome.rejected);
      expect(second.results.single.reasonCode, 'unique_violation');
    },
  );

  test('a colliding move inside an aggregate refuses the whole operation: its '
      'placeholder is rejected with it and no conflict is recorded', () async {
    final matrix = await MatrixService(harness.clientRepository)
        .current(contestId);
    final round = matrix.rounds.firstWhere((r) => r.ordinal == 1);
    final held = matrix.assignments.firstWhere(
      (a) => a.scheduledRoundId == round.id,
    );

    // An ordinary move into a free lane, accepted first, so the lane is held.
    final firstJson = held.toJson()
      ..['id'] = core.Id.create().value
      ..['revision'] = 0
      ..['lane'] = 1
      ..['assignment_type'] = 'Moved'
      ..['source_assignment_id'] = held.id.value
      ..['reason'] = 'Moved by the director'
      ..['flight_sequence'] = 20;
    final firstId = core.Id.parse(firstJson['id']! as String);
    final first = await harness.exchange(
      scope,
      mutations: [send(firstJson, 'lane-a')],
    );
    expect(first.results.single.outcome, core.MutationOutcome.accepted);

    // The second move into the same lane, sent as one operation with its
    // companion placeholder: both carry the same aggregate id, so the
    // acceptor decides them together.
    final secondId = core.Id.create();
    final placeholderId = core.Id.create();
    final aggregateId = core.Id.create();
    final secondJson = held.toJson()
      ..['id'] = secondId.value
      ..['revision'] = 0
      ..['lane'] = 1
      ..['assignment_type'] = 'Moved'
      ..['source_assignment_id'] = held.id.value
      ..['reason'] = 'Moved by the director'
      ..['flight_sequence'] = 21;
    final moveMutation = SyncMutation(
      id: core.Id.create(),
      clientMutationId: 'lane-b',
      entityType: 'MatrixAssignment',
      entityId: secondId,
      authority: core.Authority.director,
      clientTime: DateTime.utc(2026, 10, 15),
      payload: MutationPayload.save(secondJson).toJson(),
      aggregateId: aggregateId,
    );
    final placeholderMutation = SyncMutation(
      id: core.Id.create(),
      clientMutationId: 'lane-b/$placeholderId',
      entityType: 'ScorePlaceholder',
      entityId: placeholderId,
      authority: core.Authority.director,
      clientTime: DateTime.utc(2026, 10, 15),
      payload: MutationPayload.save({
        'id': placeholderId.value,
        'contest_id': contestId.value,
        'contest_participation_id': held.contestParticipationId.value,
        'assignment_id': secondId.value,
        'state': 'NotEntered',
        'score_revision': 0,
        'revision': 1,
      }).toJson(),
      aggregateId: aggregateId,
    );

    final out = await harness.exchange(
      scope,
      mutations: [moveMutation, placeholderMutation],
    );

    // The whole operation is refused, not conflicted: the colliding move
    // keeps its own reason and the placeholder is rejected with it. This is
    // the aggregate whole-op rejection — an aggregate never enters the
    // conflict flow, so a collision inside one is a reject of all of it.
    expect(out.results, hasLength(2));
    final moveResult = out.results.firstWhere(
      (r) => r.clientMutationId == 'lane-b',
    );
    final placeholderResult = out.results.firstWhere(
      (r) => r.clientMutationId == 'lane-b/$placeholderId',
    );
    expect(moveResult.outcome, core.MutationOutcome.rejected);
    expect(moveResult.reasonCode, 'unique_violation');
    expect(placeholderResult.outcome, core.MutationOutcome.rejected);
    expect(placeholderResult.reasonCode, 'dependency_failed');

    // No conflict is recorded for the refused operation, and nothing of it
    // is written: the colliding move and its placeholder are absent, and
    // the accepted side stays as it was.
    expect(out.conflicts, isEmpty);
    expect(await harness.server.count('conflict_records'), 0);
    expect(await harness.stored('MatrixAssignment', secondId), isNull);
    expect(await harness.stored('ScorePlaceholder', placeholderId), isNull);
    expect(await harness.stored('MatrixAssignment', firstId), isNotNull);
  });
}

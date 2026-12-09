import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:soar_score_api_handlers/soar_score_api_handlers.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:soar_score_server/handler.dart';
import 'package:test/test.dart';

import 'slice_client.dart';

const _contestId = '019c0000-0000-7000-8000-000000000030';
const _secret = 'a-test-secret-that-is-at-least-32-bytes-long';
const _rounds = 4;

String _profileId(int n) => '019c0000-0000-7000-8000-00000000a1${_two(n)}';
String _participationId(int n) =>
    '019c0000-0000-7000-8000-00000000b2${_two(n)}';
String _two(int n) => n.toString().padLeft(2, '0');

const _goodScore = {
  'time_flown': 540,
  'launch_height': 45,
  'landing': 'points_50',
};

/// Fails the first [failures] recalculations, then works; counts every call.
class _CountingResults extends core.ResultsService {
  _CountingResults(super.repository, {this.failures = 0});

  final int failures;
  int calls = 0;

  @override
  Future<core.ContestResults> recalculate(core.Id contestId) {
    calls++;
    if (calls <= failures) throw StateError('transient failure');
    return super.recalculate(contestId);
  }
}

/// A pilot's own retirement over a real database, the way the self-scoring
/// app calls it: JSON over `/self-scoring/retirement` with the guest session
/// of an invitation link (#1119).
void main() {
  final postgresMissing = PostgresConfig.fromEnvironment() == null;
  for (final backend in SliceBackend.values) {
    group(
      backend.name,
      () => _tests(backend),
      skip: backend == SliceBackend.postgres && postgresMissing
          ? 'no PostgreSQL instance configured (set DATABASE_URL or POSTGRES_PASSWORD)'
          : false,
    );
  }
}

void _tests(SliceBackend backend) {
  late SliceClient api;
  late core.Repository repository;
  late core.InvitationService service;
  late Handler handler;
  late String token;
  late int matrixRevision;
  late List<Map<String, Object?>> rounds;
  late List<Map<String, Object?>> assignments;

  Future<void> contestAction(String action) async => api.expectOk(
    'POST',
    '/contests/$_contestId/actions',
    body: {
      'action': action,
      'base_revision': (await api.expectOk(
        'GET',
        '/contests/$_contestId',
      ))['revision'],
    },
  );

  setUp(() async {
    api = await SliceClient.open(backend);
    repository = Repository(api.database);
    service = core.InvitationService(
      repository,
      core.InvitationCodec.fromText(_secret),
    );
    handler = createServerHandler(
      api.database,
      authMiddleware: fixedPrincipal(Principal(accountId: api.director)),
      invitationSecret: _secret,
    );
    await api.expectOk(
      'POST',
      '/contests',
      status: 201,
      body: {
        'id': _contestId,
        'name': 'Spring Open',
        'start_date_time': '2026-10-17T14:00:00.000Z',
        'end_date_time': '2026-10-18T22:00:00.000Z',
        'timezone': 'America/Denver',
      },
    );
    await api.expectOk(
      'POST',
      '/contests/$_contestId/configuration',
      status: 201,
      body: {
        'base_revision_number': 0,
        'discipline_profile_id': core.SystemDisciplineProfiles.f5jId.value,
        'config': {
          'core': <String, Object?>{},
          'discipline': {'working_time': 600},
        },
      },
    );
    for (var n = 1; n <= 3; n++) {
      await api.expectOk(
        'POST',
        '/participants',
        status: 201,
        body: {'id': _profileId(n), 'first_name': 'P$n', 'last_name': 'X'},
      );
      await api.expectOk(
        'POST',
        '/contests/$_contestId/participations',
        status: 201,
        body: {
          'id': _participationId(n),
          'participant_profile_id': _profileId(n),
          'role_id': core.SystemRoles.pilotId.value,
        },
      );
    }
    final matrix = await api.expectOk(
      'POST',
      '/contests/$_contestId/matrix/draws',
      status: 201,
      body: {
        'id': '019c0000-0000-7000-8000-000000000502',
        'rounds': _rounds,
        'groups_per_round': 1,
        'random_seed': 7,
      },
    );
    rounds = (matrix['rounds']! as List).cast<Map<String, Object?>>();
    assignments = (matrix['assignments']! as List).cast<Map<String, Object?>>();
    matrixRevision =
        (await repository.matrixRevisionRepository.latestForContest(
          core.Id.parse(_contestId),
        ))!.revisionNumber;
    await contestAction('openScoring');
    final issued = await service.issue(
      contestId: core.Id.parse(_contestId),
      participationId: core.Id.parse(_participationId(1)),
      issuedBy: api.director,
      clientMutationId: 'issue-1',
    );
    token = (await service.resolve(issued.credential)).sessionToken;
  });
  tearDown(() => api.close());

  /// Serves the routes with a results service that fails [failures] times.
  _CountingResults countRecalculations({int failures = 0}) {
    final results = _CountingResults(repository, failures: failures);
    handler = createServerHandler(
      api.database,
      authMiddleware: fixedPrincipal(Principal(accountId: api.director)),
      invitationSecret: _secret,
      recalculation: core.RecalculationService(results),
    );
    return results;
  }

  Future<(int, Map<String, Object?>)> call(
    String method,
    String path, [
    Map<String, Object?>? body,
  ]) async {
    final response = await handler(
      Request(
        method,
        Uri.parse('http://localhost/api/v1/self-scoring$path'),
        body: body == null ? null : jsonEncode(body),
        headers: {'authorization': 'Bearer $token'},
      ),
    );
    final text = await response.readAsString();
    return (response.statusCode, jsonDecode(text) as Map<String, Object?>);
  }

  Future<(int, Map<String, Object?>)> retire([String mutation = 'r-1']) =>
      call('POST', '/retirement', {'client_mutation_id': mutation});

  Future<(int, Map<String, Object?>)> preview() => call('GET', '/retirement');

  Future<(int, Map<String, Object?>)> submit(int round, [String? mutation]) =>
      call('POST', '/rounds/$round/scores', {
        'client_mutation_id': mutation ?? 'm-$round',
        'matrix_revision': matrixRevision,
        'components': _goodScore,
      });

  /// The director enters pilot 1's score for [round], official at once.
  Future<void> directorEnters(int round) async {
    final slot = assignments.singleWhere(
      (a) =>
          a['scheduled_round_id'] == rounds[round - 1]['id'] &&
          a['contest_participation_id'] == _participationId(1),
    );
    await api.expectOk(
      'POST',
      '/contests/$_contestId/assignments/${slot['id']}/scores',
      status: 201,
      body: {
        'client_mutation_id': 'director-$round',
        'base_score_revision': 0,
        'components': _goodScore,
        'reason': 'Entered by the director',
      },
    );
  }

  Future<core.ContestParticipation> stored() async => (await repository
      .contestParticipationRepository
      .findById(core.Id.parse(_participationId(1))))!;

  Future<List<core.AuditEvent>> retirementEvents() async => [
    for (final event in await repository.auditEventRepository.listForContest(
      core.Id.parse(_contestId),
      action: core.AuditAction.stateTransition,
    ))
      if (core.PilotRetirementAudit.parse(event) != null) event,
  ];

  test('a pilot with no entry retires from round 1; the client sends no '
      'round', () async {
    final (status, body) = await retire();
    expect(status, 201, reason: '$body');
    expect(body['retirement_round'], 1);
    expect(body['retired'], isTrue);
    expect(body['changed'], isTrue);
    expect(body['last_entry_round'], isNull);
    expect(body['round_count'], _rounds);
    expect((await stored()).retiredAtRound, 1);

    // Entry for the retirement round or later is refused.
    final (late, error) = await submit(1);
    expect(late, 409, reason: '$error');
    expect((error['error']! as Map)['code'], 'pilot_retired');
  });

  test('the retirement starts after the last entry and keeps every '
      'entry', () async {
    expect((await submit(1)).$1, 201);
    expect((await submit(2)).$1, 201);
    final (_, shown) = await preview();
    expect(shown['retirement_round'], 3);
    expect(shown['retired'], isFalse);
    expect(shown['last_entry_round'], 2);
    expect(shown['unavailable'], isNull);

    final (status, body) = await retire();
    expect(status, 201, reason: '$body');
    expect(body['retirement_round'], 3);
    expect((await stored()).retiredAtRound, 3);

    // Both waiting entries are kept and can be marked official.
    final scores = await api.expectOk('GET', '/contests/$_contestId/scores');
    final slots = (scores['scores']! as List).cast<Map<String, Object?>>();
    expect(
      slots.where((s) => (s['placeholder']! as Map)['state'] == 'Submitted'),
      hasLength(2),
    );
    expect((await submit(3)).$1, 409);
  });

  test('a gap keeps rule R at the last entry plus one', () async {
    expect((await submit(1)).$1, 201);
    await directorEnters(3);
    final (status, body) = await retire();
    expect(status, 201, reason: '$body');
    expect(body['retirement_round'], 4);
    expect(body['last_entry_round'], 3);
  });

  test('a pilot who flew every round has no round left', () async {
    for (var round = 1; round <= _rounds; round++) {
      await directorEnters(round);
    }
    final (_, shown) = await preview();
    expect(shown['unavailable'], 'no_rounds_left');
    final (status, body) = await retire();
    expect(status, 409, reason: '$body');
    expect((body['error']! as Map)['code'], 'no_rounds_left');
    expect((await stored()).retiredAtRound, isNull);
  });

  test('a preview writes nothing', () async {
    await preview();
    expect((await stored()).retiredAtRound, isNull);
    expect(await retirementEvents(), isEmpty);
  });

  test('a repeat, with the same id or another, changes nothing', () async {
    expect((await submit(1)).$1, 201);
    final (first, firstBody) = await retire();
    expect(first, 201);
    final revision = (await stored()).revision;

    for (final id in ['r-1', 'r-2']) {
      final (status, body) = await retire(id);
      expect(status, 200, reason: '$body');
      expect(body['retirement_round'], firstBody['retirement_round']);
      expect(body['retired'], isTrue);
      expect(body['changed'], isFalse);
    }
    // A new entry after the retirement does not move the stored round.
    expect((await stored()).revision, revision);
    expect(await retirementEvents(), hasLength(1));
    final (_, shown) = await preview();
    expect(shown['retired'], isTrue);
    expect(shown['retirement_round'], 2);
  });

  test('the actor is recorded in a StateTransition event', () async {
    expect((await submit(1)).$1, 201);
    await retire();
    final events = await retirementEvents();
    expect(events, hasLength(1));
    final event = events.single;
    expect(event.action, core.AuditAction.stateTransition);
    expect(event.entityId, core.Id.parse(_participationId(1)));
    expect(event.reason, startsWith('retire: pilot '));
    expect(event.reason, contains('from round 2'));
    expect(event.reason, endsWith('; by pilot'));
    expect(event.authority, core.Authority.participant);
    final ref = core.PilotRetirementAudit.parse(event)!;
    expect(ref.round, 2);
    expect(ref.by, core.PilotRetirementActor.pilot);
  });

  test('the director can reinstate through the participation update', () async {
    await retire();
    final before = await stored();
    final (status, body) = await call('GET', '/retirement');
    expect(status, 200, reason: '$body');
    await api.expectOk(
      'PUT',
      '/contests/$_contestId/participations/${_participationId(1)}',
      body: {
        'base_revision': before.revision,
        'role_id': core.SystemRoles.pilotId.value,
        'retired_at_round': null,
      },
    );
    expect((await stored()).retiredAtRound, isNull);
    final events = await retirementEvents();
    expect(events, hasLength(2));
    final reinstated = core.PilotRetirementAudit.parse(events.first)!;
    expect(reinstated.kind, core.PilotRetirementKind.reinstate);
    expect(reinstated.by, core.PilotRetirementActor.director);
  });

  test('a director edit made before the retirement is refused as '
      'stale', () async {
    final before = await stored();
    expect((await retire()).$1, 201);
    final response = await api.send(
      'PUT',
      '/contests/$_contestId/participations/${_participationId(1)}',
      body: {
        'base_revision': before.revision,
        'role_id': core.SystemRoles.pilotId.value,
        'classification': 'Sportsman',
      },
    );
    expect(response.status, 409, reason: '${response.body}');
    expect((response.body['error']! as Map)['code'], 'stale_revision');
    expect((await stored()).classification, isNull);
    expect((await stored()).retiredAtRound, 1);
  });

  test('a locked contest takes no retirement', () async {
    await contestAction('lock');
    final (_, shown) = await preview();
    expect(shown['unavailable'], 'scoring_closed');
    final (status, body) = await retire();
    expect(status, 409, reason: '$body');
    expect((body['error']! as Map)['code'], 'scoring_closed');
    expect((await stored()).retiredAtRound, isNull);
  });

  Future<void> reinstate() async {
    final before = await stored();
    await api.expectOk(
      'PUT',
      '/contests/$_contestId/participations/${_participationId(1)}',
      body: {
        'base_revision': before.revision,
        'role_id': core.SystemRoles.pilotId.value,
        'retired_at_round': null,
      },
    );
  }

  group('a request id accepted before', () {
    test('replayed after reinstatement changes nothing', () async {
      expect((await retire('M')).$1, 201);
      await reinstate();
      final revision = (await stored()).revision;
      final events = (await retirementEvents()).length;

      final (status, body) = await retire('M');
      expect(status, 200, reason: '$body');
      expect(body['changed'], isFalse);
      expect(body['retired'], isFalse);
      expect(body['retirement_round'], 1);
      expect(body['recalculation_warning'], isNull);
      expect((await stored()).retiredAtRound, isNull);
      expect((await stored()).revision, revision);
      expect(await retirementEvents(), hasLength(events));
    });

    test('stays tied to its first outcome when rule R has moved', () async {
      expect((await retire('M')).$1, 201);
      await reinstate();
      await directorEnters(3);
      final (status, body) = await retire('M');
      expect(status, 200, reason: '$body');
      expect(body['changed'], isFalse);
      expect(body['retirement_round'], 1);
      expect((await stored()).retiredAtRound, isNull);
    });

    test('a new id after reinstatement retires at the current rule', () async {
      expect((await retire('M')).$1, 201);
      await reinstate();
      await directorEnters(3);
      final (status, body) = await retire('N');
      expect(status, 201, reason: '$body');
      expect(body['retirement_round'], 4);
      expect((await stored()).retiredAtRound, 4);
      expect(await retirementEvents(), hasLength(3));
    });

    test('an id used by another operation is a mutation conflict', () async {
      expect((await submit(1, 'M')).$1, 201);
      final (status, body) = await retire('M');
      expect(status, 409, reason: '$body');
      expect((body['error']! as Map)['code'], 'mutation_conflict');
      expect((await stored()).retiredAtRound, isNull);
      expect(await retirementEvents(), isEmpty);
    });
  });

  test('a retirement recalculates the results of a scored contest', () async {
    await directorEnters(1);
    final (status, body) = await retire();
    expect(status, 201, reason: '$body');
    expect(body['recalculation_warning'], isNull);
    final results = await api.expectOk('GET', '/contests/$_contestId/results');
    expect(results, isNotEmpty);
  });

  group('the recalculation after a retirement', () {
    test('runs when a discarded score left standings behind', () async {
      await directorEnters(1);
      final stored = await repository.participationStandingRepository
          .listForContest(core.Id.parse(_contestId));
      expect(stored, isNotEmpty);
      final results = countRecalculations();
      final slot = assignments.singleWhere(
        (a) =>
            a['scheduled_round_id'] == rounds[0]['id'] &&
            a['contest_participation_id'] == _participationId(1),
      );
      await api.expectOk(
        'POST',
        '/contests/$_contestId/matrix/assignments/${slot['id']}/moves',
        status: 201,
        body: {
          'id': core.Id.create().value,
          'group': slot['group'],
          'lane': slot['lane'],
          'reason': core.discardScoreReason,
          'expected_score_revision': 1,
        },
      );
      // The discard cleared the results; put the earlier standings back, as
      // when the discard's own recalculation had failed.
      await repository.participationStandingRepository.replaceForContest(
        core.Id.parse(_contestId),
        stored,
      );
      final before = results.calls;
      final (status, body) = await retire();
      expect(status, 201, reason: '$body');
      expect(results.calls, greaterThan(before));
    });

    test('is skipped for a contest with no score or result', () async {
      final results = countRecalculations();
      final (status, body) = await retire();
      expect(status, 201, reason: '$body');
      expect(body['recalculation_warning'], isNull);
      expect(results.calls, 0);
    });

    test('is retried by a repeat of a failed retirement', () async {
      await directorEnters(1);
      final results = countRecalculations(failures: 2);
      final (first, firstBody) = await retire();
      expect(first, 201, reason: '$firstBody');
      expect(firstBody['recalculation_warning'], isNotNull);

      for (final id in ['r-1', 'r-2']) {
        final calls = results.calls;
        final (status, body) = await retire(id);
        expect(status, 200, reason: '$body');
        expect(body['changed'], isFalse);
        expect(results.calls, calls + 1);
        expect(body['recalculation_warning'], isNull);
      }
    });

    test('is not repeated for a replay after reinstatement', () async {
      await directorEnters(1);
      final results = countRecalculations();
      expect((await retire('M')).$1, 201);
      await reinstate();
      final calls = results.calls;

      final (status, body) = await retire('M');
      expect(status, 200, reason: '$body');
      expect(body['retired'], isFalse);
      expect(results.calls, calls);
    });
  });
}

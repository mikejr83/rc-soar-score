import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:soar_score_api_handlers/soar_score_api_handlers.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:soar_score_server/handler.dart';
import 'package:test/test.dart';

import 'slice_client.dart';

const _contestId = '019c0000-0000-7000-8000-000000000050';
const _teamId = '019c0000-0000-7000-8000-000000000051';
const _secret = 'a-test-secret-that-is-at-least-32-bytes-long';

String _two(int n) => n.toString().padLeft(2, '0');
String _profileId(int n) => '019c0000-0000-7000-8000-0000000005${_two(n)}';
String _participationId(int n) =>
    '019c0000-0000-7000-8000-0000000006${_two(n)}';

// Pilots 1 and 2 fly; 3 is a helper on their team.
const _helper = 3;

/// One valid set of times for [task]: the first is over the cap of the tasks
/// that cap below 75 seconds, so counted and entered times differ there.
Map<String, Object?> _times(core.F3kTask task) => {
  for (var i = 0; i < task.attemptCount; i++) 'attempt_${i + 1}_time': 75.5 - i,
};

/// F3K self-scoring through the deployed handler (#1281): the task in every
/// participant answer, submission under a task and the same calculation as the
/// director's entry. One real database per test.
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
  late List<Map<String, Object?>> rounds;
  late List<Map<String, Object?>> assignments;
  late int matrixRevision;
  late int configRevision;
  final tokens = <int, String>{};

  Map<String, Object?> core_(List<String?> tasks) => {
    'teams_enabled': true,
    'team_pilot_count': 2,
    'roles_enabled': true,
    'round_tasks': [
      for (var i = 0; i < tasks.length; i++)
        if (tasks[i] != null) {'round': i + 1, 'task': tasks[i]},
    ],
  };

  Future<void> configure(
    List<String?> tasks, {
    Map<String, Object?> extra = const {},
  }) async {
    await api.expectOk(
      'POST',
      '/contests/$_contestId/configuration',
      status: 201,
      body: {
        'base_revision_number': configRevision,
        'discipline_profile_id': core.SystemDisciplineProfiles.f3kId.value,
        'config': {
          'core': {...core_(tasks), ...extra},
          'discipline': <String, Object?>{},
        },
      },
    );
    configRevision++;
  }

  core.MutationMetadata metadata(String id) => core.MutationMetadata(
    clientMutationId: id,
    authority: core.Authority.director,
    clientTime: DateTime.utc(2026, 10, 17, 15),
    actorId: api.director,
  );

  /// A contest with one round per entry of [tasks], null being a round
  /// without a task, drawn and open for scoring.
  Future<void> contest(List<String?> tasks) async {
    await configure(tasks);
    for (var n = 1; n <= _helper; n++) {
      await api.expectOk(
        'POST',
        '/participants',
        status: 201,
        body: {
          'id': _profileId(n),
          'first_name': 'P$n',
          'last_name': 'Pilot$n',
        },
      );
      await api.expectOk(
        'POST',
        '/contests/$_contestId/participations',
        status: 201,
        body: {
          'id': _participationId(n),
          'participant_profile_id': _profileId(n),
          'role_id': n == _helper
              ? core.SystemRoles.helperId.value
              : core.SystemRoles.pilotId.value,
        },
      );
    }
    final teams = core.TeamsService(repository);
    final id = core.Id.parse(_contestId);
    await teams.createTeam(
      id,
      id: core.Id.parse(_teamId),
      name: 'A',
      metadata: metadata('team'),
    );
    for (var n = 1; n <= _helper; n++) {
      await teams.addMember(
        id,
        id: core.Id.parse('019c0000-0000-7000-8000-0000000007${_two(n)}'),
        teamId: core.Id.parse(_teamId),
        participationId: core.Id.parse(_participationId(n)),
        metadata: metadata('member-$n'),
      );
    }
    final matrix = await api.expectOk(
      'POST',
      '/contests/$_contestId/matrix/draws',
      status: 201,
      body: {
        'id': '019c0000-0000-7000-8000-000000000552',
        'rounds': tasks.length,
        'groups_per_round': 1,
        'random_seed': 7,
      },
    );
    rounds = (matrix['rounds']! as List).cast<Map<String, Object?>>();
    assignments = (matrix['assignments']! as List).cast<Map<String, Object?>>();
    matrixRevision =
        (await repository.matrixRevisionRepository.latestForContest(id))!
            .revisionNumber;
    await api.expectOk(
      'POST',
      '/contests/$_contestId/actions',
      body: {
        'action': 'openScoring',
        'base_revision': (await api.expectOk(
          'GET',
          '/contests/$_contestId',
        ))['revision'],
      },
    );
    for (var n = 1; n <= _helper; n++) {
      final issued = await service.issue(
        contestId: id,
        participationId: core.Id.parse(_participationId(n)),
        issuedBy: api.director,
        clientMutationId: 'issue-$n',
      );
      tokens[n] = (await service.resolve(issued.credential)).sessionToken;
    }
  }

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
    configRevision = 0;
    tokens.clear();
    await api.expectOk(
      'POST',
      '/contests',
      status: 201,
      body: {
        'id': _contestId,
        'name': 'F3K Open',
        'start_date_time': '2026-10-17T14:00:00.000Z',
        'end_date_time': '2026-10-18T22:00:00.000Z',
        'timezone': 'America/Denver',
      },
    );
  });
  tearDown(() => api.close());

  Future<(int, Map<String, Object?>)> call(
    String path, {
    int pilot = 1,
    Object? body,
  }) async {
    final response = await handler(
      Request(
        body == null ? 'GET' : 'POST',
        Uri.parse('http://localhost/api/v1/self-scoring$path'),
        body: body == null ? null : jsonEncode(body),
        headers: {'authorization': 'Bearer ${tokens[pilot]}'},
      ),
    );
    final text = await response.readAsString();
    return (
      response.statusCode,
      text.isEmpty
          ? <String, Object?>{}
          : jsonDecode(text) as Map<String, Object?>,
    );
  }

  Future<Map<String, Object?>> read(String path, {int pilot = 1}) async {
    final (status, body) = await call(path, pilot: pilot);
    expect(status, 200, reason: '$path: $body');
    return body;
  }

  Future<(int, Map<String, Object?>)> submit(
    int round,
    Map<String, Object?> components, {
    int pilot = 1,
    String? task,
    String? mutation,
  }) => call(
    '/rounds/$round/scores',
    pilot: pilot,
    body: {
      'client_mutation_id': mutation ?? 'm-$pilot-$round',
      'matrix_revision': matrixRevision,
      'components': components,
      'task_code': ?task,
    },
  );

  String assignmentOf(int pilot, int round) =>
      assignments.singleWhere(
            (a) =>
                a['scheduled_round_id'] == rounds[round - 1]['id'] &&
                a['contest_participation_id'] == _participationId(pilot),
          )['id']!
          as String;

  Future<void> director(
    int pilot,
    int round,
    Map<String, Object?> components, {
    int baseRevision = 0,
  }) => api.expectOk(
    'POST',
    '/contests/$_contestId/assignments/${assignmentOf(pilot, round)}/scores',
    status: 201,
    body: {
      'client_mutation_id': 'director-$pilot-$round-$baseRevision',
      'base_score_revision': baseRevision,
      'components': components,
      if (baseRevision > 0) 'reason': 'Checked the logger',
    },
  );

  List<Map<String, Object?>> list(Object? value) =>
      (value! as List).cast<Map<String, Object?>>();

  test(
    'every task scores as the director\'s entry of the same times',
    () async {
      final tasks = core.f3kTaskCatalogue;
      await contest([for (final task in tasks) task.code]);

      for (var i = 0; i < tasks.length; i++) {
        final task = tasks[i];
        final round = i + 1;
        final (status, body) = await submit(
          round,
          _times(task),
          task: task.code,
        );
        expect(status, 201, reason: '${task.code}: $body');
        await director(2, round, _times(task));

        final group = await read('/rounds/$round/group-results');
        expect((group['task']! as Map)['code'], task.code);
        final rows = list(group['rows']);
        final mine = rows.singleWhere((r) => r['is_you'] == true);
        final theirs = rows.singleWhere((r) => r['is_you'] == false);
        for (final key in ['raw_score', 'flight_score', 'attempts']) {
          expect(mine[key], theirs[key], reason: '${task.code} $key');
        }
        expect((body['score']! as Map)['raw_score'], theirs['raw_score']);
        expect((body['score']! as Map)['attempts'], mine['attempts']);
        expect(list(mine['attempts']), hasLength(task.attemptCount));
      }

      final results = await api.expectOk(
        'POST',
        '/contests/$_contestId/results/recalculation',
      );
      final stored = list(results['standings']);
      final standing = list((await read('/results'))['standings']);
      // Pilot 2's scores are official and stored; pilot 1's, the same times,
      // are ranked level with them in the preliminary standings.
      expect(standing.map((s) => s['score']).toSet(), hasLength(1));
      expect(
        stored.singleWhere(
          (s) => s['contest_participation_id'] == _participationId(2),
        )['overall_score'],
        standing.first['score'],
      );
    },
  );

  test('the answers carry the round\'s task and only its fields', () async {
    await contest(['G', null]);

    final overview = list((await read('/overview'))['rounds']);
    expect(overview[0]['task_type'], 'G');
    expect((overview[0]['task']! as Map)['attempt_count'], 5);
    expect(overview[0].containsKey('task_not_set'), isFalse);
    expect(overview[1]['task_type'], isNull);
    expect(overview[1].containsKey('task'), isFalse);
    expect(overview[1]['task_not_set'], isTrue);

    final entry = await read('/rounds/1/entry');
    expect((entry['task']! as Map)['code'], 'G');
    final fields = list(entry['fields']);
    expect(fields.map((f) => f['key']), [
      for (var i = 1; i <= 5; i++) 'attempt_${i}_time',
    ]);
    // The longest time accepted, not the 120 seconds that count.
    expect(fields.map((f) => f['max']).toSet(), {600});
    expect(fields.first['precision'], 1);
    expect(entry['decimal_places'], 1);

    final next = await read('/rounds/2/entry');
    expect(next['fields'], isEmpty);
    expect(next['task_not_set'], isTrue);
    expect(next.containsKey('task'), isFalse);
    expect(next.containsKey('decimal_places'), isFalse);

    final review = await read('/rounds/1/review');
    expect((review['task']! as Map)['code'], 'G');

    final helper = await read('/team', pilot: _helper);
    for (final pilot in list(helper['pilots'])) {
      expect((pilot['next_task']! as Map)['code'], 'G');
      expect(pilot.containsKey('next_task_not_set'), isFalse);
    }

    expect(
      (await submit(1, _times(core.f3kTaskForCode('G')!), task: 'G')).$1,
      201,
    );
    final (status, refused) = await submit(2, {'attempt_1_time': 60});
    expect(status, 409, reason: '$refused');
    expect(refused['code'], 'task_not_set');
    expect(refused.containsKey('current_task'), isFalse);

    final after = await read('/team', pilot: _helper);
    final scored = list(after['pilots'])
        .singleWhere((p) => p['pilot_name'] == 'P1 Pilot1');
    expect(scored['next_task_not_set'], isTrue);
    expect(scored.containsKey('next_task'), isFalse);
  });

  test('the entry context says how precise the round scores are', () async {
    await contest(['G']);
    await configure(['G'], extra: {'decimal_places': 2});
    expect((await read('/rounds/1/entry'))['decimal_places'], 2);
  });

  test('a score entered under another task is not stored', () async {
    await contest(['G']);
    final old = _times(core.f3kTaskForCode('G')!);
    // The director changes the task while the pilot has the form open.
    await configure(['I']);

    for (final task in ['G', null]) {
      final (status, body) = await submit(1, old, task: task);
      expect(status, 409, reason: '$body');
      expect(body['code'], 'task_changed');
      expect((body['current_task']! as Map)['code'], 'I');
    }
    var entry = await read('/rounds/1/entry');
    expect((entry['task']! as Map)['code'], 'I');
    expect(entry['state'], 'not_entered');
    expect(list(entry['fields']), hasLength(3));

    // Naming the new task does not let the old form's five times through.
    final (tooMany, tooManyBody) = await submit(1, old, task: 'I');
    expect(tooMany, 400, reason: '$tooManyBody');
    expect(tooManyBody['code'], 'validation_failed');

    final times = _times(core.f3kTaskForCode('I')!);
    final (stored, body) = await submit(1, times, task: 'I');
    expect(stored, 201, reason: '$body');
    final (again, repeat) = await submit(1, times, task: 'I');
    expect(again, 200, reason: '$repeat');
    expect((repeat['score']! as Map)['attempts'], hasLength(3));
    final (reused, conflict) = await submit(1, times, task: 'G');
    expect(reused, 409, reason: '$conflict');
    expect(conflict['code'], 'mutation_conflict');

    final (other, already) = await submit(1, times, task: 'G', mutation: 'x');
    expect(other, 409, reason: '$already');
    expect(already['code'], 'score_already_submitted');
    expect((already['accepted_score']! as Map)['attempts'], hasLength(3));

    entry = await read('/rounds/1/entry');
    expect((entry['submitted_score']! as Map)['attempts'], hasLength(3));
  });

  test('a director\'s score for another task is not stored', () async {
    await contest(['G']);
    await configure(['I']);
    final slot = assignmentOf(1, 1);
    Map<String, Object?> body(String id) => {
      'client_mutation_id': id,
      'base_score_revision': 0,
      'components': {'attempt_1_time': 60.0},
      'task_code': 'G',
    };

    final single = await api.expectOk(
      'POST',
      '/contests/$_contestId/assignments/$slot/scores',
      status: 409,
      body: body('single'),
    );
    final bulk = await api.expectOk(
      'POST',
      '/contests/$_contestId/scores/bulk',
      status: 200,
      body: {
        'entries': [
          {...body('bulk'), 'assignment_id': slot},
        ],
      },
    );

    for (final error in [
      single['error']! as Map,
      (list(bulk['results']).single['error']! as Map),
    ]) {
      expect(error['code'], 'task_changed');
      expect(error['current_task_code'], 'I');
    }
    expect((await read('/rounds/1/entry'))['state'], 'not_entered');
  });

  test('a zero and a director\'s correction read back', () async {
    await contest(['K', 'H']);
    final (status, body) = await submit(1, const {}, task: 'K');
    expect(status, 201, reason: '$body');
    expect((body['score']! as Map)['attempts'], isEmpty);
    expect((body['score']! as Map)['raw_score'], 0);
    var group = await read('/rounds/1/group-results');
    var mine = list(group['rows']).singleWhere((r) => r['is_you'] == true);
    expect(mine['state'], 'zero');
    expect(mine['attempts'], isEmpty);

    // Task K caps the first attempt at 60 seconds.
    await director(1, 1, {'attempt_1_time': 75.5}, baseRevision: 1);
    const corrected = [
      {'number': 1, 'entered_seconds': 75.5, 'counted_seconds': 60.0},
    ];
    final entry = await read('/rounds/1/entry');
    final score = entry['submitted_score']! as Map;
    expect(score['state'], 'official');
    expect(score['attempts'], corrected);
    expect(score['raw_score'], 60);
    group = await read('/rounds/1/group-results');
    mine = list(group['rows']).singleWhere((r) => r['is_you'] == true);
    expect(mine['attempts'], corrected);

    final results = await api.expectOk(
      'POST',
      '/contests/$_contestId/results/recalculation',
    );
    final standing = list(
      results['standings'],
    ).singleWhere((s) => s['contest_participation_id'] == _participationId(1));
    expect(standing['overall_score'], 1000);
  });
}

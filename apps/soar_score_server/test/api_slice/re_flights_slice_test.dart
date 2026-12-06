import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import 'slice_client.dart';

const _contestId = '019c0000-0000-7000-8000-000000000050';
const _pilots = 4;

String _profileId(int n) => '019c0000-0000-7000-8000-00000000c3${_two(n)}';
String _participationId(int n) =>
    '019c0000-0000-7000-8000-00000000d4${_two(n)}';
String _two(int n) => n.toString().padLeft(2, '0');

/// The director's re-flight routes over a real database.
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
  late List<Map<String, Object?>> rounds;
  late List<Map<String, Object?>> assignments;

  List<Map<String, Object?>> groupOne() => [
    for (final a in assignments)
      if (a['scheduled_round_id'] == rounds[0]['id'] && a['group'] == 1) a,
  ];

  Map<String, Object?> request(String id, {List<Object?>? awarded}) => {
    'id': id,
    'round_id': rounds[0]['id'],
    'group': 1,
    'awarded_participation_ids':
        awarded ?? [groupOne().first['contest_participation_id']],
    'reason': 'Interference',
  };

  setUp(() async {
    api = await SliceClient.open(backend);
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
    for (var n = 1; n <= _pilots; n++) {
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
        'id': '019c0000-0000-7000-8000-000000000503',
        'rounds': 2,
        'groups_per_round': 2,
        'random_seed': 7,
      },
    );
    rounds = (matrix['rounds']! as List).cast<Map<String, Object?>>();
    assignments = (matrix['assignments']! as List).cast<Map<String, Object?>>();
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
  });

  tearDown(() => api.close());

  /// Scores the last pilot of group 1 of round 1, so the group has flown.
  Future<void> fly() => api.expectOk(
    'POST',
    '/contests/$_contestId/assignments/${groupOne().last['id']}/scores',
    status: 201,
    body: {
      'client_mutation_id': 'flown',
      'base_score_revision': 0,
      'components': {
        'time_flown': 540,
        'launch_height': 200,
        'landing': 'points_50',
      },
    },
  );

  test('re-flies a group once and lists the re-flight', () async {
    await fly();
    const id = '019c0000-0000-7000-8000-000000000701';
    final path = '/contests/$_contestId/re-flights/group';
    final created = await api.expectOk(
      'POST',
      path,
      status: 201,
      body: request(id),
    );
    expect(created['id'], id);
    expect(created['status'], 'ReadyToFly');
    expect(created['flown_group'], 3);
    // Repeating the request stores nothing more.
    await api.expectOk('POST', path, status: 201, body: request(id));

    final list = await api.expectOk('GET', '/contests/$_contestId/re-flights');
    expect(list['re_flights'], hasLength(1));
    final matrix = await api.expectOk('GET', '/contests/$_contestId/matrix');
    final flights = (matrix['assignments']! as List)
        .cast<Map<String, Object?>>()
        .where((a) => a['re_flight_id'] == id);
    expect(flights, hasLength(groupOne().length));
  });

  test('names the claimants and cancels a re-flight once', () async {
    await fly();
    const id = '019c0000-0000-7000-8000-000000000702';
    final claimant = groupOne().first['contest_participation_id'];
    await api.expectOk(
      'POST',
      '/contests/$_contestId/re-flights/group',
      status: 201,
      body: request(id),
    );
    var listed = await api.expectOk('GET', '/contests/$_contestId/re-flights');
    expect(listed['claimants'], {
      id: [claimant],
    });

    final path = '/contests/$_contestId/re-flights/$id/cancel';
    for (var attempt = 0; attempt < 2; attempt++) {
      final cancelled = await api.expectOk(
        'POST',
        path,
        body: {'reason': 'Awarded by mistake'},
      );
      expect(cancelled['status'], 'Cancelled');
    }

    listed = await api.expectOk('GET', '/contests/$_contestId/re-flights');
    expect(listed['re_flights'], hasLength(1));
    expect(listed['claimants'], isEmpty);
  });

  test('refuses to move a pilot whose group has not flown', () async {
    final answer = await api.send(
      'POST',
      '/contests/$_contestId/re-flights/move',
      body: {
        'id': '019c0000-0000-7000-8000-000000000721',
        'source_assignment_id': groupOne().first['id'],
        'target_group': 2,
        'reason': 'Mid-air',
        'allow_not_ideal': true,
      },
    );
    expect(answer.status, 409);
    expect('${answer.body}', contains('group_not_flown'));
  });

  test('lists the groups a pilot can move to and moves once', () async {
    await fly();
    final source = groupOne().first;
    final targetsPath =
        '/contests/$_contestId/re-flights/move-targets'
        '?assignment_id=${source['id']}';
    final listed = await api.expectOk('GET', targetsPath);
    final targets = (listed['targets']! as List).cast<Map<String, Object?>>();
    expect(targets.map((t) => t['group']), [1, 2]);
    expect(targets[0]['fit'], 'blocked');
    // The other group is as large as the draw made any group.
    expect(targets[1]['fit'], 'notIdeal');
    expect(targets[1]['code'], 'group_full');
    expect(targets[1]['pilots'], 2);
    expect(targets[1]['capacity'], 2);

    const id = '019c0000-0000-7000-8000-000000000711';
    final path = '/contests/$_contestId/re-flights/move';
    final body = <String, Object?>{
      'id': id,
      'source_assignment_id': source['id'],
      'target_group': 2,
      'reason': 'Mid-air',
    };
    expect((await api.send('POST', path, body: body)).status, 409);

    final accepted = {...body, 'allow_not_ideal': true};
    final created = await api.expectOk(
      'POST',
      path,
      status: 201,
      body: accepted,
    );
    expect(created['type'], 'MoveToGroup');
    expect(created['flown_group'], 2);
    await api.expectOk('POST', path, status: 201, body: accepted);
    final list = await api.expectOk('GET', '/contests/$_contestId/re-flights');
    expect(list['re_flights'], hasLength(1));
  });

  test('reads what a draw can be made of and creates it once', () async {
    await fly();
    final context = await api.expectOk(
      'GET',
      '/contests/$_contestId/re-flights/draw-context'
          '?round_id=${rounds[0]['id']}',
    );
    expect(context['maximum_size'], 2);
    expect(context['recommended_size'], 2);
    final pilots = (context['pilots']! as List).cast<Map<String, Object?>>();
    expect(pilots, hasLength(_pilots));

    final claimant = groupOne().first['contest_participation_id']! as String;
    final other =
        assignments.firstWhere(
              (a) =>
                  a['scheduled_round_id'] == rounds[0]['id'] && a['group'] == 2,
            )['contest_participation_id']!
            as String;
    final body = <String, Object?>{
      'id': '019c0000-0000-7000-8000-000000000731',
      'round_id': rounds[0]['id'],
      'history': [
        {'action': 'added', 'participation_id': claimant},
        {'action': 'added', 'participation_id': other},
        {'action': 'chose', 'participation_id': other, 'choice': 'accepts'},
      ],
      'seed': 5,
      'requested_group_size': 2,
      'reason': 'Mid-air',
    };
    final path = '/contests/$_contestId/re-flights/draw';
    final created = await api.expectOk('POST', path, status: 201, body: body);
    expect(created['type'], 'RandomDraw');
    expect(created['status'], 'ReadyToFly');
    expect(created['flown_group'], 3);
    await api.expectOk('POST', path, status: 201, body: body);
    final list = await api.expectOk('GET', '/contests/$_contestId/re-flights');
    expect(list['re_flights'], hasLength(1));
  });

  test('refuses a pilot of another group and a blank reason', () async {
    final path = '/contests/$_contestId/re-flights/group';
    final other = assignments.firstWhere(
      (a) => a['scheduled_round_id'] == rounds[0]['id'] && a['group'] == 2,
    );
    final wrong = await api.send(
      'POST',
      path,
      body: request(
        '019c0000-0000-7000-8000-000000000702',
        awarded: [other['contest_participation_id']],
      ),
    );
    expect(wrong.status, 409);
    final blank = await api.send(
      'POST',
      path,
      body: {...request('019c0000-0000-7000-8000-000000000703'), 'reason': ' '},
    );
    expect(blank.status, 400);
  });
}

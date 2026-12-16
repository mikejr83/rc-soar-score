import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:soar_score_api_handlers/soar_score_api_handlers.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:soar_score_server/handler.dart';
import 'package:test/test.dart';

import 'slice_client.dart';

const _contestId = '019c0000-0000-7000-8000-000000000020';
const _secret = 'a-test-secret-that-is-at-least-32-bytes-long';
const _pilots = 6;

String _profileId(int n) => '019c0000-0000-7000-8000-0000000001${_pad(n)}';
String _participationId(int n) =>
    '019c0000-0000-7000-8000-0000000002${_pad(n)}';
int _participationNumber(String id) => int.parse(id.substring(id.length - 2));
String _pad(int n) => n.toString().padLeft(2, '0');

/// The F3J slice through the deployed server's handler: create a contest,
/// add pilots, draw the matrix, enter scores, read the results, publish and
/// read the publication from the public endpoint, and read the entry context
/// the way the self-scoring app does. One real database per test; no socket
/// and no mocks.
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
        'discipline_profile_id': core.SystemDisciplineProfiles.f3jId.value,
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
        'id': '019c0000-0000-7000-8000-000000000501',
        'rounds': 3,
        'groups_per_round': 2,
        'random_seed': 7,
      },
    );
    rounds = (matrix['rounds']! as List).cast<Map<String, Object?>>();
    assignments = (matrix['assignments']! as List)
        .cast<Map<String, Object?>>();
    expect(rounds, hasLength(3));
    expect(assignments, hasLength(3 * _pilots));
  });
  tearDown(() => api.close());

  Future<(int, Map<String, Object?>)> call(String path, {String? token}) async {
    final response = await handler(
      Request(
        'GET',
        Uri.parse('http://localhost/api/v1/self-scoring$path'),
        headers: {if (token != null) 'authorization': 'Bearer $token'},
      ),
    );
    final text = await response.readAsString();
    return (
      response.statusCode,
      text.isEmpty ? <String, Object?>{} : jsonDecode(text) as Map<String, Object?>,
    );
  }

  /// A guest session for pilot [n], through the link.
  Future<String> sessionFor(int n) async {
    final issued = await service.issue(
      contestId: core.Id.parse(_contestId),
      participationId: core.Id.parse(_participationId(n)),
      issuedBy: api.director,
      clientMutationId: 'issue-$n',
    );
    return (await service.resolve(issued.credential)).sessionToken;
  }

  test('create, draw, score, publish and read it publicly', () async {
    var mutations = 0;
    for (final round in rounds.take(2)) {
      for (var n = 1; n <= _pilots; n++) {
        final slot = assignments.singleWhere(
          (a) =>
              a['scheduled_round_id'] == round['id'] &&
              a['contest_participation_id'] == _participationId(n),
        );
        await api.expectOk(
          'POST',
          '/contests/$_contestId/assignments/${slot['id']}/scores',
          status: 201,
          body: {
            'client_mutation_id': 'entry-${mutations++}',
            'base_score_revision': 0,
            'components': {
              'time_flown': 600 - n * 10,
              'landing': 'points_50',
            },
          },
        );
      }
    }
    final contest = await api.expectOk('GET', '/contests/$_contestId');
    expect(contest['lifecycle_state'], 'Running');
    final results = await api.expectOk(
      'POST',
      '/contests/$_contestId/results/recalculation',
    );
    final standings = (results['standings']! as List)
        .cast<Map<String, Object?>>();
    expect(results['as_of_round'], 2);
    expect(standings, hasLength(_pilots));
    expect(
      {for (final s in standings) s['contest_participation_id']},
      {for (var n = 1; n <= _pilots; n++) _participationId(n)},
    );
    final places = [for (final s in standings) s['place']! as int];
    expect(places.first, 1);
    expect(places, orderedEquals([...places]..sort()));
    for (final s in standings) {
      expect(s['overall_score'], inInclusiveRange(0, 2000));
    }
    final published = await api.expectOk(
      'POST',
      '/contests/$_contestId/publication',
      status: 201,
      body: {
        'client_mutation_id': 'publish-1',
        'source_contest_revision': contest['revision'],
      },
    );
    final publicationId = published['publication_id']! as String;
    expect(published['visibility'], 'Unlisted');
    expect(published['contest_id'], _contestId);

    // Unlisted: readable by its link, not in the public listing.
    expect(
      (await api.publicGet('/publications')).body['publications'],
      isEmpty,
    );
    final byLink = await api.publicGet('/publications/$publicationId');
    expect(byLink.status, 200, reason: '${byLink.body}');
    final projection = byLink.body;
    expect((projection['contest']! as Map)['name'], 'Spring Open');
    expect(projection['discipline_type'], 'F3J');
    expect(projection['participants'], hasLength(_pilots));
    expect(projection['scores'], hasLength(2 * _pilots));

    // The public standings are the director's standings, pilot for pilot.
    final nameOf = {
      for (final p in (projection['participants']! as List).cast<Map>())
        p['pilot_key']: (p['details'] as Map)['first_name'],
    };
    final publicRound = ((projection['standings']! as Map)['rounds']! as List)
        .cast<Map>()
        .singleWhere((r) => r['as_of_round'] == 2);
    final publicByName = {
      for (final p in (publicRound['pilots']! as List).cast<Map>())
        nameOf[p['pilot_key']]: (p['place'], p['overall_score']),
    };
    expect(publicByName, {
      for (final s in standings)
        'P${_participationNumber(s['contest_participation_id']! as String)}': (
          s['place'],
          s['overall_score'],
        ),
    });

    await api.expectOk(
      'PATCH',
      '/contests/$_contestId/publication/visibility',
      body: {'visibility': 'Public'},
    );
    final listing = (await api.publicGet('/publications')).body;
    expect(listing['publications'], [
      containsPair('publication_id', publicationId),
    ]);

    // The deployed handler republishes a discarded score even when the
    // previously completed round becomes incomplete.
    final discarded = assignments.singleWhere(
      (a) =>
          a['scheduled_round_id'] == rounds[1]['id'] &&
          a['contest_participation_id'] == _participationId(1),
    );
    await api.expectOk(
      'POST',
      '/contests/$_contestId/matrix/assignments/${discarded['id']}/moves',
      status: 201,
      body: {
        'id': core.Id.create().value,
        'group': discarded['group'],
        'lane': discarded['lane'],
        'reason': core.discardScoreReason,
        'expected_score_revision': 1,
      },
    );
    final updated = await api.publicGet('/publications/$publicationId');
    expect(updated.status, 200);
    expect(updated.body['scores'], hasLength(2 * _pilots - 1));
  });

  test('the entry context carries the F3J form, landing table and rules',
      () async {
        final token = await sessionFor(1);
        final (status, body) = await call('/rounds/2/entry', token: token);
        expect(status, 200, reason: '$body');
        expect(body['round'], 2);
        expect(body['state'], 'not_entered');
        expect(body['rules_version'], 'f3j-1');
        expect(body['allows_motor_restart'], isFalse);

        final keys = [
          for (final f in (body['fields']! as List).cast<Map<String, Object?>>())
            f['key'],
        ];
        expect(
          keys,
          containsAll(
            ['time_flown', 'landing', 'late_landing', 'out_of_bounds', 'flight_penalty'],
          ),
        );
        expect(keys, isNot(contains('launch_height')));
        expect(keys, isNot(contains('motor_restart')));
        expect(keys, isNot(contains('cumulative_penalty')));
        expect(keys, isNot(contains('raw_score')));
        // F3J advertises the working time as the exclusive cap of time_flown;
        // non-time fields have no cap.
        final fields = (body['fields']! as List).cast<Map<String, Object?>>();
        final timeFlown = fields.singleWhere((f) => f['key'] == 'time_flown');
        expect(timeFlown['max_exclusive'], 600);
        final flightPenalty =
            fields.singleWhere((f) => f['key'] == 'flight_penalty');
        expect(flightPenalty['max_exclusive'], isNull);
        final landing = (body['landing_table']! as List)
            .cast<Map<String, Object?>>();
        expect(landing.map((l) => l['id']), contains('points_50'));
        expect(landing.firstWhere((l) => l['id'] == 'points_50')['points'], 50);
      });

  test('an official entry accepts the cumulative penalty and applies it to '
      'the standing', () async {
    final round3 = rounds[2];
    final slot1 = assignments.singleWhere(
      (a) =>
          a['scheduled_round_id'] == round3['id'] &&
          a['contest_participation_id'] == _participationId(1),
    );
    final slot2 = assignments.singleWhere(
      (a) =>
          a['scheduled_round_id'] == round3['id'] &&
          a['contest_participation_id'] == _participationId(2),
    );

    // Before the fix this request failed validation with `unknown_field`.
    final entered = await api.expectOk(
      'POST',
      '/contests/$_contestId/assignments/${slot1['id']}/scores',
      status: 201,
      body: {
        'client_mutation_id': 'f1-penalty',
        'base_score_revision': 0,
        'components': {
          'time_flown': 500,
          'cumulative_penalty': 30,
          'landing': 'points_50',
        },
      },
    );
    // The cumulative penalty is applied at round level, not in the flight's
    // raw score.
    expect((entered['calculated']! as Map)['raw_score'], 550);

    // The same flight entered without the penalty is the control.
    await api.expectOk(
      'POST',
      '/contests/$_contestId/assignments/${slot2['id']}/scores',
      status: 201,
      body: {
        'client_mutation_id': 'f1-control',
        'base_score_revision': 0,
        'components': {'time_flown': 500, 'landing': 'points_50'},
      },
    );

    final results = await api.expectOk(
      'POST',
      '/contests/$_contestId/results/recalculation',
    );
    final standings = (results['standings']! as List)
        .cast<Map<String, Object?>>();
    final byPilot = {for (final s in standings) s['contest_participation_id']: s};
    final penalized = byPilot[_participationId(1)]!;
    final control = byPilot[_participationId(2)]!;
    // The same raw flight; 30 points lower after the penalty.
    expect(penalized['raw_total'], control['raw_total']);
    expect(penalized['penalty_total'], 30);
    expect(control['penalty_total'], 0);
    expect(
      (control['overall_score']! as num) - (penalized['overall_score']! as num),
      closeTo(30, 1e-9),
    );
  });

  test('a late landing carries its fixed penalty in the breakdown and '
      'publication', () async {
    final round3 = rounds[2];
    final slot = assignments.singleWhere(
      (a) =>
          a['scheduled_round_id'] == round3['id'] &&
          a['contest_participation_id'] == _participationId(1),
    );
    final entered = await api.expectOk(
      'POST',
      '/contests/$_contestId/assignments/${slot['id']}/scores',
      status: 201,
      body: {
        'client_mutation_id': 'f2-late',
        'base_score_revision': 0,
        'components': {
          'time_flown': 595,
          'late_landing': true,
          'landing': 'points_50',
        },
      },
    );
    final calculated = entered['calculated']! as Map;
    expect(calculated['late_penalty'], 30);
    expect(calculated['flight_penalty'], 0);
    expect(calculated['landing_bonus'], 0);
    expect(calculated['raw_score'], 565);

    // Recalculate and publish: the stored and public breakdown now explains
    // the raw total (595 flight points, 0 landing, 30 late penalty).
    await api.expectOk('POST', '/contests/$_contestId/results/recalculation');
    final contest = await api.expectOk('GET', '/contests/$_contestId');
    final published = await api.expectOk(
      'POST',
      '/contests/$_contestId/publication',
      status: 201,
      body: {
        'client_mutation_id': 'f2-publish',
        'source_contest_revision': contest['revision'],
      },
    );
    final publicationId = published['publication_id']! as String;
    final projection =
        (await api.publicGet('/publications/$publicationId')).body;
    final scores = (projection['scores']! as List).cast<Map<String, Object?>>();
    final late = scores
        .where((s) => (s['raw_components']! as Map)['time_flown'] == 595)
        .single;
    expect(late['penalty_points'], 30);
    expect(late['raw_points'], 565);
    expect(late['landing_points'], 0);
  });

  test('a late landing awards no landing points in the group result',
      () async {
    final round3 = rounds[2];
    final mySlot = assignments.singleWhere(
      (a) =>
          a['scheduled_round_id'] == round3['id'] &&
          a['contest_participation_id'] == _participationId(1),
    );
    // A normally landed flight in the same group is the control.
    final mateSlot = assignments.firstWhere(
      (a) =>
          a['scheduled_round_id'] == round3['id'] &&
          a['group'] == mySlot['group'] &&
          a['contest_participation_id'] != _participationId(1),
    );
    await api.expectOk(
      'POST',
      '/contests/$_contestId/assignments/${mySlot['id']}/scores',
      status: 201,
      body: {
        'client_mutation_id': 'f4-late',
        'base_score_revision': 0,
        'components': {
          'time_flown': 595,
          'late_landing': true,
          'landing': 'points_50',
        },
      },
    );
    await api.expectOk(
      'POST',
      '/contests/$_contestId/assignments/${mateSlot['id']}/scores',
      status: 201,
      body: {
        'client_mutation_id': 'f4-control',
        'base_score_revision': 0,
        'components': {'time_flown': 500, 'landing': 'points_50'},
      },
    );
    await api.expectOk('POST', '/contests/$_contestId/results/recalculation');

    final token = await sessionFor(1);
    final (status, body) = await call('/rounds/3/group-results', token: token);
    expect(status, 200, reason: '$body');
    final rows = (body['rows']! as List).cast<Map<String, Object?>>();
    final late = rows.singleWhere((r) => r['is_you'] == true);
    expect(late['landing_points'], 0);
    expect(late['raw_score'], 565);
    // The normally landed flight still shows its landing-table points.
    final control = rows.singleWhere(
      (r) => r['is_you'] != true && r['landing_points'] == 50,
    );
    expect(control['landing_points'], 50);
  });
}

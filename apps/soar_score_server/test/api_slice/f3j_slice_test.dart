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
String _pad(int n) => n.toString().padLeft(2, '0');

/// The F3J slice through the deployed server's handler: create a contest,
/// add pilots, draw the matrix, enter scores, read the results, publish and
/// read the publication from the public endpoint; then the entry context the
/// self-scoring app reads, the cumulative penalty and the late landing the
/// F3J rules add. One real database per test; no socket and no mocks.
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
        'name': 'F3J Open',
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
        body: {
          'id': _profileId(n),
          'first_name': n <= 2 ? 'Sam' : 'P$n',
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
          'role_id': core.SystemRoles.pilotId.value,
        },
      );
    }
    // Each test opens a fresh database, so the draw id never collides.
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
    assignments = (matrix['assignments']! as List).cast<Map<String, Object?>>();
    expect(rounds, hasLength(3));
    expect(assignments, hasLength(3 * _pilots));
  });
  tearDown(() => api.close());

  Future<(int, Map<String, Object?>)> call(
    String path, {
    String? token,
    Object? body,
  }) async {
    final response = await handler(
      Request(
        body == null ? 'GET' : 'POST',
        Uri.parse('http://localhost/api/v1/self-scoring$path'),
        body: body == null ? null : jsonEncode(body),
        headers: {if (token != null) 'authorization': 'Bearer $token'},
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

  Future<Map<String, Object?>> slotIn(int round, int pilot) async =>
      assignments.singleWhere(
        (a) =>
            a['scheduled_round_id'] == rounds[round - 1]['id'] &&
            a['contest_participation_id'] == _participationId(pilot),
      );

  test('create, draw, score, publish and read it publicly', () async {
    var mutations = 0;
    for (final round in rounds.take(2)) {
      for (var n = _pilots; n >= 1; n--) {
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
            // F3J has no launch height: time plus a landing-table entry.
            'components': {'time_flown': 600 - n * 10, 'landing': 'points_50'},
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
      expect(s['calculation_version'], 'f3j-1');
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
    expect((projection['contest']! as Map)['name'], 'F3J Open');
    expect(projection['discipline_type'], 'F3J');
    expect(projection['calculation_version'], 'f3j-1');
    expect(projection['participants'], hasLength(_pilots));
    expect(projection['scores'], hasLength(2 * _pilots));

    final publicPilots = await repository.publicationParticipantRepository
        .listForPublication(core.Id.parse(publicationId));
    final keyOf = {
      for (final p in publicPilots) p.sourceParticipationId!.value: p.pilotKey,
    };
    final participants = (projection['participants']! as List).cast<Map>();
    expect(
      participants
          .where((p) => (p['details'] as Map)['first_name'] == 'Sam')
          .map((p) => p['pilot_key']),
      unorderedEquals([keyOf[_participationId(1)], keyOf[_participationId(2)]]),
    );
    final publicRound = ((projection['standings']! as Map)['rounds']! as List)
        .cast<Map>()
        .singleWhere((r) => r['as_of_round'] == 2);
    expect(
      (publicRound['pilots']! as List).cast<Map>().map(
        (p) => (p['pilot_key'], p['place'], p['overall_score']),
      ),
      unorderedEquals([
        for (final s in standings)
          (
            keyOf[s['contest_participation_id']],
            s['place'],
            s['overall_score'],
          ),
      ]),
    );
    expect(
      (projection['scores']! as List).cast<Map>().map(
        (s) => (s['round'], s['pilot_key'], s['raw_points']),
      ),
      unorderedEquals([
        for (final round in [1, 2])
          for (var n = 1; n <= _pilots; n++)
            (round, keyOf[_participationId(n)], 650 - n * 10),
      ]),
    );

    await api.expectOk(
      'PATCH',
      '/contests/$_contestId/publication/visibility',
      body: {'visibility': 'Public'},
    );
    final listing = (await api.publicGet('/publications')).body;
    expect(listing['publications'], [
      containsPair('publication_id', publicationId),
    ]);
  });

  test('a pilot enters through the F3J entry context', () async {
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
    final token = await sessionFor(1);
    final matrixRevision =
        (await repository.matrixRevisionRepository.latestForContest(
          core.Id.parse(_contestId),
        ))!.revisionNumber;

    final (status, context) = await call('/rounds/1/entry', token: token);
    expect(status, 200, reason: '$context');
    expect(context['round'], 1);
    expect(context['state'], 'not_entered');
    expect(context['rules_version'], 'f3j-1');
    // F3J has no motor restart, so the form never offers one.
    expect(context['allows_motor_restart'], isFalse);
    final fields = (context['fields']! as List).cast<Map<String, Object?>>();
    expect(
      {for (final f in fields) f['key']},
      {
        'time_flown',
        'landing',
        'late_landing',
        'out_of_bounds',
        'flight_penalty',
      },
    );
    // The cumulative penalty is the director's alone and the raw score is
    // derived, so neither reaches the pilot's form.
    final timeField = fields.singleWhere((f) => f['key'] == 'time_flown');
    expect(timeField['type'], 'seconds');
    // The F3J default records one fractional-second digit.
    expect(timeField['precision'], 1);
    expect(context['submitted_score'], isNull);
    // The contest runs the profile's own F3J landing table.
    final landing = (context['landing_table']! as List)
        .cast<Map<String, Object?>>();
    final pointsOf = {for (final l in landing) l['id']: l['points']};
    expect(pointsOf, containsPair('points_100', 100));
    expect(pointsOf, containsPair('points_50', 50));
    expect(pointsOf.keys, isNot(contains('points_25')));

    final (submitted, body) = await call(
      '/rounds/1/scores',
      token: token,
      body: {
        'client_mutation_id': 'm-1',
        'matrix_revision': matrixRevision,
        'components': {'time_flown': 540, 'landing': 'points_50'},
      },
    );
    expect(submitted, 201, reason: '$body');
    final score = body['score']! as Map<String, Object?>;
    expect(score['state'], 'submitted');
    expect(score['revision'], 1);
    expect(score['components'], {'time_flown': 540, 'landing': 'points_50'});

    // The entry context now carries the submitted score back.
    final (againStatus, again) = await call('/rounds/1/entry', token: token);
    expect(againStatus, 200);
    expect(again['state'], 'submitted');
    expect((again['submitted_score']! as Map)['components'], {
      'time_flown': 540,
      'landing': 'points_50',
    });

    // A pilot's submission stays preliminary; the director enters the
    // official scores, over the pilot's one for round 1.
    for (var n = 1; n <= _pilots; n++) {
      final slot = await slotIn(1, n);
      await api.expectOk(
        'POST',
        '/contests/$_contestId/assignments/${slot['id']}/scores',
        status: 201,
        body: {
          'client_mutation_id': 'director-$n',
          // Pilot 1's official score lands on the pilot's own revision.
          'base_score_revision': n == 1 ? 1 : 0,
          'components': {'time_flown': 500 + n * 10, 'landing': 'points_50'},
          // Correcting the pilot's submission needs a reason.
          if (n == 1) 'reason': 'Checked the logger',
        },
      );
    }

    // The director's recalculation carries the F3J calculation version.
    final results = await api.expectOk(
      'POST',
      '/contests/$_contestId/results/recalculation',
    );
    final standings = (results['standings']! as List)
        .cast<Map<String, Object?>>();
    expect(standings, hasLength(_pilots));
    for (final s in standings) {
      expect(s['calculation_version'], 'f3j-1');
    }
    final contest = await api.expectOk('GET', '/contests/$_contestId');
    expect(contest['lifecycle_state'], 'Running');
  });

  test('a time equal to the working time is refused; just under it is '
      'accepted', () async {
    final slot1 = await slotIn(3, 1);
    final slot2 = await slotIn(3, 2);
    Map<String, Object?> body(String id, num time) => {
      'client_mutation_id': id,
      'base_score_revision': 0,
      'components': {'time_flown': time, 'landing': 'points_50'},
    };

    final refused = await api.send(
      'POST',
      '/contests/$_contestId/assignments/${slot1['id']}/scores',
      body: body('f3-at-working-time', 600),
    );
    expect(refused.status, anyOf(400, 422), reason: '${refused.body}');

    await api.expectOk(
      'POST',
      '/contests/$_contestId/assignments/${slot2['id']}/scores',
      status: 201,
      body: body('f3-just-under', 599.9),
    );
  });

  test('an official entry accepts the cumulative penalty and applies it to '
      'the standing', () async {
    final slot1 = await slotIn(3, 1);
    final slot2 = await slotIn(3, 2);

    final entered = await api.expectOk(
      'POST',
      '/contests/$_contestId/assignments/${slot1['id']}/scores',
      status: 201,
      body: {
        'client_mutation_id': 'f3-penalty',
        'base_score_revision': 0,
        'components': {
          'time_flown': 500,
          'cumulative_penalty': 30,
          'landing': 'points_50',
        },
      },
    );
    // The cumulative penalty is a round deduction, not part of the
    // flight's raw score.
    expect((entered['calculated']! as Map)['raw_score'], 550);

    // The same flight entered without the penalty is the control.
    await api.expectOk(
      'POST',
      '/contests/$_contestId/assignments/${slot2['id']}/scores',
      status: 201,
      body: {
        'client_mutation_id': 'f3-control',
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
    final byPilot = {
      for (final s in standings) s['contest_participation_id']: s,
    };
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
    final slot = await slotIn(3, 1);
    final entered = await api.expectOk(
      'POST',
      '/contests/$_contestId/assignments/${slot['id']}/scores',
      status: 201,
      body: {
        'client_mutation_id': 'f4-late',
        'base_score_revision': 0,
        // A late landing keeps the flight points, drops the landing bonus
        // and takes the fixed 30 point penalty; the entry form leaves the
        // landing unselected for it.
        'components': {'time_flown': 595, 'late_landing': true},
      },
    );
    final calculated = entered['calculated']! as Map;
    expect(calculated['late_penalty'], 30);
    expect(calculated['flight_penalty'], 0);
    expect(calculated['landing_bonus'], 0);
    expect(calculated['raw_score'], 565);

    // Recalculate and publish: the public entry explains the raw total
    // (595 flight points, no landing, the 30 point penalty inside it).
    await api.expectOk('POST', '/contests/$_contestId/results/recalculation');
    final contest = await api.expectOk('GET', '/contests/$_contestId');
    final published = await api.expectOk(
      'POST',
      '/contests/$_contestId/publication',
      status: 201,
      body: {
        'client_mutation_id': 'f4-publish',
        'source_contest_revision': contest['revision'],
      },
    );
    final projection = (await api.publicGet(
      '/publications/${published['publication_id']}',
    )).body;
    final scores = (projection['scores']! as List).cast<Map<String, Object?>>();
    expect(scores, hasLength(1));
    expect(scores.single['raw_points'], 565);
    expect(scores.single['landing_points'], 0);
    expect(scores.single['penalty_points'], 0);
    expect(scores.single['raw_components'], {
      'time_flown': 595,
      'late_landing': true,
    });
  });

  test('a late landing awards no landing points in the group result', () async {
    final mine = await slotIn(3, 1);
    // A normally landed flight in the same group is the control.
    final mate = assignments.firstWhere(
      (a) =>
          a['scheduled_round_id'] == rounds[2]['id'] &&
          a['group'] == mine['group'] &&
          a['contest_participation_id'] != _participationId(1),
    );
    await api.expectOk(
      'POST',
      '/contests/$_contestId/assignments/${mine['id']}/scores',
      status: 201,
      body: {
        'client_mutation_id': 'f5-late',
        'base_score_revision': 0,
        'components': {'time_flown': 595, 'late_landing': true},
      },
    );
    await api.expectOk(
      'POST',
      '/contests/$_contestId/assignments/${mate['id']}/scores',
      status: 201,
      body: {
        'client_mutation_id': 'f5-control',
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
    // No landing was entered, and a late landing earns none.
    expect(late['landing_points'], isNull);
    expect(late['raw_score'], 565);
    // The normally landed flight still shows its landing-table points.
    final control = rows.singleWhere(
      (r) => r['is_you'] != true && r['landing_points'] == 50,
    );
    expect(control['raw_score'], 550);
  });
}

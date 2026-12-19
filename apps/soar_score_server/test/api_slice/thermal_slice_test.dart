import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:soar_score_api_handlers/soar_score_api_handlers.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:soar_score_server/handler.dart';
import 'package:test/test.dart';

import 'slice_client.dart';

const _contestId = '019c0000-0000-7000-8000-000000000040';
const _pilots = 6;
const _secret = 'a-test-secret-that-is-at-least-32-bytes-long';

String _profileId(int n) => '019c0000-0000-7000-8000-0000000001${_pad(n)}';
String _participationId(int n) =>
    '019c0000-0000-7000-8000-0000000002${_pad(n)}';
int _participationNumber(String id) => int.parse(id.substring(id.length - 2));
String _pad(int n) => n.toString().padLeft(2, '0');

/// The Thermal Duration slice through the deployed server's handler:
/// create a contest, add pilots, draw the matrix, enter scores, read the
/// results, publish and read the publication from the public endpoint; then
/// the pilot's own self-scoring entry context and submission. One real
/// database per test; no socket and no mocks.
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

  setUp(() async => api = await SliceClient.open(backend));
  tearDown(() => api.close());

  Future<void> createContest({String? officialization}) async {
    await api.expectOk(
      'POST',
      '/contests',
      status: 201,
      body: {
        'id': _contestId,
        'name': 'Thermal Open',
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
        'discipline_profile_id': core.SystemDisciplineProfiles.thermalId.value,
        'config': {
          'core': <String, Object?>{'scores_become_official': ?officialization},
          'discipline': <String, Object?>{},
        },
      },
    );
  }

  Future<void> addPilots({int count = _pilots}) async {
    for (var n = 1; n <= count; n++) {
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
  }

  /// Issues invitations for the first [count] pilots over the deployed
  /// invitation service, and returns the handler that serves the
  /// self-scoring routes with each pilot's session token.
  Future<({Handler handler, List<String> tokens})> invitePilots(
    int count,
  ) async {
    final invitations = core.InvitationService(
      Repository(api.database),
      core.InvitationCodec.fromText(_secret),
    );
    final handler = createServerHandler(
      api.database,
      authMiddleware: fixedPrincipal(Principal(accountId: api.director)),
      invitationSecret: _secret,
    );
    final tokens = <String>[];
    for (var n = 1; n <= count; n++) {
      final issued = await invitations.issue(
        contestId: core.Id.parse(_contestId),
        participationId: core.Id.parse(_participationId(n)),
        issuedBy: api.director,
        clientMutationId: 'issue-$n',
      );
      tokens.add((await invitations.resolve(issued.credential)).sessionToken);
    }
    return (handler: handler, tokens: tokens);
  }

  Future<Map<String, Object?>> selfSubmit(
    Handler handler,
    String token, {
    required String mutation,
    required int matrixRevision,
    required Map<String, Object?> components,
  }) async {
    final response = await handler(
      Request(
        'POST',
        Uri.parse('http://localhost/api/v1/self-scoring/rounds/1/scores'),
        body: jsonEncode({
          'client_mutation_id': mutation,
          'matrix_revision': matrixRevision,
          'components': components,
        }),
        headers: {'authorization': 'Bearer $token'},
      ),
    );
    final text = await response.readAsString();
    expect(response.statusCode, anyOf(200, 201), reason: text);
    return jsonDecode(text) as Map<String, Object?>;
  }

  Future<({List<Map<String, Object?>> assignments, int matrixRevision})>
  drawAndOpen(int pilots, {String? officialization}) async {
    await createContest(officialization: officialization);
    await addPilots(count: pilots);
    // Each test opens a fresh database, so the draw id never collides.
    final matrix = await api.expectOk(
      'POST',
      '/contests/$_contestId/matrix/draws',
      status: 201,
      body: {
        'id': '019c0000-0000-7000-8000-000000000505',
        'rounds': 1,
        'groups_per_round': 1,
        'random_seed': 7,
      },
    );
    final repository = Repository(api.database);
    final matrixRevision =
        (await repository.matrixRevisionRepository.latestForContest(
          core.Id.parse(_contestId),
        ))!.revisionNumber;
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
    return (
      assignments: (matrix['assignments']! as List)
          .cast<Map<String, Object?>>(),
      matrixRevision: matrixRevision,
    );
  }

  test('create, draw, score, publish and read it publicly', () async {
    await createContest();
    await addPilots();
    final matrix = await api.expectOk(
      'POST',
      '/contests/$_contestId/matrix/draws',
      status: 201,
      body: {
        'id': '019c0000-0000-7000-8000-000000000503',
        'rounds': 3,
        'groups_per_round': 2,
        'random_seed': 7,
      },
    );
    final rounds = (matrix['rounds']! as List).cast<Map<String, Object?>>();
    final assignments = (matrix['assignments']! as List)
        .cast<Map<String, Object?>>();
    expect(rounds, hasLength(3));
    expect(assignments, hasLength(3 * _pilots));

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
            // Thermal has no launch height: time plus a 50 pt landing.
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
      expect(s['calculation_version'], 'thermal-1');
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
    expect((projection['contest']! as Map)['name'], 'Thermal Open');
    expect(projection['discipline_type'], 'ThermalDuration');
    expect(projection['calculation_version'], 'thermal-1');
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
  });

  test('a pilot enters through the thermal entry context', () async {
    core.Repository repository;
    core.InvitationService service;
    Handler handler;
    String token;
    int matrixRevision;
    List<Map<String, Object?>> rounds;
    List<Map<String, Object?>> assignments;

    await createContest();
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
        'id': '019c0000-0000-7000-8000-000000000504',
        'rounds': 3,
        'groups_per_round': 1,
        'random_seed': 7,
      },
    );
    rounds = (matrix['rounds']! as List).cast<Map<String, Object?>>();
    assignments = (matrix['assignments']! as List).cast<Map<String, Object?>>();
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
    matrixRevision =
        (await repository.matrixRevisionRepository.latestForContest(
          core.Id.parse(_contestId),
        ))!.revisionNumber;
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
    final issued = await service.issue(
      contestId: core.Id.parse(_contestId),
      participationId: core.Id.parse(_participationId(1)),
      issuedBy: api.director,
      clientMutationId: 'issue-1',
    );
    token = (await service.resolve(issued.credential)).sessionToken;

    Future<Map<String, Object?>> entry() async {
      final response = await handler(
        Request(
          'GET',
          Uri.parse('http://localhost/api/v1/self-scoring/rounds/1/entry'),
          headers: {'authorization': 'Bearer $token'},
        ),
      );
      expect(response.statusCode, 200);
      return jsonDecode(await response.readAsString()) as Map<String, Object?>;
    }

    final context = await entry();
    // The entry context names the rules version with the discipline's Dart
    // name, as 'f5j-1' does.
    expect(context['rules_version'], 'thermalDuration-1');
    expect(context['allows_motor_restart'], isFalse);
    final fields = (context['fields']! as List).cast<Map<String, Object?>>();
    final keys = {for (final f in fields) f['key']};
    expect(keys, {
      'time_flown',
      'landing',
      'out_of_bounds',
      'overflight_gt_one_min',
      'flight_penalty',
    });
    final timeField = fields.singleWhere((f) => f['key'] == 'time_flown');
    expect(timeField['type'], 'seconds');
    expect(timeField['precision'], 0);
    expect(context['state'], 'not_entered');
    expect(context['submitted_score'], isNull);

    final response = await handler(
      Request(
        'POST',
        Uri.parse('http://localhost/api/v1/self-scoring/rounds/1/scores'),
        body: jsonEncode({
          'client_mutation_id': 'm-1',
          'matrix_revision': matrixRevision,
          'components': {'time_flown': 540, 'landing': 'points_50'},
        }),
        headers: {'authorization': 'Bearer $token'},
      ),
    );
    expect(response.statusCode, 201);
    final body =
        jsonDecode(await response.readAsString()) as Map<String, Object?>;
    final score = body['score']! as Map;
    expect(score['state'], 'submitted');
    expect(score['revision'], 1);
    expect(score['components'], {'time_flown': 540, 'landing': 'points_50'});

    // The entry context now carries the submitted score back.
    final again = await entry();
    expect(again['state'], 'submitted');
    expect((again['submitted_score']! as Map)['components'], {
      'time_flown': 540,
      'landing': 'points_50',
    });

    // A pilot's submission stays preliminary; the director enters the official
    // scores, over the pilot's one for round 1.
    for (var n = 1; n <= 3; n++) {
      final slot = assignments.singleWhere(
        (a) =>
            a['scheduled_round_id'] == rounds[0]['id'] &&
            a['contest_participation_id'] == _participationId(n),
      );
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

    // The director's recalculation carries the thermal calculation version.
    final results = await api.expectOk(
      'POST',
      '/contests/$_contestId/results/recalculation',
    );
    final standings = (results['standings']! as List)
        .cast<Map<String, Object?>>();
    expect(standings, hasLength(3));
    for (final s in standings) {
      expect(s['calculation_version'], 'thermal-1');
    }
    final contest = await api.expectOk('GET', '/contests/$_contestId');
    expect(contest['lifecycle_state'], 'Running');
  });

  test(
    'the EndOfRound policy makes a completed Thermal round official',
    () async {
      final drawn = await drawAndOpen(3, officialization: 'EndOfRound');
      final access = await invitePilots(3);
      for (var n = 1; n <= 3; n++) {
        final submit = await selfSubmit(
          access.handler,
          access.tokens[n - 1],
          mutation: 'm-$n',
          matrixRevision: drawn.matrixRevision,
          components: {'time_flown': 540 - n * 10, 'landing': 'points_50'},
        );
        final score = submit['score']! as Map<String, Object?>;
        // The submission that completes the round is told it is official.
        expect(score['state'], n < 3 ? 'submitted' : 'official');
      }
      // Every score went official on its own, citing the pilot's attempt.
      final repository = Repository(api.database);
      for (var n = 1; n <= 3; n++) {
        final slot = drawn.assignments.singleWhere(
          (a) => a['contest_participation_id'] == _participationId(n),
        );
        final placeholder = (await repository.scorePlaceholderRepository
            .findForAssignment(core.Id.parse(slot['id']! as String)))!;
        expect(placeholder.state, core.ScorePlaceholderState.official);
        final official = (await repository.officialScoreRepository
            .currentForPlaceholder(placeholder.id))!;
        expect(official.selectionOrigin, core.SelectionOrigin.automatic);
        expect(official.reason, core.automaticRoundCompleteReason);
        expect(official.components, {
          'time_flown': 540 - n * 10,
          'landing': 'points_50',
        });
        final attempt = (await repository.scoreAttemptRepository.findById(
          official.scoreAttemptId,
        ))!;
        expect(attempt.authority, core.Authority.participant);
      }
      // The standings count the accepted scores under the thermal version.
      final results = await api.expectOk(
        'POST',
        '/contests/$_contestId/results/recalculation',
      );
      final standings = (results['standings']! as List)
          .cast<Map<String, Object?>>();
      expect(standings, hasLength(3));
      for (final s in standings) {
        expect(s['calculation_version'], 'thermal-1');
      }
    },
  );

  test('the Manual policy leaves Thermal submissions waiting', () async {
    final drawn = await drawAndOpen(3, officialization: 'Manual');
    final access = await invitePilots(3);
    for (var n = 1; n <= 3; n++) {
      final submit = await selfSubmit(
        access.handler,
        access.tokens[n - 1],
        mutation: 'm-$n',
        matrixRevision: drawn.matrixRevision,
        components: {'time_flown': 540 - n * 10, 'landing': 'points_50'},
      );
      expect((submit['score']! as Map<String, Object?>)['state'], 'submitted');
    }
    final repository = Repository(api.database);
    for (var n = 1; n <= 3; n++) {
      final slot = drawn.assignments.singleWhere(
        (a) => a['contest_participation_id'] == _participationId(n),
      );
      final placeholder = (await repository.scorePlaceholderRepository
          .findForAssignment(core.Id.parse(slot['id']! as String)))!;
      expect(placeholder.state, core.ScorePlaceholderState.submitted);
      expect(
        await repository.officialScoreRepository.currentForPlaceholder(
          placeholder.id,
        ),
        isNull,
      );
    }
    // Running the evaluator finds nothing to accept.
    final run = await core.ScoresService(repository)
        .evaluateAutomaticOfficialization(core.Id.parse(_contestId));
    expect(run.promoted, isEmpty);
  });

  test('a publication carries the official Thermal scores, not the pilots\' '
      'submissions', () async {
    final drawn = await drawAndOpen(3);
    final access = await invitePilots(2);
    for (var n = 1; n <= 2; n++) {
      await selfSubmit(
        access.handler,
        access.tokens[n - 1],
        mutation: 'm-$n',
        matrixRevision: drawn.matrixRevision,
        components: {'time_flown': 540 - n * 10, 'landing': 'points_50'},
      );
    }
    // The director makes one submission official, correcting it; the other
    // stays a submission.
    final slot1 = drawn.assignments.singleWhere(
      (a) => a['contest_participation_id'] == _participationId(1),
    );
    await api.expectOk(
      'POST',
      '/contests/$_contestId/assignments/${slot1['id']}/scores',
      status: 201,
      body: {
        'client_mutation_id': 'director-1',
        'base_score_revision': 1,
        'components': {'time_flown': 510, 'landing': 'points_50'},
        'reason': 'Checked the logger',
      },
    );
    await api.expectOk('POST', '/contests/$_contestId/results/recalculation');
    final published = await api.expectOk(
      'POST',
      '/contests/$_contestId/publication',
      status: 201,
      body: {
        'client_mutation_id': 'publish-3',
        'source_contest_revision': (await api.expectOk(
          'GET',
          '/contests/$_contestId',
        ))['revision'],
      },
    );
    final byLink = await api.publicGet(
      '/publications/${published['publication_id']}',
    );
    expect(byLink.status, 200, reason: '${byLink.body}');
    final scores = (byLink.body['scores']! as List)
        .cast<Map<String, Object?>>();
    // Only the official score is published; the pilots' own attempts are
    // never in the projection.
    expect(scores, hasLength(1));
    expect(scores.single['raw_components'], {'time_flown': 510});
    expect(scores.single['landing_points'], 50);
  });

  group('director entry', () {
    late List<Map<String, Object?>> assignments;
    var mutation = 0;

    Future<Map<String, Object?>> slotOf(int pilot) async =>
        assignments.singleWhere(
          (a) => a['contest_participation_id'] == _participationId(pilot),
        );

    Future<SliceResponse> enter(
      int pilot,
      Map<String, Object?> components, {
      int base = 0,
      String? reason,
    }) async => api.send(
      'POST',
      '/contests/$_contestId/assignments/${(await slotOf(pilot))['id']}/scores',
      body: {
        'client_mutation_id': 'direct-${mutation++}',
        'base_score_revision': base,
        'components': components,
        'reason': ?reason,
      },
    );

    /// Enters a score that must be accepted.
    Future<void> enterOk(
      int pilot,
      Map<String, Object?> components, {
      int base = 0,
      String? reason,
    }) async {
      final response = await enter(
        pilot,
        components,
        base: base,
        reason: reason,
      );
      expect(response.status, 201, reason: '${response.body}');
    }

    Future<Map<String, Object?>> contestNow() =>
        api.expectOk('GET', '/contests/$_contestId');

    Future<List<Map<String, Object?>>> officialScores() async {
      final listed = await api.expectOk('GET', '/contests/$_contestId/scores');
      return (listed['scores']! as List)
          .cast<Map<String, Object?>>()
          .where((s) => s['official_score'] != null)
          .toList();
    }

    Future<Map<String, Map<String, Object?>>> standings() async {
      final results = await api.expectOk(
        'POST',
        '/contests/$_contestId/results/recalculation',
      );
      return {
        for (final s
            in (results['standings']! as List).cast<Map<String, Object?>>())
          s['contest_participation_id']! as String: s,
      };
    }

    setUp(() async {
      assignments = (await drawAndOpen(3)).assignments;
      mutation = 0;
    });

    test('the one-minute over-flight boundary: at, below and above', () async {
      // 660 s is exactly a minute past the 600 s target: scored, no flag.
      final at = await enter(1, {'time_flown': 660, 'landing': 'points_50'});
      expect(at.status, 201, reason: '${at.body}');
      final calculated = at.body['calculated']! as Map;
      expect(calculated['outcome'], 'Scored');
      // 600 points less twice the 60 s over (the loss is taken off the
      // 600 s that count), plus the landing.
      expect(calculated['flight_points'], 540);
      expect(calculated['raw_score'], 590);

      // Just below: 659 s scores, and may not carry the flag.
      expect(
        (await enter(2, {'time_flown': 659, 'landing': 'points_50'})).status,
        201,
      );
      final belowFlagged = await enter(3, {
        'time_flown': 659,
        'overflight_gt_one_min': true,
      });
      expect(belowFlagged.status, 400, reason: '${belowFlagged.body}');

      // Above: 661 s is refused without the flag and leaves nothing behind.
      expect(await officialScores(), hasLength(2));
      final above = await enter(3, {'time_flown': 661, 'landing': 'points_50'});
      expect(above.status, 400, reason: '${above.body}');
      expect(await officialScores(), hasLength(2));
      final placeholder = await Repository(api.database)
          .scorePlaceholderRepository
          .findForAssignment(core.Id.parse((await slotOf(3))['id']! as String));
      expect(placeholder!.state, isNot(core.ScorePlaceholderState.official));
      final attempts = await Repository(api.database).scoreAttemptRepository
          .listForPlaceholder(placeholder.id);
      expect(attempts, isEmpty);

      // With the flag it is the over-flight zero, landing ignored.
      final flagged = await enter(3, {
        'time_flown': 661,
        'landing': 'points_50',
        'overflight_gt_one_min': true,
      });
      expect(flagged.status, 201, reason: '${flagged.body}');
      final zero = flagged.body['calculated']! as Map;
      expect(zero['outcome'], 'Zero');
      expect(zero['zero_reasons'], ['overflight_gt_one_min']);
      expect(zero['landing_bonus'], 0);
      expect(zero['raw_score'], 0);
    });

    test(
      'out of bounds is a zero with its reason; both flags are refused',
      () async {
        final oob = await enter(1, {'out_of_bounds': true});
        expect(oob.status, 201, reason: '${oob.body}');
        final calculated = oob.body['calculated']! as Map;
        expect(calculated['outcome'], 'Zero');
        expect(calculated['zero_reasons'], ['out_of_bounds']);
        expect(calculated['raw_score'], 0);

        final both = await enter(2, {
          'out_of_bounds': true,
          'overflight_gt_one_min': true,
        });
        expect(both.status, 400, reason: '${both.body}');
        expect(await officialScores(), hasLength(1));
      },
    );

    test('the flight penalty is part of the round and the cumulative penalty '
        'comes off the total', () async {
      await enterOk(1, {
        'time_flown': 500,
        'landing': 'points_50',
        'flight_penalty': 100,
      });
      await enterOk(2, {
        'time_flown': 500,
        'landing': 'points_50',
        'cumulative_penalty': 30,
      });
      await enterOk(3, {'time_flown': 500, 'landing': 'points_50'});
      final byPilot = await standings();
      // Raw 450 against a group best of 550 normalizes to 818.
      final penalized = byPilot[_participationId(1)]!;
      expect(penalized['raw_total'], 818);
      expect(penalized['penalty_total'], 0);
      expect(penalized['overall_score'], 818);
      // The cumulative penalty leaves the round score and takes 30 off.
      final cumulative = byPilot[_participationId(2)]!;
      expect(cumulative['raw_total'], 1000);
      expect(cumulative['penalty_total'], 30);
      expect(cumulative['overall_score'], 970);
      expect(byPilot[_participationId(3)]!['overall_score'], 1000);
    });
    test('the landing is added before the group is normalized', () async {
      // Raw 320 against a group best of 640: normalized, 500 of 1000.
      await enterOk(1, {'time_flown': 300, 'landing': 'points_20'});
      await enterOk(2, {'time_flown': 540, 'landing': 'points_100'});
      await enterOk(3, {'time_flown': 600, 'landing': 'points_0'});
      final byPilot = await standings();
      expect(byPilot[_participationId(2)]!['place'], 1);
      expect(byPilot[_participationId(2)]!['overall_score'], 1000);
      expect(byPilot[_participationId(3)]!['overall_score'], 938);
      expect(byPilot[_participationId(1)]!['overall_score'], 500);
    });

    test(
      'a group of zeros scores zero for everyone, without a division',
      () async {
        await enterOk(1, {'out_of_bounds': true});
        await enterOk(2, {'overflight_gt_one_min': true});
        await enterOk(3, <String, Object?>{});
        final byPilot = await standings();
        expect(byPilot, hasLength(3));
        for (final standing in byPilot.values) {
          expect(standing['raw_total'], 0);
          expect(standing['overall_score'], 0);
          expect(standing['calculation_version'], 'thermal-1');
        }
      },
    );

    test(
      'a correction is the next revision, read back and recalculated',
      () async {
        await enterOk(1, {'time_flown': 400, 'landing': 'points_50'});
        await enterOk(2, {'time_flown': 500, 'landing': 'points_50'});
        await enterOk(3, {'time_flown': 450, 'landing': 'points_50'});
        var byPilot = await standings();
        expect(byPilot[_participationId(1)]!['place'], 3);

        // A correction without a reason and one on a stale revision are
        // refused and change nothing.
        final noReason = await enter(1, {
          'time_flown': 590,
          'landing': 'points_50',
        }, base: 1);
        expect(noReason.status, 400, reason: '${noReason.body}');
        final stale = await enter(
          1,
          {'time_flown': 590, 'landing': 'points_50'},
          base: 0,
          reason: 'Timer misread',
        );
        expect(stale.status, 409, reason: '${stale.body}');

        final corrected = await enter(
          1,
          {'time_flown': 590, 'landing': 'points_50'},
          base: 1,
          reason: 'Timer misread',
        );
        expect(corrected.status, 201, reason: '${corrected.body}');
        final official = corrected.body['official_score']! as Map;
        expect(official['score_revision'], 2);
        expect(official['reason'], 'Timer misread');
        expect((corrected.body['calculated']! as Map)['raw_score'], 640);

        final readBack = (await officialScores()).singleWhere(
          (s) =>
              (s['official_score']! as Map)['components'].toString() ==
              {'time_flown': 590, 'landing': 'points_50'}.toString(),
        );
        expect((readBack['official_score']! as Map)['score_revision'], 2);

        byPilot = await standings();
        expect(byPilot[_participationId(1)]!['place'], 1);
      },
    );

    test('results with a missing score read as preliminary until it is '
        'entered', () async {
      await enterOk(1, {'time_flown': 500, 'landing': 'points_50'});
      await enterOk(2, {'time_flown': 400, 'landing': 'points_50'});
      final first = await standings();
      expect(
        first.values.every((s) => s['is_preliminary'] == true),
        isTrue,
        reason: 'pilot 3 has not flown',
      );
      await enterOk(3, {'time_flown': 450, 'landing': 'points_50'});
      final done = await standings();
      expect(done.values.every((s) => s['is_preliminary'] == false), isTrue);
      final read = await api.expectOk('GET', '/contests/$_contestId/results');
      expect(read['stale'], isFalse);
      expect(read['preliminary'], isFalse);
      expect((await contestNow())['lifecycle_state'], 'Running');
    });
  });
}

import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import 'slice_client.dart';

const _contestId = '019c0000-0000-7000-8000-000000000040';
const _pilots = 6;

String _profileId(int n) => '019c0000-0000-7000-8000-0000000001${_pad(n)}';
String _participationId(int n) =>
    '019c0000-0000-7000-8000-0000000002${_pad(n)}';
String _pad(int n) => n.toString().padLeft(2, '0');

/// The ALES slice through the deployed server's handler:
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

  Future<void> createContest({
    String? officialization,
    Map<String, Object?> discipline = const {},
    Map<String, Object?> coreOptions = const {},
  }) async {
    await api.expectOk(
      'POST',
      '/contests',
      status: 201,
      body: {
        'id': _contestId,
        'name': 'ALES Open',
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
        'discipline_profile_id': core.SystemDisciplineProfiles.alesId.value,
        'config': {
          'core': <String, Object?>{
            ...coreOptions,
            'scores_become_official': ?officialization,
          },
          'discipline': discipline,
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

  Future<({List<Map<String, Object?>> assignments, int matrixRevision})>
  drawAndOpen(
    int pilots, {
    String? officialization,
    Map<String, Object?> discipline = const {},
    Map<String, Object?> coreOptions = const {},
  }) async {
    await createContest(
      officialization: officialization,
      discipline: discipline,
      coreOptions: coreOptions,
    );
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
    for (final s in standings) {
      expect(s['calculation_version'], 'ales-1');
    }
    // Longer flights place higher, pilot 1 (590 s) first.
    final byPlace = [...standings]
      ..sort((a, b) => (a['place']! as int).compareTo(b['place']! as int));
    expect(
      [for (final s in byPlace) s['contest_participation_id']],
      [for (var n = 1; n <= _pilots; n++) _participationId(n)],
    );

    final published = await api.expectOk(
      'POST',
      '/contests/$_contestId/publication',
      status: 201,
      body: {
        'client_mutation_id': 'publish-1',
        'source_contest_revision': contest['revision'],
      },
    );
    final byLink = await api.publicGet(
      '/publications/${published['publication_id']}',
    );
    expect(byLink.status, 200, reason: '${byLink.body}');
    final projection = byLink.body;
    expect(projection['discipline_type'], 'ALES');
    expect(projection['calculation_version'], 'ales-1');
    expect(projection['participants'], hasLength(_pilots));
    expect(projection['scores'], hasLength(2 * _pilots));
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
        'P${int.parse((s['contest_participation_id']! as String).substring(34))}':
            (s['place'], s['overall_score']),
    });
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
      // The 60 s over are charged twice: 660 - 120 = 540, plus the landing.
      expect(calculated['flight_points'], 540);
      expect(calculated['raw_score'], 590);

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

    test('motor restart and out of bounds are zeros with their reason; two '
        'zero statuses are refused', () async {
      final restart = await enter(1, {
        'time_flown': 400,
        'landing': 'points_50',
        'motor_restart': true,
      });
      expect(restart.status, 201, reason: '${restart.body}');
      final restarted = restart.body['calculated']! as Map;
      expect(restarted['outcome'], 'Zero');
      expect(restarted['zero_reasons'], ['motor_restart']);
      expect(restarted['landing_bonus'], 0);
      expect(restarted['raw_score'], 0);

      final oob = await enter(2, {'out_of_bounds': true});
      expect(oob.status, 201, reason: '${oob.body}');
      final out = oob.body['calculated']! as Map;
      expect(out['zero_reasons'], ['out_of_bounds']);
      expect(out['raw_score'], 0);

      final both = await enter(3, {
        'motor_restart': true,
        'out_of_bounds': true,
      });
      expect(both.status, 400, reason: '${both.body}');
      expect(await officialScores(), hasLength(2));
    });

    test(
      'a landing the table does not have is refused and stores nothing',
      () async {
        final bad = await enter(1, {'time_flown': 400, 'landing': 'points_7'});
        expect(bad.status, 400, reason: '${bad.body}');
        expect(await officialScores(), isEmpty);
        final placeholder = await Repository(api.database)
            .scorePlaceholderRepository
            .findForAssignment(
              core.Id.parse((await slotOf(1))['id']! as String),
            );
        expect(placeholder!.state, isNot(core.ScorePlaceholderState.official));
        final attempts = await Repository(api.database).scoreAttemptRepository
            .listForPlaceholder(placeholder.id);
        expect(attempts, isEmpty);
      },
    );

    test(
      'the default Time mode adds the landing after normalizing the time',
      () async {
        // Time scores 300, 540 and 600; the landing is not normalized.
        await enterOk(1, {'time_flown': 300, 'landing': 'points_20'});
        await enterOk(2, {'time_flown': 540, 'landing': 'points_50'});
        await enterOk(3, {'time_flown': 600, 'landing': 'points_0'});
        final byPilot = await standings();
        expect(byPilot[_participationId(3)]!['place'], 1);
        expect(byPilot[_participationId(3)]!['overall_score'], 1000);
        // 540 / 600 * 1000 = 900, plus 50.
        expect(byPilot[_participationId(2)]!['overall_score'], 950);
        // 300 / 600 * 1000 = 500, plus 20.
        expect(byPilot[_participationId(1)]!['overall_score'], 520);
        for (final s in byPilot.values) {
          expect(s['calculation_version'], 'ales-1');
        }
      },
    );

    test('the flight penalty comes off the time score and the cumulative '
        'penalty off the total', () async {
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
      // Time score 400 against a best of 500: 800, plus the landing.
      expect(byPilot[_participationId(1)]!['overall_score'], 850);
      final cumulative = byPilot[_participationId(2)]!;
      expect(cumulative['raw_total'], 1050);
      expect(cumulative['penalty_total'], 30);
      expect(cumulative['overall_score'], 1020);
      expect(byPilot[_participationId(3)]!['overall_score'], 1050);
    });

    test(
      'a group of zeros scores zero for everyone, without a division',
      () async {
        await enterOk(1, {'out_of_bounds': true});
        await enterOk(2, {'motor_restart': true});
        await enterOk(3, <String, Object?>{});
        final byPilot = await standings();
        expect(byPilot, hasLength(3));
        for (final standing in byPilot.values) {
          expect(standing['raw_total'], 0);
          expect(standing['overall_score'], 0);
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
      expect(first, hasLength(3));
      // Time scores 500 and 400 against a best of 500, plus the landing;
      // pilot 3 has not flown.
      expect(first[_participationId(1)]!['overall_score'], 1050);
      expect(first[_participationId(2)]!['overall_score'], 850);
      expect(first[_participationId(3)]!['overall_score'], 0);
      for (final s in first.values) {
        expect(s['is_preliminary'], isTrue, reason: 'pilot 3 has not flown');
      }
      final before = await api.expectOk('GET', '/contests/$_contestId/results');
      expect(before['stale'], isFalse);
      expect(before['preliminary'], isTrue);
      expect(before['standings'], hasLength(3));

      await enterOk(3, {'time_flown': 450, 'landing': 'points_50'});
      final done = await standings();
      expect(done, hasLength(3));
      expect(done[_participationId(3)]!['overall_score'], 950);
      for (final s in done.values) {
        expect(s['is_preliminary'], isFalse);
      }
      final read = await api.expectOk('GET', '/contests/$_contestId/results');
      expect(read['stale'], isFalse);
      expect(read['preliminary'], isFalse);
    });
  });

  group('configured options', () {
    test(
      'Normalized group mode puts the landing inside the normalization',
      () async {
        final drawn = await drawAndOpen(
          3,
          coreOptions: {'group_score_mode': 'Normalized'},
        );
        var n = 0;
        for (final (pilot, time, landing) in [
          (1, 300, 'points_20'),
          (2, 540, 'points_50'),
          (3, 600, 'points_0'),
        ]) {
          final slot = drawn.assignments.singleWhere(
            (a) => a['contest_participation_id'] == _participationId(pilot),
          );
          await api.expectOk(
            'POST',
            '/contests/$_contestId/assignments/${slot['id']}/scores',
            status: 201,
            body: {
              'client_mutation_id': 'norm-${n++}',
              'base_score_revision': 0,
              'components': {'time_flown': time, 'landing': landing},
            },
          );
        }
        final results = await api.expectOk(
          'POST',
          '/contests/$_contestId/results/recalculation',
        );
        final byPilot = {
          for (final s
              in (results['standings']! as List).cast<Map<String, Object?>>())
            s['contest_participation_id']! as String: s,
        };
        // Raw 320, 590, 600 over a best of 600 (the landing counts).
        expect(
          byPilot[_participationId(3)]!['overall_score'],
          closeTo(1000, 0.05),
        );
        expect(
          byPilot[_participationId(2)]!['overall_score'],
          closeTo(983.3, 0.05),
        );
        expect(
          byPilot[_participationId(1)]!['overall_score'],
          closeTo(533.3, 0.05),
        );
      },
    );

    test('a configured target time moves the one-minute boundary', () async {
      final drawn = await drawAndOpen(2, discipline: {'target_time': 480});
      Future<SliceResponse> enter(int pilot, Map<String, Object?> components) {
        final slot = drawn.assignments.singleWhere(
          (a) => a['contest_participation_id'] == _participationId(pilot),
        );
        return api.send(
          'POST',
          '/contests/$_contestId/assignments/${slot['id']}/scores',
          body: {
            'client_mutation_id': 'target-$pilot-${components.length}',
            'base_score_revision': 0,
            'components': components,
          },
        );
      }

      // 540 s is exactly a minute past a 480 s target; 541 s is not.
      final at = await enter(1, {'time_flown': 540, 'landing': 'points_10'});
      expect(at.status, 201, reason: '${at.body}');
      expect((at.body['calculated']! as Map)['flight_points'], 420);
      final above = await enter(2, {'time_flown': 541});
      expect(above.status, 400, reason: '${above.body}');
    });
  });
}

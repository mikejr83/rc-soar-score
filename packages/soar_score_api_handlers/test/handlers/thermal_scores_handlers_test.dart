import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

import 'handler_test_support.dart';
import 'matrix_test_support.dart';

final _owner = Id.parse('019c0000-0000-7000-8000-000000000001');
const _contestId = matrixTestContestId;

/// Creates, configures and draws a Thermal Duration contest with the
/// official defaults: a 600 s target, Normalized group scoring, whole
/// points, no fractional seconds.
Future<void> drawnThermalContest(HandlerHarness api) async {
  await api.send(
    'POST',
    '/contests',
    body: {
      'id': _contestId,
      'name': 'Thermal Open',
      'start_date_time': '2026-10-17T14:00:00.000Z',
      'end_date_time': '2026-10-18T22:00:00.000Z',
      'timezone': 'America/Denver',
    },
  );
  final configured = await api.send(
    'POST',
    '/contests/$_contestId/configuration',
    body: {
      'base_revision_number': 0,
      'discipline_profile_id': SystemDisciplineProfiles.thermalId.value,
      'config': {
        'core': <String, Object?>{},
        'discipline': <String, Object?>{},
      },
    },
  );
  expect(configured.statusCode, 201, reason: '${await api.json(configured)}');
  for (var n = 1; n <= 6; n++) {
    await api.send(
      'POST',
      '/participants',
      body: {
        'id':
            '019c0000-0000-7000-8000-0000000001${n.toString().padLeft(2, '0')}',
        'first_name': 'P$n',
        'last_name': 'X',
      },
    );
    await api.send(
      'POST',
      '/contests/$_contestId/participations',
      body: {
        'id':
            '019c0000-0000-7000-8000-0000000002${n.toString().padLeft(2, '0')}',
        'participant_profile_id':
            '019c0000-0000-7000-8000-0000000001${n.toString().padLeft(2, '0')}',
        'role_id': SystemRoles.pilotId.value,
      },
    );
  }
  final response = await api.send(
    'POST',
    '/contests/$_contestId/matrix/draws',
    body: {
      'id': '019c0000-0000-7000-8000-000000000501',
      'rounds': 3,
      'groups_per_round': 2,
      'random_seed': 7,
    },
  );
  expect(response.statusCode, 201, reason: '${await api.json(response)}');
}

void main() {
  late HandlerHarness api;

  setUp(() {
    api = HandlerHarness(_owner);
  });

  var mutations = 0;
  Future<dynamic> enter(
    Map<String, Object?> assignment, {
    Map<String, Object?>? components,
    int base = 0,
    String? mutation,
    String? reason,
  }) => api.send(
    'POST',
    '/contests/$_contestId/assignments/${assignment['id']}/scores',
    body: {
      'client_mutation_id': mutation ?? 'entry-${mutations++}',
      'base_score_revision': base,
      'components': components ?? {'time_flown': 540, 'landing': 'points_50'},
      'reason': ?reason,
    },
  );

  Future<Map<String, Object?>> assignmentOf(int n, {int ordinal = 1}) =>
      assignmentOfPilot(api, n, ordinal: ordinal);

  Future<Map<String, Object?>> contest() async =>
      api.json(await api.send('GET', '/contests/$_contestId'));

  group('entering a thermal score', () {
    test('stores it, calculates the flight and starts the contest', () async {
      await drawnThermalContest(api);
      expect((await contest())['lifecycle_state'], 'Ready');

      final response = await enter(await assignmentOf(1));
      final body = await api.json(response);

      expect(response.statusCode, 201, reason: '$body');
      final official = body['official_score']! as Map;
      expect(official['score_revision'], 1);
      expect((official['components'] as Map)['time_flown'], 540);
      final placeholder = body['placeholder']! as Map;
      expect(placeholder['state'], 'Official');
      // Thermal has no height penalty: the raw score is the time plus the
      // landing.
      final calculated = body['calculated']! as Map;
      expect(calculated['outcome'], 'Scored');
      expect(calculated['flight_points'], 540);
      expect(calculated['landing_bonus'], 50);
      expect(calculated['height_penalty'], 0);
      expect(calculated['raw_score'], 590);
      expect((body['contest']! as Map)['lifecycle_state'], 'Running');
      expect((await contest())['lifecycle_state'], 'Running');
    });

    test('a cumulative penalty is accepted and stored', () async {
      await drawnThermalContest(api);

      final response = await enter(
        await assignmentOf(1),
        components: {'time_flown': 540, 'cumulative_penalty': 25},
      );
      final body = await api.json(response);

      expect(response.statusCode, 201, reason: '$body');
      expect((body['official_score']! as Map)['components'], {
        'time_flown': 540,
        'cumulative_penalty': 25,
      });
    });

    test(
      'a flight penalty larger than the score floors the raw at zero',
      () async {
        await drawnThermalContest(api);

        final body = await api.json(
          await enter(
            await assignmentOf(1),
            components: {
              'time_flown': 100,
              'flight_penalty': 150,
              'landing': 'points_50',
            },
          ),
        );

        final calculated = body['calculated']! as Map;
        expect(calculated['outcome'], 'Scored');
        expect(calculated['flight_points'], 100);
        expect(calculated['landing_bonus'], 50);
        expect(calculated['raw_score'], 0);
      },
    );

    test('out of bounds zeroes the flight with its reason', () async {
      await drawnThermalContest(api);

      final body = await api.json(
        await enter(await assignmentOf(1), components: {'out_of_bounds': true}),
      );

      final calculated = body['calculated']! as Map;
      expect(calculated['outcome'], 'Zero');
      expect(calculated['raw_score'], 0);
      expect(calculated['zero_reasons'], ['out_of_bounds']);
    });

    test('an over-flight past the limit needs the flag', () async {
      await drawnThermalContest(api);
      final slot = await assignmentOf(1);

      // 665 s is more than a minute past the 600 s target.
      final refused = await enter(slot, components: {'time_flown': 665});
      expect(refused.statusCode, 400);
      expect(api.repository.officialScores.stored, isEmpty);

      final accepted = await api.json(
        await enter(
          slot,
          mutation: 'entry-665',
          components: {'time_flown': 665, 'overflight_gt_one_min': true},
        ),
      );
      final calculated = accepted['calculated']! as Map;
      expect(calculated['outcome'], 'Zero');
      expect(calculated['zero_reasons'], ['overflight_gt_one_min']);
    });

    test('the flag is refused at and under the limit', () async {
      await drawnThermalContest(api);

      for (final time in const [600, 659, 660]) {
        final response = await enter(
          await assignmentOf(1),
          components: {'time_flown': time, 'overflight_gt_one_min': true},
        );
        expect(response.statusCode, 400);
      }
      expect(api.repository.officialScores.stored, isEmpty);
    });

    test('an over-flight with an omitted time is accepted', () async {
      await drawnThermalContest(api);
      final slot = await assignmentOf(1);

      final response = await enter(
        slot,
        components: {'overflight_gt_one_min': true},
      );
      final body = await api.json(response);

      expect(response.statusCode, 201, reason: '$body');
      final calculated = body['calculated']! as Map;
      expect(calculated['outcome'], 'Zero');
      expect(calculated['zero_reasons'], ['overflight_gt_one_min']);
      expect(calculated['raw_score'], 0);
      expect((body['official_score']! as Map)['components'], {
        'overflight_gt_one_min': true,
      });
    });

    test('an over-flight with a zero time is accepted', () async {
      await drawnThermalContest(api);
      final slot = await assignmentOf(1);

      final response = await enter(
        slot,
        components: {'time_flown': 0, 'overflight_gt_one_min': true},
      );
      final body = await api.json(response);

      expect(response.statusCode, 201, reason: '$body');
      final calculated = body['calculated']! as Map;
      expect(calculated['outcome'], 'Zero');
      expect(calculated['zero_reasons'], ['overflight_gt_one_min']);
      expect(calculated['raw_score'], 0);
    });

    test('a motor restart is a component the discipline refuses', () async {
      await drawnThermalContest(api);

      final response = await enter(
        await assignmentOf(1),
        components: {'motor_restart': true},
      );

      expect(response.statusCode, 400);
      expect((await api.errorOf(response))['code'], 'invalid_request');
      expect(api.repository.officialScores.stored, isEmpty);
    });

    test('a fractional second is rejected at the default precision', () async {
      await drawnThermalContest(api);

      final response = await enter(
        await assignmentOf(1),
        components: {'time_flown': 500.5},
      );

      expect(response.statusCode, 400);
      expect((await api.errorOf(response))['code'], 'invalid_request');
      expect(api.repository.officialScores.stored, isEmpty);
    });

    test('a correction adds the next revision and keeps the first', () async {
      await drawnThermalContest(api);
      final slot = await assignmentOf(1);
      await enter(slot);

      final response = await enter(
        slot,
        base: 1,
        components: {'time_flown': 500},
        reason: 'Timer misread',
      );
      final body = await api.json(response);

      expect(response.statusCode, 201, reason: '$body');
      expect((body['official_score']! as Map)['score_revision'], 2);
      expect((body['official_score']! as Map)['reason'], 'Timer misread');
      expect((body['calculated']! as Map)['landing_bonus'], 0);
      expect(api.repository.officialScores.stored, hasLength(2));
    });

    test('a stale score revision is 409 and stores nothing', () async {
      await drawnThermalContest(api);
      final slot = await assignmentOf(1);
      await enter(slot);

      final response = await enter(slot, base: 0);

      expect(response.statusCode, 409);
      expect((await api.errorOf(response))['code'], 'stale_revision');
      expect(api.repository.officialScores.stored, hasLength(1));
    });

    test('a landing the table does not have is 400', () async {
      // The default table is 0..100 points, one per inch.
      await drawnThermalContest(api);

      final response = await enter(
        await assignmentOf(1),
        components: {'time_flown': 540, 'landing': 'points_101'},
      );

      expect(response.statusCode, 400);
      expect(api.repository.officialScores.stored, isEmpty);
    });

    test('a locked contest is 409', () async {
      await drawnThermalContest(api);
      final locked = await api.send(
        'POST',
        '/contests/$_contestId/actions',
        body: {
          'action': 'lock',
          'base_revision': (await contest())['revision'],
        },
      );
      expect(locked.statusCode, 200);

      final response = await enter(await assignmentOf(1));

      expect(response.statusCode, 409);
      expect((await api.errorOf(response))['code'], 'contest_locked');
    });

    test('an unknown slot is 404', () async {
      await drawnThermalContest(api);

      final response = await enter({'id': Id.create().value});

      expect(response.statusCode, 404);
    });
  });
}

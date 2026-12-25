import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

import 'handler_test_support.dart';
import 'matrix_test_support.dart';

final _owner = Id.parse('019c0000-0000-7000-8000-000000000001');
const _contestId = matrixTestContestId;

/// F3L and F5L through the real save, score entry and results paths: a
/// configuration the save accepts must also be one that scores.
void main() {
  late HandlerHarness api;

  setUp(() => api = HandlerHarness(_owner));

  /// Sends a request that must succeed and returns its body.
  Future<Map<String, Object?>> ok(
    String method,
    String path, {
    Map<String, Object?>? body,
  }) async {
    final response = await api.send(method, path, body: body);
    final json = await api.json(response);
    expect(response.statusCode, inInclusiveRange(200, 299), reason: '$json');
    return json;
  }

  /// Creates a contest with [discipline] as its settings and draws one round
  /// with one group of two pilots.
  Future<void> drawnContest(
    Id profileId,
    Map<String, Object?> discipline,
  ) async {
    await ok(
      'POST',
      '/contests',
      body: {
        'id': _contestId,
        'name': 'RES Open',
        'start_date_time': '2026-10-17T14:00:00.000Z',
        'end_date_time': '2026-10-18T22:00:00.000Z',
        'timezone': 'America/Denver',
      },
    );
    await ok(
      'POST',
      '/contests/$_contestId/configuration',
      body: {
        'base_revision_number': 0,
        'discipline_profile_id': profileId.value,
        'config': {'core': <String, Object?>{}, 'discipline': discipline},
      },
    );
    for (var n = 1; n <= 2; n++) {
      final participant = '019c0000-0000-7000-8000-00000000010$n';
      await ok(
        'POST',
        '/participants',
        body: {'id': participant, 'first_name': 'P$n', 'last_name': 'X'},
      );
      await ok(
        'POST',
        '/contests/$_contestId/participations',
        body: {
          'id': '019c0000-0000-7000-8000-00000000020$n',
          'participant_profile_id': participant,
          'role_id': SystemRoles.pilotId.value,
        },
      );
    }
    await ok(
      'POST',
      '/contests/$_contestId/matrix/draws',
      body: {
        'id': '019c0000-0000-7000-8000-000000000501',
        'rounds': 1,
        'groups_per_round': 1,
        'random_seed': 7,
      },
    );
  }

  for (final (name, profileId, target) in [
    ('F3L', SystemDisciplineProfiles.f3lId, 360),
    ('F5L', SystemDisciplineProfiles.f5lId, 390),
  ]) {
    test('$name: a setting saved as null scores as its default', () async {
      await drawnContest(profileId, {'target_time': null, 'working_time': 540});

      // Ten seconds over the default target: the excess is deducted.
      for (final (n, time) in [(1, target), (2, target + 10)]) {
        final slot = await assignmentOfPilot(api, n);
        final entered = await ok(
          'POST',
          '/contests/$_contestId/assignments/${slot['id']}/scores',
          body: {
            'client_mutation_id': 'entry-$n',
            'base_score_revision': 0,
            'components': {'time_flown': time},
          },
        );
        expect(
          (entered['calculated']! as Map)['flight_points'],
          (n == 1 ? target : target - 10) * 2,
        );
      }

      // Recalculating the contest reads the same stored settings.
      final results = await ok('GET', '/contests/$_contestId/results/rounds/1');
      final flights = results['flights']! as List;
      expect(flights, hasLength(2));
      expect(
        {for (final f in flights) ((f as Map)['result']! as Map)['raw_points']},
        {target * 2, (target - 10) * 2},
      );
    });
  }
}

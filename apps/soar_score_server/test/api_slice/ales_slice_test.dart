import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import 'slice_client.dart';

const _contestId = '019c0000-0000-7000-8000-000000000060';
const _pilots = 6;

String _profileId(int n) => '019c0000-0000-7000-8000-0000000001${_pad(n)}';
String _participationId(int n) =>
    '019c0000-0000-7000-8000-0000000002${_pad(n)}';
int _participationNumber(String id) => int.parse(id.substring(id.length - 2));
String _pad(int n) => n.toString().padLeft(2, '0');

/// The ALES slice through the deployed server's handler: create a contest,
/// add pilots, draw the matrix, enter scores (one pilot over-flies by more
/// than a minute), read the results, publish and read the publication from
/// the public endpoint. The pilots' own self-scoring routes for ALES are in
/// `participant_disciplines_slice_test.dart`. One real database per test; no
/// socket and no mocks.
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

  test('create, draw, score, publish and read it publicly', () async {
    await createContest();
    await addPilots();
    final matrix = await api.expectOk(
      'POST',
      '/contests/$_contestId/matrix/draws',
      status: 201,
      body: {
        'id': '019c0000-0000-7000-8000-000000000563',
        'rounds': 2,
        'groups_per_round': 1,
        'random_seed': 7,
      },
    );
    final rounds = (matrix['rounds']! as List).cast<Map<String, Object?>>();
    final assignments = (matrix['assignments']! as List)
        .cast<Map<String, Object?>>();
    expect(assignments, hasLength(2 * _pilots));

    // Pilot 1 over-flies by more than a minute in round 1: a zero with no
    // time or landing. Everyone else flies under the 10:00 target.
    var mutations = 0;
    for (final round in rounds) {
      for (var n = 1; n <= _pilots; n++) {
        final slot = assignments.singleWhere(
          (a) =>
              a['scheduled_round_id'] == round['id'] &&
              a['contest_participation_id'] == _participationId(n),
        );
        final overflight = n == 1 && round == rounds.first;
        await api.expectOk(
          'POST',
          '/contests/$_contestId/assignments/${slot['id']}/scores',
          status: 201,
          body: {
            'client_mutation_id': 'entry-${mutations++}',
            'base_score_revision': 0,
            'components': overflight
                ? {'overflight_gt_one_min': true}
                : {'time_flown': 600 - n * 10, 'landing': 'points_50'},
          },
        );
      }
    }
    final contest = await api.expectOk('GET', '/contests/$_contestId');
    final results = await api.expectOk(
      'POST',
      '/contests/$_contestId/results/recalculation',
    );
    final standings = (results['standings']! as List)
        .cast<Map<String, Object?>>();
    expect(results['as_of_round'], 2);
    expect(standings, hasLength(_pilots));
    final places = [for (final s in standings) s['place']! as int];
    expect(places.first, 1);
    expect(places, orderedEquals([...places]..sort()));
    for (final s in standings) {
      expect(s['calculation_version'], 'ales-1');
    }
    // The over-flight zeroed one round, so that pilot cannot win.
    expect(
      standings.first['contest_participation_id'],
      isNot(_participationId(1)),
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
    final publicationId = published['publication_id']! as String;
    final byLink = await api.publicGet('/publications/$publicationId');
    expect(byLink.status, 200, reason: '${byLink.body}');
    final projection = byLink.body;
    expect((projection['contest']! as Map)['name'], 'ALES Open');
    expect(projection['discipline_type'], 'ALES');
    expect(projection['calculation_version'], 'ales-1');
    expect(projection['participants'], hasLength(_pilots));
    expect(projection['scores'], hasLength(2 * _pilots));

    // The public standings are the director's, pilot for pilot.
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
  });
}

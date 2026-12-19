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
const _pilots = 3;

String _profileId(int n) => '019c0000-0000-7000-8000-0000000003${_pad(n)}';
String _participationId(int n) =>
    '019c0000-0000-7000-8000-0000000004${_pad(n)}';
String _pad(int n) => n.toString().padLeft(2, '0');

/// One duration discipline under test: its stored profile, the rules
/// version the entry context reports and the components that score.
class _Discipline {
  const _Discipline(this.name, this.profileId, this.rulesVersion, this.config);

  final String name;
  final core.Id profileId;
  final String rulesVersion;
  final Map<String, Object?> config;

  /// A valid submission for pilot [n]; the times differ so the group has a
  /// strict order.
  Map<String, Object?> components(int n) => {
    'time_flown': 400 + n * 40,
    'landing': 'points_50',
  };
}

final _disciplines = [
  _Discipline('F3J', core.SystemDisciplineProfiles.f3jId, 'f3j-1', {
    'working_time': 600,
  }),
  _Discipline(
    'Thermal Duration',
    core.SystemDisciplineProfiles.thermalId,
    'thermalDuration-1',
    const {},
  ),
  _Discipline('ALES', core.SystemDisciplineProfiles.alesId, 'ales-1', const {}),
];

/// The participant routes for every duration discipline through the deployed
/// handler: the entry context from the stored profile, a submission read back
/// as preliminary, and the group and overall results sharing the director's
/// calculator. One real database per test; no socket and no mocks.
void main() {
  final postgresMissing = PostgresConfig.fromEnvironment() == null;
  for (final backend in SliceBackend.values) {
    for (final discipline in _disciplines) {
      group(
        '${backend.name} ${discipline.name}',
        () => _tests(backend, discipline),
        skip: backend == SliceBackend.postgres && postgresMissing
            ? 'no PostgreSQL instance configured (set DATABASE_URL or POSTGRES_PASSWORD)'
            : false,
      );
    }
  }
}

void _tests(SliceBackend backend, _Discipline discipline) {
  late SliceClient api;
  late core.Repository repository;
  late core.InvitationService service;
  late Handler handler;
  late List<Map<String, Object?>> rounds;
  late List<Map<String, Object?>> assignments;
  late int matrixRevision;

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
        'name': '${discipline.name} Open',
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
        'discipline_profile_id': discipline.profileId.value,
        'config': {
          'core': <String, Object?>{},
          'discipline': discipline.config,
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
          'role_id': core.SystemRoles.pilotId.value,
        },
      );
    }
    final matrix = await api.expectOk(
      'POST',
      '/contests/$_contestId/matrix/draws',
      status: 201,
      body: {
        'id': '019c0000-0000-7000-8000-000000000601',
        'rounds': 1,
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

  Future<(int, Map<String, Object?>)> call(
    String path, {
    required String token,
    Object? body,
  }) async {
    final response = await handler(
      Request(
        body == null ? 'GET' : 'POST',
        Uri.parse('http://localhost/api/v1/self-scoring$path'),
        body: body == null ? null : jsonEncode(body),
        headers: {'authorization': 'Bearer $token'},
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

  Future<String> sessionFor(int n) async {
    final issued = await service.issue(
      contestId: core.Id.parse(_contestId),
      participationId: core.Id.parse(_participationId(n)),
      issuedBy: api.director,
      clientMutationId: 'issue-$n',
    );
    return (await service.resolve(issued.credential)).sessionToken;
  }

  Future<(int, Map<String, Object?>)> submit(
    int n, {
    required String mutation,
    required Map<String, Object?> components,
    int? revision,
  }) async => call(
    '/rounds/1/scores',
    token: await sessionFor(n),
    body: {
      'client_mutation_id': mutation,
      'matrix_revision': revision ?? matrixRevision,
      'components': components,
    },
  );

  Future<void> directorScores(int n, {int baseRevision = 0}) async {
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
        'base_score_revision': baseRevision,
        'components': discipline.components(n),
        if (baseRevision > 0) 'reason': 'Checked the logger',
      },
    );
  }

  test('the entry context follows the stored profile', () async {
    final (status, context) = await call(
      '/rounds/1/entry',
      token: await sessionFor(1),
    );
    expect(status, 200, reason: '$context');
    expect(context['rules_version'], discipline.rulesVersion);
    expect(context['state'], 'not_entered');
    final keys = {
      for (final f in (context['fields']! as List).cast<Map>()) f['key'],
    };
    expect(keys, containsAll(['time_flown', 'landing']));
    // The derived raw score and the director's cumulative penalty never
    // reach the pilot's form.
    expect(keys, isNot(contains('raw_score')));
    expect(keys, isNot(contains('cumulative_penalty')));
    expect(context['landing_table'], isNotEmpty);
  });

  test('a submission reads back as preliminary in both results', () async {
    // Pilots 1 and 2 are official; pilot 3 only submits.
    await directorScores(1);
    await directorScores(2);
    final (submitted, body) = await submit(
      3,
      mutation: 'm-3',
      components: discipline.components(3),
    );
    expect(submitted, 201, reason: '$body');
    expect((body['score']! as Map)['state'], 'submitted');

    final token = await sessionFor(3);
    final (groupStatus, group) = await call(
      '/rounds/1/group-results',
      token: token,
    );
    expect(groupStatus, 200, reason: '$group');
    expect(group['preliminary'], isTrue);
    final rows = (group['rows']! as List).cast<Map<String, Object?>>();
    expect(rows, hasLength(_pilots));
    expect(
      {for (final r in rows) r['is_you'] == true: r['state']},
      {true: 'submitted', false: 'official'},
    );
    // Every row carries a calculated raw score, the submitted one included.
    expect(rows.every((r) => r['raw_score'] != null), isTrue);

    final (overallStatus, overall) = await call('/results', token: token);
    expect(overallStatus, 200, reason: '$overall');
    expect(overall['preliminary'], isTrue);
    expect((overall['standings']! as List), hasLength(_pilots));
    expect(overall['your_place'], isNotNull);
  });

  test('official results match the director calculation', () async {
    for (var n = 1; n <= _pilots; n++) {
      await directorScores(n);
    }
    final director = await api.expectOk(
      'POST',
      '/contests/$_contestId/results/recalculation',
    );
    final standings = (director['standings']! as List)
        .cast<Map<String, Object?>>();
    expect(standings, hasLength(_pilots));

    final token = await sessionFor(1);
    final (status, overall) = await call('/results', token: token);
    expect(status, 200, reason: '$overall');
    expect(overall['preliminary'], isFalse);
    final mine = (overall['standings']! as List).cast<Map<String, Object?>>();
    // The same calculator ranks the same pilots in the same order with the
    // same scores.
    expect(
      [for (final s in mine) s['place']],
      [for (final s in standings) s['place']],
    );
    expect(
      [for (final s in mine) s['score']],
      [for (final s in standings) s['overall_score']],
    );

    final (groupStatus, group) = await call(
      '/rounds/1/group-results',
      token: token,
    );
    expect(groupStatus, 200, reason: '$group');
    expect(group['preliminary'], isFalse);
  });

  test('invalid and stale submissions change nothing', () async {
    final token = await sessionFor(1);
    final (invalid, invalidBody) = await submit(
      1,
      mutation: 'bad',
      components: {'time_flown': -5, 'landing': 'points_50'},
    );
    expect(invalid, 400, reason: '$invalidBody');
    expect(invalidBody['code'], 'validation_failed');
    expect(invalidBody['field_errors'], isNotEmpty);

    final (unknown, unknownBody) = await submit(
      1,
      mutation: 'unknown',
      components: {'time_flown': 500, 'landing': 'no_such_entry'},
    );
    expect(unknown, 400, reason: '$unknownBody');
    expect(unknownBody['code'], 'validation_failed');

    final (stale, staleBody) = await submit(
      1,
      mutation: 'stale',
      components: discipline.components(1),
      revision: matrixRevision + 1,
    );
    expect(stale, 409, reason: '$staleBody');
    expect(staleBody['code'], 'stale_matrix');

    // Nothing was stored: the pilot still has nothing entered and the
    // director's results hold no score.
    final (_, context) = await call('/rounds/1/entry', token: token);
    expect(context['state'], 'not_entered');
    expect(context['submitted_score'], isNull);
    final results = await api.expectOk(
      'POST',
      '/contests/$_contestId/results/recalculation',
    );
    expect(results['standings'] as List? ?? const [], isEmpty);
  });
}

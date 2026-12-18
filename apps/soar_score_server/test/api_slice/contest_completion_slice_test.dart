import 'package:soar_score_api_handlers/soar_score_api_handlers.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:soar_score_server/handler.dart';
import 'package:test/test.dart';

import 'gated_repository.dart';
import 'slice_client.dart';

const _contestId = '019c0000-0000-7000-8000-000000000061';
const _secret = 'a-test-secret-that-is-at-least-32-bytes-long';

String _two(int n) => n.toString().padLeft(2, '0');
String _profileId(int n) => '019c0000-0000-7000-8000-00000000a6${_two(n)}';
String _participationId(int n) =>
    '019c0000-0000-7000-8000-00000000b6${_two(n)}';

/// Completing a published contest publishes the Completed status; a publish
/// that fails leaves the contest completed, warns, and is recovered (#1187).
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
  late GatedRepository repository;
  late core.Id publication;

  Future<SliceResponse> action(String name) async {
    final contest = await api.expectOk('GET', '/contests/$_contestId');
    return api.send(
      'POST',
      '/contests/$_contestId/actions',
      body: {'action': name, 'base_revision': contest['revision']},
    );
  }

  Future<int> projections() async =>
      (await repository.publicationProjectionRepository.listForPublication(
        publication,
      )).length;

  Future<int> contestMarkers() async =>
      (await repository.publicationPendingRepository.listForContest(
        core.Id.parse(_contestId),
      )).where((e) => e.roundId.value == _contestId).length;

  setUp(() async {
    api = await SliceClient.open(backend);
    repository = GatedRepository(api.database);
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
    for (var n = 1; n <= 2; n++) {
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
        'id': '019c0000-0000-7000-8000-000000000562',
        'rounds': 1,
        'groups_per_round': 1,
        'random_seed': 7,
      },
    );
    api.useHandler(
      createServerHandler(
        api.database,
        authMiddleware: fixedPrincipal(Principal(accountId: api.director)),
        invitationSecret: _secret,
        repository: repository,
      ),
    );
    expect((await action('openScoring')).status, 200);
    // The first score moves the contest to Running, which can be completed.
    final first = (matrix['assignments']! as List).first as Map;
    await api.expectOk(
      'POST',
      '/contests/$_contestId/assignments/${first['id']}/scores',
      status: 201,
      body: {
        'client_mutation_id': 'first-score',
        'base_score_revision': 0,
        'components': {
          'time_flown': 540,
          'launch_height': 45,
          'landing': 'points_50',
        },
      },
    );
    final contest = await api.expectOk('GET', '/contests/$_contestId');
    final published = await api.expectOk(
      'POST',
      '/contests/$_contestId/publication',
      status: 201,
      body: {
        'client_mutation_id': 'publish-1',
        'source_contest_revision': contest['revision'],
      },
    );
    publication = core.Id.parse(published['publication_id']! as String);
  });

  tearDown(() => api.close());

  test('completing publishes the Completed status, with no warning', () async {
    final before = await projections();

    final done = await action('complete');

    expect(done.status, 200, reason: '${done.body}');
    expect(done.body.containsKey('public_update_warning'), isFalse);
    expect(await projections(), before + 1);
    expect(await contestMarkers(), 0);
  });

  test('a failed publish keeps the contest completed, warns, and the repeat '
      'publishes once', () async {
    final before = await projections();

    repository.failOnce(GatedOperation.publish);
    final done = await action('complete');

    expect(done.status, 200, reason: '${done.body}');
    expect(done.body['lifecycle_state'], 'Completed');
    expect(done.body['public_update_warning'], isNotNull);
    expect(await projections(), before);
    expect(await contestMarkers(), 1, reason: 'the marker was kept');

    // Any later write or the startup pass recovers it; the repeat of the action is
    // refused (already completed), so recover as the server start does.
    final recovered = await core.PublicUpdateService(repository).recoverAll();
    expect(recovered, 1);
    expect(await projections(), before + 1);
    expect(await contestMarkers(), 0);
    expect(await core.PublicUpdateService(repository).recoverAll(), 0);
  });
}

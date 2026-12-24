@Timeout(Duration(minutes: 5))
library;

import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:soar_score_api_handlers/soar_score_api_handlers.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:soar_score_server/handler.dart';
import 'package:test/test.dart';

import 'slice_client.dart';

const _secret = 'a-test-secret-that-is-at-least-32-bytes-long';

/// The F3L and F5L demo contests through the three APIs the apps read: the
/// director's (contest app), the public one (public site) and the pilot's
/// (self-scoring app).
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
  late List<Map<String, Object?>> contests;

  // Seeding every demo contest takes most of a minute on PostgreSQL, so the
  // tests share one database. None of them depends on what another stores.
  setUpAll(() async {
    api = await SliceClient.open(backend);
    repository = Repository(api.database);
    await DemoDataSeeder(repository, localAccountId: api.director).seed();
    contests = ((await api.expectOk('GET', '/contests'))['contests']! as List)
        .cast<Map<String, Object?>>();
  });
  tearDownAll(() => api.close());

  for (final (discipline, name, zeros, pilots) in [
    (
      'F3L',
      'Rocky Mountain F3L Classic',
      {'out_of_bounds', 'overflight_gt_30s'},
      8,
    ),
    (
      'F5L',
      'High Plains F5L Sprint',
      {'out_of_bounds', 'overflight_gt_30s', 'limiter_invalid'},
      10,
    ),
  ]) {
    test('$name shows in the contest app and, published, in public', () async {
      final contest = contests.singleWhere((c) => c['name'] == name);
      final published = await api.expectOk(
        'POST',
        '/contests/${contest['id']}/publication',
        status: 201,
        body: {
          'client_mutation_id': 'publish-$discipline',
          'source_contest_revision': contest['revision'],
        },
      );
      final answer = await api.publicGet(
        '/publications/${published['publication_id']}',
      );
      expect(answer.status, 200);
      expect(answer.body['discipline_type'], discipline);
      final scores = (answer.body['scores']! as List)
          .cast<Map<String, Object?>>();
      final shown = {
        for (final score in scores)
          for (final MapEntry(:key, :value)
              in (score['raw_components']! as Map<String, Object?>).entries)
            if (value == true) key,
      };
      expect(shown, {...zeros, 'late_landing', 'no_landing_bonus'});
      final standings =
          (((answer.body['standings']! as Map)['rounds']! as List).first
                  as Map)['pilots']!
              as List;
      expect(standings, hasLength(pilots));
    });
  }

  test(
    'a pilot of the running F5L contest sees the form and results',
    () async {
      final contest = contests.singleWhere(
        (c) => c['name'] == 'High Plains F5L Sprint',
      );
      final contestId = core.Id.parse(contest['id']! as String);
      final service = core.InvitationService(
        repository,
        core.InvitationCodec.fromText(_secret),
      );
      final pilot =
          (await repository.contestParticipationRepository.listForContest(
            contestId,
          )).first;
      final issued = await service.issue(
        contestId: contestId,
        participationId: pilot.id,
        issuedBy: api.director,
        clientMutationId: 'issue-1',
      );
      final token = (await service.resolve(issued.credential)).sessionToken;
      final handler = createServerHandler(
        api.database,
        authMiddleware: fixedPrincipal(Principal(accountId: api.director)),
        invitationSecret: _secret,
      );
      Future<Map<String, Object?>> read(String path) async {
        final response = await handler(
          Request(
            'GET',
            Uri.parse('http://localhost/api/v1/self-scoring$path'),
            headers: {'authorization': 'Bearer $token'},
          ),
        );
        final text = await response.readAsString();
        expect(response.statusCode, 200, reason: text);
        return jsonDecode(text) as Map<String, Object?>;
      }

      final entry = await read('/rounds/6/entry');
      expect(entry['target_time'], 390);
      expect(entry['working_time'], 540);
      final results = await read('/rounds/1/group-results');
      expect(results['rows'], isNotEmpty);
    },
  );
}

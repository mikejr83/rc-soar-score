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

String _profileId(int n) => '019c0000-0000-7000-8000-00000000a1${_two(n)}';
String _participationId(int n) =>
    '019c0000-0000-7000-8000-00000000b2${_two(n)}';
String _two(int n) => n.toString().padLeft(2, '0');

const _goodScore = {
  'time_flown': 540,
  'launch_height': 45,
  'landing': 'points_50',
};

/// The director's view of participant submissions and kept conflicts over a
/// real database (#1128).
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
  late String token;
  late core.Id invitationId;
  late int matrixRevision;
  late List<Map<String, Object?>> rounds;
  late List<Map<String, Object?>> assignments;

  Future<void> contestAction(String action) async => api.expectOk(
    'POST',
    '/contests/$_contestId/actions',
    body: {
      'action': action,
      'base_revision': (await api.expectOk(
        'GET',
        '/contests/$_contestId',
      ))['revision'],
    },
  );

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
        'discipline_profile_id': core.SystemDisciplineProfiles.f5jId.value,
        'config': {
          'core': <String, Object?>{},
          'discipline': {'working_time': 600},
        },
      },
    );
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
        'id': '019c0000-0000-7000-8000-000000000502',
        'rounds': 3,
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
    await contestAction('openScoring');
    final issued = await service.issue(
      contestId: core.Id.parse(_contestId),
      participationId: core.Id.parse(_participationId(1)),
      issuedBy: api.director,
      clientMutationId: 'issue-1',
    );
    invitationId = issued.invitation.id;
    token = (await service.resolve(issued.credential)).sessionToken;
  });
  tearDown(() => api.close());

  Future<(int, Map<String, Object?>)> submit(
    int round, {
    String mutation = 'm-1',
    Map<String, Object?> components = _goodScore,
    int? revision,
  }) async {
    final response = await handler(
      Request(
        'POST',
        Uri.parse('http://localhost/api/v1/self-scoring/rounds/$round/scores'),
        body: jsonEncode({
          'client_mutation_id': mutation,
          'matrix_revision': revision ?? matrixRevision,
          'components': components,
        }),
        headers: {'authorization': 'Bearer $token'},
      ),
    );
    final text = await response.readAsString();
    return (response.statusCode, jsonDecode(text) as Map<String, Object?>);
  }

  Future<Map<String, Object?>> waiting() =>
      api.expectOk('GET', '/contests/$_contestId/submissions/waiting');

  test(
    'a pilot\'s waiting entry names who entered it, for whom and when',
    () async {
      expect((await waiting())['submissions'], isEmpty);

      final (status, body) = await submit(1);
      expect(status, 201, reason: '$body');

      final list = ((await waiting())['submissions']! as List)
          .cast<Map<String, Object?>>();
      final entry = list.single;
      expect(entry['round'], 1);
      expect(entry['group'], 1);
      expect(entry['subject_name'], 'P1 X');
      expect(entry['actor_name'], 'P1 X');
      expect(entry['authority'], 'Participant');
      expect(entry['state'], 'Submitted');
      expect(entry['entered_at'], isNotNull);
      expect(entry['components'], _goodScore);
      expect(entry['invitation_id'], invitationId.value);
      for (final key in entry.keys) {
        expect(key, isNot(contains('credential')));
        expect(key, isNot(contains('token')));
      }
    },
  );

  test('an adopted submission is no longer waiting', () async {
    await submit(1);
    final placeholder = await _placeholder(repository, assignments, rounds, 1);
    await core.ScoresService(repository).promoteSubmission(
      core.Id.parse(_contestId),
      placeholder.assignmentId,
      sourceAttemptId: placeholder.currentAttemptId!,
      expectedScoreRevision: 1,
      actorId: api.director,
      metadata: core.MutationMetadata(
        clientMutationId: 'p-1',
        authority: core.Authority.director,
        clientTime: DateTime.utc(2026, 10, 17, 16),
        actorId: api.director,
      ),
    );

    expect((await waiting())['submissions'], isEmpty);
  });

  test('a kept submission is listed, acknowledged once and stays', () async {
    final sourcePlaceholder = (await _placeholder(
      repository,
      assignments,
      rounds,
      1,
    )).id;
    final record = core.ConflictRecord(
      id: core.Id.create(),
      contestId: core.Id.parse(_contestId),
      entityType: 'OfficialScore',
      entityId: core.Id.create(),
      competingMutationId: core.Id.create(),
      reasonCode: 'director_over_participant',
      requiresAction: false,
      resolution: core.ConflictResolution.automatic,
      createdAt: DateTime.utc(2026, 10, 17, 15),
      acceptedPayload: {
        'score_placeholder_id': sourcePlaceholder.value,
        'components': _goodScore,
      },
      competingPayload: {
        'score_placeholder_id': sourcePlaceholder.value,
        'components': {..._goodScore, 'time_flown': 500},
      },
    );
    await repository.syncAcceptorStore.transaction(
      (tx) => tx.saveConflict(record),
    );
    final base = '/contests/$_contestId/submissions/conflicts';

    final listed = await api.expectOk('GET', '$base?pending=true');
    final first = (listed['conflicts']! as List).cast<Map<String, Object?>>();
    expect(first.single['id'], record.id.value);
    expect(first.single['acknowledged_at'], isNull);
    expect((first.single['competing']! as Map)['components'], {
      ..._goodScore,
      'time_flown': 500,
    });

    final done = await api.expectOk(
      'POST',
      '$base/${record.id.value}/acknowledge',
    );
    expect(done['acknowledged_at'], isNotNull);
    expect(done['acknowledged_by'], api.director.value);
    final again = await api.expectOk(
      'POST',
      '$base/${record.id.value}/acknowledge',
    );
    expect(again['acknowledged_at'], done['acknowledged_at']);

    expect(
      (await api.expectOk('GET', '$base?pending=true'))['conflicts'],
      isEmpty,
    );
    expect(
      ((await api.expectOk('GET', base))['conflicts']! as List).single['id'],
      record.id.value,
    );
  });

  test('malformed stored ids give safe null fields, not an error', () async {
    final placeholder = await _placeholder(repository, assignments, rounds, 1);
    core.ConflictRecord conflict(
      Map<String, Object?> a,
      Map<String, Object?> c,
    ) => core.ConflictRecord(
      id: core.Id.create(),
      contestId: core.Id.parse(_contestId),
      entityType: 'OfficialScore',
      entityId: core.Id.create(),
      competingMutationId: core.Id.create(),
      reasonCode: 'director_over_participant',
      requiresAction: false,
      resolution: core.ConflictResolution.automatic,
      createdAt: DateTime.utc(2026, 10, 17, 15),
      acceptedPayload: a,
      competingPayload: c,
    );
    final good = {
      'score_placeholder_id': placeholder.id.value,
      'components': _goodScore,
    };
    final bad = conflict(
      {'score_attempt_id': 'not-an-id', 'components': _goodScore},
      {'score_placeholder_id': 42, 'components': _goodScore},
    );
    final ok = conflict(good, good);
    await repository.syncAcceptorStore.transaction((tx) async {
      await tx.saveConflict(bad);
      await tx.saveConflict(ok);
    });
    final base = '/contests/$_contestId/submissions/conflicts';

    final listed = ((await api.expectOk('GET', base))['conflicts']! as List)
        .cast<Map<String, Object?>>();

    expect(listed, hasLength(2));
    final byId = {for (final c in listed) c['id']: c};
    final safe = byId[bad.id.value]!;
    expect((safe['accepted']! as Map)['components'], isNull);
    expect((safe['competing']! as Map)['components'], isNull);
    expect(safe['assignment_id'], isNull);
    expect((byId[ok.id.value]!['accepted']! as Map)['components'], _goodScore);

    // A malformed id in the URL is still a request error.
    final response = await api.send(
      'GET',
      '/contests/not-an-id/submissions/conflicts',
    );
    expect(response.status, anyOf(400, 404));
  });

  test('acknowledging an unknown record is a 404', () async {
    await api.expectOk(
      'POST',
      '/contests/$_contestId/submissions/conflicts/${core.Id.create().value}/acknowledge',
      status: 404,
    );
  });
}

Future<core.ScorePlaceholder> _placeholder(
  core.Repository repository,
  List<Map<String, Object?>> assignments,
  List<Map<String, Object?>> rounds,
  int round,
) async {
  final slot = assignments.singleWhere(
    (a) =>
        a['scheduled_round_id'] == rounds[round - 1]['id'] &&
        a['contest_participation_id'] == _participationId(1),
  );
  return (await repository.scorePlaceholderRepository.findForAssignment(
    core.Id.parse(slot['id']! as String),
  ))!;
}

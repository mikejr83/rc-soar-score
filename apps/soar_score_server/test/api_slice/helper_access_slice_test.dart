import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:soar_score_api_handlers/soar_score_api_handlers.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:soar_score_server/handler.dart';
import 'package:test/test.dart';

import 'slice_client.dart';

const _contestId = '019c0000-0000-7000-8000-000000000040';
const _secret = 'a-test-secret-that-is-at-least-32-bytes-long';

String _two(int n) => n.toString().padLeft(2, '0');
String _profileId(int n) => '019c0000-0000-7000-8000-00000000c1${_two(n)}';
String _participationId(int n) =>
    '019c0000-0000-7000-8000-00000000d2${_two(n)}';
String _teamId(int n) => '019c0000-0000-7000-8000-00000000e3${_two(n)}';
String _membershipId(int n) => '019c0000-0000-7000-8000-00000000f4${_two(n)}';

// Pilots 1 and 2 are on team A, pilot 3 on team B. Helper 4 is on team A,
// helper 5 is on no team.
const _helper = 4;
const _teamlessHelper = 5;

const _goodScore = {
  'time_flown': 540,
  'launch_height': 45,
  'landing': 'points_50',
};

/// The helper's server access over a real database (#1124): who a helper may
/// act for, and who is recorded when they do.
Map<String, Object?> _withoutRequestId(Map<String, Object?> body) => {
  ...body,
  'error': {...(body['error']! as Map<String, Object?>)}..remove('requestId'),
};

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
  late int matrixRevision;
  late String helperToken;
  late String pilotToken;
  late core.Id helperGuest;

  core.MutationMetadata metadata(String id) => core.MutationMetadata(
    clientMutationId: id,
    authority: core.Authority.director,
    clientTime: DateTime.utc(2026, 10, 17, 15),
    actorId: api.director,
  );

  Future<core.IssuedInvitation> issue(int participation) => service.issue(
    contestId: core.Id.parse(_contestId),
    participationId: core.Id.parse(_participationId(participation)),
    issuedBy: api.director,
    clientMutationId: 'issue-$participation',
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
        'name': 'Team Open',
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
          'core': {
            'teams_enabled': true,
            'team_pilot_count': 2,
            'roles_enabled': true,
          },
          'discipline': {'working_time': 600},
        },
      },
    );
    for (var n = 1; n <= 5; n++) {
      await api.expectOk(
        'POST',
        '/participants',
        status: 201,
        body: {
          'id': _profileId(n),
          'first_name': n <= 3 ? 'Pilot$n' : 'Helper$n',
          'last_name': 'X',
        },
      );
      await api.expectOk(
        'POST',
        '/contests/$_contestId/participations',
        status: 201,
        body: {
          'id': _participationId(n),
          'participant_profile_id': _profileId(n),
          'role_id': n <= 3
              ? core.SystemRoles.pilotId.value
              : core.SystemRoles.helperId.value,
        },
      );
    }
    final teams = core.TeamsService(repository);
    final contest = core.Id.parse(_contestId);
    for (final (team, name) in [(1, 'A'), (2, 'B')]) {
      await teams.createTeam(
        contest,
        id: core.Id.parse(_teamId(team)),
        name: name,
        metadata: metadata('team-$team'),
      );
    }
    for (final (n, team) in [(1, 1), (2, 1), (3, 2), (_helper, 1)]) {
      await teams.addMember(
        contest,
        id: core.Id.parse(_membershipId(n)),
        teamId: core.Id.parse(_teamId(team)),
        participationId: core.Id.parse(_participationId(n)),
        metadata: metadata('member-$n'),
      );
    }
    final matrix = await api.expectOk(
      'POST',
      '/contests/$_contestId/matrix/draws',
      status: 201,
      body: {
        'id': '019c0000-0000-7000-8000-000000000542',
        'rounds': 3,
        'groups_per_round': 1,
        'random_seed': 7,
      },
    );
    expect(matrix['assignments'], isNotEmpty);
    matrixRevision =
        (await repository.matrixRevisionRepository.latestForContest(contest))!
            .revisionNumber;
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
    final helperLink = await issue(_helper);
    expect(helperLink.invitation.audience, core.InvitationAudience.helper);
    final helperSession = await service.resolve(helperLink.credential);
    helperToken = helperSession.sessionToken;
    helperGuest = helperSession.access.guestAccountId;
    pilotToken = (await service.resolve((await issue(1)).credential))
        .sessionToken;
  });
  tearDown(() => api.close());

  Future<(int, Map<String, Object?>)> call(
    String method,
    String path,
    String token, {
    Object? body,
  }) async {
    final response = await handler(
      Request(
        method,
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

  Future<(int, Map<String, Object?>)> submit(
    String token,
    int round, {
    String? pilot,
    String mutation = 'm-1',
  }) => call(
    'POST',
    '${pilot == null ? '' : '/pilots/${_participationId(int.parse(pilot))}'}'
        '/rounds/$round/scores',
    token,
    body: {
      'client_mutation_id': mutation,
      'matrix_revision': matrixRevision,
      'components': _goodScore,
    },
  );

  Future<List<core.ScoreAttempt>> attemptsOf(int pilot) async {
    final mine = await repository.matrixAssignmentRepository
        .listForParticipation(core.Id.parse(_participationId(pilot)));
    final found = <core.ScoreAttempt>[];
    for (final slot in mine) {
      final placeholder = await repository.scorePlaceholderRepository
          .findForAssignment(slot.id);
      if (placeholder == null) continue;
      final attempt = await repository.scoreAttemptRepository
          .latestForPlaceholder(placeholder.id);
      if (attempt != null) found.add(attempt);
    }
    return found;
  }

  group('issuing', () {
    test('a helper on no team cannot be invited', () async {
      await expectLater(
        issue(_teamlessHelper),
        throwsA(
          isA<core.ContestStateError>().having(
            (e) => e.code,
            'code',
            'helper_invitations_unavailable',
          ),
        ),
      );
    });

    test('a helper link is a helper-audience invitation', () async {
      final again = await issue(_helper);
      expect(again.created, isFalse);
      expect(again.invitation.audience, core.InvitationAudience.helper);
      final pilot = await issue(1);
      expect(pilot.invitation.audience, core.InvitationAudience.pilot);
    });

    test('a signed-in account cannot claim a helper link', () async {
      final link = await issue(_helper);
      await expectLater(
        service.lookup(link.credential),
        throwsA(isA<core.InvitationAccessError>()),
      );
    });

    test(
      'a helper link stops opening when the helper leaves the team',
      () async {
        final link = await issue(_helper);
        await core.TeamsService(repository).removeMember(
          core.Id.parse(_contestId),
          core.Id.parse(_membershipId(_helper)),
          metadata: metadata('leave'),
        );
        await expectLater(
          service.resolve(link.credential),
          throwsA(isA<core.InvitationAccessError>()),
        );
      },
    );
  });

  group('the session context', () {
    test('a helper is a helper in the resolution and in /session', () async {
      final link = await issue(_helper);
      final (status, resolved) = await call(
        'POST',
        '/invitations/resolve',
        '',
        body: {'credential': link.credential},
      );
      expect(status, 200, reason: '$resolved');
      final participant = resolved['participant']! as Map<String, Object?>;
      expect(participant['role'], 'helper');
      expect(participant['participation_id'], _participationId(_helper));
      expect(participant['team_name'], 'A');

      final (sessionStatus, session) = await call(
        'GET',
        '/session',
        resolved['session_token']! as String,
      );
      expect(sessionStatus, 200);
      expect(session['participant'], participant);
    });

    test('a pilot stays a pilot', () async {
      final link = await issue(1);
      final (_, resolved) = await call(
        'POST',
        '/invitations/resolve',
        '',
        body: {'credential': link.credential},
      );
      final participant = resolved['participant']! as Map<String, Object?>;
      expect(participant['role'], 'pilot');
      expect(participant['participation_id'], _participationId(1));
      final (_, session) = await call(
        'GET',
        '/session',
        resolved['session_token']! as String,
      );
      expect(session['participant'], participant);
    });
  });

  group('reading', () {
    test('a helper reads a pilot of their team', () async {
      final (status, body) = await call(
        'GET',
        '/pilots/${_participationId(1)}/overview',
        helperToken,
      );
      expect(status, 200, reason: '$body');
      final (own, _) = await call('GET', '/overview', pilotToken);
      expect(own, 200);
      final (group, groupBody) = await call(
        'GET',
        '/pilots/${_participationId(2)}/rounds/1/group-results',
        helperToken,
      );
      expect(group, 200, reason: '$groupBody');
    });

    test('the entry names the pilot the helper acts for', () async {
      final (status, body) = await call(
        'GET',
        '/pilots/${_participationId(2)}/rounds/1/entry',
        helperToken,
      );
      expect(status, 200, reason: '$body');
      expect(body['pilot_name'], isNotEmpty);
      final (_, otherBody) = await call(
        'GET',
        '/pilots/${_participationId(1)}/rounds/1/entry',
        helperToken,
      );
      expect(otherBody['pilot_name'], isNot(body['pilot_name']));
    });

    test('a pilot outside the team answers like an unknown pilot', () async {
      final outside = await call(
        'GET',
        '/pilots/${_participationId(3)}/overview',
        helperToken,
      );
      final unknown = await call(
        'GET',
        '/pilots/019c0000-0000-7000-8000-000000009999/overview',
        helperToken,
      );
      final notAnId = await call('GET', '/pilots/x/overview', helperToken);
      final helperAsSubject = await call(
        'GET',
        '/pilots/${_participationId(_helper)}/overview',
        helperToken,
      );
      for (final answer in [outside, unknown, notAnId, helperAsSubject]) {
        expect(answer.$1, 404);
        expect(_withoutRequestId(answer.$2), _withoutRequestId(outside.$2));
      }
    });

    test('the pilot routes are not the helper\'s own', () async {
      expect((await call('GET', '/overview', helperToken)).$1, 404);
      // The standings are the contest's, read as the helper.
      expect((await call('GET', '/results', helperToken)).$1, 200);
      expect((await call('GET', '/session', helperToken)).$1, 200);
    });

    test('a pilot has no /pilots routes', () async {
      final (status, _) = await call(
        'GET',
        '/pilots/${_participationId(1)}/overview',
        pilotToken,
      );
      expect(status, 404);
    });
  });

  group('submitting', () {
    test('a helper entry records the helper and the pilot', () async {
      final (status, body) = await submit(helperToken, 1, pilot: '1');
      expect(status, 201, reason: '$body');
      final score = body['score']! as Map<String, Object?>;
      expect(score['entered_by'], 'Helper');
      expect(score['state'], 'submitted');
      final attempt = (await attemptsOf(1)).single;
      expect(attempt.authority, core.Authority.helper);
      expect(attempt.actorId, helperGuest);
      expect(attempt.invitationId, isNotNull);
      expect(await attemptsOf(2), isEmpty);
    });

    test('pilot and helper on one flight: the first wins', () async {
      expect((await submit(helperToken, 1, pilot: '1')).$1, 201);
      final (status, body) = await submit(pilotToken, 1, mutation: 'p-1');
      expect(status, 409);
      expect(body['code'], 'score_already_submitted');
      final accepted = body['accepted_score']! as Map<String, Object?>;
      expect(accepted['entered_by'], 'Helper');
      expect(accepted['entered_at'], isNotNull);
      expect(await attemptsOf(1), hasLength(1));
    });

    test('helper after pilot: the pilot is named', () async {
      expect((await submit(pilotToken, 1)).$1, 201);
      final (status, body) = await submit(
        helperToken,
        1,
        pilot: '1',
        mutation: 'h-1',
      );
      expect(status, 409);
      expect(body['code'], 'score_already_submitted');
      expect(
        (body['accepted_score']! as Map<String, Object?>)['entered_by'],
        'Pilot1 X',
      );
      expect(
        (await attemptsOf(1)).single.authority,
        core.Authority.participant,
      );
    });

    test('a helper repeating their request gets the first answer', () async {
      expect((await submit(helperToken, 1, pilot: '1')).$1, 201);
      final (status, body) = await submit(helperToken, 1, pilot: '1');
      expect(status, 200, reason: '$body');
      expect((await attemptsOf(1)), hasLength(1));
    });

    test(
      'a request id of a helper entry is not the pilot\'s to repeat',
      () async {
        expect((await submit(helperToken, 1, pilot: '1')).$1, 201);
        final (status, body) = await submit(pilotToken, 1, mutation: 'm-1');
        expect(status, 409);
        expect(body['code'], 'mutation_conflict');
        expect(await attemptsOf(1), hasLength(1));
      },
    );

    test('a pilot outside the team takes nothing from the helper', () async {
      final (status, _) = await submit(helperToken, 1, pilot: '3');
      expect(status, 404);
      expect(await attemptsOf(3), isEmpty);
    });

    test('a helper cannot submit without naming a pilot', () async {
      final (status, _) = await submit(helperToken, 1);
      expect(status, 404);
    });

    test('a retired pilot can be read but takes no score', () async {
      final pilot = (await repository.contestParticipationRepository.findById(
        core.Id.parse(_participationId(1)),
      ))!;
      await repository.contestParticipationRepository.save(
        pilot.withRetiredAtRound(1),
        metadata: metadata('retire-1'),
      );
      expect(
        (await call(
          'GET',
          '/pilots/${_participationId(1)}/overview',
          helperToken,
        )).$1,
        200,
      );
      final (status, body) = await submit(helperToken, 1, pilot: '1');
      expect(status, 409, reason: '$body');
      expect((body['error']! as Map)['code'], 'pilot_retired', reason: '$body');
      expect(await attemptsOf(1), isEmpty);
    });
  });

  group('the team is checked on every request', () {
    test('removing the helper from the team ends the session', () async {
      expect(
        (await call(
          'GET',
          '/pilots/${_participationId(1)}/overview',
          helperToken,
        )).$1,
        200,
      );
      await core.TeamsService(repository).removeMember(
        core.Id.parse(_contestId),
        core.Id.parse(_membershipId(_helper)),
        metadata: metadata('leave'),
      );
      final (status, body) = await call('GET', '/session', helperToken);
      expect(status, 401);
      expect((body['error']! as Map)['code'], 'session_invalid');
      expect((await submit(helperToken, 1, pilot: '1')).$1, 401);
    });

    test('deleting the team ends the session', () async {
      await repository.teamRepository.delete(
        core.Id.parse(_teamId(1)),
        metadata: metadata('delete-team'),
      );
      expect((await call('GET', '/session', helperToken)).$1, 401);
    });

    test('moving the helper to another team changes who they reach', () async {
      final teams = core.TeamsService(repository);
      final contest = core.Id.parse(_contestId);
      await teams.removeMember(
        contest,
        core.Id.parse(_membershipId(_helper)),
        metadata: metadata('leave'),
      );
      await teams.addMember(
        contest,
        id: core.Id.parse(_membershipId(_helper)),
        teamId: core.Id.parse(_teamId(2)),
        participationId: core.Id.parse(_participationId(_helper)),
        metadata: metadata('rejoin'),
      );
      expect(
        (await call(
          'GET',
          '/pilots/${_participationId(1)}/overview',
          helperToken,
        )).$1,
        404,
      );
      expect(
        (await call(
          'GET',
          '/pilots/${_participationId(3)}/overview',
          helperToken,
        )).$1,
        200,
      );
    });
  });
}

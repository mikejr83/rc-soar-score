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
// helper 5 is on no team and cannot be invited.
const _helper = 4;

const _goodScore = {
  'time_flown': 540,
  'launch_height': 45,
  'landing': 'points_50',
};

/// The helper's team page over a real database (#547).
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

  Future<(int, Map<String, Object?>)> team(String token) =>
      call('GET', '/team', token);

  List<Map<String, Object?>> pilotsOf(Map<String, Object?> body) =>
      (body['pilots']! as List).cast<Map<String, Object?>>();

  Map<String, Object?> pilotNamed(Map<String, Object?> body, String name) =>
      pilotsOf(body).singleWhere((p) => p['pilot_name'] == name);

  test(
    'the helper sees only their own team, with Up now before any score',
    () async {
      final (status, body) = await team(helperToken);
      expect(status, 200, reason: '$body');
      expect(body['team_name'], 'A');
      expect(pilotsOf(body).map((p) => p['pilot_name']), [
        'Pilot1 X',
        'Pilot2 X',
      ]);
      // One group per round: both pilots are in the first group of round 1.
      for (final pilot in pilotsOf(body)) {
        expect(pilot['indicator'], 'upNow');
        expect(pilot['just_flown'], isFalse);
        expect(pilot['is_retired'], isFalse);
        expect(pilot['next_round'], 1);
        expect(pilot['next_group'], 'A');
      }
      expect(body['no_further_flight_drawn'], isFalse);
      expect(jsonEncode(body), isNot(contains('email')));
      expect(jsonEncode(body), isNot(contains('Pilot3')));
      expect(jsonEncode(body), isNot(contains('Helper')));
    },
  );

  test(
    'a score in the latest group marks the unscored pilots just flown',
    () async {
      final other = (await service.resolve((await issue(3)).credential))
          .sessionToken;
      expect((await submit(other, 1)).$1, 201);
      final (_, body) = await team(helperToken);
      for (final pilot in pilotsOf(body)) {
        expect(pilot['just_flown'], isTrue);
        expect(pilot['next_round'], 1);
        // Round 2 is drawn and directly after: Up now there as well.
        expect(pilot['indicator'], 'upNow');
        expect(pilot['up_round'], 2);
      }
    },
  );

  test(
    'a scored pilot is no longer owed; the team can run out of flights',
    () async {
      for (final (pilot, round) in [
        (1, 1),
        (1, 2),
        (1, 3),
        (2, 1),
        (2, 2),
        (2, 3),
      ]) {
        expect(
          (await submit(
            helperToken,
            round,
            pilot: '$pilot',
            mutation: 'm-$pilot-$round',
          )).$1,
          201,
        );
      }
      final (_, body) = await team(helperToken);
      expect(body['no_further_flight_drawn'], isTrue);
      for (final pilot in pilotsOf(body)) {
        expect(pilot['indicator'], 'none');
        expect(pilot['just_flown'], isFalse);
        expect(pilot['next_round'], isNull);
      }
    },
  );

  test('a retired pilot is marked and gets no flight', () async {
    final id = core.Id.parse(_participationId(1));
    final participation = (await repository.contestParticipationRepository
        .findById(id))!;
    await repository.contestParticipationRepository.save(
      participation.withRetiredAtRound(1),
      metadata: metadata('retire'),
    );
    final (_, body) = await team(helperToken);
    final retired = pilotNamed(body, 'Pilot1 X');
    expect(retired['is_retired'], isTrue);
    expect(retired['indicator'], 'none');
    expect(retired['next_round'], isNull);
    expect(pilotNamed(body, 'Pilot2 X')['indicator'], 'upNow');
  });

  test('team standings are the stored ones of the held round', () async {
    final contest = core.Id.parse(_contestId);
    final config = (await repository.contestConfigurationRevisionRepository
        .latestForContest(contest))!;
    final matrix = (await repository.matrixRevisionRepository.latestForContest(
      contest,
    ))!;
    core.TeamStanding standing(int round, int team, int place, double score) =>
        core.TeamStanding(
          id: core.Id.parse(
            '019c0000-0000-7000-8000-00000000e5${_two(round * 10 + team)}',
          ),
          contestId: contest,
          teamId: core.Id.parse(_teamId(team)),
          asOfRound: round,
          place: place,
          teamScore: score,
          isPreliminary: round == 2,
          configRevisionId: config.id,
          matrixRevisionId: matrix.id,
          calculationVersion: 'test',
          computedAt: DateTime.utc(2026, 10, 17, 16),
        );
    await repository.teamStandingRepository.replaceForContest(contest, [
      standing(1, 2, 1, 1900),
      standing(1, 1, 2, 1800),
      standing(2, 1, 1, 3800),
      standing(2, 2, 2, 3700),
    ]);
    // Scores in rounds 1 and 2 make round 2 the latest scored round.
    final other = (await service.resolve((await issue(3)).credential))
        .sessionToken;
    expect((await submit(other, 1)).$1, 201);
    expect((await submit(other, 2, mutation: 'm-2')).$1, 201);
    final (_, latest) = await team(helperToken);
    expect(latest['standings_as_of_round'], 2);
    final standings = (latest['standings']! as List)
        .cast<Map<String, Object?>>();
    expect(standings.map((t) => t['team_name']), ['A', 'B']);
    expect(standings.map((t) => t['is_your_team']), [true, false]);
    expect(latest['preliminary'], isTrue);

    final stored = (await repository.contestRepository.findById(contest))!;
    await repository.contestRepository.save(
      stored.copyWithState(
        hideResultsThroughRound: 1,
        updatedAt: DateTime.utc(2026, 10, 17, 16),
      ),
      metadata: metadata('hide'),
    );
    final (_, held) = await team(helperToken);
    expect(held['standings_as_of_round'], 1);
    expect(held['held_at_round'], 1);
    final heldStandings = (held['standings']! as List)
        .cast<Map<String, Object?>>();
    expect(heldStandings.map((t) => t['team_name']), ['B', 'A']);
    expect(heldStandings.map((t) => t['score']), [1900, 1800]);
  });

  test('a pilot link does not reach the team page', () async {
    final (status, body) = await team(pilotToken);
    expect(status, 404);
    expect((body['error']! as Map)['code'], 'not_found');
  });

  test('every request reads the helper team: leaving ends access', () async {
    await core.TeamsService(repository).removeMember(
      core.Id.parse(_contestId),
      core.Id.parse(_membershipId(_helper)),
      metadata: metadata('leave'),
    );
    expect((await team(helperToken)).$1, 401);
  });

  test('turning teams off ends the helper link like an invalid one', () async {
    final revision = (await repository.contestConfigurationRevisionRepository
        .latestForContest(core.Id.parse(_contestId)))!;
    await api.expectOk(
      'POST',
      '/contests/$_contestId/configuration',
      status: 201,
      body: {
        'base_revision_number': revision.revisionNumber,
        'discipline_profile_id': core.SystemDisciplineProfiles.f5jId.value,
        'config': {
          'core': {'teams_enabled': false},
          'discipline': {'working_time': 600},
        },
      },
    );
    final (status, _) = await team(helperToken);
    expect([401, 404], contains(status));
  });

  test('two requests give the same answer', () async {
    final first = (await team(helperToken)).$2;
    final second = (await team(helperToken)).$2;
    expect(second, first);
  });
}

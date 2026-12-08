import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:soar_score_api_handlers/soar_score_api_handlers.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:soar_score_server/handler.dart';
import 'package:test/test.dart';

import 'slice_client.dart';

const _contestId = '019c0000-0000-7000-8000-000000000031';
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

String _teamId(int n) => '019c0000-0000-7000-8000-00000000c3${_two(n)}';

/// Team standings in the participant results (#1123) over a real database:
/// the stored per-round team standings, the hidden-results freeze, and
/// nothing when teams are off.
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
  late Handler handler;
  late int matrixRevision;
  late String token;

  core.MutationMetadata metadata(String id) => core.MutationMetadata(
    clientMutationId: id,
    authority: core.Authority.director,
    clientTime: DateTime.utc(2026, 10, 17, 16),
    actorId: api.director,
  );

  /// A contest of four pilots; with [teams] two teams of two (P1 and P2 in
  /// team 1, P3 and P4 in team 2) and a stored standing for rounds 1 and 2.
  Future<void> open({required bool teams}) async {
    api = await SliceClient.open(backend);
    repository = Repository(api.database);
    final service = core.InvitationService(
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
          'core': <String, Object?>{
            if (teams) ...{'teams_enabled': true, 'team_pilot_count': 2},
          },
          'discipline': {'working_time': 600},
        },
      },
    );
    for (var n = 1; n <= 4; n++) {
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
    await api.expectOk(
      'POST',
      '/contests/$_contestId/matrix/draws',
      status: 201,
      body: {
        'id': '019c0000-0000-7000-8000-000000000503',
        'rounds': 3,
        'groups_per_round': 1,
        'random_seed': 7,
      },
    );
    final contestId = core.Id.parse(_contestId);
    final matrix = (await repository.matrixRevisionRepository.latestForContest(
      contestId,
    ))!;
    matrixRevision = matrix.revisionNumber;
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
    final issued = await service.issue(
      contestId: contestId,
      participationId: core.Id.parse(_participationId(1)),
      issuedBy: api.director,
      clientMutationId: 'issue-1',
    );
    token = (await service.resolve(issued.credential)).sessionToken;

    if (!teams) return;
    for (var t = 1; t <= 2; t++) {
      await repository.teamRepository.save(
        core.Team(
          id: core.Id.parse(_teamId(t)),
          contestId: contestId,
          name: 'Team $t',
        ),
        metadata: metadata('team-$t'),
      );
      for (var p = 0; p < 2; p++) {
        final pilot = (t - 1) * 2 + p + 1;
        await repository.teamMembershipRepository.save(
          core.TeamMembership(
            id: core.Id.parse(
              '019c0000-0000-7000-8000-00000000d4${_two(pilot)}',
            ),
            teamId: core.Id.parse(_teamId(t)),
            contestParticipationId: core.Id.parse(_participationId(pilot)),
            contestId: contestId,
          ),
          metadata: metadata('member-$pilot'),
        );
      }
    }
    final configRevision = (await repository
        .contestConfigurationRevisionRepository
        .latestForContest(contestId))!;
    // Team 2 leads after round 1, team 1 after round 2.
    core.TeamStanding standing(int round, int team, int place, double score) =>
        core.TeamStanding(
          id: core.Id.parse(
            '019c0000-0000-7000-8000-00000000e5${_two(round * 10 + team)}',
          ),
          contestId: contestId,
          teamId: core.Id.parse(_teamId(team)),
          asOfRound: round,
          place: place,
          teamScore: score,
          isPreliminary: round == 2,
          configRevisionId: configRevision.id,
          matrixRevisionId: matrix.id,
          calculationVersion: 'test',
          computedAt: DateTime.utc(2026, 10, 17, 16),
        );
    await repository.teamStandingRepository.replaceForContest(contestId, [
      standing(1, 2, 1, 1900),
      standing(1, 1, 2, 1800),
      standing(2, 1, 1, 3800),
      standing(2, 2, 2, 3700),
    ]);
  }

  tearDown(() => api.close());

  Future<(int, Map<String, Object?>)> get(String path) async {
    final response = await handler(
      Request(
        'GET',
        Uri.parse('http://localhost/api/v1/self-scoring$path'),
        headers: {'authorization': 'Bearer $token'},
      ),
    );
    return (
      response.statusCode,
      jsonDecode(await response.readAsString()) as Map<String, Object?>,
    );
  }

  Future<void> submit(int round) async {
    final response = await handler(
      Request(
        'POST',
        Uri.parse('http://localhost/api/v1/self-scoring/rounds/$round/scores'),
        body: jsonEncode({
          'client_mutation_id': 'm-$round',
          'matrix_revision': matrixRevision,
          'components': _goodScore,
        }),
        headers: {'authorization': 'Bearer $token'},
      ),
    );
    expect(response.statusCode, 201, reason: await response.readAsString());
  }

  Future<void> hideThrough(int round) async {
    final repo = repository.contestRepository;
    final contest = (await repo.findById(core.Id.parse(_contestId)))!;
    await repo.save(
      contest.copyWithState(
        hideResultsThroughRound: round,
        updatedAt: DateTime.utc(2026, 10, 17, 16),
      ),
      metadata: metadata('hide-$round'),
    );
  }

  List<Map<String, Object?>> teamsOf(Map<String, Object?> body) =>
      (body['team_standings']! as List).cast<Map<String, Object?>>();

  test('every pilot sees the stored team standings of the round', () async {
    await open(teams: true);
    await submit(1);
    await submit(2);
    final (status, body) = await get('/results');
    expect(status, 200, reason: '$body');
    expect(body['as_of_round'], 2);
    final teams = teamsOf(body);
    expect(teams.map((t) => t['team_name']), ['Team 1', 'Team 2']);
    expect(teams.map((t) => t['place']), [1, 2]);
    expect(teams.map((t) => t['score']), [3800, 3700]);
    // The viewer (P1) is on team 1 only.
    expect(teams.map((t) => t['is_your_team']), [true, false]);
    // The stored round-2 standing is preliminary.
    expect(body['preliminary'], isTrue);

    final (_, round1) = await get('/results?round=1');
    expect(teamsOf(round1).map((t) => t['team_name']), ['Team 2', 'Team 1']);
    expect(teamsOf(round1).map((t) => t['is_your_team']), [false, true]);
  });

  test('hiding results freezes the team table with the individuals', () async {
    await open(teams: true);
    await submit(1);
    await submit(2);
    await hideThrough(1);
    final (status, held) = await get('/results?round=2');
    expect(status, 200, reason: '$held');
    expect(held['as_of_round'], 1);
    expect(held['held_at_round'], 1);
    expect(teamsOf(held).map((t) => t['team_name']), ['Team 2', 'Team 1']);
    expect(teamsOf(held).map((t) => t['score']), [1900, 1800]);
    final (_, latest) = await get('/results');
    expect(teamsOf(latest).map((t) => t['score']), [1900, 1800]);
  });

  test('a contest without teams returns no team standings', () async {
    await open(teams: false);
    await submit(1);
    final (status, body) = await get('/results');
    expect(status, 200, reason: '$body');
    expect(body['team_standings'], isNull);
  });
}

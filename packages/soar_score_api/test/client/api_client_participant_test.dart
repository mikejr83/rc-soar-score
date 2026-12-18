import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

String _fixture(String name) =>
    File('fixtures/self_scoring/$name.json').readAsStringSync();

void main() {
  final baseUrl = Uri.parse('http://localhost:8085');
  const jsonHeaders = <String, String>{
    'content-type': 'application/json; charset=utf-8',
  };

  late http.Request seen;

  ApiClient clientFor(
    http.Response Function(http.Request) respond, {
    TokenProvider? tokenProvider,
  }) {
    final client = ApiClient(
      baseUrl: baseUrl,
      tokenProvider: tokenProvider,
      httpClient: MockClient((request) async {
        seen = request;
        return respond(request);
      }),
    );
    addTearDown(client.close);
    return client;
  }

  http.Response fixture(String name, [int status = 200]) =>
      http.Response(_fixture(name), status, headers: jsonHeaders);

  test('resolveInvitation POSTs the credential without a token', () async {
    final client = clientFor(
      (_) => fixture('resolve_invitation_response'),
      tokenProvider: () async => 'stale-token',
    );

    final answer = await client.resolveInvitation(
      const ResolveInvitationRequest(credential: 'abc'),
    );

    expect(answer.sessionToken, 'example-session-token');
    expect(answer.participant.pilotName, 'Alex Rivera');
    expect(seen.method, 'POST');
    expect(seen.url.path, '/api/v1/self-scoring/invitations/resolve');
    expect(seen.headers.containsKey('authorization'), isFalse);
    expect(jsonDecode(seen.body), containsPair('credential', 'abc'));
  });

  test('participantTeamOverview GETs /team with the session token', () async {
    final client = clientFor(
      (_) => http.Response(
        jsonEncode({
          'team_name': 'Team A',
          'pilots': [
            {
              'participation_id': '01900000-0000-7000-8000-000000000001',
              'pilot_name': 'Zoe',
              'pilot_number': 3,
              'indicator': 'upNext',
              'is_retired': false,
              'just_flown': true,
              'next_round': 2,
              'next_group': 'A',
              'next_lane': 1,
              'up_round': 3,
              'up_group': 'B',
              'up_lane': null,
            },
          ],
          'no_further_flight_drawn': false,
          'standings': [
            {
              'place': 1,
              'team_name': 'Team A',
              'score': 1000,
              'is_your_team': true,
              'tied': false,
            },
          ],
          'standings_as_of_round': 2,
          'held_at_round': null,
          'preliminary': true,
        }),
        200,
        headers: jsonHeaders,
      ),
      tokenProvider: () async => 'session-1',
    );

    final answer = await client.participantTeamOverview();

    expect(seen.method, 'GET');
    expect(seen.url.path, '/api/v1/self-scoring/team');
    expect(seen.headers['authorization'], 'Bearer session-1');
    expect(answer.teamName, 'Team A');
    expect(answer.pilots.single.justFlown, isTrue);
    expect(answer.pilots.single.indicator, TeamPilotIndicator.upNext);
    expect(answer.standings.single.isYourTeam, isTrue);
  });

  test(
    'the retirement preview GETs and retire POSTs without a round',
    () async {
      final client = clientFor((request) => fixture('retirement'));

      final preview = await client.participantRetirementPreview();
      expect(seen.method, 'GET');
      expect(seen.url.path, '/api/v1/self-scoring/retirement');
      expect(preview.retirementRound, 4);

      final done = await client.retireParticipant(
        const RetireParticipantRequest(clientMutationId: 'retire-1'),
      );
      expect(seen.method, 'POST');
      expect(seen.url.path, '/api/v1/self-scoring/retirement');
      expect(jsonDecode(seen.body), {'client_mutation_id': 'retire-1'});
      expect(done.retired, isTrue);
    },
  );

  test(
    'the review state GETs and a review request POSTs, with a pilot',
    () async {
      final client = clientFor((request) => fixture('review_state'));
      final state = await client.participantReview(3, flight: 2);
      expect(seen.method, 'GET');
      expect(seen.url.path, '/api/v1/self-scoring/rounds/3/review');
      expect(seen.url.queryParameters, {'flight': '2'});
      expect(state.available, isTrue);
      expect(state.scoreRevision, 1);

      final pilot = Id.create();
      final answering = clientFor((request) => fixture('review_response', 201));
      final done = await answering.requestParticipantReview(
        3,
        RequestParticipantReviewRequest.fromJson(
          jsonDecode(_fixture('review_request')) as Map<String, dynamic>,
        ),
        pilotId: pilot,
      );
      expect(seen.method, 'POST');
      expect(
        seen.url.path,
        '/api/v1/self-scoring/pilots/${pilot.value}/rounds/3/review',
      );
      expect(jsonDecode(seen.body)['client_mutation_id'], 'review-8b21f0');
      expect(done.review.status, ParticipantReviewStatus.submitted);
    },
  );

  test('a cookie session has no token in the body', () async {
    final client = clientFor(
      (_) => fixture('resolve_invitation_response_cookie'),
    );
    final answer = await client.resolveInvitation(
      const ResolveInvitationRequest(credential: 'abc'),
    );
    expect(answer.sessionToken, isNull);
    expect(answer.sessionExpiresAt, DateTime.utc(2026, 11, 8, 23));
  });

  test(
    'default headers go on every request, and endGuestSession POSTs',
    () async {
      final client = ApiClient(
        baseUrl: baseUrl,
        defaultHeaders: const {'X-Requested-With': 'soar-score-self-score'},
        httpClient: MockClient((request) async {
          seen = request;
          return http.Response('', 204);
        }),
      );
      addTearDown(client.close);

      await client.endGuestSession();

      expect(seen.method, 'POST');
      expect(seen.url.path, '/api/v1/self-scoring/session/end');
      expect(seen.headers['X-Requested-With'], 'soar-score-self-score');
      expect(seen.headers['accept'], 'application/json');
    },
  );

  test(
    'the participant invitation link is read with the session token',
    () async {
      final client = clientFor(
        (request) => http.Response(
          '{"participation_id":"019c0000-0000-7000-8000-000000000201",'
          '"link":"https://score.example/invitations/abc"}',
          200,
          headers: {'content-type': 'application/json'},
        ),
        tokenProvider: () async => 'session-1',
      );

      final answer = await client.participantInvitationLink();

      expect(answer.link, 'https://score.example/invitations/abc');
      expect(seen.url.path, '/api/v1/self-scoring/invitation-link');
      expect(seen.headers['authorization'], 'Bearer session-1');
    },
  );

  test('participant reads send the session token', () async {
    final client = clientFor(
      (request) => switch (request.url.path) {
        '/api/v1/self-scoring/overview' => fixture('participant_overview'),
        '/api/v1/self-scoring/rounds/2/entry' => fixture('entry_context'),
        '/api/v1/self-scoring/rounds/1/group-results' => fixture(
          'group_results',
        ),
        _ => fixture('overall_results'),
      },
      tokenProvider: () async => 'session-1',
    );

    expect((await client.participantOverview()).rounds, hasLength(3));
    expect(seen.headers['authorization'], 'Bearer session-1');
    expect((await client.participantEntryContext(2)).group, 'B');
    expect(seen.url.path, '/api/v1/self-scoring/rounds/2/entry');
    expect((await client.participantGroupResults(1)).rows, hasLength(3));
    expect(seen.url.path, '/api/v1/self-scoring/rounds/1/group-results');
    expect((await client.participantOverallResults()).yourPlace, 2);
    expect(seen.url.query, isEmpty);
    await client.participantOverallResults(asOfRound: 1);
    expect(seen.url.queryParameters, {'round': '1'});
  });

  test('a re-flight is named by the flight query and read as one', () async {
    final client = clientFor((request) {
      return request.url.path.endsWith('/entry')
          ? fixture('entry_context_reflight')
          : fixture('group_results_reflight');
    });

    final entry = await client.participantEntryContext(1, flight: 2);
    expect(seen.url.path, '/api/v1/self-scoring/rounds/1/entry');
    expect(seen.url.queryParameters, {'flight': '2'});
    expect(entry.flight, 2);
    expect(entry.reFlight?.type, ParticipantReFlightType.reflyEntireGroup);
    expect(entry.reFlight?.role, ParticipantReFlightRole.claimant);

    final group = await client.participantGroupResults(1, flight: 2);
    expect(seen.url.queryParameters, {'flight': '2'});
    expect(group.reFlightNumber, 1);
    expect(group.sourceGroup, 'A');
    expect(group.rows.first.indicator, ParticipantRoundIndicator.claimed);

    await client.participantEntryContext(1);
    expect(seen.url.query, isEmpty);
    await client.participantGroupResults(1);
    expect(seen.url.query, isEmpty);
  });

  test('submitParticipantScore sends the flight of a re-flight', () async {
    final client = clientFor((_) => fixture('submit_response'));
    await client.submitParticipantScore(
      1,
      const SubmitParticipantScoreRequest(
        clientMutationId: 'x',
        matrixRevision: 3,
        components: {'time_flown': 540},
        flight: 2,
      ),
    );
    expect(jsonDecode(seen.body), containsPair('flight', 2));
  });

  test('submitParticipantScore POSTs the mutation id and components', () async {
    final client = clientFor((_) => fixture('submit_response'));

    final answer = await client.submitParticipantScore(
      2,
      SubmitParticipantScoreRequest.fromJson(
        jsonDecode(_fixture('submit_request')) as Map<String, dynamic>,
      ),
    );

    expect(answer.score.flightScore, 962.5);
    expect(answer.nextRound, 3);
    expect(seen.url.path, '/api/v1/self-scoring/rounds/2/scores');
    expect(
      jsonDecode(seen.body),
      containsPair('client_mutation_id', 'entry-7-2-1'),
    );
  });

  test('a refusal exposes the participant error', () async {
    final client = clientFor(
      (_) => fixture('error_score_already_submitted', 409),
    );

    try {
      await client.submitParticipantScore(
        2,
        const SubmitParticipantScoreRequest(
          clientMutationId: 'x',
          matrixRevision: 3,
          components: {},
        ),
      );
      fail('expected a refusal');
    } on ApiHttpError catch (error) {
      expect(error.statusCode, 409);
      final refusal = error.participantError!;
      expect(refusal.code, ParticipantErrorCodes.scoreAlreadySubmitted);
      expect(refusal.acceptedScore?.flightScore, 962.5);
    }
  });

  test('a body that is not a participant error reads as null', () {
    final error = ApiHttpError(
      'bad gateway',
      statusCode: 502,
      body: '<html>',
      requestUri: Uri.parse('http://x'),
    );
    expect(error.participantError, isNull);
  });

  test(
    'contestInvitations and issueInvitations call the director routes',
    () async {
      const id = '019c0000-0000-7000-8000-000000000020';
      const participation = '019c0000-0000-7000-8000-000000000201';
      final client = clientFor((request) {
        final created = request.method == 'POST';
        return http.Response(
          jsonEncode({
            if (created)
              'issued_count': 1
            else ...{
              'contest_id': id,
              'can_issue': false,
              'cannot_issue_code': 'invitations_not_issuable',
              'cannot_issue_reason': 'not now',
            },
            'invitations': [
              {
                'participation_id': participation,
                'link': 'https://score.example/invitations/abc.def',
              },
            ],
          }),
          200,
          headers: jsonHeaders,
        );
      });

      final listed = await client.contestInvitations(Id.parse(id));
      expect(seen.method, 'GET');
      expect(seen.url.path, '/api/v1/contests/$id/invitations');
      expect(listed.canIssue, isFalse);
      expect(listed.cannotIssueReason, 'not now');
      expect(listed.invitations.single.participationId.value, participation);

      final issued = await client.issueInvitations(
        Id.parse(id),
        IssueInvitationsRequest(
          requestId: 'r1',
          participationIds: [Id.parse(participation)],
        ),
      );
      expect(seen.method, 'POST');
      expect(jsonDecode(seen.body), {
        'request_id': 'r1',
        'participation_ids': [participation],
      });
      expect(issued.issuedCount, 1);
      expect(issued.invitations.single.link, endsWith('/invitations/abc.def'));
    },
  );

  test('emailInvitations posts the request and reads each outcome', () async {
    const id = '019c0000-0000-7000-8000-000000000020';
    const sent = '019c0000-0000-7000-8000-000000000201';
    const skipped = '019c0000-0000-7000-8000-000000000202';
    final client = clientFor(
      (request) => http.Response(
        jsonEncode({
          'results': [
            {'participation_id': sent, 'status': 'accepted', 'repeated': true},
            {'participation_id': skipped, 'skipped': 'no_email'},
          ],
        }),
        200,
        headers: jsonHeaders,
      ),
    );

    final answer = await client.emailInvitations(
      Id.parse(id),
      EmailInvitationsRequest(
        requestId: 'r1',
        participationIds: [Id.parse(sent), Id.parse(skipped)],
      ),
    );
    expect(seen.method, 'POST');
    expect(seen.url.path, '/api/v1/contests/$id/invitations/email');
    expect(jsonDecode(seen.body), {
      'request_id': 'r1',
      'participation_ids': [sent, skipped],
    });
    expect(answer.results.first.status, 'accepted');
    expect(answer.results.first.repeated, isTrue);
    expect(answer.results.last.skipped, 'no_email');
    expect(answer.results.last.status, isNull);
  });
}

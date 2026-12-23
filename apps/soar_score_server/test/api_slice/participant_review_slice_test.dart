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
String _teamId(int n) => '019c0000-0000-7000-8000-00000000e3${_two(n)}';
String _membershipId(int n) => '019c0000-0000-7000-8000-00000000f4${_two(n)}';
String _two(int n) => n.toString().padLeft(2, '0');

// Pilots 1 to 3, helper 4. Pilots 1 and 2 and the helper are on team A.
const _helper = 4;

const _score = {'time_flown': 540, 'launch_height': 45, 'landing': 'points_50'};
const _proposal = {
  'time_flown': 545,
  'launch_height': 45,
  'landing': 'points_50',
};

/// A pilot's or helper's request for a score review over a real database,
/// the way the self-scoring app calls it (#1171).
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
  late core.ScoresService scores;
  late Handler handler;
  late int matrixRevision;
  late List<Map<String, Object?>> rounds;
  late List<Map<String, Object?>> assignments;
  final tokens = <int, String>{};

  core.MutationMetadata director(String id) => core.MutationMetadata(
    clientMutationId: id,
    authority: core.Authority.director,
    clientTime: DateTime.utc(2026, 10, 17, 16),
    actorId: api.director,
  );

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

  /// Opens the contest: three pilots and a helper, two rounds. [policy] is
  /// the "scores become official" rule (null = manual), [reviews] the
  /// director's review switch.
  Future<void> open({
    String? policy,
    bool reviews = true,
    int groups = 1,
  }) async {
    api = await SliceClient.open(backend);
    repository = Repository(api.database);
    scores = core.ScoresService(repository);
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
        'name': 'Review Open',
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
            'teams_enabled': true,
            'team_pilot_count': 2,
            'roles_enabled': true,
            'review_requests_enabled': reviews,
            'scores_become_official': ?policy,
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
        body: {
          'id': _profileId(n),
          'first_name': n < _helper ? 'P$n' : 'Helper',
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
          'role_id': n < _helper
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
        metadata: director('team-$team'),
      );
    }
    for (final (n, team) in [(1, 1), (2, 1), (3, 2), (_helper, 1)]) {
      await teams.addMember(
        contest,
        id: core.Id.parse(_membershipId(n)),
        teamId: core.Id.parse(_teamId(team)),
        participationId: core.Id.parse(_participationId(n)),
        metadata: director('member-$n'),
      );
    }
    final matrix = await api.expectOk(
      'POST',
      '/contests/$_contestId/matrix/draws',
      status: 201,
      body: {
        'id': '019c0000-0000-7000-8000-000000000532',
        'rounds': 2,
        'groups_per_round': groups,
        'random_seed': 7,
      },
    );
    rounds = (matrix['rounds']! as List).cast<Map<String, Object?>>();
    assignments = (matrix['assignments']! as List).cast<Map<String, Object?>>();
    matrixRevision =
        (await repository.matrixRevisionRepository.latestForContest(contest))!
            .revisionNumber;
    await contestAction('openScoring');
    for (var n = 1; n <= _helper; n++) {
      final issued = await service.issue(
        contestId: contest,
        participationId: core.Id.parse(_participationId(n)),
        issuedBy: api.director,
        clientMutationId: 'issue-$n',
      );
      tokens[n] = (await service.resolve(issued.credential)).sessionToken;
    }
  }

  tearDown(() => api.close());

  Future<(int, Map<String, Object?>)> call(
    String method,
    String path,
    int session, {
    Object? body,
  }) async {
    final response = await handler(
      Request(
        method,
        Uri.parse('http://localhost/api/v1/self-scoring$path'),
        body: body == null ? null : jsonEncode(body),
        headers: {'authorization': 'Bearer ${tokens[session]}'},
      ),
    );
    final text = await response.readAsString();
    return (response.statusCode, jsonDecode(text) as Map<String, Object?>);
  }

  Future<(int, Map<String, Object?>)> submit(
    int pilot,
    int round, {
    Map<String, Object?> components = _score,
  }) => call(
    'POST',
    '/rounds/$round/scores',
    pilot,
    body: {
      'client_mutation_id': 'm-$pilot-$round',
      'matrix_revision': matrixRevision,
      'components': components,
    },
  );

  Future<(int, Map<String, Object?>)> review(
    int round, {
    int session = 1,
    String? pilotPath,
    String mutation = 'r-1',
    int base = 1,
    Map<String, Object?> components = _proposal,
    String? message,
  }) => call(
    'POST',
    '${pilotPath ?? ''}/rounds/$round/review',
    session,
    body: {
      'client_mutation_id': mutation,
      'base_score_revision': base,
      'components': components,
      'message': ?message,
    },
  );

  String code((int, Map<String, Object?>) answer) {
    final body = answer.$2;
    final error = body['error'];
    return (error is Map ? error['code'] : body['code']) as String;
  }

  Map<String, Object?> assignmentOf(int round, int pilot) =>
      assignments.singleWhere(
        (a) =>
            a['scheduled_round_id'] == rounds[round - 1]['id'] &&
            a['contest_participation_id'] == _participationId(pilot),
      );

  /// Locks or unlocks the score, group or round of pilot 1's round 1 flight
  /// through the lock route, as the contest app does.
  Future<void> lockRoute(String action, String scope) async {
    final assignment = assignmentOf(1, 1);
    final answer = await api.send(
      'POST',
      '/contests/$_contestId/locks',
      body: {
        'action': action,
        'scope': scope,
        if (scope == 'score') 'assignment_id': assignment['id'],
        if (scope != 'score') 'round_id': rounds[0]['id'],
        if (scope == 'group') 'group': assignment['group'],
      },
    );
    expect(answer.status, 200, reason: '${answer.body}');
  }

  Future<core.ScorePlaceholder> placeholderOf(int round, int pilot) async =>
      (await repository.scorePlaceholderRepository.findForAssignment(
        core.Id.parse(assignmentOf(round, pilot)['id']! as String),
      ))!;

  Future<List<core.ReviewRequest>> reviewsOf(int round, int pilot) async =>
      repository.reviewRequestRepository.listForScorePlaceholder(
        (await placeholderOf(round, pilot)).id,
      );

  group('a request', () {
    setUp(() => open());

    test('holds the score and stores the proposal beside it', () async {
      expect((await submit(1, 1)).$1, 201);
      final before = await placeholderOf(1, 1);

      final answer = await review(1, message: '  I misread the timer.  ');
      expect(answer.$1, 201, reason: '${answer.$2}');
      final dto = answer.$2['review']! as Map;
      expect(dto['status'], 'submitted');
      expect(dto['components'], _proposal);
      expect(dto['message'], 'I misread the timer.');
      expect(dto['base_score_revision'], 1);
      expect(dto['requested_by'], 'pilot');
      expect(dto['decision_message'], isNull);

      final stored = (await reviewsOf(1, 1)).single;
      expect(stored.state, core.ReviewRequestState.submitted);
      expect(stored.requesterKind, core.ReviewRequesterKind.guestPilot);
      expect(stored.invitationId, isNotNull);
      expect(stored.clientMutationId, 'r-1');
      expect(stored.proposedComponents, _proposal);

      // The score itself is untouched: same attempt, same revision, no
      // official version.
      final after = await placeholderOf(1, 1);
      expect(after.state, core.ScorePlaceholderState.inReview);
      expect(after.scoreRevision, before.scoreRevision);
      expect(after.currentAttemptId, before.currentAttemptId);
      expect(
        await repository.officialScoreRepository.currentForPlaceholder(
          after.id,
        ),
        isNull,
      );
      final attempt = await repository.scoreAttemptRepository.findById(
        after.currentAttemptId!,
      );
      expect(attempt!.rawComponents, _score);
    });

    test('leaves one audit event naming pilot, round and who', () async {
      await submit(1, 1);
      await review(1);
      final events = await repository.auditEventRepository.listForContest(
        core.Id.parse(_contestId),
        action: core.AuditAction.scoreReview,
      );
      final event = events.single;
      expect(event.entityType, 'ReviewRequest');
      expect(event.reason, startsWith('review requested: '));
      expect(event.reason, contains('round 1'));
      expect(event.reason, endsWith('by pilot'));
      expect(event.authority, core.Authority.participant);
      expect(event.actorId, isNotNull);
    });

    test('is idempotent by client mutation id', () async {
      await submit(1, 1);
      final first = await review(1);
      final again = await review(1);
      expect(again.$1, 200);
      expect(
        (again.$2['review']! as Map)['id'],
        (first.$2['review']! as Map)['id'],
      );
      expect(await reviewsOf(1, 1), hasLength(1));

      // Another proposal under the same id is a reused id, not a retry.
      final reused = await review(
        1,
        components: {..._proposal, 'time_flown': 550},
      );
      expect(reused.$1, 409);
      expect(code(reused), 'mutation_conflict');
      expect(await reviewsOf(1, 1), hasLength(1));
    });

    test('a reused key with another base revision is a conflict', () async {
      await submit(1, 1);
      await review(1);
      final reused = await review(1, base: 2);
      expect(reused.$1, 409);
      expect(code(reused), 'mutation_conflict');
      expect(await reviewsOf(1, 1), hasLength(1));
    });

    test('refuses a second open request on the flight', () async {
      await submit(1, 1);
      await review(1);
      final second = await review(1, mutation: 'r-2');
      expect(second.$1, 409);
      expect(code(second), 'review_already_open');
      expect(await reviewsOf(1, 1), hasLength(1));
    });

    test('a replay is answered after the request was decided', () async {
      await submit(1, 1);
      await review(1);
      final stored = (await reviewsOf(1, 1)).single;
      await repository.reviewRequestRepository.save(
        core.ReviewRequest(
          id: stored.id,
          contestId: stored.contestId,
          scorePlaceholderId: stored.scorePlaceholderId,
          proposedComponents: stored.proposedComponents,
          requesterId: stored.requesterId,
          requesterKind: stored.requesterKind,
          invitationId: stored.invitationId,
          clientMutationId: stored.clientMutationId,
          baseScoreRevision: stored.baseScoreRevision,
          requestedAt: stored.requestedAt,
          state: core.ReviewRequestState.rejected,
          decisionActorId: api.director,
          decisionTime: DateTime.now().toUtc(),
          decisionMessage: 'The log shows 540.',
          revision: stored.revision,
        ),
        metadata: director('decide-1'),
      );
      final again = await review(1);
      expect(again.$1, 200);
      final dto = again.$2['review']! as Map;
      expect(dto['status'], 'rejected');
      expect(dto['decision_message'], 'The log shows 540.');
    });

    test('refuses a flight that has no score yet', () async {
      final answer = await review(1);
      expect(answer.$1, 409);
      expect(code(answer), 'review_not_available');
    });

    test('refuses a round the pilot is not in', () async {
      final answer = await review(9);
      expect(answer.$1, 404);
    });
  });

  group('validation', () {
    setUp(() async {
      await open();
      await submit(1, 1);
    });

    Future<void> expectRefused(
      (int, Map<String, Object?>) answer,
      int status,
      String expected,
    ) async {
      expect(answer.$1, status, reason: '${answer.$2}');
      expect(code(answer), expected);
      expect(await reviewsOf(1, 1), isEmpty);
      expect(
        (await placeholderOf(1, 1)).state,
        core.ScorePlaceholderState.submitted,
      );
    }

    test('the cumulative penalty is never accepted', () async {
      final answer = await review(
        1,
        components: {..._proposal, 'cumulative_penalty': 10},
      );
      await expectRefused(answer, 400, 'validation_failed');
      final fields = answer.$2['field_errors']! as List;
      expect((fields.single as Map)['field'], 'cumulative_penalty');
    });

    test('a field the discipline rejects is a validation error', () async {
      final answer = await review(
        1,
        components: {..._proposal, 'time_flown': -3},
      );
      await expectRefused(answer, 400, 'validation_failed');
      expect((answer.$2['field_errors']! as List), isNotEmpty);
      await expectRefused(
        await review(
          1,
          mutation: 'r-2',
          components: {'launch_height': 45, 'landing': 'points_50'},
        ),
        400,
        'validation_failed',
      );
    });

    test('an unsupported time key is named as it was sent', () async {
      final answer = await review(1, components: {..._proposal, 'time': 540});
      await expectRefused(answer, 400, 'validation_failed');
      expect(answer.$2['field_errors'], [
        {'field': 'time', 'code': 'not_allowed'},
      ]);
    });

    test('a proposal that changes nothing is refused', () async {
      await expectRefused(
        await review(1, components: _score),
        400,
        'no_change',
      );
    });

    test('a score that moved since it was read is refused', () async {
      await expectRefused(await review(1, base: 3), 409, 'score_changed');
    });

    test('a long message is refused', () async {
      final answer = await review(1, message: 'x' * 501);
      await expectRefused(answer, 400, 'validation_failed');
      expect(
        ((answer.$2['field_errors']! as List).single as Map)['field'],
        'message',
      );
      expect((await review(1, message: 'x' * 500)).$1, 201);
    });
  });

  group('the gate', () {
    test('review_requests_enabled off refuses with its own code', () async {
      await open(reviews: false);
      await submit(1, 1);
      final answer = await review(1);
      expect(answer.$1, 409);
      expect(code(answer), 'review_requests_disabled');
      expect(await reviewsOf(1, 1), isEmpty);

      final state = await call('GET', '/rounds/1/review', 1);
      expect(state.$1, 200);
      expect(state.$2['available'], isFalse);
      expect(state.$2['unavailable_code'], 'review_requests_disabled');
    });

    test('a locked score takes the request and stays locked', () async {
      await open();
      await submit(1, 1);
      await lockRoute('lock', 'score');
      final state = await call('GET', '/rounds/1/review', 1);
      expect(state.$2['available'], isTrue);
      expect(state.$2['locked'], isTrue);
      expect(state.$2['unavailable_code'], isNull);

      final answer = await review(1);
      expect(answer.$1, 201, reason: '${answer.$2}');
      expect((await reviewsOf(1, 1)).single.isOpen, isTrue);
      expect((await placeholderOf(1, 1)).isLocked, isTrue);
      final after = await call('GET', '/rounds/1/review', 1);
      expect(after.$2['locked'], isTrue);
    });

    test('a locked group or round takes the request too', () async {
      await open();
      await submit(1, 1);
      await submit(2, 1);
      await lockRoute('lock', 'group');
      expect((await review(1)).$1, 201);
      await lockRoute('unlock', 'group');
      await lockRoute('lock', 'round');
      final state = await call('GET', '/rounds/1/review', 2);
      expect(state.$2['available'], isTrue);
      expect(state.$2['locked'], isTrue);
      expect((await review(1, session: 2, mutation: 'r-2')).$1, 201);
    });

    test('an unlocked score reads as not locked', () async {
      await open();
      await submit(1, 1);
      final state = await call('GET', '/rounds/1/review', 1);
      expect(state.$2['locked'], isFalse);
    });

    test('a score the director made official is closed', () async {
      await open();
      await submit(1, 1);
      final slot = await placeholderOf(1, 1);
      await scores.promoteSubmission(
        core.Id.parse(_contestId),
        slot.assignmentId,
        sourceAttemptId: slot.currentAttemptId!,
        expectedScoreRevision: 1,
        actorId: api.director,
        metadata: director('promote-1'),
      );
      final answer = await review(1, base: 2);
      expect(answer.$1, 409);
      expect(code(answer), 'review_closed');
      final state = await call('GET', '/rounds/1/review', 1);
      expect(state.$2['available'], isFalse);
      expect(state.$2['unavailable_code'], 'review_closed');
    });

    test(
      'a retry of an accepted request is answered after scoring closes',
      () async {
        await open();
        await submit(1, 1);
        final first = await review(1);
        expect(first.$1, 201);
        await contestAction('closeScoring');
        final again = await review(1);
        expect(again.$1, 200, reason: '${again.$2}');
        expect(
          (again.$2['review']! as Map)['id'],
          (first.$2['review']! as Map)['id'],
        );
        // A new request is still refused.
        expect(code(await review(1, mutation: 'r-2')), 'scoring_closed');
        await contestAction('lock');
        expect((await review(1)).$1, 200);
      },
    );

    test(
      'a retired pilot takes no new review but keeps what was accepted',
      () async {
        await open();
        await submit(1, 1);
        await submit(2, 1);
        final first = await review(1);
        expect(first.$1, 201);
        // Both retire from round 2; round 1 is still a scored, eligible flight.
        for (final pilot in [1, 2]) {
          final retire = await call(
            'POST',
            '/retirement',
            pilot,
            body: {'client_mutation_id': 'retire-$pilot'},
          );
          expect(retire.$1, anyOf(200, 201), reason: '${retire.$2}');
        }

        final state = await call('GET', '/rounds/1/review', 2);
        expect(state.$2['available'], isFalse);
        expect(state.$2['unavailable_code'], 'pilot_retired');
        expect(state.$2['components'], _score);
        final answer = await review(1, session: 2, mutation: 'r-2');
        expect(answer.$1, 409);
        expect(code(answer), 'pilot_retired');
        expect(await reviewsOf(1, 2), isEmpty);
        expect(
          (await placeholderOf(1, 2)).state,
          core.ScorePlaceholderState.submitted,
        );

        // The request accepted before retiring stays readable and repeatable.
        final again = await review(1);
        expect(again.$1, 200);
        final old = await call('GET', '/rounds/1/review', 1);
        expect((old.$2['review']! as Map)['status'], 'submitted');
      },
    );

    test('a retirement committed after the session was read still refuses', () async {
      await open();
      await submit(1, 1);
      await submit(2, 1);
      // Read the access before the pilot retires, as a request in flight does.
      final stale = await service.authorize(tokens[2]!);
      final retire = await call(
        'POST',
        '/retirement',
        2,
        body: {'client_mutation_id': 'retire-2'},
      );
      expect(retire.$1, anyOf(200, 201), reason: '${retire.$2}');
      await expectLater(
        core.ReviewService(repository).request(
          stale,
          1,
          clientMutationId: 'stale-1',
          baseScoreRevision: 1,
          components: _score,
        ),
        throwsA(
          isA<core.ContestStateError>().having(
            (e) => e.code,
            'code',
            'pilot_retired',
          ),
        ),
      );
      expect(await reviewsOf(1, 2), isEmpty);
    });

    test('a contest closed to participants refuses the request', () async {
      await open();
      await submit(1, 1);
      await contestAction('closeScoring');
      final answer = await review(1);
      expect(answer.$1, 409);
      expect(code(answer), 'scoring_closed');
      expect(await reviewsOf(1, 1), isEmpty);
    });
  });

  group('reading the state', () {
    setUp(() => open());

    test('a flight without a score is not available', () async {
      final state = await call('GET', '/rounds/1/review', 1);
      expect(state.$1, 200);
      expect(state.$2['available'], isFalse);
      expect(state.$2['unavailable_code'], 'review_not_available');
      expect(state.$2['score_revision'], 0);
      expect(state.$2['review'], isNull);
    });

    test('a scored flight starts the form from the score', () async {
      await submit(1, 1);
      final state = await call('GET', '/rounds/1/review', 1);
      expect(state.$2['available'], isTrue);
      expect(state.$2['score_revision'], 1);
      expect(state.$2['components'], _score);
      expect(state.$2['review'], isNull);
    });

    test('a pending request shows with its reason to wait', () async {
      await submit(1, 1);
      await review(1, message: 'Please check.');
      final state = await call('GET', '/rounds/1/review', 1);
      expect(state.$2['available'], isFalse);
      expect(state.$2['unavailable_code'], 'review_already_open');
      final dto = state.$2['review']! as Map;
      expect(dto['status'], 'submitted');
      expect(dto['message'], 'Please check.');
    });
  });

  group('a helper', () {
    setUp(() => open());

    test('requests a review for a pilot of the team', () async {
      await submit(1, 1);
      final path = '/pilots/${_participationId(1)}';
      final answer = await review(
        1,
        session: _helper,
        pilotPath: path,
        mutation: 'h-1',
      );
      expect(answer.$1, 201, reason: '${answer.$2}');
      expect((answer.$2['review']! as Map)['requested_by'], 'helper');
      final stored = (await reviewsOf(1, 1)).single;
      expect(stored.requesterKind, core.ReviewRequesterKind.guestHelper);
      expect(stored.invitationId, isNotNull);

      // The pilot sees the helper's request pending and cannot add another.
      final state = await call('GET', '/rounds/1/review', 1);
      expect(state.$2['unavailable_code'], 'review_already_open');
      expect((state.$2['review']! as Map)['requested_by'], 'helper');
      expect(code(await review(1, mutation: 'p-1')), 'review_already_open');

      final events = await repository.auditEventRepository.listForContest(
        core.Id.parse(_contestId),
        action: core.AuditAction.scoreReview,
      );
      expect(events.single.reason, endsWith('by helper'));
      expect(events.single.authority, core.Authority.helper);
    });

    test('cannot reach a pilot outside the team', () async {
      await submit(3, 1);
      final answer = await review(
        1,
        session: _helper,
        pilotPath: '/pilots/${_participationId(3)}',
        mutation: 'h-2',
      );
      expect(answer.$1, 404);
      expect(await reviewsOf(1, 3), isEmpty);
    });
  });

  group('automatic officialization', () {
    test('holds the reviewed score and accepts the rest', () async {
      await open(policy: 'EndOfRound');
      await submit(1, 1);
      expect((await review(1)).$1, 201);
      await submit(2, 1);
      await submit(3, 1);

      Future<core.OfficialScore?> officialOf(int pilot) async => repository
          .officialScoreRepository
          .currentForPlaceholder((await placeholderOf(1, pilot)).id);
      expect(await officialOf(2), isNotNull);
      expect(await officialOf(3), isNotNull);
      expect(await officialOf(1), isNull);
      expect(
        (await placeholderOf(1, 1)).state,
        core.ScorePlaceholderState.inReview,
      );
      expect((await reviewsOf(1, 1)).single.isOpen, isTrue);
    });

    test('an automatically accepted score can be reviewed', () async {
      await open(policy: 'EndOfRound');
      await submit(1, 1);
      await submit(2, 1);
      await submit(3, 1);
      final official = await repository.officialScoreRepository
          .currentForPlaceholder((await placeholderOf(1, 1)).id);
      expect(official?.selectionOrigin, core.SelectionOrigin.automatic);

      final state = await call('GET', '/rounds/1/review', 1);
      expect(state.$2['available'], isTrue);
      final base = state.$2['score_revision']! as int;
      final answer = await review(1, base: base);
      expect(answer.$1, 201, reason: '${answer.$2}');

      // The accepted score keeps standing; the request waits beside it.
      final still = await repository.officialScoreRepository
          .currentForPlaceholder((await placeholderOf(1, 1)).id);
      expect(still, official);
      expect(
        (await placeholderOf(1, 1)).state,
        core.ScorePlaceholderState.inReview,
      );
    });
  });

  group('after the first request', () {
    Future<core.ReviewRequest> onlyReview(int round, int pilot) async =>
        (await reviewsOf(round, pilot)).single;

    test(
      'closed participant scoring shows in the state, with the review',
      () async {
        await open();
        await submit(1, 1);
        await review(1, message: 'Please check.');
        await contestAction('closeScoring');
        final state = await call('GET', '/rounds/1/review', 1);
        expect(state.$1, 200);
        expect(state.$2['available'], isFalse);
        expect(state.$2['unavailable_code'], 'scoring_closed');
        expect(state.$2['score_revision'], 1);
        expect(state.$2['components'], _score);
        expect((state.$2['review']! as Map)['status'], 'submitted');
      },
    );

    test('a locked group keeps the score and review visible', () async {
      await open();
      await submit(1, 1);
      await review(1);
      final group = (await repository.roundGroupRepository.listForRound(
        core.Id.parse(rounds[0]['id']! as String),
      )).single;
      await repository.roundGroupRepository.save(
        core.RoundGroup(
          id: group.id,
          contestId: group.contestId,
          roundId: group.roundId,
          groupNumber: group.groupNumber,
          status: core.GroupStatus.locked,
          lockedBy: api.director,
          lockedAt: DateTime.now().toUtc(),
          revision: group.revision,
        ),
        metadata: director('lock-group'),
      );
      final state = await call('GET', '/rounds/1/review', 1);
      expect(state.$1, 200, reason: '${state.$2}');
      expect(state.$2['available'], isFalse);
      expect(state.$2['score_revision'], 1);
      expect(state.$2['components'], _score);
      expect((state.$2['review']! as Map)['status'], 'submitted');
      expect(state.$2['unavailable_code'], 'review_already_open');
      expect(state.$2['locked'], isTrue);
    });

    test('a director correction closes the open review', () async {
      await open();
      await submit(1, 1);
      await review(1);
      final slot = await placeholderOf(1, 1);
      await scores.enterOfficialScore(
        core.Id.parse(_contestId),
        slot.assignmentId,
        clientMutationId: 'fix-1',
        baseScoreRevision: slot.scoreRevision,
        components: _proposal,
        reason: 'Checked the log',
        actorId: api.director,
        metadata: director('fix-1'),
      );
      expect(
        (await onlyReview(1, 1)).state,
        core.ReviewRequestState.superseded,
      );
      expect(
        (await placeholderOf(1, 1)).state,
        core.ScorePlaceholderState.official,
      );
      final state = await call('GET', '/rounds/1/review', 1);
      expect(state.$2['unavailable_code'], 'review_closed');
      expect((state.$2['review']! as Map)['status'], 'superseded');
      final events = await repository.auditEventRepository.listForContest(
        core.Id.parse(_contestId),
        action: core.AuditAction.scoreReview,
      );
      expect(events, hasLength(2));

      // The corrected score and the closed review share one sync aggregate,
      // so a pull page never separates them.
      final rows = await api.database
          .customSelect(
            'SELECT entity_type, aggregate_id FROM mutation_records '
            "WHERE entity_type IN ('OfficialScore', 'ReviewRequest') "
            "AND authority = 'Director'",
          )
          .get();
      final byType = {
        for (final row in rows)
          row.read<String>('entity_type'): row.read<String?>('aggregate_id'),
      };
      expect(byType['OfficialScore'], isNotNull);
      expect(byType['ReviewRequest'], byType['OfficialScore']);
    });

    test('a bulk director entry closes the open review', () async {
      await open();
      await submit(1, 1);
      await review(1);
      final slot = await placeholderOf(1, 1);
      final outcomes = await scores.enterOfficialScores(
        core.Id.parse(_contestId),
        [
          core.BulkScoreEntry(
            assignmentId: slot.assignmentId,
            clientMutationId: 'bulk-1',
            baseScoreRevision: slot.scoreRevision,
            components: _proposal,
            reason: 'Checked the log',
          ),
        ],
        actorId: api.director,
        metadata: director('bulk-1'),
      );
      expect(outcomes, hasLength(1));
      expect(
        (await onlyReview(1, 1)).state,
        core.ReviewRequestState.superseded,
      );
      expect(
        (await placeholderOf(1, 1)).state,
        core.ScorePlaceholderState.official,
      );
    });

    test('confirming an accepted score returns the slot to official', () async {
      await open(policy: 'EndOfRound');
      await submit(1, 1);
      await submit(2, 1);
      await submit(3, 1);
      await review(1, base: (await placeholderOf(1, 1)).scoreRevision);
      final slot = await placeholderOf(1, 1);
      expect(slot.state, core.ScorePlaceholderState.inReview);
      await scores.promoteSubmission(
        core.Id.parse(_contestId),
        slot.assignmentId,
        sourceAttemptId: slot.currentAttemptId!,
        expectedScoreRevision: slot.scoreRevision,
        actorId: api.director,
        metadata: director('confirm-1'),
      );
      expect(
        (await onlyReview(1, 1)).state,
        core.ReviewRequestState.superseded,
      );
      expect(
        (await placeholderOf(1, 1)).state,
        core.ScorePlaceholderState.official,
      );
      final state = await call('GET', '/rounds/1/review', 1);
      expect(state.$2['unavailable_code'], 'review_closed');
    });
  });

  test('a retry is answered for a late add credited to an earlier round', () async {
    await open(groups: 2);
    await api.expectOk(
      'POST',
      '/participants',
      status: 201,
      body: {'id': _profileId(5), 'first_name': 'Late', 'last_name': 'X'},
    );
    await api.expectOk(
      'POST',
      '/contests/$_contestId/participations',
      status: 201,
      body: {
        'id': _participationId(5),
        'participant_profile_id': _profileId(5),
        'role_id': core.SystemRoles.pilotId.value,
      },
    );
    await api.expectOk(
      'POST',
      '/contests/$_contestId/matrix/late-adds',
      status: 201,
      body: {
        'id': '019c0000-0000-7000-8000-000000000a01',
        'contest_participation_id': _participationId(5),
        'scheduled_round_id': rounds[1]['id'],
        'credited_round_id': rounds[0]['id'],
        'group': 1,
        'reason': 'Joined late',
      },
    );
    matrixRevision =
        (await repository.matrixRevisionRepository.latestForContest(
          core.Id.parse(_contestId),
        ))!.revisionNumber;
    final issued = await service.issue(
      contestId: core.Id.parse(_contestId),
      participationId: core.Id.parse(_participationId(5)),
      issuedBy: api.director,
      clientMutationId: 'issue-5',
    );
    tokens[5] = (await service.resolve(issued.credential)).sessionToken;

    expect((await submit(5, 1)).$1, 201);
    final first = await review(1, session: 5);
    expect(first.$1, 201, reason: '${first.$2}');
    final again = await review(1, session: 5);
    expect(again.$1, 200, reason: '${again.$2}');
    expect(
      (again.$2['review']! as Map)['id'],
      (first.$2['review']! as Map)['id'],
    );

    // A director move replaces the flight with a new assignment; the retry is
    // still the request that was accepted.
    final slot = (await repository.scorePlaceholderRepository.findForAssignment(
      core.Id.parse('019c0000-0000-7000-8000-000000000a01'),
    ))!;
    await api.expectOk(
      'POST',
      '/contests/$_contestId/matrix/assignments/${slot.assignmentId.value}/moves',
      status: 201,
      body: {
        'id': '019c0000-0000-7000-8000-000000000a02',
        'group': 1,
        'reason': 'Moved to group 1',
        'expected_score_revision': slot.scoreRevision,
      },
    );
    final moved = await review(1, session: 5);
    expect(moved.$1, 200, reason: '${moved.$2}');
    expect(
      (moved.$2['review']! as Map)['id'],
      (first.$2['review']! as Map)['id'],
    );
    // The move replaced the score the review was made on, so it is closed.
    expect((moved.$2['review']! as Map)['status'], 'superseded');
    expect(
      (await repository.reviewRequestRepository.listForScorePlaceholder(
        slot.id,
      )).single.state,
      core.ReviewRequestState.superseded,
    );
  });
}

import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:soar_score_api_handlers/soar_score_api_handlers.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:soar_score_server/handler.dart';
import 'package:test/test.dart';

import 'gated_repository.dart';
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

/// A director's decision on score review requests over a real database
/// (#1172), the way the contest app calls it.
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
  late core.InvitationService service;
  // Whether the next automatic acceptance pass fails (one pass, then it works).
  var failAcceptancePass = false;
  // Whether recalculations after a request do nothing (a crash between a
  // score's commit and its recalculation).
  var skipRecalculation = false;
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
    repository = GatedRepository(api.database);
    failAcceptancePass = false;
    skipRecalculation = false;
    service = core.InvitationService(
      repository,
      core.InvitationCodec.fromText(_secret),
    );
    handler = createServerHandler(
      api.database,
      authMiddleware: fixedPrincipal(Principal(accountId: api.director)),
      invitationSecret: _secret,
      repository: repository,
      recalculation: _SkippableRecalculation(
        core.ResultsService(repository),
        skip: () => skipRecalculation,
        officialize: (contestId) async {
          if (failAcceptancePass) {
            failAcceptancePass = false;
            throw StateError('injected failure of the acceptance pass');
          }
          return core.ScoresService(repository)
              .officializeAndRecalculate(contestId);
        },
      ),
    );
    api.useHandler(handler);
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

  Future<core.ScorePlaceholder> placeholderOf(int round, int pilot) async =>
      (await repository.scorePlaceholderRepository.findForAssignment(
        core.Id.parse(assignmentOf(round, pilot)['id']! as String),
      ))!;

  Future<List<core.ReviewRequest>> reviewsOf(int round, int pilot) async =>
      repository.reviewRequestRepository.listForScorePlaceholder(
        (await placeholderOf(round, pilot)).id,
      );

  String reviewPath(String id) => '/contests/$_contestId/reviews/$id/decision';

  Future<SliceResponse> decide(
    core.ReviewRequest stored,
    String decision, {
    String? message,
  }) => api.send(
    'POST',
    reviewPath(stored.id.value),
    body: {'decision': decision, 'message': ?message},
  );

  /// Locks or unlocks through the lock route, as the contest app does.
  Future<void> setLock(
    String action,
    String scope,
    int round,
    int pilot,
  ) async {
    final assignment = assignmentOf(round, pilot);
    final answer = await api.send(
      'POST',
      '/contests/$_contestId/locks',
      body: {
        'action': action,
        'scope': scope,
        if (scope == 'score') 'assignment_id': assignment['id'],
        if (scope != 'score') 'round_id': rounds[round - 1]['id'],
        if (scope == 'group') 'group': assignment['group'],
      },
    );
    expect(answer.status, 200, reason: '${answer.body}');
  }

  Future<core.ReviewRequest> onlyReview(int round, int pilot) async =>
      (await reviewsOf(round, pilot)).single;

  Future<core.OfficialScore?> officialOf(int round, int pilot) async =>
      repository.officialScoreRepository.currentForPlaceholder(
        (await placeholderOf(round, pilot)).id,
      );

  String errorCode(SliceResponse response) =>
      (response.body['error']! as Map)['code']! as String;

  Future<int> auditCount(String prefix) async =>
      (await repository.auditEventRepository.listForContest(
        core.Id.parse(_contestId),
        action: core.AuditAction.scoreReview,
      )).where((e) => e.reason?.startsWith(prefix) ?? false).length;

  group('the open reviews', () {
    setUp(() => open());

    test('list the proposal beside the score that stands', () async {
      await submit(2, 1);
      await submit(1, 1);
      await review(1, session: 2, mutation: 'a');
      await review(1, mutation: 'b', message: 'Timer misread');
      final body = await api.expectOk('GET', '/contests/$_contestId/reviews');
      final list = (body['reviews']! as List).cast<Map<String, Object?>>();
      expect(list, hasLength(2));
      // By pilot number within the group.
      expect(list.map((r) => r['pilot_number']), [1, 2]);
      final first = list.first;
      expect(first['round'], 1);
      expect(first['requested_by'], 'pilot');
      expect(first['message'], 'Timer misread');
      expect(first['proposed_components'], _proposal);
      expect(first['current_components'], _score);
      expect(first['score_revision'], 1);
      expect(first['base_score_revision'], 1);
      expect(first['stale'], isFalse);
    });

    test('say when the score, its group or its round is locked', () async {
      await submit(1, 1);
      await review(1);
      Future<Object?> locked() async {
        final body = await api.expectOk('GET', '/contests/$_contestId/reviews');
        return (body['reviews']! as List)
            .cast<Map<String, Object?>>()
            .single['locked'];
      }

      expect(await locked(), isFalse);
      for (final scope in ['score', 'group', 'round']) {
        await setLock('lock', scope, 1, 1);
        expect(await locked(), isTrue, reason: scope);
        await setLock('unlock', scope, 1, 1);
        expect(await locked(), isFalse, reason: 'after unlocking the $scope');
      }
    });

    test('leave out a decided review', () async {
      await submit(1, 1);
      await review(1);
      final stored = await onlyReview(1, 1);
      expect((await decide(stored, 'reject')).status, 201);
      final body = await api.expectOk('GET', '/contests/$_contestId/reviews');
      expect(body['reviews'], isEmpty);
    });

    test('need the contest director', () async {
      await submit(1, 1);
      await review(1);
      final stored = await onlyReview(1, 1);
      final outsider = core.Id.create();
      await api.expectForeignDenied(
        outsider,
        'GET',
        '/contests/$_contestId/reviews',
      );
      await api.expectForeignDenied(
        outsider,
        'POST',
        reviewPath(stored.id.value),
        body: {'decision': 'approve'},
      );
      expect((await onlyReview(1, 1)).isOpen, isTrue);
    });
  });

  group('approving', () {
    setUp(() => open());

    test('makes the proposal the official score', () async {
      await submit(1, 1);
      await review(1, message: 'I misread the timer.');
      final stored = await onlyReview(1, 1);

      final answer = await decide(stored, 'approve');
      expect(answer.status, 201, reason: '${answer.body}');
      expect(answer.body['state'], 'Approved');
      expect(answer.body['replayed'], isFalse);
      expect(answer.body['score_revision'], 2);

      final official = (await officialOf(1, 1))!;
      expect(official.components, _proposal);
      expect(official.selectionOrigin, core.SelectionOrigin.reviewDecision);
      expect(official.scoreRevision, 2);
      expect(official.setBy, api.director);
      expect(answer.body['official_score_id'], official.id.value);

      final attempt = (await repository.scoreAttemptRepository.findById(
        official.scoreAttemptId,
      ))!;
      expect(attempt.authority, core.Authority.director);
      expect(attempt.rawComponents, _proposal);

      final placeholder = await placeholderOf(1, 1);
      expect(placeholder.state, core.ScorePlaceholderState.official);
      expect(placeholder.scoreRevision, 2);
      expect(placeholder.currentAttemptId, attempt.id);

      final decided = await onlyReview(1, 1);
      expect(decided.state, core.ReviewRequestState.approved);
      expect(decided.resultingAttemptId, attempt.id);
      expect(decided.decisionActorId, api.director);
      expect(await auditCount('review approved: '), 1);
    });

    test('is idempotent and a different decision is refused', () async {
      await submit(1, 1);
      await review(1);
      final stored = await onlyReview(1, 1);
      await decide(stored, 'approve');

      final again = await decide(stored, 'approve');
      expect(again.status, 200);
      expect(again.body['replayed'], isTrue);
      expect(again.body['state'], 'Approved');
      expect((await officialOf(1, 1))!.scoreRevision, 2);
      expect(await auditCount('review approved: '), 1);

      final other = await decide(stored, 'reject');
      expect(other.status, 409);
      expect(errorCode(other), 'review_decided');
      expect((await officialOf(1, 1))!.components, _proposal);
    });

    test('replaces an automatically accepted score', () async {
      await api.close();
      await open(policy: 'EndOfRound');
      await submit(1, 1);
      await submit(2, 1);
      await submit(3, 1);
      final base = (await placeholderOf(1, 1)).scoreRevision;
      expect((await review(1, base: base)).$1, 201);
      final stored = await onlyReview(1, 1);

      expect((await decide(stored, 'approve')).status, 201);
      final official = (await officialOf(1, 1))!;
      expect(official.components, _proposal);
      expect(official.scoreRevision, base + 1);
      expect(official.selectionOrigin, core.SelectionOrigin.reviewDecision);
      // The participant can no longer review a decided score.
      final again = await review(1, mutation: 'r-2', base: base + 1);
      expect(again.$1, 409);
      expect(code(again), 'review_closed');
    });

    test('is refused on a locked score, group or round', () async {
      await submit(1, 1);
      await review(1);
      final stored = await onlyReview(1, 1);
      for (final (scope, expected) in [
        ('score', 'score_locked'),
        ('group', 'group_locked'),
        ('round', 'round_locked'),
      ]) {
        await setLock('lock', scope, 1, 1);
        final answer = await decide(stored, 'approve');
        expect(answer.status, 409, reason: scope);
        expect(errorCode(answer), expected, reason: scope);
        expect((await onlyReview(1, 1)).isOpen, isTrue, reason: scope);
        await setLock('unlock', scope, 1, 1);
      }
    });

    test('works after lock, request, unlock and lock again', () async {
      await submit(1, 1);
      await setLock('lock', 'score', 1, 1);
      // The pilot can still ask; the lock stays as it is.
      final asked = await review(1);
      expect(asked.$1, 201, reason: '${asked.$2}');
      expect((await placeholderOf(1, 1)).isLocked, isTrue);
      final stored = await onlyReview(1, 1);

      expect(errorCode(await decide(stored, 'approve')), 'score_locked');
      await setLock('unlock', 'score', 1, 1);
      expect((await decide(stored, 'approve')).status, 201);
      await setLock('lock', 'score', 1, 1);

      final official = (await officialOf(1, 1))!;
      expect(official.components, _proposal);
      expect((await placeholderOf(1, 1)).isLocked, isTrue);
    });

    test('is refused in a completed contest', () async {
      await submit(1, 1);
      await review(1);
      final stored = await onlyReview(1, 1);
      await contestAction('closeScoring');
      await contestAction('complete');
      final answer = await decide(stored, 'approve');
      expect(answer.status, 409);
      expect((await onlyReview(1, 1)).isOpen, isTrue);
    });
  });

  group('rejecting', () {
    setUp(() => open());

    test('works on a locked score and leaves the lock', () async {
      await submit(1, 1);
      await review(1);
      final stored = await onlyReview(1, 1);
      await setLock('lock', 'score', 1, 1);
      await setLock('lock', 'round', 1, 1);

      final answer = await decide(stored, 'reject', message: 'Log shows 540.');
      expect(answer.status, 201, reason: '${answer.body}');
      expect(answer.body['state'], 'Rejected');
      final placeholder = await placeholderOf(1, 1);
      expect(placeholder.isLocked, isTrue);
      expect((await officialOf(1, 1))!.components, _score);
    });

    test('makes a waiting submission official as it is', () async {
      await submit(1, 1);
      await review(1);
      final stored = await onlyReview(1, 1);

      final answer = await decide(stored, 'reject', message: 'Log shows 540.');
      expect(answer.status, 201, reason: '${answer.body}');
      expect(answer.body['state'], 'Rejected');
      expect(answer.body['decision_message'], 'Log shows 540.');

      final official = (await officialOf(1, 1))!;
      expect(official.components, _score);
      expect(official.selectionOrigin, core.SelectionOrigin.reviewDecision);
      expect(official.scoreRevision, 2);
      final placeholder = await placeholderOf(1, 1);
      expect(placeholder.state, core.ScorePlaceholderState.official);
      expect(placeholder.isReviewClosed(official), isTrue);
      expect(await auditCount('review rejected: '), 1);
      expect(
        (await repository.auditEventRepository.listForContest(
          core.Id.parse(_contestId),
          action: core.AuditAction.scoreReview,
        )).any((e) => e.reason!.endsWith('; Log shows 540.')),
        isTrue,
      );
    });

    test('shows the pilot the message', () async {
      await submit(1, 1);
      await review(1);
      await decide(await onlyReview(1, 1), 'reject', message: 'Log shows 540.');
      final state = await call('GET', '/rounds/1/review', 1);
      final dto = state.$2['review']! as Map;
      expect(dto['status'], 'rejected');
      expect(dto['decision_message'], 'Log shows 540.');
      expect(state.$2['available'], isFalse);
      expect(state.$2['unavailable_code'], 'review_closed');
    });

    test('only closes review of an accepted score', () async {
      await api.close();
      await open(policy: 'EndOfRound');
      await submit(1, 1);
      await submit(2, 1);
      await submit(3, 1);
      final before = (await officialOf(1, 1))!;
      await review(1, base: before.scoreRevision);
      final stored = await onlyReview(1, 1);

      final answer = await decide(stored, 'reject');
      expect(answer.status, 201);
      expect(answer.body['official_score_id'], isNull);
      expect(await officialOf(1, 1), before);
      final placeholder = await placeholderOf(1, 1);
      expect(placeholder.state, core.ScorePlaceholderState.official);
      expect(placeholder.scoreRevision, before.scoreRevision);
      expect(placeholder.reviewClosedScoreRevision, before.scoreRevision);
      expect(placeholder.isReviewClosed(before), isTrue);
      final again = await review(
        1,
        mutation: 'r-2',
        base: before.scoreRevision,
      );
      expect(code(again), 'review_closed');
    });

    test('is idempotent', () async {
      await submit(1, 1);
      await review(1);
      final stored = await onlyReview(1, 1);
      await decide(stored, 'reject', message: 'No.');
      final again = await decide(stored, 'reject', message: 'No.');
      expect(again.status, 200);
      expect(again.body['replayed'], isTrue);
      expect(again.body['decision_message'], 'No.');
      expect((await officialOf(1, 1))!.scoreRevision, 2);
      expect(await auditCount('review rejected: '), 1);
    });

    test('refuses a message over 500 characters', () async {
      await submit(1, 1);
      await review(1);
      final stored = await onlyReview(1, 1);
      final answer = await decide(stored, 'reject', message: 'x' * 501);
      expect(answer.status, 400);
      expect((await onlyReview(1, 1)).isOpen, isTrue);
    });
  });

  group('a stale review', () {
    setUp(() => open());

    /// The pilot resubmits while the review waits, which moves the score.
    Future<void> moveScore() async {
      final placeholder = await placeholderOf(1, 1);
      final attempt = (await repository.scoreAttemptRepository.findById(
        placeholder.currentAttemptId!,
      ))!;
      await repository.scorePlaceholderRepository.save(
        core.ScorePlaceholder(
          id: placeholder.id,
          contestId: placeholder.contestId,
          contestParticipationId: placeholder.contestParticipationId,
          assignmentId: placeholder.assignmentId,
          state: placeholder.state,
          scoreRevision: placeholder.scoreRevision + 1,
          currentAttemptId: attempt.id,
          revision: placeholder.revision,
        ),
        metadata: director('move-1'),
      );
    }

    test('can only be superseded', () async {
      await submit(1, 1);
      await review(1);
      final stored = await onlyReview(1, 1);
      await moveScore();

      final listed = await api.expectOk('GET', '/contests/$_contestId/reviews');
      expect(((listed['reviews']! as List).single as Map)['stale'], isTrue);

      for (final decision in ['approve', 'reject']) {
        final refused = await decide(stored, decision);
        expect(refused.status, 409);
        expect(errorCode(refused), 'review_stale');
      }
      expect((await onlyReview(1, 1)).isOpen, isTrue);
      expect(await officialOf(1, 1), isNull);

      final answer = await decide(stored, 'supersede');
      expect(answer.status, 201, reason: '${answer.body}');
      expect(answer.body['state'], 'Superseded');
      expect(answer.body['decision_message'], isNull);
      expect(
        (await onlyReview(1, 1)).state,
        core.ReviewRequestState.superseded,
      );
      expect(await officialOf(1, 1), isNull);
      expect(
        (await placeholderOf(1, 1)).state,
        core.ScorePlaceholderState.submitted,
      );
      expect(await auditCount('review superseded: '), 1);
    });
  });

  group('superseding', () {
    setUp(() => open());

    test('works on a locked score and leaves the lock', () async {
      await submit(1, 1);
      await review(1);
      final stored = await onlyReview(1, 1);
      await setLock('lock', 'score', 1, 1);
      await setLock('lock', 'group', 1, 1);

      final answer = await decide(stored, 'supersede');
      expect(answer.status, 201, reason: '${answer.body}');
      expect((await placeholderOf(1, 1)).isLocked, isTrue);
      expect(await officialOf(1, 1), isNull);
    });

    test('closes a current review without a score change', () async {
      await submit(1, 1);
      await review(1);
      final stored = await onlyReview(1, 1);
      final answer = await decide(stored, 'supersede');
      expect(answer.status, 201);
      expect(await officialOf(1, 1), isNull);
      final placeholder = await placeholderOf(1, 1);
      expect(placeholder.state, core.ScorePlaceholderState.submitted);
      expect(placeholder.hasReviewClosure, isFalse);
      // The pilot can ask again.
      final next = await review(1, mutation: 'r-2');
      expect(next.$1, 201, reason: '${next.$2}');
      final repeat = await decide(stored, 'supersede');
      expect(repeat.status, 200);
      expect(repeat.body['replayed'], isTrue);
    });
  });

  group('a director entry', () {
    setUp(() => open());

    test('still supersedes an open review', () async {
      await submit(1, 1);
      await review(1);
      final placeholder = await placeholderOf(1, 1);
      final answer = await api.send(
        'POST',
        '/contests/$_contestId/assignments/${placeholder.assignmentId.value}/scores',
        body: {
          'client_mutation_id': 'dir-1',
          'base_score_revision': placeholder.scoreRevision,
          'components': _proposal,
          'reason': 'Corrected at the field',
        },
      );
      expect(answer.status, 201, reason: '${answer.body}');
      final stored = await onlyReview(1, 1);
      expect(stored.state, core.ReviewRequestState.superseded);
      final repeat = await decide(stored, 'approve');
      expect(repeat.status, 409);
      expect(errorCode(repeat), 'review_decided');
    });
  });

  group('public results', () {
    test('keep the original score while a review waits', () async {
      await open(policy: 'EndOfRound');
      await submit(1, 1);
      await submit(2, 1);
      await submit(3, 1);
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
      final path = '/publications/${published['publication_id']}';
      Future<List<Object?>> publicScore() async {
        final scores = ((await api.publicGet(path)).body['scores']! as List)
            .cast<Map<String, Object?>>();
        return [for (final s in scores) jsonEncode(s)];
      }

      final original = await publicScore();
      final base = (await placeholderOf(1, 1)).scoreRevision;
      expect((await review(1, base: base)).$1, 201);
      expect(
        await publicScore(),
        original,
        reason: 'a request changes nothing',
      );

      expect((await decide(await onlyReview(1, 1), 'approve')).status, 201);
      expect(
        await publicScore(),
        isNot(original),
        reason: 'the decision republishes the changed score',
      );
    });
  });

  group('when the official score arrives ahead of the placeholder', () {
    setUp(() => open());

    Future<core.ReviewRequest> aheadOfSlot() async {
      expect((await submit(1, 1)).$1, 201);
      final submitted = await placeholderOf(1, 1);
      expect((await review(1, base: submitted.scoreRevision)).$1, 201);
      final slot = await placeholderOf(1, 1);
      final attempt = (await repository.scoreAttemptRepository.findById(
        slot.currentAttemptId!,
      ))!;
      // The official row arrives before its placeholder update.
      await repository.officialScoreRepository.append(
        core.OfficialScore(
          id: core.Id.parse('019c0000-0000-7000-8000-000000009851'),
          contestId: slot.contestId,
          scorePlaceholderId: slot.id,
          scoreAttemptId: attempt.id,
          scoreRevision: slot.scoreRevision + 1,
          components: attempt.rawComponents,
          setAt: DateTime.utc(2026, 10, 17, 17),
          setBy: api.director,
          reason: 'test: official score arrived before placeholder',
        ),
        metadata: director('official-ahead'),
      );
      return onlyReview(1, 1);
    }

    for (final outcome in ['approve', 'reject', 'supersede']) {
      test('$outcome returns score_changed without writing', () async {
        final pending = await aheadOfSlot();
        final slot = await placeholderOf(1, 1);
        final officials = repository.officialScoreRepository;
        final beforeOfficials = await officials.listForPlaceholder(slot.id);
        final beforeAudits = await auditCount('review ');

        final answer = await decide(pending, outcome);
        expect(answer.status, 409, reason: '${answer.body}');
        expect(errorCode(answer), 'score_changed');
        expect((await onlyReview(1, 1)).isOpen, isTrue);
        expect(await placeholderOf(1, 1), slot);
        expect(await officials.listForPlaceholder(slot.id), beforeOfficials);
        expect(await auditCount('review '), beforeAudits);
      });
    }

    test('once the slot catches up the request is stale', () async {
      final pending = await aheadOfSlot();
      final slot = await placeholderOf(1, 1);
      await repository.scorePlaceholderRepository.save(
        core.ScorePlaceholder(
          id: slot.id,
          contestId: slot.contestId,
          contestParticipationId: slot.contestParticipationId,
          assignmentId: slot.assignmentId,
          state: core.ScorePlaceholderState.official,
          scoreRevision: slot.scoreRevision + 1,
          currentAttemptId: slot.currentAttemptId,
          revision: slot.revision,
        ),
        metadata: director('catch-up'),
      );
      final standing = (await officialOf(1, 1))!;
      for (final outcome in ['approve', 'reject']) {
        final refused = await decide(pending, outcome);
        expect(errorCode(refused), 'review_stale');
      }
      expect((await decide(pending, 'supersede')).status, 201);
      expect(await officialOf(1, 1), standing);
    });
  });

  group('a repeated decision after a correction', () {
    Future<void> correct(int pilot) async {
      final slot = await placeholderOf(1, pilot);
      final answer = await api.send(
        'POST',
        '/contests/$_contestId/assignments/${slot.assignmentId.value}/scores',
        body: {
          'client_mutation_id': 'dir-after-review-$pilot',
          'base_score_revision': slot.scoreRevision,
          'components': {..._score, 'time_flown': 500},
          'reason': 'Corrected at the field',
        },
      );
      expect(answer.status, 201, reason: '${answer.body}');
    }

    Future<void> expectOriginal(
      core.ReviewRequest pending,
      String decision,
      SliceResponse first,
      core.OfficialScore newer,
    ) async {
      final audits = await auditCount('review ');
      final retry = await decide(pending, decision);
      expect(retry.status, 200, reason: '${retry.body}');
      expect(retry.body['replayed'], isTrue);
      expect(retry.body['official_score_id'], first.body['official_score_id']);
      expect(retry.body['score_revision'], first.body['score_revision']);
      expect(await officialOf(1, 1), newer);
      expect(await auditCount('review '), audits);
    }

    test('answers an approval with its own score', () async {
      await open();
      await submit(1, 1);
      await review(1);
      final pending = await onlyReview(1, 1);
      final first = await decide(pending, 'approve');
      expect(first.body['official_score_id'], isNotNull);
      await correct(1);
      final newer = (await officialOf(1, 1))!;
      expect(newer.scoreRevision, 3);
      await expectOriginal(pending, 'approve', first, newer);
    });

    test('answers a rejection that made a submission official', () async {
      await open();
      await submit(1, 1);
      await review(1);
      final pending = await onlyReview(1, 1);
      final first = await decide(pending, 'reject');
      expect(first.body['official_score_id'], isNotNull);
      await correct(1);
      await expectOriginal(pending, 'reject', first, (await officialOf(1, 1))!);
    });

    test('answers a rejection that only closed review', () async {
      await open(policy: 'EndOfRound');
      await submit(1, 1);
      await submit(2, 1);
      await submit(3, 1);
      final base = (await placeholderOf(1, 1)).scoreRevision;
      await review(1, base: base);
      final pending = await onlyReview(1, 1);
      final first = await decide(pending, 'reject');
      expect(first.body['official_score_id'], isNull);
      expect(first.body['score_revision'], base);
      await correct(1);
      await expectOriginal(pending, 'reject', first, (await officialOf(1, 1))!);
    });
  });

  group('superseding a held submission', () {
    test('releases an eligible EndOfRound score', () async {
      await open(policy: 'EndOfRound');
      await submit(1, 1);
      await submit(2, 1);
      final slot = await placeholderOf(1, 1);
      expect((await review(1, base: slot.scoreRevision)).$1, 201);
      final pending = await onlyReview(1, 1);

      await submit(3, 1);
      final otherBefore = await officialOf(1, 2);
      expect(otherBefore, isNotNull, reason: 'the round is eligible');
      expect(await officialOf(1, 1), isNull, reason: 'the review holds P1');

      final result = await decide(pending, 'supersede');
      expect(result.status, 201, reason: '${result.body}');
      expect(result.body['state'], 'Superseded');
      final released = await officialOf(1, 1);
      expect(released, isNotNull, reason: 'no further score entry is needed');
      expect(released!.components, _score);
      expect(released.selectionOrigin, core.SelectionOrigin.automatic);
      expect(await officialOf(1, 2), otherBefore);
      expect(await auditCount('review superseded: '), 1);

      final retry = await decide(pending, 'supersede');
      expect(retry.status, 200);
      expect(retry.body['replayed'], isTrue);
      expect(retry.body['score_revision'], result.body['score_revision']);
      expect(retry.body['official_score_id'], result.body['official_score_id']);
      expect(await officialOf(1, 1), released);
      expect(await auditCount('review superseded: '), 1);
    });

    test('releases the score into the public results', () async {
      await open(policy: 'EndOfRound');
      await submit(1, 1);
      await submit(2, 1);
      final slot = await placeholderOf(1, 1);
      await review(1, base: slot.scoreRevision);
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
      final path = '/publications/${published['publication_id']}';
      await submit(3, 1);
      Future<int> publicScores() async =>
          ((await api.publicGet(path)).body['scores']! as List).length;
      expect(await publicScores(), lessThan(3));

      await decide(await onlyReview(1, 1), 'supersede');
      expect(await publicScores(), 3, reason: 'the released score is public');
    });

    test('a repeat after a correction keeps the first revision', () async {
      await open();
      await submit(1, 1);
      await review(1);
      final pending = await onlyReview(1, 1);
      final first = await decide(pending, 'supersede');
      expect(first.status, 201);
      final slot = await placeholderOf(1, 1);
      final entered = await api.send(
        'POST',
        '/contests/$_contestId/assignments/${slot.assignmentId.value}/scores',
        body: {
          'client_mutation_id': 'dir-after-supersede',
          'base_score_revision': slot.scoreRevision,
          'components': _proposal,
          'reason': 'Entered at the field',
        },
      );
      expect(entered.status, 201, reason: '${entered.body}');
      final audits = await auditCount('review ');
      final retry = await decide(pending, 'supersede');
      expect(retry.status, 200);
      expect(retry.body['score_revision'], first.body['score_revision']);
      expect(await auditCount('review '), audits);
    });

    test('of a standing score leaves another round unpublished', () async {
      await open(policy: 'EndOfRound');
      await submit(1, 1);
      await submit(2, 1);
      await submit(3, 1);
      final base = (await placeholderOf(1, 1)).scoreRevision;
      expect((await review(1, base: base)).$1, 201);
      final pending = await onlyReview(1, 1);
      final standing = (await officialOf(1, 1))!;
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
      final path = '/publications/${published['publication_id']}';
      Future<String> publicScores() async =>
          jsonEncode((await api.publicGet(path)).body['scores']);
      final before = await publicScores();

      final later = await placeholderOf(2, 1);
      final entered = await api.send(
        'POST',
        '/contests/$_contestId/assignments/${later.assignmentId.value}/scores',
        body: {
          'client_mutation_id': 'dir-round-2',
          'base_score_revision': later.scoreRevision,
          'components': _score,
        },
      );
      expect(entered.status, 201, reason: '${entered.body}');
      expect(await publicScores(), before);

      final answer = await decide(pending, 'supersede');
      expect(answer.status, 201, reason: '${answer.body}');
      expect(answer.body['state'], 'Superseded');
      expect(await officialOf(1, 1), standing);
      expect(await publicScores(), before);
    });

    test('keeps a submission waiting while the round is incomplete', () async {
      await open(policy: 'EndOfRound');
      await submit(1, 1);
      await submit(2, 1);
      await review(1);
      await decide(await onlyReview(1, 1), 'supersede');
      expect(await officialOf(1, 1), isNull);
      expect(
        (await placeholderOf(1, 1)).state,
        core.ScorePlaceholderState.submitted,
      );
      await submit(3, 1);
      expect(await officialOf(1, 1), isNotNull);
    });
  });

  group('a replayed decision', () {
    test('leaves another incomplete round unpublished', () async {
      await open(policy: 'EndOfRound');
      await submit(1, 1);
      await submit(2, 1);
      await submit(3, 1);
      final base = (await placeholderOf(1, 1)).scoreRevision;
      expect((await review(1, base: base)).$1, 201);
      final pending = await onlyReview(1, 1);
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
      final path = '/publications/${published['publication_id']}';
      Future<String> publicScores() async =>
          jsonEncode((await api.publicGet(path)).body['scores']);

      final first = await decide(pending, 'approve');
      expect(first.status, 201, reason: '${first.body}');
      final afterDecision = await publicScores();
      expect(afterDecision, contains('"time_flown":545'));

      // A director's score in round 2, which is still incomplete, is not
      // published.
      final later = await placeholderOf(2, 1);
      final entered = await api.send(
        'POST',
        '/contests/$_contestId/assignments/${later.assignmentId.value}/scores',
        body: {
          'client_mutation_id': 'dir-round-2',
          'base_score_revision': later.scoreRevision,
          'components': _score,
        },
      );
      expect(entered.status, 201, reason: '${entered.body}');
      expect(await publicScores(), afterDecision);

      final replay = await decide(pending, 'approve');
      expect(replay.status, 200);
      expect(replay.body['replayed'], isTrue);
      expect(replay.body['official_score_id'], first.body['official_score_id']);
      expect(replay.body['score_revision'], first.body['score_revision']);
      expect(await publicScores(), afterDecision);
    });
  });

  group('a failed public update', () {
    late String path;

    Future<void> publishContest() async {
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
      path = '/publications/${published['publication_id']}';
    }

    Future<String> publicScores() async =>
        jsonEncode((await api.publicGet(path)).body['scores']);

    Future<int> projections() async {
      final identity = await repository.publicationIdentityRepository
          .findForContest(core.Id.parse(_contestId));
      return (await repository.publicationProjectionRepository
              .listForPublication(identity!.id))
          .length;
    }

    Future<List<String>> pendingRounds() async => [
      for (final entry
          in await repository.publicationPendingRepository.listForContest(
            core.Id.parse(_contestId),
          ))
        entry.roundId.value,
    ];

    Future<SliceResponse> enter(
      int round,
      int pilot, {
      Map<String, Object?> components = _score,
      String? mutation,
      String? reason,
    }) async {
      final slot = await placeholderOf(round, pilot);
      return api.send(
        'POST',
        '/contests/$_contestId/assignments/${slot.assignmentId.value}/scores',
        body: {
          'client_mutation_id': mutation ?? 'dir-$round-$pilot',
          'base_score_revision': slot.scoreRevision,
          'components': components,
          'reason': ?reason,
        },
      );
    }

    /// Round 1 complete and official, a review open on pilot 1's score,
    /// the contest published.
    Future<core.ReviewRequest> reviewedRound() async {
      await open(policy: 'EndOfRound');
      await submit(1, 1);
      await submit(2, 1);
      await submit(3, 1);
      final base = (await placeholderOf(1, 1)).scoreRevision;
      expect((await review(1, base: base)).$1, 201);
      await publishContest();
      return onlyReview(1, 1);
    }

    test('is retried by a repeat of the decision', () async {
      final pending = await reviewedRound();
      final before = await publicScores();
      repository.failOnce(GatedOperation.publish);

      final first = await decide(pending, 'approve');
      expect(first.status, 201, reason: 'the decision stands: ${first.body}');
      expect(await publicScores(), before, reason: 'the publish failed');
      expect(await pendingRounds(), hasLength(1));

      final replay = await decide(pending, 'approve');
      expect(replay.status, 200);
      expect(await publicScores(), contains('"time_flown":545'));
      expect(await pendingRounds(), isEmpty);
    });

    test('a repeat with nothing new publishes nothing', () async {
      final pending = await reviewedRound();
      expect((await decide(pending, 'approve')).status, 201);
      final published = await projections();
      final audits = await auditCount('review ');
      final versions =
          (await repository.officialScoreRepository.listForPlaceholder(
            (await placeholderOf(1, 1)).id,
          )).length;

      for (var n = 0; n < 2; n++) {
        expect((await decide(pending, 'approve')).status, 200);
      }
      expect(await projections(), published);
      expect(await auditCount('review '), audits);
      expect(
        (await repository.officialScoreRepository.listForPlaceholder(
          (await placeholderOf(1, 1)).id,
        )).length,
        versions,
      );
      expect(await pendingRounds(), isEmpty);
    });

    test('is recovered by the next entry without showing the partly scored '
        'round 2', () async {
      final pending = await reviewedRound();
      repository.failOnce(GatedOperation.publish);
      expect((await decide(pending, 'approve')).status, 201);
      final before = await publicScores();
      expect(before, isNot(contains('"time_flown":545')));

      // The first score of round 2 recovers round 1, which is complete; round
      // 2 stays private and marked until it completes.
      expect(
        (await enter(2, 1, components: {..._score, 'time_flown': 551})).status,
        201,
      );
      final recovered = await publicScores();
      expect(recovered, contains('"time_flown":545'));
      expect(recovered, isNot(contains('"time_flown":551')));
      expect(await pendingRounds(), hasLength(1));
      expect((await enter(2, 2)).status, 201);
      expect(await publicScores(), recovered);

      // Neither a replay of the approval nor the startup pass publishes
      // while round 2 is partly scored.
      final published = await projections();
      expect((await decide(pending, 'approve')).status, 200);
      expect(await core.PublicUpdateService(repository).recoverAll(), 0);
      expect(await projections(), published);
      expect(await pendingRounds(), hasLength(1));

      expect((await enter(2, 3)).status, 201);
      expect(await publicScores(), contains('"time_flown":551'));
      expect(await pendingRounds(), isEmpty);
    });

    test(
      'is reported in the response, and a repeat reports it recovered',
      () async {
        final pending = await reviewedRound();
        repository.failOnce(GatedOperation.publish);
        final first = await decide(pending, 'approve');
        expect(first.status, 201);
        expect(first.body['public_update_warning'], isNotNull);

        final replay = await decide(pending, 'approve');
        expect(replay.status, 200);
        expect(replay.body['public_update_warning'], isNull);
        expect(await pendingRounds(), isEmpty);
      },
    );

    test('of a score entry is reported in the response', () async {
      await reviewedRound();
      expect((await enter(2, 1)).status, 201);
      expect((await enter(2, 2)).status, 201);
      // The entry that completes round 2 is the one that publishes.
      repository.failOnce(GatedOperation.publish);
      final entry = await enter(2, 3);
      expect(entry.status, 201);
      expect(entry.body['public_update_warning'], isNotNull);
      expect(await pendingRounds(), hasLength(1));
    });

    test(
      'a complete round 2 publishes while an unpublished, incomplete '
      'round 1 stays private, and round 1 follows when it completes',
      () async {
        await open(policy: 'EndOfRound');
        // Published before any score: round 1 was never public.
        await publishContest();
        await submit(1, 1);
        await review(1, base: (await placeholderOf(1, 1)).scoreRevision);
        // Pilot 2 is official, pilot 3 has no score: round 1 is incomplete.
        expect((await enter(1, 2)).status, 201);
        expect(await pendingRounds(), hasLength(1));

        for (final pilot in [1, 2, 3]) {
          expect((await enter(2, pilot)).status, 201);
        }
        final shown = await publicScores();
        expect('"round":2'.allMatches(shown), hasLength(3));
        expect(shown, isNot(contains('"round":1')));
        // The standings after round 1 and later include round 1's scores.
        final standings = (await api.publicGet(path)).body['standings'] as Map;
        expect(standings['rounds'], isEmpty);
        expect(await pendingRounds(), hasLength(1), reason: 'round 1 waits');

        // Pilot 3's entry completes round 1 (pilot 1's submission counts as
        // entered): round 1 follows, with the scores that are official.
        expect((await enter(1, 3)).status, 201);
        final both = await publicScores();
        expect('"round":1'.allMatches(both), hasLength(2));
        expect('"round":2'.allMatches(both), hasLength(3));
        expect(await pendingRounds(), isEmpty);

        final pending = await onlyReview(1, 1);
        expect((await decide(pending, 'supersede')).status, 201);
        expect('"round":1'.allMatches(await publicScores()), hasLength(3));
        expect(await pendingRounds(), isEmpty);
      },
    );

    test(
      'a score write that cannot be marked pending is rolled back',
      () async {
        await reviewedRound();
        // The marker table is the pending work's only home.
        await api.database.customStatement(
          'DROP TABLE publication_pending_updates',
        );
        final entry = await enter(2, 1);
        expect(entry.status, greaterThanOrEqualTo(500));
        expect(await officialOf(2, 1), isNull);
      },
    );

    test('a manual publish during a recovery waits for it and loses '
        'nothing', () async {
      final pending = await reviewedRound();
      repository.failOnce(GatedOperation.publish);
      expect((await decide(pending, 'approve')).status, 201);

      final contest = await api.expectOk('GET', '/contests/$_contestId');
      final updates = core.PublicUpdateService(repository);
      final held = repository.pauseOnce(GatedOperation.publish);
      final recovery = updates.recoverPending(core.Id.parse(_contestId));
      await held.reached;
      // The director's publish needs the contest's score gate, which the
      // recovery holds while it builds: it runs after, not between.
      final manual = api.send(
        'POST',
        '/contests/$_contestId/publication',
        body: {
          'client_mutation_id': 'publish-2',
          'source_contest_revision': contest['revision'],
        },
      );
      held.release();
      expect(await recovery, isNotNull);
      expect((await manual).status, 201);

      expect(await publicScores(), contains('"time_flown":545'));
      expect(await pendingRounds(), isEmpty);
    });

    test('a score written while the first publication builds is marked '
        'pending, not lost', () async {
      await open(policy: 'EndOfRound');
      final contest = await api.expectOk('GET', '/contests/$_contestId');
      final held = repository.pauseOnce(GatedOperation.publish);
      final first = api.send(
        'POST',
        '/contests/$_contestId/publication',
        body: {
          'client_mutation_id': 'publish-1',
          'source_contest_revision': contest['revision'],
        },
      );
      await held.reached;
      // The projection is built and no publication exists yet: the score
      // request has to wait for the publish, so it finds the publication and
      // marks its round pending.
      final entry = enter(1, 1);
      // Give an unguarded score write the time to commit while the publish
      // is held; the gate keeps it waiting.
      await Future.any([
        entry,
        Future<void>.delayed(const Duration(milliseconds: 300)),
      ]);
      held.release();
      expect((await first).status, 201);
      expect((await entry).status, 201);
      expect(await pendingRounds(), hasLength(1));
    });

    test('of a score entry is not repeated by a replay of the entry after '
        'startup recovery', () async {
      await reviewedRound();
      repository.failOnce(GatedOperation.publish);
      final entry = await enter(
        1,
        2,
        components: {..._score, 'time_flown': 550},
        mutation: 'correct-2',
        reason: 'Timer misread',
      );
      expect(entry.status, 201, reason: '${entry.body}');
      expect(await pendingRounds(), hasLength(1));

      expect(await core.PublicUpdateService(repository).recoverAll(), 1);
      final published = await projections();
      final replay = await enter(
        1,
        2,
        components: {..._score, 'time_flown': 550},
        mutation: 'correct-2',
        reason: 'Timer misread',
      );
      expect(replay.status, anyOf(200, 201), reason: '${replay.body}');
      expect(await projections(), published);
      expect(await pendingRounds(), isEmpty);
    });

    test('of two rounds is recovered by one replay', () async {
      final pending = await reviewedRound();
      repository.failOnce(GatedOperation.publish);
      expect((await decide(pending, 'approve')).status, 201);
      expect(await pendingRounds(), hasLength(1));

      // Round 2 completes, and every publish it triggers fails too.
      for (final pilot in [1, 2, 3]) {
        repository.failOnce(GatedOperation.publish);
        expect((await enter(2, pilot)).status, 201);
      }
      expect(await pendingRounds(), hasLength(2));
      expect(await publicScores(), isNot(contains('"time_flown":545')));

      expect((await decide(pending, 'approve')).status, 200);
      final after = await publicScores();
      expect(after, contains('"time_flown":545'));
      expect('"round":2'.allMatches(after), hasLength(3));
      expect(await pendingRounds(), isEmpty);
    });

    /// Round 1 complete except pilot 1, whose submission waits behind an
    /// open review; the contest is published.
    Future<core.ReviewRequest> heldRound() async {
      await open(policy: 'EndOfRound');
      await submit(1, 1);
      await review(1, base: (await placeholderOf(1, 1)).scoreRevision);
      await submit(2, 1);
      await submit(3, 1);
      expect(await officialOf(1, 1), isNull);
      await publishContest();
      return onlyReview(1, 1);
    }

    test('after an acceptance pass that failed is recovered by a replay whose '
        'own pass promotes the score', () async {
      final pending = await heldRound();
      failAcceptancePass = true;
      final first = await decide(pending, 'supersede');
      expect(first.status, 201, reason: '${first.body}');
      expect(await officialOf(1, 1), isNull, reason: 'the pass failed');
      expect(await pendingRounds(), isEmpty);

      final replay = await decide(pending, 'supersede');
      expect(replay.status, 200);
      expect(await officialOf(1, 1), isNotNull);
      expect(await publicScores(), contains('"round":1'));
      expect('"round":1'.allMatches(await publicScores()), hasLength(3));
      expect(await pendingRounds(), isEmpty);
    });

    test('after a promotion by the pass is recovered by a replay', () async {
      final pending = await heldRound();
      final before = await publicScores();
      repository.failOnce(GatedOperation.publish);
      expect((await decide(pending, 'supersede')).status, 201);
      expect(await officialOf(1, 1), isNotNull);
      expect(await publicScores(), before);
      expect(await pendingRounds(), hasLength(1));

      expect((await decide(pending, 'supersede')).status, 200);
      expect(await publicScores(), isNot(before));
      expect(await pendingRounds(), isEmpty);
    });

    test('two recoveries at once publish the state once', () async {
      final pending = await reviewedRound();
      repository.failOnce(GatedOperation.publish);
      expect((await decide(pending, 'approve')).status, 201);
      final published = await projections();

      final updates = core.PublicUpdateService(repository);
      final held = repository.pauseOnce(GatedOperation.publish);
      final first = updates.recoverPending(core.Id.parse(_contestId));
      await held.reached;
      // The second waits for the contest's gate, then finds nothing left.
      final second = updates.recoverPending(core.Id.parse(_contestId));
      held.release();
      final results = [await first, await second];

      expect(results.whereType<core.PublishResult>(), hasLength(1));
      expect(await projections(), published + 1);
      expect(await pendingRounds(), isEmpty);
    });

    test('a second correction of a round is published after the first '
        'was recovered', () async {
      final pending = await reviewedRound();
      repository.failOnce(GatedOperation.publish);
      expect((await decide(pending, 'approve')).status, 201);
      expect((await decide(pending, 'approve')).status, 200);
      expect(await pendingRounds(), isEmpty);

      // The next correction in the same round starts a new pending state,
      // never the key of the one that was published.
      repository.failOnce(GatedOperation.publish);
      final corrected = await enter(
        1,
        2,
        components: {..._score, 'time_flown': 550},
        mutation: 'correct-2',
        reason: 'Timer misread',
      );
      expect(corrected.status, 201, reason: '${corrected.body}');
      expect(await publicScores(), isNot(contains('"time_flown":550')));
      expect(await pendingRounds(), hasLength(1));

      expect((await decide(pending, 'approve')).status, 200);
      expect(await publicScores(), contains('"time_flown":550'));
      expect(await pendingRounds(), isEmpty);
    });

    test('is published at the start of the server after a crash before '
        'the recalculation', () async {
      final pending = await reviewedRound();
      skipRecalculation = true;
      // The decision's own publish is refused: the standings are stale.
      expect((await decide(pending, 'approve')).status, 201);
      skipRecalculation = false;
      expect(await pendingRounds(), hasLength(1));

      // The standings are stale: publishing alone is refused.
      expect(
        await core.PublicUpdateService(repository).recoverAll(),
        0,
        reason: 'a stale projection is not published',
      );
      expect(await publicScores(), isNot(contains('"time_flown":545')));

      final published = await core.PublicUpdateService(
        repository,
        recalculation: core.RecalculationService.automatic(repository),
      ).recoverAll();
      expect(published, 1);
      expect(await publicScores(), contains('"time_flown":545'));
      expect(await pendingRounds(), isEmpty);
    });

    test('keeps an incomplete round pending until it completes', () async {
      final pending = await reviewedRound();
      expect((await enter(2, 2)).status, 201);
      final before = await publicScores();
      expect(await pendingRounds(), hasLength(1));

      // Nothing of round 1 is pending, round 2 is incomplete: a repeat of a
      // decision (here a rejection of the other kind) leaves it alone.
      expect((await decide(pending, 'reject')).status, 201);
      expect(await publicScores(), before);
      expect(await pendingRounds(), hasLength(1));

      expect((await enter(2, 1)).status, 201);
      expect(await publicScores(), before, reason: 'round 2 is not complete');
      expect((await enter(2, 3)).status, 201);
      expect(await publicScores(), isNot(before));
      expect(await pendingRounds(), isEmpty);
    });

    test('is published at the start of the server', () async {
      final pending = await reviewedRound();
      repository.failOnce(GatedOperation.publish);
      expect((await decide(pending, 'approve')).status, 201);
      expect(await pendingRounds(), hasLength(1));

      final published = await core.PublicUpdateService(repository).recoverAll();
      expect(published, 1);
      expect(await publicScores(), contains('"time_flown":545'));
      expect(await pendingRounds(), isEmpty);
      expect(await core.PublicUpdateService(repository).recoverAll(), 0);
    });

    test('is left alone in Manual mode', () async {
      final pending = await reviewedRound();
      final configuration = await api.expectOk(
        'GET',
        '/contests/$_contestId/configuration',
      );
      final core_ = Map<String, Object?>.from(
        (configuration['config']! as Map)['core']! as Map,
      );
      await api.expectOk(
        'POST',
        '/contests/$_contestId/configuration',
        status: 201,
        body: {
          'base_revision_number': configuration['revision_number'],
          'discipline_profile_id': core.SystemDisciplineProfiles.f5jId.value,
          'config': {
            'core': {...core_, 'public_update_mode': 'Manual'},
            'discipline': (configuration['config']! as Map)['discipline'],
          },
        },
      );
      final before = await publicScores();
      expect((await decide(pending, 'approve')).status, 201);
      expect(await publicScores(), before);
      expect(await pendingRounds(), hasLength(1));
    });
  });

  group('an unknown review', () {
    setUp(() => open());

    test('is 404', () async {
      final answer = await api.send(
        'POST',
        reviewPath(core.Id.create().value),
        body: {'decision': 'approve'},
      );
      expect(answer.status, 404);
    });
  });
}

/// A recalculation service a test can switch off, as if the request died
/// between a score's commit and its recalculation.
class _SkippableRecalculation extends core.RecalculationService {
  _SkippableRecalculation(
    super.results, {
    super.officialize,
    required this.skip,
  });

  final bool Function() skip;

  @override
  Future<String?> recalculateAfterEntry(
    core.Id contestId, {
    String cause = 'a score entry',
    void Function(Object)? onAcceptanceFailure,
  }) async => skip()
      ? 'skipped'
      : super.recalculateAfterEntry(
          contestId,
          cause: cause,
          onAcceptanceFailure: onAcceptanceFailure,
        );
}

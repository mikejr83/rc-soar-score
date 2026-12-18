import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/services/scoring/director_review_controller.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/scoring_test_support.dart';

DirectorReviewDto _review(
  int pilot, {
  int round = 1,
  int group = 1,
}) => DirectorReviewDto(
  id: Id.parse(
    '019c0000-0000-7000-8000-000e${(round * 100 + pilot).toString().padLeft(8, '0')}',
  ),
  assignmentId: scoringAssignmentId(round, pilot),
  round: round,
  group: group,
  flight: 1,
  pilotNumber: pilot,
  requestedBy: 'pilot',
  requestedAt: DateTime.utc(2026, 10, 17, 15),
  proposedComponents: const {'time_flown': 600},
  currentComponents: const {'time_flown': 540},
  scoreRevision: 1,
  baseScoreRevision: 1,
  stale: false,
);

DirectorReviewController _controller(ScoringServer server) {
  final controller = DirectorReviewController(
    client: ApiClient(
      baseUrl: Uri.parse('http://localhost'),
      httpClient: MockClient(server.handle),
    ),
    contestId: server.matrixServer.contest.id,
  );
  addTearDown(controller.dispose);
  return controller;
}

void main() {
  test('the open reviews are found by slot and listed in order', () async {
    final server = ScoringServer()
      ..openReviews = [_review(2, round: 2), _review(3), _review(1)];
    final controller = _controller(server);
    await controller.load();

    expect(controller.reviewFor(scoringAssignmentId(1, 3)), isNotNull);
    expect(controller.reviewFor(scoringAssignmentId(1, 4)), isNull);
    expect(controller.open.map((r) => r.pilotNumber), [1, 3, 2]);
  });

  test('a failed read keeps the list and says why', () async {
    final server = ScoringServer()..openReviews = [_review(1)];
    final controller = _controller(server);
    await controller.load();

    server.failNextReads = 1;
    await controller.load();

    expect(controller.loadFailure, isNotNull);
    expect(controller.open, hasLength(1));
  });

  test(
    'a decided review does not come back from a read that was older',
    () async {
      final server = ScoringServer()..openReviews = [_review(1)];
      final controller = _controller(server);
      await controller.load();
      final review = controller.open.single;

      final status = await controller.decide(
        review,
        ReviewDecisionOutcome.reject,
        message: '  ',
      );
      expect(status, ReviewDecisionStatus.decided);
      expect(server.reviewDecisions.single['message'], isNull);

      // An answer computed before the decision still lists it.
      server.openReviews!.add(review);
      await controller.load();
      expect(controller.open, isEmpty);
    },
  );

  test('a load asked for during a read waits for that read', () async {
    final server = ScoringServer()..openReviews = [_review(1)];
    final controller = _controller(server);
    final hold = Completer<void>();
    server.holdReviewList = hold;

    final first = controller.load();
    var secondDone = false;
    final second = controller.load().then((_) => secondDone = true);
    await Future<void>.delayed(Duration.zero);
    expect(secondDone, isFalse);
    expect(controller.open, isEmpty);

    hold.complete();
    await first;
    await second;
    expect(controller.open, hasLength(1));
  });

  test('the public update warning of a decision is kept', () async {
    final server = ScoringServer()
      ..openReviews = [_review(1), _review(2)]
      ..reviewPublicUpdateWarning = 'publish failed';
    final controller = _controller(server);
    await controller.load();

    await controller.decide(
      controller.open.first,
      ReviewDecisionOutcome.approve,
    );
    expect(controller.publicUpdateWarning, 'publish failed');

    server.reviewPublicUpdateWarning = null;
    await controller.decide(
      controller.open.single,
      ReviewDecisionOutcome.reject,
    );
    expect(controller.publicUpdateWarning, isNull);
  });

  test('refusals are sorted for the page', () async {
    for (final (code, status, expected) in [
      ('review_decided', 409, ReviewDecisionStatus.notOpen),
      ('not_found', 404, ReviewDecisionStatus.notOpen),
      ('review_stale', 409, ReviewDecisionStatus.stale),
      ('backend_only', 409, ReviewDecisionStatus.hostedOnly),
      ('score_locked', 409, ReviewDecisionStatus.failed),
    ]) {
      final server = ScoringServer()
        ..openReviews = [_review(1)]
        ..reviewDecisionStatus = status
        ..reviewDecisionCode = code;
      final controller = _controller(server);
      await controller.load();
      expect(
        await controller.decide(
          controller.open.single,
          ReviewDecisionOutcome.approve,
        ),
        expected,
        reason: code,
      );
      expect(
        controller.decisionFailure != null,
        expected == ReviewDecisionStatus.failed,
        reason: code,
      );
      expect(controller.open, hasLength(1), reason: code);
    }
  });
}

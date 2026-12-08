import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/services/scoring/submission_review_controller.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/scoring_test_support.dart';

void main() {
  test('a read that started before an acknowledgement cannot bring the '
      'conflict back', () async {
    final id = Id.parse('019c0000-0000-7000-8000-000d00000101');
    final server = ScoringServer()
      ..submissionReview = true
      ..submissionConflicts.add(
        SubmissionConflictDto(
          id: id,
          reasonCode: 'director_over_participant',
          createdAt: DateTime.utc(2026, 10, 17, 16),
          assignmentId: scoringAssignmentId(1, 1),
          round: 1,
          group: 1,
          accepted: const SubmissionConflictSideDto(),
          competing: const SubmissionConflictSideDto(),
        ),
      );
    final controller = SubmissionReviewController(
      client: ApiClient(
        baseUrl: Uri.parse('http://localhost'),
        httpClient: MockClient(server.handle),
      ),
      contestId: server.matrixServer.contest.id,
    );
    addTearDown(controller.dispose);
    await controller.load();
    expect(controller.pending, hasLength(1));

    // A second read is answered while the conflict still stands, but its
    // answer arrives only after the acknowledgement.
    final late = Completer<void>();
    server.holdConflictsAnswer = late;
    final refresh = controller.load();
    await Future<void>.delayed(Duration.zero);
    expect(await controller.acknowledge(controller.pending.single), isTrue);
    late.complete();
    await refresh;

    expect(controller.pending, isEmpty);
    expect(controller.hasConflict(scoringAssignmentId(1, 1)), isFalse);
  });
}

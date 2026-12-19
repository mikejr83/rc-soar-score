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
    await server.conflictsAnswerHeld.future;
    expect(await controller.acknowledge(controller.pending.single), isTrue);
    late.complete();
    await refresh;

    expect(controller.pending, isEmpty);
    expect(controller.hasConflict(scoringAssignmentId(1, 1)), isFalse);
  });

  group('the two reads stand alone', () {
    SubmissionConflictDto conflict() => SubmissionConflictDto(
      id: Id.parse('019c0000-0000-7000-8000-000d00000102'),
      reasonCode: 'director_over_participant',
      createdAt: DateTime.utc(2026, 10, 17, 16),
      assignmentId: scoringAssignmentId(1, 1),
      round: 1,
      group: 1,
      accepted: const SubmissionConflictSideDto(),
      competing: const SubmissionConflictSideDto(),
    );

    SubmissionReviewController controllerFor(ScoringServer server) {
      final controller = SubmissionReviewController(
        client: ApiClient(
          baseUrl: Uri.parse('http://localhost'),
          httpClient: MockClient(server.handle),
        ),
        contestId: server.matrixServer.contest.id,
      );
      addTearDown(controller.dispose);
      return controller;
    }

    test('a waiting read that hangs does not hold the conflicts', () async {
      final late = Completer<void>();
      final server = ScoringServer()
        ..submissionReview = true
        ..submissionConflicts.add(conflict())
        ..holdWaitingAnswer = late;
      final controller = controllerFor(server);

      final read = controller.load();
      await server.waitingAnswerHeld.future;
      await pumpEventQueue();
      expect(controller.pending, hasLength(1));
      expect(controller.conflictLoadFailure, isNull);

      // Acknowledging works while the waiting read is still out.
      expect(await controller.acknowledge(controller.pending.single), isTrue);
      expect(controller.pending, isEmpty);

      // Failing or finishing the waiting read later changes nothing else.
      server.failWaitingRead = true;
      late.complete();
      await read;
      expect(controller.pending, isEmpty);
      expect(controller.conflictLoadFailure, isNull);
      expect(controller.waitingLoadFailure, isNotNull);
    });

    test('a failed waiting read leaves the conflicts and no conflict '
        'failure', () async {
      final server = ScoringServer()
        ..submissionReview = true
        ..failWaitingRead = true
        ..submissionConflicts.add(conflict());
      final controller = controllerFor(server);
      await controller.load();
      expect(controller.pending, hasLength(1));
      expect(controller.waitingLoadFailure, isNotNull);
      expect(controller.conflictLoadFailure, isNull);
    });

    test('a failed conflicts read leaves the waiting rows', () async {
      final server = ScoringServer()
        ..submissionReview = true
        ..failConflictsRead = true;
      final controller = controllerFor(server);
      await controller.load();
      expect(controller.waitingLoadFailure, isNull);
      expect(controller.conflictLoadFailure, isNotNull);
    });

    test('both failing set both failures', () async {
      final server = ScoringServer()
        ..submissionReview = true
        ..failWaitingRead = true
        ..failConflictsRead = true;
      final controller = controllerFor(server);
      await controller.load();
      expect(controller.waitingLoadFailure, isNotNull);
      expect(controller.conflictLoadFailure, isNotNull);
    });
  });

  group('conflicts keep their identity by id', () {
    SubmissionConflictDto conflict(Id id, int pilot, DateTime createdAt) =>
        SubmissionConflictDto(
          id: id,
          reasonCode: 'director_over_participant',
          createdAt: createdAt,
          assignmentId: scoringAssignmentId(1, pilot),
          round: 1,
          group: pilot,
          accepted: const SubmissionConflictSideDto(),
          competing: const SubmissionConflictSideDto(),
        );

    SubmissionReviewController controllerFor(ScoringServer server) {
      final controller = SubmissionReviewController(
        client: ApiClient(
          baseUrl: Uri.parse('http://localhost'),
          httpClient: MockClient(server.handle),
        ),
        contestId: server.matrixServer.contest.id,
      );
      addTearDown(controller.dispose);
      return controller;
    }

    test('a server order unlike the created order still lists oldest first '
        'and acknowledges by id', () async {
      final older = Id.parse('019c0000-0000-7000-8000-000d00000111');
      final newer = Id.parse('019c0000-0000-7000-8000-000d00000112');
      final server = ScoringServer()
        ..submissionReview = true
        // The service answers the newer record first.
        ..submissionConflicts.add(
          conflict(newer, 2, DateTime.utc(2026, 10, 17, 17)),
        )
        ..submissionConflicts.add(
          conflict(older, 1, DateTime.utc(2026, 10, 17, 16)),
        );
      final controller = controllerFor(server);
      await controller.load();
      // Oldest first, however the server ordered them.
      expect([for (final c in controller.pending) c.id], [older, newer]);
      expect(controller.hasConflict(scoringAssignmentId(1, 1)), isTrue);
      expect(controller.hasConflict(scoringAssignmentId(1, 2)), isTrue);

      // Acknowledging the older one removes only it, by id.
      expect(await controller.acknowledge(controller.pending.first), isTrue);
      expect([for (final c in controller.pending) c.id], [newer]);
      expect(controller.hasConflict(scoringAssignmentId(1, 1)), isFalse);
      expect(controller.hasConflict(scoringAssignmentId(1, 2)), isTrue);
    });

    test('a stale read that lands after an acknowledgement keeps the other '
        'conflict', () async {
      final older = Id.parse('019c0000-0000-7000-8000-000d00000113');
      final newer = Id.parse('019c0000-0000-7000-8000-000d00000114');
      final server = ScoringServer()
        ..submissionReview = true
        ..submissionConflicts.add(
          conflict(older, 1, DateTime.utc(2026, 10, 17, 16)),
        )
        ..submissionConflicts.add(
          conflict(newer, 2, DateTime.utc(2026, 10, 17, 17)),
        );
      final controller = controllerFor(server);
      await controller.load();
      expect(controller.pending, hasLength(2));

      // A second read is answered while both still stand, but its answer
      // arrives only after the acknowledgement of the older one.
      final late = Completer<void>();
      server.holdConflictsAnswer = late;
      final refresh = controller.load();
      await server.conflictsAnswerHeld.future;
      expect(await controller.acknowledge(controller.pending.first), isTrue);
      late.complete();
      await refresh;

      // The stale answer still lists both; the acknowledged id is left out
      // of every read's result, and the other conflict stays.
      expect([for (final c in controller.pending) c.id], [newer]);
      expect(controller.hasConflict(scoringAssignmentId(1, 1)), isFalse);
      expect(controller.hasConflict(scoringAssignmentId(1, 2)), isTrue);
    });
  });
}

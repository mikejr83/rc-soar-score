import 'package:soar_score_core/services/services.dart' as services;
import 'package:soar_score_core/soar_score_core.dart' as core;

import 'demo_contest_plan.dart';
import 'demo_ids.dart';

/// Adds the decided review requests of a demo contest: pilots asked for a
/// review of an official score and the director has answered. The first is
/// approved (the proposal became the official score), the second rejected
/// (the score stands and the pilot reads the director's message).
///
/// The requests are stored the way the review service stores them, then
/// decided through [services.DirectorReviewService], so the audit events, the
/// closed review and the official score are the ones a real decision leaves.
/// Run it once the contest accepts scores (after scoring opens).
class DemoReviewSeeder {
  DemoReviewSeeder(
    this._repository, {
    required core.Id actorId,
    required core.MutationMetadata Function() metadata,
    required DateTime Function() clock,
  }) : _actorId = actorId,
       _metadata = metadata,
       _clock = clock;

  final core.Repository _repository;
  final core.Id _actorId;
  final core.MutationMetadata Function() _metadata;
  final DateTime Function() _clock;

  /// Where the requests sit: slots of the first round, after the ones that
  /// carry a corrected or penalised flight.
  static const firstSlot = 2;

  /// Decides [DemoContestPlan.decidedReviews] requests on scored slots of the
  /// first round, alternating approve and reject, and recalculates the
  /// results.
  Future<void> add(DemoContestPlan plan) async {
    if (plan.decidedReviews == 0) {
      return;
    }
    final contestId = DemoIds.contest(plan.number);
    final matrix = await services.MatrixService(_repository).current(contestId);
    final first = ([
      ...matrix.rounds,
    ]..sort((a, b) => a.ordinal.compareTo(b.ordinal))).first;
    final slots = [
      for (final assignment in matrix.assignments)
        if (assignment.scheduledRoundId == first.id) assignment,
    ];
    final director = services.DirectorReviewService(_repository, clock: _clock);
    for (var n = 0; n < plan.decidedReviews; n++) {
      final assignment = slots[firstSlot + n];
      final placeholder = (await _repository.scorePlaceholderRepository
          .findForAssignment(assignment.id))!;
      final official = (await _repository.officialScoreRepository
          .currentForPlaceholder(placeholder.id))!;
      final approve = n.isEven;
      final components = {...official.components};
      components['time_flown'] =
          (components['time_flown']! as int) - (approve ? 15 : 40);
      final review = core.ReviewRequest(
        id: core.Id.create(),
        contestId: contestId,
        scorePlaceholderId: placeholder.id,
        proposedComponents: components,
        participantMessage: approve
            ? 'The timer stopped 15 seconds before my landing.'
            : 'I think my flight was 40 seconds shorter.',
        requesterId: DemoIds.guest(plan.number, 100 + n),
        baseScoreRevision: placeholder.scoreRevision,
        requestedAt: _clock().toUtc(),
      );
      await _repository.reviewRequestRepository.recordRequest(
        review,
        core.ScorePlaceholder(
          id: placeholder.id,
          contestId: placeholder.contestId,
          contestParticipationId: placeholder.contestParticipationId,
          assignmentId: placeholder.assignmentId,
          state: core.ScorePlaceholderState.inReview,
          scoreRevision: placeholder.scoreRevision,
          currentAttemptId: placeholder.currentAttemptId,
          lockedBy: placeholder.lockedBy,
          lockedAt: placeholder.lockedAt,
          reviewClosedScoreRevision: placeholder.reviewClosedScoreRevision,
          revision: placeholder.revision,
        ),
        metadata: _metadata(),
      );
      await director.decide(
        contestId,
        review.id,
        approve
            ? services.ReviewDecisionOutcome.approve
            : services.ReviewDecisionOutcome.reject,
        message: approve
            ? 'Checked the video: the timer stopped early.'
            : 'The recording shows the full flight time.',
        actorId: _actorId,
        metadata: _metadata(),
      );
    }
    await services.ResultsService(_repository).recalculate(contestId);
  }
}

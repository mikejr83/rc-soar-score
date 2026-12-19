import 'package:soar_score_core/services/services.dart' as services;
import 'package:soar_score_core/soar_score_core.dart' as core;

import 'demo_contest_plan.dart';
import 'demo_ids.dart';

/// Adds the decided review requests of a demo contest: pilots asked for a
/// review of an official score and the director has answered. The first is
/// approved (the proposal became the official score), the second rejected
/// (the score stands and the pilot reads the director's message).
///
/// A pilot can only ask for a review of a score the director has not decided,
/// so the scores under review are pilots' own submissions that the contest
/// accepted automatically, not director entries ([DemoScoreSeeder] leaves
/// those slots empty). The requests are stored the way the review service
/// stores them, with their audit event, then decided through
/// [services.DirectorReviewService], so the audit events, the closed review
/// and the official score are the ones a real decision leaves. Run it once the
/// contest accepts scores (after scoring opens).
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
  /// carry a corrected or penalised flight. The score seeder leaves them
  /// empty.
  static const firstSlot = 2;

  /// Whether slot [index] of round [round] is one of [plan]'s reviewed
  /// slots, which this seeder scores.
  static bool reserves(DemoContestPlan plan, int round, int index) =>
      round == 1 &&
      index >= firstSlot &&
      index < firstSlot + plan.decidedReviews + plan.lockedReviews;

  /// Scores [DemoContestPlan.decidedReviews] slots of the first round as
  /// pilot submissions accepted automatically, asks for a review of each and
  /// decides it, alternating approve and reject. Then the same for
  /// [DemoContestPlan.lockedReviews] slots, each locked by the director
  /// and left undecided: the pilot asked for a review of a locked score, so
  /// the director must unlock it to approve. Finally recalculates the
  /// results.
  Future<void> add(DemoContestPlan plan) async {
    final total = plan.decidedReviews + plan.lockedReviews;
    if (total == 0) {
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
    final revision = await _repository.contestConfigurationRevisionRepository
        .latestForContest(contestId);
    final director = services.DirectorReviewService(_repository, clock: _clock);
    for (var n = 0; n < total; n++) {
      final decided = n < plan.decidedReviews;
      final index = firstSlot + n;
      final assignment = slots[index];
      final approve = n.isEven;
      final guest = DemoIds.guest(plan.number, 100 + n);
      // Approved: the timer was stopped early, the proposal is longer.
      // Rejected: the pilot proposes a shorter flight than the recording.
      final components = <String, Object?>{
        'time_flown': approve ? 540 : 480,
        'launch_height': 200,
        'landing': 'points_50',
      };
      final proposed = {...components, 'time_flown': approve ? 555 : 440};
      final pilot = (await _repository.contestParticipationRepository.findById(
        assignment.contestParticipationId,
      ))?.participantNumber;
      final placeholder = (await _repository.scorePlaceholderRepository
          .findForAssignment(assignment.id))!;
      final attempt = core.ScoreAttempt(
        id: core.Id.create(),
        contestId: contestId,
        scorePlaceholderId: placeholder.id,
        configRevisionId: revision!.id,
        matrixRevisionId: assignment.matrixRevisionId,
        rawComponents: components,
        actorId: guest,
        authority: core.Authority.participant,
        sourceDevice: 'demo',
        clientMutationId: 'demo/${plan.number}/reviewed/$index',
        baseScoreRevision: 0,
        acceptedAt: _clock().toUtc(),
      );
      await _repository.scoreAttemptRepository.recordAttempt(
        attempt,
        core.ScorePlaceholder(
          id: placeholder.id,
          contestId: contestId,
          contestParticipationId: placeholder.contestParticipationId,
          assignmentId: placeholder.assignmentId,
          state: core.ScorePlaceholderState.submitted,
          scoreRevision: 1,
          currentAttemptId: attempt.id,
          lockedBy: placeholder.lockedBy,
          lockedAt: placeholder.lockedAt,
          revision: placeholder.revision,
        ),
        metadata: _metadata(),
      );
      // The contest accepted the submission automatically: the score keeps
      // the automatic origin and no setter, but the mutation carries the
      // installation's authority, as in the pending seeder, because the
      // hosted service refuses a system mutation on upload.
      final submitted = (await _repository.scorePlaceholderRepository
          .findForAssignment(assignment.id))!;
      final now = _clock().toUtc();
      await _repository.officialScoreRepository.recordPromotion(
        core.PromotedScore(
          officialScore: core.OfficialScore(
            id: core.Id.create(),
            contestId: contestId,
            scorePlaceholderId: placeholder.id,
            scoreAttemptId: attempt.id,
            scoreRevision: 2,
            components: components,
            setAt: now,
            setBy: null,
            reason: 'Accepted automatically',
            selectionOrigin: core.SelectionOrigin.automatic,
          ),
          placeholder: core.ScorePlaceholder(
            id: placeholder.id,
            contestId: contestId,
            contestParticipationId: placeholder.contestParticipationId,
            assignmentId: placeholder.assignmentId,
            state: core.ScorePlaceholderState.official,
            scoreRevision: 2,
            currentAttemptId: attempt.id,
            lockedBy: placeholder.lockedBy,
            lockedAt: placeholder.lockedAt,
            revision: submitted.revision,
          ),
        ),
        metadata: _metadata(),
      );

      if (!decided) {
        await services.ScoreLockService(_repository, clock: _clock).apply(
          contestId,
          lock: true,
          scope: services.LockScope.score,
          assignmentId: assignment.id,
          reason: 'Round results checked',
          actorId: _actorId,
          metadata: _metadata(),
        );
      }
      final held = (await _repository.scorePlaceholderRepository
          .findForAssignment(assignment.id))!;
      final review = core.ReviewRequest(
        id: core.Id.create(),
        contestId: contestId,
        scorePlaceholderId: placeholder.id,
        proposedComponents: proposed,
        participantMessage: !decided
            ? 'The timer stopped early. I would like the score checked.'
            : approve
            ? 'My timer was stopped 15 seconds early.'
            : 'I think my flight was 40 seconds shorter.',
        requesterId: guest,
        baseScoreRevision: held.scoreRevision,
        requestedAt: _clock().toUtc(),
      );
      final requestedAt = _clock().toUtc();
      await _repository.reviewRequestRepository.recordRequest(
        review,
        core.ScorePlaceholder(
          id: held.id,
          contestId: held.contestId,
          contestParticipationId: held.contestParticipationId,
          assignmentId: held.assignmentId,
          state: core.ScorePlaceholderState.inReview,
          scoreRevision: held.scoreRevision,
          currentAttemptId: held.currentAttemptId,
          lockedBy: held.lockedBy,
          lockedAt: held.lockedAt,
          reviewClosedScoreRevision: held.reviewClosedScoreRevision,
          revision: held.revision,
        ),
        audit: core.AuditEvent(
          id: core.Id.create(),
          entityType: review.entityType,
          entityId: review.id,
          contestId: contestId,
          action: core.AuditAction.scoreReview,
          actorId: guest,
          authority: core.Authority.participant,
          baseRevision: 0,
          resultingRevision: 1,
          serverTimestamp: requestedAt,
          clientTimestamp: requestedAt,
          reason:
              'review requested: ${pilot == null ? '' : 'pilot $pilot; '}'
              'round ${first.ordinal}; by '
              '${core.reviewRequesterLabel(review.requesterKind)}',
          outcome: core.AuditOutcome.success,
        ),
        metadata: _metadata(),
      );
      if (!decided) {
        continue;
      }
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

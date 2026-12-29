part of 'scores_service.dart';

/// The director's side of score reviews: the open requests and deciding one.
///
/// A decision is one of [ReviewDecisionOutcome]. It is stored in one
/// transaction with the score it changes and its audit event, under the
/// contest's score gate, and it is made on the service only: a native
/// installation that syncs asks the service, and a contest that does not sync
/// takes no participant reviews at all.
///
/// - Approve enters the proposed components as a new official score (director
///   authority, origin `ReviewDecision`) and closes the review as `Approved`.
/// - Reject keeps the score that stands. An official score only gets its
///   review closed ([ScorePlaceholder.reviewClosedScoreRevision], so an
///   automatically accepted score is no longer reviewable); a submission
///   still waiting for the director becomes official as it is, with origin
///   `ReviewDecision`. The optional message is what the requester reads.
/// - Supersede closes the request without judging it. A request made on an
///   older score revision can only be decided this way; approving or
///   rejecting it is `review_stale`, never applied on its own.
///
/// A repeat of a decision the review already has answers the stored result
/// ([ReviewDecisionResult.replayed]); a different decision is
/// `review_decided`.
class DirectorReviewService {
  DirectorReviewService(
    this.repository, {
    DateTime Function()? clock,
    Id Function()? newId,
  }) : _scores = ScoresService(repository, clock: clock, newId: newId),
       _clock = clock ?? DateTime.now,
       _newId = newId ?? Id.create;

  final Repository repository;
  final ScoresService _scores;
  final DateTime Function() _clock;
  final Id Function() _newId;

  /// The open review requests of [contestId], by round, group and pilot.
  Future<List<DirectorReview>> listOpen(Id contestId) async {
    await _scores._requireContest(contestId);
    final open = await repository.reviewRequestRepository.listOpenForContest(
      contestId,
    );
    final result = <DirectorReview>[];
    for (final review in open) {
      final placeholder = await repository.scorePlaceholderRepository.findById(
        review.scorePlaceholderId,
      );
      if (placeholder == null) continue;
      final assignment = await repository.matrixAssignmentRepository.findById(
        placeholder.assignmentId,
      );
      if (assignment == null) continue;
      final round = await repository.roundRepository.findById(
        assignment.scheduledRoundId,
      );
      final participation = await repository.contestParticipationRepository
          .findById(assignment.contestParticipationId);
      final official = await repository.officialScoreRepository
          .currentForPlaceholder(placeholder.id);
      final attempt = placeholder.currentAttemptId == null
          ? null
          : (await repository.scoreAttemptRepository.findByIds([
              placeholder.currentAttemptId!,
            ])).values.firstOrNull;
      final groups = round == null
          ? null
          : await repository.roundGroupRepository.listForRound(round.id);
      result.add(
        DirectorReview(
          review: review,
          locked:
              placeholder.isLocked ||
              round?.status == RoundStatus.locked ||
              (groups?.any(
                    (g) => g.groupNumber == assignment.group && g.isLocked,
                  ) ??
                  false),
          assignmentId: assignment.id,
          round: round?.ordinal ?? 0,
          group: assignment.group,
          flight: assignment.flightSequence,
          pilotNumber: participation?.participantNumber,
          scoreRevision: placeholder.scoreRevision,
          current:
              official != null &&
                  official.scoreRevision == placeholder.scoreRevision
              ? official.components
              : attempt?.rawComponents ?? const {},
        ),
      );
    }
    result.sort((a, b) {
      final byRound = a.round.compareTo(b.round);
      if (byRound != 0) return byRound;
      final byGroup = a.group.compareTo(b.group);
      if (byGroup != 0) return byGroup;
      return (a.pilotNumber ?? 0).compareTo(b.pilotNumber ?? 0);
    });
    return result;
  }

  /// Decides the review [reviewId] of [contestId] as [outcome].
  ///
  /// Throws an [EntityNotFoundError] for an unknown review, a
  /// [ContestStateError] with `review_decided` (already decided another way),
  /// `review_stale` (the score moved since the request; only supersede is
  /// allowed), `score_locked`, `group_locked` or `round_locked` (approve
  /// only: a reject or a supersede changes no score and works on a locked
  /// one), `contest_locked`, `scoring_not_available` or `promotion_pending`, and an
  /// [ArgumentError] for a [message] over [reviewMessageMaxLength].
  Future<ReviewDecisionResult> decide(
    Id contestId,
    Id reviewId,
    ReviewDecisionOutcome outcome, {
    String? message,
    required Id actorId,
    required MutationMetadata metadata,
  }) => repository.officialScoreRepository.withContestGate(
    contestId,
    () => _decide(
      contestId,
      reviewId,
      outcome,
      message: message,
      actorId: actorId,
      metadata: metadata,
    ),
  );

  Future<ReviewDecisionResult> _decide(
    Id contestId,
    Id reviewId,
    ReviewDecisionOutcome outcome, {
    String? message,
    required Id actorId,
    required MutationMetadata metadata,
  }) async {
    final text = message?.trim();
    final note = text == null || text.isEmpty ? null : text;
    if (note != null && note.runes.length > reviewMessageMaxLength) {
      throw ArgumentError(
        'the message is at most $reviewMessageMaxLength characters',
      );
    }
    final review = await repository.reviewRequestRepository.findById(reviewId);
    if (review == null || review.contestId != contestId) {
      throw EntityNotFoundError(
        entityType: 'ReviewRequest',
        entityId: reviewId,
      );
    }
    if (!review.isOpen) return _replay(review, outcome);

    final contest = await _scores._requireContest(contestId);
    final context = await _scores._configuration(contest);
    _scores._requireScoringAllowed(contest);
    final placeholderId = review.scorePlaceholderId;
    final found = await repository.scorePlaceholderRepository.findById(
      placeholderId,
    );
    if (found == null) {
      throw EntityNotFoundError(
        entityType: 'ScorePlaceholder',
        entityId: placeholderId,
      );
    }
    final approving = outcome == ReviewDecisionOutcome.approve;
    final slot = await _scores._requireSlot(
      contestId,
      found.assignmentId,
      ignoreLocks: !approving,
    );
    await _scores._requireNoPendingPromotion(contestId, found.assignmentId);
    final placeholder = slot.placeholder;
    if (approving && placeholder.isLocked) {
      throw ContestStateError(
        'score_locked',
        'this score is locked; unlock it to decide the review',
      );
    }
    final newest = await repository.officialScoreRepository
        .currentForPlaceholder(placeholder.id);
    if (newest != null && newest.scoreRevision > placeholder.scoreRevision) {
      // A director's score reached the service in pieces (the official score
      // before its slot update): decide once the slot has caught up.
      throw ContestStateError(
        'score_changed',
        'the score is being updated; refresh and try again',
      );
    }
    if (review.baseScoreRevision != placeholder.scoreRevision &&
        outcome != ReviewDecisionOutcome.supersede) {
      throw ContestStateError(
        'review_stale',
        'the score changed after this review was requested; supersede it',
      );
    }

    final now = _clock();
    final official = await repository.officialScoreRepository
        .currentForPlaceholder(placeholder.id);
    final standing =
        official != null && official.scoreRevision == placeholder.scoreRevision
        ? official
        : null;
    final result = switch (outcome) {
      ReviewDecisionOutcome.approve => await _approve(
        contest,
        context,
        slot,
        review,
        note: note,
        actorId: actorId,
        metadata: metadata,
        now: now,
      ),
      ReviewDecisionOutcome.reject => await _reject(
        slot,
        review,
        standing,
        note: note,
        actorId: actorId,
        metadata: metadata,
        now: now,
      ),
      ReviewDecisionOutcome.supersede => await _supersede(
        slot,
        review,
        standing,
        note: note,
        actorId: actorId,
        metadata: metadata,
        now: now,
      ),
    };
    if (result.officialScore != null) {
      await _scores._finalizeReFlights(
        contestId,
        actorId: actorId,
        metadata: metadata,
      );
    }
    return result;
  }

  Future<ReviewDecisionResult> _approve(
    Contest contest,
    _Configuration context,
    _Slot slot,
    ReviewRequest review, {
    required String? note,
    required Id actorId,
    required MutationMetadata metadata,
    required DateTime now,
  }) async {
    final placeholder = slot.placeholder;
    await _scores._calculate(
      context,
      review.proposedComponents,
      placeholder.assignmentId,
    );
    final attempt = ScoreAttempt(
      id: _newId(),
      contestId: contest.id,
      scorePlaceholderId: placeholder.id,
      configRevisionId: context.revision.id,
      matrixRevisionId: slot.assignment.matrixRevisionId,
      rawComponents: review.proposedComponents,
      actorId: actorId,
      authority: Authority.director,
      clientMutationId: 'review-decision/${review.id.value}',
      baseScoreRevision: placeholder.scoreRevision,
      acceptedAt: now,
    );
    final official = OfficialScore(
      id: _newId(),
      contestId: contest.id,
      scorePlaceholderId: placeholder.id,
      scoreAttemptId: attempt.id,
      scoreRevision: placeholder.scoreRevision + 1,
      components: review.proposedComponents,
      setAt: now,
      setBy: actorId,
      reason: directorApprovedReviewReason,
      selectionOrigin: SelectionOrigin.reviewDecision,
    );
    final updated = _slotAfter(
      placeholder,
      state: ScorePlaceholderState.official,
      scoreRevision: official.scoreRevision,
      currentAttemptId: attempt.id,
    );
    final decided = _decided(
      review,
      ReviewRequestState.approved,
      actorId: actorId,
      now: now,
      message: note,
      resultingAttemptId: attempt.id,
    );
    final stored = await repository.officialScoreRepository.recordEntry(
      RecordedScore(
        attempt: attempt,
        officialScore: official,
        placeholder: updated,
        supersededReviews: [decided],
        reviewAudits: [_audit(slot, decided, 'approved', now, metadata, note)],
      ),
      metadata: metadata,
    );
    return ReviewDecisionResult(
      review: stored.supersededReviews.single,
      placeholder: stored.placeholder,
      scoreRevision: stored.officialScore.scoreRevision,
      officialScore: stored.officialScore,
    );
  }

  Future<ReviewDecisionResult> _reject(
    _Slot slot,
    ReviewRequest review,
    OfficialScore? standing, {
    required String? note,
    required Id actorId,
    required MutationMetadata metadata,
    required DateTime now,
  }) async {
    final placeholder = slot.placeholder;
    final decided = _decided(
      review,
      ReviewRequestState.rejected,
      actorId: actorId,
      now: now,
      message: note,
    );
    final audit = _audit(slot, decided, 'rejected', now, metadata, note);
    if (standing != null) {
      // The score that stands is kept and review of it is closed.
      final updated = _slotAfter(
        placeholder,
        state: ScorePlaceholderState.official,
        reviewClosedScoreRevision: placeholder.scoreRevision,
      );
      final stored = await repository.officialScoreRepository.recordPromotion(
        PromotedScore(
          officialScore: standing,
          placeholder: updated,
          supersededReviews: [decided],
          audits: [audit],
          confirmsExisting: true,
        ),
        metadata: metadata,
      );
      return ReviewDecisionResult(
        review: stored.supersededReviews.single,
        placeholder: stored.placeholder,
        scoreRevision: stored.placeholder.scoreRevision,
      );
    }
    // A submission the director has not made official: rejecting the change
    // confirms the submission, which becomes official as it is.
    final attemptId = placeholder.currentAttemptId;
    final attempt = attemptId == null
        ? null
        : await repository.scoreAttemptRepository.findById(attemptId);
    if (attempt == null) {
      throw EntityNotFoundError(
        entityType: 'ScoreAttempt',
        entityId: attemptId ?? placeholder.id,
      );
    }
    final official = OfficialScore(
      id: _newId(),
      contestId: placeholder.contestId,
      scorePlaceholderId: placeholder.id,
      scoreAttemptId: attempt.id,
      scoreRevision: placeholder.scoreRevision + 1,
      components: attempt.rawComponents,
      setAt: now,
      setBy: actorId,
      reason: directorRejectedReviewReason,
      selectionOrigin: SelectionOrigin.reviewDecision,
    );
    final updated = _slotAfter(
      placeholder,
      state: ScorePlaceholderState.official,
      scoreRevision: official.scoreRevision,
    );
    final stored = await repository.officialScoreRepository.recordPromotion(
      PromotedScore(
        officialScore: official,
        placeholder: updated,
        supersededReviews: [decided],
        audits: [audit],
      ),
      metadata: metadata,
    );
    return ReviewDecisionResult(
      review: stored.supersededReviews.single,
      placeholder: stored.placeholder,
      scoreRevision: stored.officialScore.scoreRevision,
      officialScore: stored.officialScore,
    );
  }

  Future<ReviewDecisionResult> _supersede(
    _Slot slot,
    ReviewRequest review,
    OfficialScore? standing, {
    required String? note,
    required Id actorId,
    required MutationMetadata metadata,
    required DateTime now,
  }) async {
    final decided = _decided(
      review,
      ReviewRequestState.superseded,
      actorId: actorId,
      now: now,
      // The code, then the score revision the slot stood at, so a repeat
      // answers with it even after the slot moved on.
      message:
          '$reviewSupersededByDirectorCode@${slot.placeholder.scoreRevision}',
    );
    // The slot goes back to what it was before the request: official when an
    // official score stands, otherwise waiting for the director.
    final updated = _slotAfter(
      slot.placeholder,
      state: standing == null
          ? ScorePlaceholderState.submitted
          : ScorePlaceholderState.official,
    );
    final stored = await repository.reviewRequestRepository.recordDecision(
      decided,
      updated,
      audits: [_audit(slot, decided, 'superseded', now, metadata, note)],
      metadata: metadata,
    );
    return ReviewDecisionResult(
      review: stored,
      placeholder: updated,
      scoreRevision: updated.scoreRevision,
    );
  }

  /// The answer to a review that is decided already: the same decision is a
  /// repeat, another is refused.
  Future<ReviewDecisionResult> _replay(
    ReviewRequest review,
    ReviewDecisionOutcome outcome,
  ) async {
    final same = switch (outcome) {
      ReviewDecisionOutcome.approve =>
        review.state == ReviewRequestState.approved,
      ReviewDecisionOutcome.reject =>
        review.state == ReviewRequestState.rejected,
      ReviewDecisionOutcome.supersede =>
        review.state == ReviewRequestState.superseded &&
            (review.decisionMessage?.startsWith(
                  '$reviewSupersededByDirectorCode@',
                ) ??
                false),
    };
    if (!same) {
      throw ContestStateError(
        'review_decided',
        'this review was already decided: ${review.state.name}',
      );
    }
    final placeholder = await repository.scorePlaceholderRepository.findById(
      review.scorePlaceholderId,
    );
    if (placeholder == null) {
      throw EntityNotFoundError(
        entityType: 'ScorePlaceholder',
        entityId: review.scorePlaceholderId,
      );
    }
    // The score this decision made, from the slot's history: a correction
    // entered since is a newer score, not part of the answer.
    OfficialScore? made;
    final history = await repository.officialScoreRepository.listForPlaceholder(
      placeholder.id,
    );
    if (review.state == ReviewRequestState.approved) {
      made = history
          .where((o) => o.scoreAttemptId == review.resultingAttemptId)
          .firstOrNull;
    } else if (review.state == ReviewRequestState.rejected) {
      made = history
          .where(
            (o) =>
                o.selectionOrigin == SelectionOrigin.reviewDecision &&
                o.reason == directorRejectedReviewReason &&
                o.scoreRevision == review.baseScoreRevision + 1,
          )
          .firstOrNull;
    }
    return ReviewDecisionResult(
      review: review,
      placeholder: placeholder,
      scoreRevision:
          made?.scoreRevision ??
          (review.state == ReviewRequestState.superseded
              ? int.tryParse(review.decisionMessage?.split('@').last ?? '') ??
                    placeholder.scoreRevision
              : review.baseScoreRevision),
      officialScore: made,
      replayed: true,
    );
  }

  ReviewRequest _decided(
    ReviewRequest review,
    ReviewRequestState state, {
    required Id actorId,
    required DateTime now,
    String? message,
    Id? resultingAttemptId,
  }) => ReviewRequest(
    id: review.id,
    contestId: review.contestId,
    scorePlaceholderId: review.scorePlaceholderId,
    proposedComponents: review.proposedComponents,
    participantMessage: review.participantMessage,
    requesterId: review.requesterId,
    requesterKind: review.requesterKind,
    invitationId: review.invitationId,
    clientMutationId: review.clientMutationId,
    baseScoreRevision: review.baseScoreRevision,
    requestedAt: review.requestedAt,
    state: state,
    decisionActorId: actorId,
    decisionTime: now,
    decisionMessage: message,
    resultingAttemptId: resultingAttemptId,
    revision: review.revision,
  );

  ScorePlaceholder _slotAfter(
    ScorePlaceholder placeholder, {
    required ScorePlaceholderState state,
    int? scoreRevision,
    Id? currentAttemptId,
    int? reviewClosedScoreRevision,
  }) => ScorePlaceholder(
    id: placeholder.id,
    contestId: placeholder.contestId,
    contestParticipationId: placeholder.contestParticipationId,
    assignmentId: placeholder.assignmentId,
    state: state,
    scoreRevision: scoreRevision ?? placeholder.scoreRevision,
    currentAttemptId: currentAttemptId ?? placeholder.currentAttemptId,
    lockedBy: placeholder.lockedBy,
    lockedAt: placeholder.lockedAt,
    reviewClosedScoreRevision:
        reviewClosedScoreRevision ?? placeholder.reviewClosedScoreRevision,
    revision: placeholder.revision,
  );

  /// The audit event of a decision: `review <verb>: pilot N; round R`, the
  /// same human form as the request's, with the director's note after it.
  AuditEvent _audit(
    _Slot slot,
    ReviewRequest decided,
    String verb,
    DateTime now,
    MutationMetadata metadata,
    String? note,
  ) => AuditEvent(
    id: _newId(),
    entityType: decided.entityType,
    entityId: decided.id,
    contestId: decided.contestId,
    action: AuditAction.scoreReview,
    actorId: decided.decisionActorId,
    authority: Authority.director,
    installationId: metadata.sourceInstallationId,
    device: metadata.sourceDevice,
    baseRevision: decided.revision,
    resultingRevision: decided.revision + 1,
    serverTimestamp: now,
    clientTimestamp: metadata.clientTime,
    reason:
        'review $verb: ${slot.pilotNumber == null ? '' : 'pilot ${slot.pilotNumber}; '}'
        'round ${slot.round}${note == null ? '' : '; $note'}',
    outcome: AuditOutcome.success,
  );
}

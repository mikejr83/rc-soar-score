part of 'scores_service.dart';

/// The longest explanation a participant can send with a review request.
const int reviewMessageMaxLength = 500;

/// The participant's side of score reviews: asking for a review of a score
/// the pilot or a helper entered, and reading where it stands.
///
/// A request is a proposal beside the score; it changes no score. It moves
/// the slot to `InReview`, which holds automatic acceptance of that one score
/// until a director decides (a later step).
class ReviewService {
  ReviewService(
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

  /// Asks for a review of the score on the flight of [access] in [round].
  ///
  /// The pilot and the slot come from [access] and the current matrix, never
  /// from the request. [baseScoreRevision] is the revision of the score the
  /// participant saw; the proposal replaces the whole component set of that
  /// score. A repeat of [clientMutationId] with the same proposal returns the
  /// first answer ([ReviewRequestResult.replayed]); with another it is a
  /// `mutation_conflict`.
  ///
  /// A locked score, group or round does not stop a request: the request is
  /// stored and no lock changes. The director unlocks the score to approve it.
  ///
  /// Throws a [ContestStateError] with `review_requests_disabled` (the
  /// contest does not take reviews), `scoring_closed` (the contest is locked
  /// or completed), `review_closed` (a director decided
  /// the score), `review_not_available` (the flight has no score yet) or
  /// `review_already_open`; and a [ParticipantSubmissionRefusal] for a proposal
  /// with a rejected or invalid field (the cumulative penalty is never
  /// accepted), one that changes no value (`no_change`), a score that moved
  /// since it was read (`score_changed`) or a reused mutation id.
  Future<ReviewRequestResult> request(
    ParticipantAccess access,
    int round, {
    required String clientMutationId,
    required int baseScoreRevision,
    required Map<String, Object?> components,
    String? message,
    int? flight,
  }) => repository.officialScoreRepository.withContestGate(
    access.contestId,
    () => _request(
      access,
      round,
      clientMutationId: clientMutationId,
      baseScoreRevision: baseScoreRevision,
      components: components,
      message: message,
      flight: flight,
    ),
  );

  /// Where the review of the flight of [access] in [round] stands: the latest
  /// request on it and whether another can be made now. Reads only.
  ///
  /// Throws an [EntityNotFoundError] when the pilot has no flight in [round].
  Future<ParticipantReviewState> state(
    ParticipantAccess access,
    int round, {
    int? flight,
  }) async {
    if (!access.hasPilotSubject) {
      throw ArgumentError('a helper session needs a pilot to act for');
    }
    final contest = await _scores._requireContest(access.contestId);
    final context = await _scores._configuration(contest);
    final found = await _find(access, contest, context, round, flight);
    return ParticipantReviewState(
      round: round,
      scoreRevision: found.placeholder?.scoreRevision ?? 0,
      components: found.current ?? const {},
      unavailableCode: found.refusal?.code,
      locked: found.locked,
      review: found.latest,
    );
  }

  Future<ReviewRequestResult> _request(
    ParticipantAccess access,
    int round, {
    required String clientMutationId,
    required int baseScoreRevision,
    required Map<String, Object?> components,
    String? message,
    int? flight,
  }) async {
    if (!access.hasPilotSubject) {
      throw ArgumentError('a helper session needs a pilot to act for');
    }
    final text = _messageOf(message);
    final contest = await _scores._requireContest(access.contestId);
    final context = await _scores._configuration(contest);

    // A repeat is answered before the current score is looked at: a decision
    // or a lock since the first request must not turn an accepted request
    // into a failure.
    final earlier = await repository.reviewRequestRepository
        .findByClientMutationId(contest.id, clientMutationId);
    if (earlier != null) {
      return _replay(
        access,
        round,
        earlier,
        baseScoreRevision,
        components,
        text,
        flight,
      );
    }

    final found = await _find(access, contest, context, round, flight);
    final refusal = found.refusal;
    if (refusal != null) throw refusal;
    final placeholder = found.placeholder!;
    if (placeholder.scoreRevision != baseScoreRevision) {
      throw ParticipantSubmissionRefusal(
        409,
        'score_changed',
        'the score changed since you opened it; reload it',
      );
    }

    final fieldErrors = _scores._participantFieldErrors(context, components);
    if (fieldErrors.isNotEmpty) {
      throw ParticipantSubmissionRefusal(
        400,
        'validation_failed',
        'the proposal has fields that are missing or not allowed',
        fieldErrors: fieldErrors,
      );
    }
    try {
      await _scores._calculate(context, components, placeholder.assignmentId);
    } on ScoringValidationError catch (error) {
      throw ParticipantSubmissionRefusal(
        400,
        'validation_failed',
        _scores._issueMessage(error.issues),
        fieldErrors: _scores._issueFieldErrors(error.issues),
      );
    }
    if (_scores._sameComponents(found.current!, components)) {
      throw ParticipantSubmissionRefusal(
        400,
        'no_change',
        'the proposal changes no value of the score',
      );
    }

    final now = _clock();
    final kind = access.signedIn
        ? ReviewRequesterKind.account
        : access.isHelper
        ? ReviewRequesterKind.guestHelper
        : ReviewRequesterKind.guestPilot;
    final review = ReviewRequest(
      id: _newId(),
      contestId: contest.id,
      scorePlaceholderId: placeholder.id,
      proposedComponents: components,
      participantMessage: text,
      requesterId: access.guestAccountId,
      requesterKind: kind,
      invitationId: access.signedIn ? null : access.invitation.id,
      clientMutationId: clientMutationId,
      baseScoreRevision: placeholder.scoreRevision,
      requestedAt: now,
      state: ReviewRequestState.submitted,
    );
    final held = ScorePlaceholder(
      id: placeholder.id,
      contestId: placeholder.contestId,
      contestParticipationId: placeholder.contestParticipationId,
      assignmentId: placeholder.assignmentId,
      state: ScorePlaceholderState.inReview,
      scoreRevision: placeholder.scoreRevision,
      currentAttemptId: placeholder.currentAttemptId,
      lockedBy: placeholder.lockedBy,
      lockedAt: placeholder.lockedAt,
      reviewClosedScoreRevision: placeholder.reviewClosedScoreRevision,
      revision: placeholder.revision,
    );
    final authority = ParticipantScoresService._authorityOf(access);
    final metadata = MutationMetadata(
      clientMutationId: clientMutationId,
      authority: authority,
      clientTime: now,
      actorId: access.guestAccountId,
    );
    final pilot = access.participation.participantNumber;
    final audit = AuditEvent(
      id: _newId(),
      entityType: review.entityType,
      entityId: review.id,
      contestId: contest.id,
      action: AuditAction.scoreReview,
      actorId: access.guestAccountId,
      authority: authority,
      baseRevision: 0,
      resultingRevision: 1,
      serverTimestamp: now,
      clientTimestamp: now,
      reason:
          'review requested: ${pilot == null ? '' : 'pilot $pilot; '}'
          'round $round; by ${reviewRequesterLabel(kind)}',
      outcome: AuditOutcome.success,
    );
    try {
      final stored = await repository.reviewRequestRepository.recordRequest(
        review,
        held,
        audit: audit,
        metadata: metadata,
      );
      return ReviewRequestResult(stored);
    } on SyncConstraintError catch (error) {
      if (error.kind != SyncConstraintKind.unique) rethrow;
      // A concurrent request with the same id stored first: this one is a
      // repeat of it. Otherwise another request holds the score.
      final winner = await repository.reviewRequestRepository
          .findByClientMutationId(contest.id, clientMutationId);
      if (winner != null) {
        return _replay(
          access,
          round,
          winner,
          baseScoreRevision,
          components,
          text,
          flight,
        );
      }
      throw _alreadyOpen();
    } on StaleRevisionError {
      // The score changed (a decision, a submission, another request) after
      // it was read.
      throw ParticipantSubmissionRefusal(
        409,
        'score_changed',
        'the score changed since you opened it; reload it',
      );
    }
  }

  /// The first answer to [earlier]'s mutation id: it must be this pilot's own
  /// request for [round] with the same base revision and proposal, else the id was reused.
  Future<ReviewRequestResult> _replay(
    ParticipantAccess access,
    int round,
    ReviewRequest earlier,
    int baseScoreRevision,
    Map<String, Object?> components,
    String? message,
    int? flight,
  ) async {
    final placeholder = await repository.scorePlaceholderRepository.findById(
      earlier.scorePlaceholderId,
    );
    final assignment = placeholder == null
        ? null
        : await repository.matrixAssignmentRepository.findById(
            placeholder.assignmentId,
          );
    final scheduled = assignment == null
        ? null
        : await repository.roundRepository.findById(
            assignment.scheduledRoundId,
          );
    // The route names the round a flight is credited to, which a late add
    // flown later can differ from its scheduled round. The stored assignment
    // keeps it even after a move or a discard replaced the flight.
    final credited = assignment == null
        ? null
        : await repository.roundRepository.findById(assignment.creditedRoundId);
    if (placeholder == null ||
        assignment == null ||
        scheduled == null ||
        earlier.contestId != access.contestId ||
        placeholder.contestParticipationId != access.participationId ||
        (credited?.ordinal ?? scheduled.ordinal) != round ||
        (flight != null && assignment.flightSequence != flight) ||
        earlier.requesterId != access.guestAccountId ||
        earlier.baseScoreRevision != baseScoreRevision ||
        earlier.participantMessage != message ||
        !_scores._sameComponents(earlier.proposedComponents, components)) {
      throw ParticipantSubmissionRefusal(
        409,
        'mutation_conflict',
        'this request id was already used for a different request',
      );
    }
    return ReviewRequestResult(earlier, replayed: true);
  }

  /// The flight's slot with what a review of it starts from, the latest
  /// request on it and the reason a new one is refused, if any.
  ///
  /// A refusal never hides the score and review: a closed flight still
  /// answers what stands on it. A lock is no refusal; it is reported in
  /// [_ReviewTarget.locked].
  Future<_ReviewTarget> _find(
    ParticipantAccess access,
    Contest contest,
    _Configuration context,
    int round,
    int? flight,
  ) async {
    final flights = await _scores._participantFlights(access);
    final found = flights.find(round, sequence: flight);
    if (found == null || found.placeholder == null) {
      throw EntityNotFoundError(
        entityType: 'Round',
        entityId: access.participationId,
      );
    }
    var placeholder = found.placeholder!;
    ContestStateError? refusal;
    // The slot guard (moved or retired pilot, ...). Locks are looked at but
    // do not refuse a review. It also takes the slot for update; when it
    // refuses, the flight's own read of the slot stands in.
    var lockedAbove = false;
    if (flight != null && !found.canBeSubmitted && !found.hasScore) {
      refusal = ContestStateError(
        'flight_replaced',
        'a re-flight replaces this flight; score the re-flight',
      );
    } else {
      try {
        final slot = await _scores._requireSlot(
          access.contestId,
          found.assignment.id,
          ignoreLocks: true,
        );
        placeholder = slot.placeholder;
        lockedAbove = slot.lockedAbove;
      } on ContestStateError catch (error) {
        refusal = error;
      }
    }
    final reviews = await repository.reviewRequestRepository
        .listForScorePlaceholder(placeholder.id);
    final official = await repository.officialScoreRepository
        .currentForPlaceholder(placeholder.id);
    final attempt = placeholder.currentAttemptId == null
        ? null
        : (await repository.scoreAttemptRepository.findByIds([
            placeholder.currentAttemptId!,
          ])).values.firstOrNull;
    final current =
        official != null && official.scoreRevision == placeholder.scoreRevision
        ? official.components
        : attempt?.rawComponents;
    final latest = reviews.isEmpty ? null : reviews.last;

    // The same reasons as the request, in the order a request meets them.
    if (_closedToParticipants(access, contest)) {
      refusal = ContestStateError(
        'scoring_closed',
        'the contest is closed to participant changes',
      );
    } else if ((await repository.contestParticipationRepository.findById(
          access.participationId,
        ))?.retiredAtRound !=
        null) {
      // Read under the gate, not from the access loaded before it. The slot
      // guard only looks at retirement as of the flight's own round;
      // a pilot who retired from a later round takes no new review either.
      // Their scores and reviews stay readable.
      refusal = ContestStateError(
        'pilot_retired',
        'the pilot has retired, so no review can be requested',
      );
    } else if (!context.revision.config.coreOptions.reviewRequestsEnabled) {
      refusal = ContestStateError(
        'review_requests_disabled',
        'the director does not take score review requests in this contest',
      );
    } else if (placeholder.scoreRevision == 0 || current == null) {
      refusal = ContestStateError(
        'review_not_available',
        'this flight has no score to review yet',
      );
    } else if (official != null &&
        official.scoreRevision > placeholder.scoreRevision) {
      // A director's correction reached the service in pieces (an older
      // installation sends the official score and the slot in separate
      // exchanges): the slot has yet to advance to the score that stands.
      // A review of the old revision would be left open on a replaced score.
      refusal = ContestStateError(
        'score_changed',
        'the score is being updated; refresh and try again',
      );
    } else if (reviews.any((r) => r.isOpen) ||
        placeholder.state == ScorePlaceholderState.inReview) {
      refusal = _alreadyOpen();
    } else if (refusal != null) {
      // A moved or replaced slot, kept from above.
    } else if (placeholder.isReviewClosed(official)) {
      refusal = ContestStateError(
        'review_closed',
        'the director has decided this score; it cannot be reviewed',
      );
    } else {
      try {
        _scores._requireScoringAllowed(contest);
      } on ContestStateError catch (error) {
        refusal = error;
      }
    }
    return _ReviewTarget(
      placeholder: placeholder,
      current: current,
      latest: latest,
      refusal: refusal,
      locked: placeholder.isLocked || lockedAbove,
    );
  }

  /// True when participants cannot change anything now: the same reasons the
  /// session layer refuses a write for.
  bool _closedToParticipants(ParticipantAccess access, Contest contest) =>
      access.readOnly ||
      contest.lifecycleState == LifecycleState.completed ||
      contest.adminLock == AdminLock.locked ||
      contest.scoringAccess != ScoringAccess.open;

  ContestStateError _alreadyOpen() => ContestStateError(
    'review_already_open',
    'a review of this score is already waiting for the director',
  );

  /// The message trimmed to null when blank. Throws a refusal for one over
  /// [reviewMessageMaxLength] characters.
  String? _messageOf(String? message) {
    final text = message?.trim();
    if (text == null || text.isEmpty) return null;
    if (text.runes.length > reviewMessageMaxLength) {
      throw ParticipantSubmissionRefusal(
        400,
        'validation_failed',
        'the message is too long',
        fieldErrors: const [SubmissionFieldError('message', 'out_of_range')],
      );
    }
    return text;
  }
}

class _ReviewTarget {
  const _ReviewTarget({
    this.placeholder,
    this.current,
    this.latest,
    this.refusal,
    this.locked = false,
  });

  final ScorePlaceholder? placeholder;

  /// The components of the score that stands on the slot now.
  final Map<String, Object?>? current;
  final ReviewRequest? latest;
  final ContestStateError? refusal;

  /// True when the score, its group or its round is locked.
  final bool locked;
}

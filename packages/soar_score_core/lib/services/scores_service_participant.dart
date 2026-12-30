part of 'scores_service.dart';

/// A pilot's own score submission (`POST /self-scoring/rounds/{round}/scores`),
/// on top of the checks and the store of a director's entry.
extension ParticipantScoresService on ScoresService {
  /// Stores the score the pilot of [access] submits for [round], as a
  /// preliminary score.
  ///
  /// The pilot and the slot come from [access] and the current matrix, never
  /// from the request. The submission is stored as a score attempt with
  /// authority `Participant` (the guest as actor, the invitation as access
  /// reference) and the slot becomes `Submitted`; no official score is made,
  /// so official results and the public site do not see it. A `Ready`
  /// contest moves to `Running` in the same transaction. The director's own
  /// entry for the slot is what makes it official.
  ///
  /// When the contest accepts scores on its own and this submission completes
  /// its round or group, the same transaction makes it (and the other waiting
  /// submissions of the round or group) official; see
  /// [AutomaticOfficializationService.evaluateAutomaticOfficialization].
  ///
  /// A repeat of [clientMutationId] with the same components returns the
  /// first answer ([ParticipantSubmission.replayed]); with other components
  /// it is a `mutation_conflict`.
  ///
  /// [taskCode] names the task the times were entered for. A round with a
  /// task takes only a score that names the task it has now (`task_changed`),
  /// and one without a task takes none (`task_not_set`). It is ignored for a
  /// discipline without tasks.
  ///
  /// Throws a [ParticipantSubmissionRefusal] for a stale matrix, a round that
  /// is not the pilot's next, a slot that already has a score, a rejected
  /// field (the cumulative penalty is never accepted) or a reused mutation
  /// id; an [EntityNotFoundError] when the pilot has no flight in [round];
  /// and a [ContestStateError] for a locked group or score, a retired pilot
  /// or a contest that takes no scores.
  Future<ParticipantSubmission> submitParticipantScore(
    ParticipantAccess access,
    int round, {
    required String clientMutationId,
    required int matrixRevision,
    required Map<String, Object?> components,
    String? sourceDevice,
    int? flight,
    String? taskCode,
  }) => repository.officialScoreRepository.withContestGate(
    access.contestId,
    () async {
      Future<ParticipantSubmission> submit() => _submitParticipantScore(
        access,
        round,
        clientMutationId: clientMutationId,
        matrixRevision: matrixRevision,
        components: components,
        sourceDevice: sourceDevice,
        flight: flight,
        taskCode: taskCode,
      );
      final stored = await submit();
      // The submission may complete its round or group. The acceptances and
      // the recalculation of the results run in their own savepoint of this
      // transaction: they commit with the pilot's score or not at all, so a
      // failure leaves the submission waiting and the standings as they
      // were. A repeat of the request runs it again, which finishes what a
      // failed run left. A busy contest escapes to the caller.
      final AutomaticOfficialization run;
      try {
        run = await officializeAndRecalculate(access.contestId);
      } on ContestBusyError {
        rethrow;
      } on Object catch (error) {
        _logger.warning(
          'Automatic officialization failed after a submission in contest '
          '${access.contestId}: ${error.runtimeType}',
        );
        return stored;
      }
      // A repeat is answered again from what is stored now.
      if (stored.replayed) return run.changedScores ? submit() : stored;
      return stored.copyWithOfficialization(
        run.promoted.contains(stored.assignmentId),
        officialRevision: run.revisions[stored.assignmentId],
      );
    },
  );

  Future<ParticipantSubmission> _submitParticipantScore(
    ParticipantAccess access,
    int round, {
    required String clientMutationId,
    required int matrixRevision,
    required Map<String, Object?> components,
    String? sourceDevice,
    int? flight,
    String? taskCode,
  }) async {
    if (!access.hasPilotSubject) {
      throw ArgumentError('a helper session needs a pilot to act for');
    }
    final contest = await _requireContest(access.contestId);
    final context = await _configuration(contest);

    // A repeat is answered from the stored attempt, before the current
    // matrix is looked at: a redraw since the first request must not turn an
    // accepted submission into a failure.
    final earlier = await repository.scoreAttemptRepository
        .findByClientMutationId(contest.id, clientMutationId);
    if (earlier != null) {
      return _participantReplay(
        access,
        round,
        context,
        earlier,
        components,
        flight: flight,
        taskCode: taskCode,
      );
    }
    final slot = await _participantSlot(access, round, flight);
    final revision = await repository.matrixRevisionRepository.findById(
      slot.assignment.matrixRevisionId,
    );
    final latest = await repository.matrixRevisionRepository.latestForContest(
      contest.id,
    );
    if (revision == null ||
        latest == null ||
        revision.id != latest.id ||
        revision.revisionNumber != matrixRevision) {
      throw ParticipantSubmissionRefusal(
        409,
        'stale_matrix',
        'the draw changed since you opened this round; reload it',
      );
    }

    if (slot.placeholder.scoreRevision > 0) {
      throw ParticipantSubmissionRefusal(
        409,
        'score_already_submitted',
        'this flight already has a score',
        accepted: await _accepted(context, slot, round),
      );
    }
    final next = await _nextParticipantRound(access, slot.assignment);
    if (next.earlierUnscored != null) {
      throw ParticipantSubmissionRefusal(
        409,
        'out_of_order',
        'round ${next.earlierUnscored} has to be scored first',
      );
    }

    // Before the fields, which an older task may not even have.
    final task = await _roundTask(context.revision, slot.assignment.id);
    if (task.hasTasks) {
      if (task.code == null) {
        throw ParticipantSubmissionRefusal(
          409,
          'task_not_set',
          'This round has no task yet.',
        );
      }
      if (taskCode != task.code) {
        throw ParticipantSubmissionRefusal(
          409,
          'task_changed',
          'The task of this round changed.',
          currentTaskCode: task.code,
        );
      }
    }

    final fieldErrors = _participantFieldErrors(context, components);
    if (fieldErrors.isNotEmpty) {
      throw ParticipantSubmissionRefusal(
        400,
        'validation_failed',
        'the score has fields that are missing or not allowed',
        fieldErrors: fieldErrors,
      );
    }

    _requireScoringAllowed(contest);
    if (slot.placeholder.isLocked) {
      throw ContestStateError(
        'score_locked',
        'this score is locked; ask the director',
      );
    }
    final CalculatedFlight calculated;
    try {
      calculated = await _calculate(context, components, slot.assignment.id);
    } on ScoringValidationError catch (error) {
      throw ParticipantSubmissionRefusal(
        400,
        'validation_failed',
        _issueMessage(error.issues),
        fieldErrors: _issueFieldErrors(error.issues),
      );
    }

    // The pilot's score is preliminary: an attempt and a `Submitted` slot,
    // no official score. The director's entry makes it official.
    final now = _clock();
    final attempt = ScoreAttempt(
      id: _newId(),
      contestId: contest.id,
      scorePlaceholderId: slot.placeholder.id,
      configRevisionId: context.revision.id,
      matrixRevisionId: slot.assignment.matrixRevisionId,
      rawComponents: components,
      actorId: access.guestAccountId,
      authority: _authorityOf(access),
      invitationId: access.invitation.id,
      sourceDevice: sourceDevice,
      clientMutationId: clientMutationId,
      baseScoreRevision: 0,
      acceptedAt: now,
    );
    final placeholder = ScorePlaceholder(
      id: slot.placeholder.id,
      contestId: contest.id,
      contestParticipationId: slot.placeholder.contestParticipationId,
      assignmentId: slot.placeholder.assignmentId,
      state: ScorePlaceholderState.submitted,
      scoreRevision: 1,
      currentAttemptId: attempt.id,
      lockedBy: slot.placeholder.lockedBy,
      lockedAt: slot.placeholder.lockedAt,
      revision: slot.placeholder.revision,
    );
    final metadata = MutationMetadata(
      clientMutationId: clientMutationId,
      authority: _authorityOf(access),
      clientTime: now,
      actorId: access.guestAccountId,
    );
    try {
      await repository.scoreAttemptRepository.recordAttempt(
        attempt,
        placeholder,
        contest: contest.lifecycleState == LifecycleState.ready
            ? contest.copyWithState(
                lifecycleState: LifecycleState.running,
                updatedAt: now,
              )
            : null,
        metadata: metadata,
      );
    } on SyncConstraintError catch (error) {
      // A concurrent request with the same id stored its attempt first: this
      // one is a repeat of it.
      if (error.kind != SyncConstraintKind.unique) rethrow;
      final winner = await repository.scoreAttemptRepository
          .findByClientMutationId(contest.id, clientMutationId);
      if (winner == null) rethrow;
      return _participantReplay(
        access,
        round,
        context,
        winner,
        components,
        flight: flight,
        taskCode: taskCode,
      );
    } on StaleRevisionError {
      // A concurrent request stored a score for the slot first.
      final current = await repository.scorePlaceholderRepository
          .findForAssignment(slot.assignment.id);
      if (current == null || current.scoreRevision == 0) rethrow;
      throw ParticipantSubmissionRefusal(
        409,
        'score_already_submitted',
        'this flight already has a score',
        accepted: await _accepted(
          context,
          _Slot(slot.assignment, current, round: slot.round),
          round,
        ),
      );
    }
    return ParticipantSubmission(
      assignmentId: slot.assignment.id,
      round: round,
      components: components,
      revision: 1,
      enteredAt: attempt.acceptedAt,
      calculated: calculated,
      authority: _authorityOf(access),
      nextRound: (await _nextParticipantRound(access, slot.assignment)).after,
      taskCode: task.code,
    );
  }

  /// The authority a score entered through [access] carries: a helper's
  /// session acts as Helper, the pilot's own as Participant.
  static Authority _authorityOf(ParticipantAccess access) =>
      access.isHelper ? Authority.helper : Authority.participant;

  /// The pilot's flight in [round] of the current matrix: the one with
  /// flight sequence [flight], else the first the pilot still owes (the
  /// original when nothing is owed).
  Future<_Slot> _participantSlot(
    ParticipantAccess access,
    int round,
    int? flight,
  ) async {
    final flights = await _participantFlights(access);
    final found = flights.find(round, sequence: flight);
    if (found == null) {
      throw EntityNotFoundError(
        entityType: 'Round',
        entityId: access.participationId,
      );
    }
    // A flight a claimed re-flight replaces is not flown again: it takes no
    // new score, but one it already has is still answered as stored.
    if (flight != null && !found.canBeSubmitted && !found.hasScore) {
      throw ParticipantSubmissionRefusal(
        409,
        'flight_replaced',
        'a re-flight replaces this flight; score the re-flight',
      );
    }
    return _requireSlot(access.contestId, found.assignment.id);
  }

  Future<ParticipantFlights> _participantFlights(
    ParticipantAccess access,
  ) async => ParticipantFlights.load(
    repository,
    access,
    rounds: (await repository.roundRepository.listForContest(access.contestId))
        .where((r) => r.isCurrent)
        .toList(),
  );

  /// The flights around [current] for the pilot, in the order they are
  /// flown: [_NextRound.earlierUnscored] is the round of the first earlier
  /// flight without a score (the pilot may not skip it) and
  /// [_NextRound.after] the round of the first later flight without one. A
  /// flight a claimed re-flight replaces does not have to be scored.
  Future<_NextRound> _nextParticipantRound(
    ParticipantAccess access,
    MatrixAssignment current,
  ) async {
    final flights = await _participantFlights(access);
    final here = flights.flights
        .where((f) => f.assignment.id == current.id)
        .firstOrNull;
    if (here == null) return const _NextRound(null, null);
    int? earlier;
    int? after;
    for (final f in flights.flights) {
      if (f.assignment.id == current.id) continue;
      if (access.participation.hasRetiredBy(f.round.ordinal)) continue;
      if (!f.owesScore) continue;
      final before =
          f.round.ordinal < here.round.ordinal ||
          (f.round.ordinal == here.round.ordinal && f.sequence < here.sequence);
      if (before) {
        earlier ??= f.round.ordinal;
      } else {
        after ??= f.round.ordinal;
      }
    }
    return _NextRound(earlier, after);
  }

  /// The first answer to a mutation id that was stored before, worked out
  /// from the stored attempt: it must be this pilot's own submission for
  /// [round] with the same components, else the id was reused
  /// (`mutation_conflict`). The next round is worked out from the pilot's
  /// scores now.
  Future<ParticipantSubmission> _participantReplay(
    ParticipantAccess access,
    int round,
    _Configuration context,
    ScoreAttempt earlier,
    Map<String, Object?> components, {
    int? flight,
    String? taskCode,
  }) async {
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
    if (placeholder == null ||
        assignment == null ||
        scheduled == null ||
        earlier.contestId != access.contestId ||
        placeholder.contestParticipationId != access.participationId ||
        scheduled.ordinal != round ||
        // A request that names a flight is for that flight; one that omits it
        // is answered whatever flight it first scored.
        (flight != null && assignment.flightSequence != flight) ||
        earlier.authority != _authorityOf(access) ||
        !_sameComponents(earlier.rawComponents, components)) {
      throw ParticipantSubmissionRefusal(
        409,
        'mutation_conflict',
        'this request id was already used for a different score',
      );
    }
    // The score is answered under the task it was entered for: the round's
    // task can have changed since, once the score was discarded.
    var entered = context;
    var task = await _roundTask(context.revision, assignment.id);
    if (task.hasTasks) {
      final revision = await repository.contestConfigurationRevisionRepository
          .findById(earlier.configRevisionId);
      if (revision != null) {
        entered = _Configuration(revision);
        task = await _roundTask(revision, assignment.id);
      }
      if (taskCode != task.code) {
        throw ParticipantSubmissionRefusal(
          409,
          'mutation_conflict',
          'this request id was already used for a different score',
        );
      }
    }
    // The submission may have been made official on its own since.
    final official = await repository.officialScoreRepository
        .currentForPlaceholder(placeholder.id);
    final accepted =
        official != null &&
        official.selectionOrigin == SelectionOrigin.automatic &&
        official.scoreAttemptId == earlier.id;
    return ParticipantSubmission(
      assignmentId: assignment.id,
      round: round,
      components: earlier.rawComponents,
      revision: accepted ? official.scoreRevision : 1,
      enteredAt: earlier.acceptedAt,
      calculated: await _calculate(
        entered,
        earlier.rawComponents,
        assignment.id,
      ),
      taskCode: task.code,
      authority: earlier.authority,
      nextRound: (await _nextParticipantRound(access, assignment)).after,
      replayed: true,
      isOfficial: accepted,
    );
  }

  /// The score that stands on the slot, for `score_already_submitted`: the
  /// director's official score when there is one, else the pilot's attempt.
  Future<ParticipantSubmission> _accepted(
    _Configuration context,
    _Slot slot,
    int round,
  ) async {
    final official = await repository.officialScoreRepository
        .currentForPlaceholder(slot.placeholder.id);
    final task = await _roundTask(context.revision, slot.assignment.id);
    if (official != null) {
      return ParticipantSubmission(
        assignmentId: slot.assignment.id,
        round: round,
        components: official.components,
        revision: official.scoreRevision,
        enteredAt: official.setAt,
        calculated: await _calculate(
          context,
          official.components,
          slot.assignment.id,
        ),
        // An automatically accepted score is still its entrant's own, the
        // pilot's or the helper's.
        authority: official.selectionOrigin == SelectionOrigin.automatic
            ? (await repository.scoreAttemptRepository.findByIds([
                    official.scoreAttemptId,
                  ])).values.firstOrNull?.authority ??
                  Authority.participant
            : Authority.director,
        isOfficial: true,
        taskCode: task.code,
      );
    }
    final attempt = (await repository.scoreAttemptRepository
        .latestForPlaceholder(slot.placeholder.id))!;
    return ParticipantSubmission(
      assignmentId: slot.assignment.id,
      round: round,
      components: attempt.rawComponents,
      revision: slot.placeholder.scoreRevision,
      enteredAt: attempt.acceptedAt,
      calculated: await _calculate(
        context,
        attempt.rawComponents,
        slot.assignment.id,
      ),
      authority: attempt.authority,
      taskCode: task.code,
    );
  }

  /// Whether the contest's discipline flies a task each round, and the code
  /// of the task [revision] gives the round the flight is credited to.
  Future<({bool hasTasks, String? code})> _roundTask(
    ContestConfigurationRevision revision,
    Id assignmentId,
  ) async {
    final profile = await resolveContestProfile(
      repository,
      revision,
      notSupported: (name) => 'score entry is not available for $name yet',
    );
    if (profile.tasks.isEmpty) return (hasTasks: false, code: null);
    final assignment = await repository.matrixAssignmentRepository.findById(
      assignmentId,
    );
    final round = assignment == null
        ? null
        : await repository.roundRepository.findById(assignment.creditedRoundId);
    return (
      hasTasks: true,
      code: round == null
          ? null
          : roundTaskOf(profile, revision, round.ordinal)?.code,
    );
  }

  List<SubmissionFieldError> _participantFieldErrors(
    _Configuration context,
    Map<String, Object?> components,
  ) => [
    // Only the director applies the cumulative penalty, whatever its value.
    if (components.containsKey('cumulative_penalty'))
      const SubmissionFieldError('cumulative_penalty', 'not_allowed'),
  ];

  /// What is wrong with a refused score, in the engine's own words.
  String _issueMessage(List<ScoringIssue> issues) =>
      {for (final issue in issues) issue.message}.join(' ');

  /// The refused fields by the key the client sent. The shared time rules name
  /// the flight time `time`; the component is `time_flown`. An unknown field
  /// keeps its key, even when that is `time`.
  List<SubmissionFieldError> _issueFieldErrors(List<ScoringIssue> issues) => [
    for (final issue in issues)
      SubmissionFieldError(
        switch (issue.fieldId) {
          null => 'score',
          'time' when issue.code != 'unknown_field' => 'time_flown',
          final field => field,
        },
        switch (issue.code) {
          'required' => 'required',
          'unknown_field' || 'derived_field' => 'not_allowed',
          'wrong_type' || 'invalid_type' => 'wrong_type',
          'not_allowed' => 'not_allowed',
          _ => 'out_of_range',
        },
      ),
  ];

  bool _sameComponents(Map<String, Object?> a, Map<String, Object?> b) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      if (!b.containsKey(entry.key) || b[entry.key] != entry.value) {
        return false;
      }
    }
    return true;
  }
}

class _NextRound {
  const _NextRound(this.earlierUnscored, this.after);

  final int? earlierUnscored;
  final int? after;
}

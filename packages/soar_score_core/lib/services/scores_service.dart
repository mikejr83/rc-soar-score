import 'dart:convert';

import 'package:equatable/equatable.dart';
import 'package:logging/logging.dart';

import '../enums/admin_lock.dart';
import '../enums/audit_action.dart';
import '../enums/audit_outcome.dart';
import '../enums/review_request_state.dart';
import '../enums/review_requester_kind.dart';
import '../enums/round_status.dart';
import '../enums/authority.dart';
import '../enums/existing_score_handling.dart';
import '../enums/lifecycle_state.dart';
import '../enums/officialization_mode.dart';
import '../enums/score_placeholder_state.dart';
import '../enums/scoring_access.dart';
import '../enums/selection_origin.dart';
import '../errors/contest_state_error.dart';
import '../errors/entity_not_found_error.dart';
import '../errors/scoring_validation_error.dart';
import '../errors/sync_constraint_error.dart';
import '../models/contest/contest.dart';
import '../models/contest/contest_configuration_revision.dart';
import '../models/id.dart';
import '../models/shared/versioned_payload.dart';
import '../models/sync/audit_event.dart';
import '../models/matrix/matrix_assignment.dart';
import '../models/scores/official_score.dart';
import '../models/scores/pending_promotion.dart';
import '../models/scores/review_request.dart';
import '../models/scores/score_attempt.dart';
import '../models/scores/score_placeholder.dart';
import '../repositories/already_stored_error.dart';
import '../repositories/mutation_metadata.dart';
import '../repositories/promotion_intent_policy.dart';
import '../repositories/recorded_score.dart';
import '../repositories/repository.dart';
import '../repositories/contest_busy_error.dart';
import '../repositories/stale_revision_error.dart';
import '../scoring/profile/scoring_engine_profile.dart';
import '../scoring/profile/scoring_issue.dart';
import '../scoring/profile/scoring_profile.dart';
import '../scoring/task/task_definition.dart';
import 'bulk_score_entry.dart';
import 'calculated_flight.dart';
import 'contest_scores.dart';
import 'director_review.dart';
import 'invitations/participant_access.dart';
import 'participant_flights.dart';
import 'participant_review.dart';
import 'participant_submission.dart';
import 'landing_bonus.dart';
import 'results_service.dart';
import 'score_correction_audit.dart';
import 'score_entry_result.dart';
import 'round_task.dart';
import 'score_history.dart';
import 'reflight_claims.dart';
import 'review_supersession.dart';
import 'scoring_profile_resolver.dart';
import 'matrix/re_flight_service.dart';

part 'scores_service_automatic.dart';
part 'scores_service_bulk.dart';
part 'scores_service_review_decision.dart';
part 'scores_service_participant.dart';
part 'scores_service_promotion.dart';
part 'scores_service_review.dart';

final _logger = Logger('ScoresService');

/// Reads the scores of a contest and lets the director enter an official
/// score for a pilot in a group.
///
/// An entry stores the attempt (the raw components as the director gave
/// them), the official score taken from it and the placeholder in its new
/// state, in one transaction. The first accepted score also moves a `Ready`
/// contest to `Running`. Entering a score for a slot that already has one is
/// a correction: it adds the next score revision, keeps the earlier ones and
/// leaves a `ScoreAttempt` audit event naming the pilot and round, stored
/// with it (see `ScoreCorrectionAudit`). A first entry leaves none.
///
/// Every registered duration discipline scores through the same path.
class ScoresService {
  ScoresService(
    this.repository, {
    DateTime Function()? clock,
    Id Function()? newId,
    PromotionIntentPolicy? promotionIntents,
  }) : _clock = clock ?? DateTime.now,
       _newId = newId ?? Id.create,
       _promotionIntents = promotionIntents ?? const NoPromotionIntents();

  /// Starts the reason of an authorised correction of a locked score (or of a
  /// score in a completed contest).
  static const String lockedCorrectionPrefix = 'Locked score corrected: ';

  /// The reason stored with a first entry that gives none.
  static const String defaultReason = 'Entered by the director';

  final Repository repository;
  final DateTime Function() _clock;
  final Id Function() _newId;
  final PromotionIntentPolicy _promotionIntents;

  /// Every score slot of the current matrix of contest [contestId], with the
  /// scored and total count of each round.
  ///
  /// Throws an [EntityNotFoundError] when the contest does not exist. A
  /// contest that is not drawn yet has no slots.
  Future<ContestScores> list(Id contestId) async {
    await _requireContest(contestId);
    final rounds =
        (await repository.roundRepository.listForContest(contestId))
            .where((round) => round.isCurrent)
            .toList()
          ..sort((a, b) => a.ordinal.compareTo(b.ordinal));
    final placeholders = {
      for (final placeholder
          in await repository.scorePlaceholderRepository.listForContest(
            contestId,
          ))
        placeholder.assignmentId: placeholder,
    };

    final participations = {
      for (final participation
          in await repository.contestParticipationRepository.listForContest(
            contestId,
          ))
        participation.id: participation,
    };

    // The slots of a pilot who retired stay in the list; the counts leave out
    // the ones nobody can fill (see RoundProgress.count).
    final pending = await repository.scoreAttemptRepository
        .latestForPlaceholders([
          for (final placeholder in placeholders.values)
            if (placeholder.state == ScorePlaceholderState.submitted ||
                placeholder.state == ScorePlaceholderState.inReview)
              placeholder.id,
        ]);
    final officials = await repository.officialScoreRepository
        .currentForPlaceholders([
          for (final placeholder in placeholders.values) placeholder.id,
        ]);
    // Who first entered each official score's values; the slot's pending
    // attempt does not say once the score is official.
    final adopted = await repository.scoreAttemptRepository.findByIds([
      for (final official in officials.values) official.scoreAttemptId,
    ]);
    final waiting = {
      for (final intent
          in await repository.promotionIntentRepository.pendingForContest(
            contestId,
          ))
        intent.assignmentId: intent,
    };
    final claims = await ReflightClaims.load(repository, contestId);
    // One read for every round's locked groups (the statement budget of the
    // score list allows none per round).
    final lockedGroupsOf = <Id, List<int>>{};
    for (final group in await repository.roundGroupRepository.listForContest(
      contestId,
    )) {
      if (group.isLocked) {
        (lockedGroupsOf[group.roundId] ??= []).add(group.groupNumber);
      }
    }
    final slots = <ScoreSlot>[];
    final progress = <RoundProgress>[];
    for (final round in rounds) {
      final live = await repository.matrixAssignmentRepository.listLiveForRound(
        round.id,
      );
      progress.add(
        RoundProgress.count(
          round,
          live,
          placeholders: placeholders,
          participations: participations,
          excused: claims.excusedSources(live),
          lockedGroups: lockedGroupsOf[round.id] ?? const [],
        ),
      );
      for (final assignment in live) {
        final placeholder = placeholders[assignment.id];
        if (placeholder == null) continue;
        slots.add(
          ScoreSlot(
            placeholder: placeholder,
            officialScore: officials[placeholder.id],
            pendingAttempt: pending[placeholder.id],
            pendingPromotion: waiting[assignment.id],
            officialAttemptAuthority:
                adopted[officials[placeholder.id]?.scoreAttemptId]?.authority,
          ),
        );
      }
    }
    return ContestScores(slots: slots, rounds: progress);
  }

  /// Every submission to the slot [assignmentId] of contest [contestId],
  /// oldest first: each official revision with its reason, who set it and
  /// when, and the attempts that never became official: a participant's
  /// entry that lost to the director's decision, or the newest one while the
  /// slot is still Submitted or InReview (pending).
  ///
  /// Throws an [EntityNotFoundError] for an unknown contest or slot. A slot
  /// that was moved keeps its history.
  Future<ScoreHistory> history(Id contestId, Id assignmentId) async {
    await _requireContest(contestId);
    final assignment = await repository.matrixAssignmentRepository.findById(
      assignmentId,
    );
    final placeholder = assignment == null || assignment.contestId != contestId
        ? null
        : await repository.scorePlaceholderRepository.findForAssignment(
            assignmentId,
          );
    if (placeholder == null) {
      throw EntityNotFoundError(
        entityType: 'MatrixAssignment',
        entityId: assignmentId,
      );
    }
    final chain = <({ScorePlaceholder placeholder, MatrixAssignment? reset})>[
      (placeholder: placeholder, reset: null),
    ];
    var next = assignment!;
    final seen = <Id>{next.id};
    while (next.existingScoreHandling == ExistingScoreHandling.reset &&
        next.sourceAssignmentId != null) {
      final previous = await repository.matrixAssignmentRepository.findById(
        next.sourceAssignmentId!,
      );
      if (previous == null ||
          previous.contestId != contestId ||
          previous.scheduledRoundId != next.scheduledRoundId ||
          previous.group != next.group ||
          previous.lane != next.lane ||
          !seen.add(previous.id)) {
        break;
      }
      final oldPlaceholder = await repository.scorePlaceholderRepository
          .findForAssignment(previous.id);
      if (oldPlaceholder == null) break;
      chain.add((placeholder: oldPlaceholder, reset: next));
      next = previous;
    }
    final entries = <ScoreHistoryEntry>[];
    for (final item in chain.reversed) {
      final slot = item.placeholder;
      final reset = item.reset;
      final attempts = await repository.scoreAttemptRepository
          .listForPlaceholder(slot.id);
      final officials = {
        for (final score
            in await repository.officialScoreRepository.listForPlaceholder(
              slot.id,
            ))
          score.scoreAttemptId: score,
      };
      final awaiting =
          slot.state == ScorePlaceholderState.submitted ||
          slot.state == ScorePlaceholderState.inReview;
      final current = officials.values.fold<int>(
        0,
        (best, score) =>
            score.scoreRevision > best ? score.scoreRevision : best,
      );
      entries.addAll([
        for (final (i, attempt) in attempts.indexed)
          if (officials[attempt.id] case final official?)
            ScoreHistoryEntry(
              attemptId: attempt.id,
              outcome: official.scoreRevision == current
                  ? (reset == null
                        ? ScoreHistoryOutcome.current
                        : ScoreHistoryOutcome.discarded)
                  : ScoreHistoryOutcome.superseded,
              scoreRevision: official.scoreRevision,
              components: official.components,
              reason: official.reason,
              actorId: official.setBy,
              authority: attempt.authority,
              selectionOrigin: official.selectionOrigin,
              at: official.setAt,
              reviewClosed:
                  official.scoreRevision == current &&
                  slot.isReviewClosed(official),
              discardedBy: official.scoreRevision == current
                  ? reset?.actorId
                  : null,
              discardedAt: official.scoreRevision == current
                  ? reset?.createdAt
                  : null,
              discardReason: official.scoreRevision == current
                  ? reset?.reason
                  : null,
            )
          else
            ScoreHistoryEntry(
              attemptId: attempt.id,
              // Only the newest attempt can still be waiting for a decision.
              outcome: awaiting && i == attempts.length - 1
                  ? (reset == null
                        ? ScoreHistoryOutcome.pending
                        : ScoreHistoryOutcome.discarded)
                  : ScoreHistoryOutcome.notAdopted,
              components: attempt.rawComponents,
              actorId: attempt.actorId,
              authority: attempt.authority,
              discardedBy: awaiting && i == attempts.length - 1
                  ? reset?.actorId
                  : null,
              discardedAt: awaiting && i == attempts.length - 1
                  ? reset?.createdAt
                  : null,
              discardReason: awaiting && i == attempts.length - 1
                  ? reset?.reason
                  : null,
            ),
      ]);
    }
    return ScoreHistory(assignmentId: assignmentId, entries: entries);
  }

  /// Enters [components] as the official score of the slot [assignmentId].
  ///
  /// [baseScoreRevision] is the score revision the caller read from the
  /// slot's placeholder (0 for a slot with no score); a different stored
  /// revision is a [StaleRevisionError]. A repeated [clientMutationId]
  /// returns the entry it made the first time and stores nothing. A
  /// correction needs a [reason]; a first entry defaults to
  /// [defaultReason].
  ///
  /// [taskCode] is the task the caller entered the score for, in a discipline
  /// with tasks. When the round the flight is credited to has another task
  /// now, the entry is refused with a [TaskChangedError] before anything is
  /// stored. Without it the score counts for the task the round has now.
  ///
  /// Throws an [EntityNotFoundError] for an unknown contest or slot, a
  /// [ScoringValidationError] for components the discipline refuses, and a
  /// [ContestStateError] when the contest or slot cannot take a score.
  Future<ScoreEntryResult> enterOfficialScore(
    Id contestId,
    Id assignmentId, {
    required String clientMutationId,
    required int baseScoreRevision,
    required Map<String, Object?> components,
    String? reason,
    bool correctLocked = false,
    String? taskCode,
    required Id actorId,
    required MutationMetadata metadata,
  }) => repository.officialScoreRepository.withContestGate(
    contestId,
    () => _enterOfficialScore(
      contestId,
      assignmentId,
      clientMutationId: clientMutationId,
      baseScoreRevision: baseScoreRevision,
      components: components,
      reason: reason,
      correctLocked: correctLocked,
      taskCode: taskCode,
      actorId: actorId,
      metadata: metadata,
    ),
  );

  Future<ScoreEntryResult> _enterOfficialScore(
    Id contestId,
    Id assignmentId, {
    required String clientMutationId,
    required int baseScoreRevision,
    required Map<String, Object?> components,
    String? reason,
    required bool correctLocked,
    required String? taskCode,
    required Id actorId,
    required MutationMetadata metadata,
  }) async {
    final contest = await _requireContest(contestId);
    final context = await _configuration(contest);
    final prepared = await _prepare(
      contest,
      context,
      assignmentId,
      clientMutationId: clientMutationId,
      baseScoreRevision: baseScoreRevision,
      components: components,
      reason: reason,
      actorId: actorId,
      metadata: metadata,
      moveContest: true,
      correctLocked: correctLocked,
      taskCode: taskCode,
    );
    final replay = prepared.replay;
    if (replay != null) {
      // An earlier request may have stored the last score and failed before
      // it finalized the re-flight.
      await _finalizeReFlights(contestId, actorId: actorId, metadata: metadata);
      return replay;
    }
    final recorded = await repository.officialScoreRepository.recordEntry(
      prepared.entry!,
      metadata: metadata,
    );
    await _finalizeReFlights(contestId, actorId: actorId, metadata: metadata);
    return ScoreEntryResult(
      officialScore: recorded.officialScore,
      placeholder: recorded.placeholder,
      contest: recorded.contest ?? contest,
      calculated: prepared.calculated!,
    );
  }

  /// Checks one entry and builds what would be stored for it, or finds that
  /// it was entered before ([_Prepared.replay]). Stores nothing.
  Future<_Prepared> _prepare(
    Contest contest,
    _Configuration context,
    Id assignmentId, {
    required String clientMutationId,
    required int baseScoreRevision,
    required Map<String, Object?> components,
    required String? reason,
    required Id actorId,
    required MutationMetadata metadata,
    required bool moveContest,
    bool correctLocked = false,
    String? taskCode,
    Authority authority = Authority.director,
    Id? invitationId,
    String? sourceDevice,
  }) async {
    final contestId = contest.id;
    final earlier = await repository.scoreAttemptRepository
        .findByClientMutationId(contestId, clientMutationId);
    if (earlier != null) {
      return _Prepared.replay(
        await _replay(contest, context, earlier, assignmentId),
      );
    }

    _requireScoringAllowed(contest, allowCompleted: correctLocked);
    // Score, group and round locks guard the director against accidents in
    // the contest app's screens only; participant entry enforces them.
    final slot = await _requireSlot(contestId, assignmentId, ignoreLocks: true);
    final placeholder = slot.placeholder;
    if (authority == Authority.director) {
      await _requireNoPendingPromotion(contestId, assignmentId);
    }
    // A completed contest takes corrections of scores that are official, not
    // a first score for a slot that was never scored: that would change the
    // final results.
    if (correctLocked &&
        contest.lifecycleState == LifecycleState.completed &&
        await repository.officialScoreRepository.currentForPlaceholder(
              placeholder.id,
            ) ==
            null) {
      throw ContestStateError(
        'scoring_not_available',
        'a completed contest takes corrections of official scores only',
      );
    }
    // An authorised correction of a locked score (or a completed contest) is
    // recorded as one. Every lock stays in place.
    final overridesLock =
        correctLocked &&
        (placeholder.isLocked ||
            slot.lockedAbove ||
            contest.lifecycleState == LifecycleState.completed);
    if (taskCode != null) {
      await _requireTask(context.revision, assignmentId, taskCode);
    }
    if (placeholder.scoreRevision != baseScoreRevision) {
      throw StaleRevisionError(
        entityType: 'ScorePlaceholder',
        entityId: placeholder.id,
        expectedRevision: baseScoreRevision,
        storedRevision: placeholder.scoreRevision,
      );
    }
    final isCorrection = placeholder.scoreRevision > 0;
    var trimmed = reason?.trim();
    if ((isCorrection || overridesLock) &&
        (trimmed == null || trimmed.isEmpty)) {
      throw ArgumentError('a reason is required to correct a score');
    }
    if (overridesLock) trimmed = '$lockedCorrectionPrefix$trimmed';

    final calculated = await _calculate(context, components, assignmentId);
    final now = _clock();
    final attempt = ScoreAttempt(
      id: _newId(),
      contestId: contestId,
      scorePlaceholderId: placeholder.id,
      configRevisionId: context.revision.id,
      matrixRevisionId: slot.assignment.matrixRevisionId,
      rawComponents: components,
      actorId: actorId,
      authority: authority,
      invitationId: invitationId,
      sourceDevice: sourceDevice,
      clientMutationId: clientMutationId,
      baseScoreRevision: baseScoreRevision,
      acceptedAt: now,
    );
    final official = OfficialScore(
      id: _newId(),
      contestId: contestId,
      scorePlaceholderId: placeholder.id,
      scoreAttemptId: attempt.id,
      scoreRevision: baseScoreRevision + 1,
      components: components,
      setAt: now,
      setBy: actorId,
      reason: (trimmed == null || trimmed.isEmpty) ? defaultReason : trimmed,
      selectionOrigin: SelectionOrigin.manual,
    );
    final updated = ScorePlaceholder(
      id: placeholder.id,
      contestId: contestId,
      contestParticipationId: placeholder.contestParticipationId,
      assignmentId: placeholder.assignmentId,
      state: ScorePlaceholderState.official,
      scoreRevision: official.scoreRevision,
      currentAttemptId: attempt.id,
      lockedBy: placeholder.lockedBy,
      lockedAt: placeholder.lockedAt,
      revision: placeholder.revision,
    );
    // A director's entry replaces the score an open review was made on, so
    // the review closes with it.
    final (:superseded, :audits) = await _supersedeOpenReviews(
      placeholder,
      actorId: actorId,
      metadata: metadata,
      now: now,
      sourceAttemptId: attempt.id,
      officialScoreId: official.id,
    );
    final entry = RecordedScore(
      attempt: attempt,
      officialScore: official,
      placeholder: updated,
      supersededReviews: superseded,
      reviewAudits: audits,
      contest: moveContest && contest.lifecycleState == LifecycleState.ready
          ? contest.copyWithState(
              lifecycleState: LifecycleState.running,
              updatedAt: now,
            )
          : null,
      audit: isCorrection || overridesLock
          ? ScoreCorrectionAudit.event(
              id: _newId(),
              attempt: attempt,
              official: official,
              previousRevision: baseScoreRevision,
              pilotNumber: slot.pilotNumber,
              round: slot.round,
              group: slot.assignment.group,
              previousPoints: await _previousPoints(context, placeholder),
              points: calculated.rawScore,
              metadata: metadata,
              at: now,
            )
          : null,
    );
    return _Prepared(entry, calculated, slot.round);
  }

  /// The points of the score now official on [placeholder], or null when they
  /// cannot be worked out any more (the configuration changed under them).
  Future<double?> _previousPoints(
    _Configuration context,
    ScorePlaceholder placeholder,
  ) async {
    final current = await repository.officialScoreRepository
        .currentForPlaceholder(placeholder.id);
    if (current == null) return null;
    try {
      return (await _calculate(
        context,
        current.components,
        placeholder.assignmentId,
      )).rawScore;
    } on ScoringValidationError {
      return null;
    }
  }

  Future<ScoreEntryResult> _replay(
    Contest contest,
    _Configuration context,
    ScoreAttempt earlier,
    Id assignmentId,
  ) async {
    final placeholder = await repository.scorePlaceholderRepository
        .findForAssignment(assignmentId);
    if (placeholder == null || placeholder.id != earlier.scorePlaceholderId) {
      throw AlreadyStoredError(
        entityType: 'ScoreAttempt',
        entityId: earlier.id,
      );
    }
    final official =
        (await repository.officialScoreRepository.listForPlaceholder(
          placeholder.id,
        )).where((score) => score.scoreAttemptId == earlier.id).firstOrNull;
    if (official == null) {
      throw AlreadyStoredError(
        entityType: 'ScoreAttempt',
        entityId: earlier.id,
      );
    }
    return ScoreEntryResult(
      officialScore: official,
      placeholder: placeholder,
      contest: contest,
      calculated: await _calculate(
        await _enteredUnder(context, earlier, assignmentId),
        official.components,
        assignmentId,
      ),
    );
  }

  /// The configuration [earlier] is answered under when it is replayed. In a
  /// discipline with tasks that is the one it was entered under: the round's
  /// task can have changed since, once the score was discarded.
  Future<_Configuration> _enteredUnder(
    _Configuration context,
    ScoreAttempt earlier,
    Id assignmentId,
  ) async {
    final task = await _roundTask(context.revision, assignmentId);
    if (!task.hasTasks) return context;
    final revision = await repository.contestConfigurationRevisionRepository
        .findById(earlier.configRevisionId);
    return revision == null ? context : _Configuration(revision);
  }

  /// Refuses a score entered for the task [taskCode] when the round the
  /// flight is credited to has another one under [revision]. A round without
  /// a task is left to [_taskFor], and a discipline without tasks has nothing
  /// to compare.
  Future<void> _requireTask(
    ContestConfigurationRevision revision,
    Id assignmentId,
    String taskCode,
  ) async {
    final current = (await _roundTask(revision, assignmentId)).code;
    if (current != null && current != taskCode) {
      throw TaskChangedError(currentTaskCode: current);
    }
  }

  ContestStateError _promotionPending() => ContestStateError(
    'promotion_pending',
    'this score is waiting for the service to decide marking it official',
  );

  /// Refuses a local save or promotion of a slot whose `promote_score` intent
  /// the service has not decided: the slot accepts no other change until the
  /// intent is decided.
  Future<void> _requireNoPendingPromotion(Id contestId, Id assignmentId) async {
    final pending = await repository.promotionIntentRepository
        .pendingForAssignment(contestId, assignmentId);
    if (pending != null) throw _promotionPending();
  }

  void _requireScoringAllowed(Contest contest, {bool allowCompleted = false}) {
    if (contest.adminLock == AdminLock.locked) {
      throw ContestStateError(
        'contest_locked',
        'the contest is locked; unlock it to enter scores',
      );
    }
    if (contest.lifecycleState != LifecycleState.ready &&
        contest.lifecycleState != LifecycleState.running &&
        !(allowCompleted &&
            contest.lifecycleState == LifecycleState.completed)) {
      throw ContestStateError(
        'scoring_not_available',
        'scores can be entered once the matrix is drawn and until the '
            'contest is completed',
      );
    }
  }

  /// Finalizes the re-flights of [contestId] whose flights are all official
  /// now. Called after scores become official; a failure is logged and left
  /// for the next call, since the score it follows is already stored.
  ///
  /// [actorId] is the director who made the score official; null for the
  /// system (an automatic acceptance).
  Future<void> _finalizeReFlights(
    Id contestId, {
    Id? actorId,
    required MutationMetadata metadata,
  }) async {
    try {
      await ReFlightService(
        repository,
        clock: _clock,
        newId: _newId,
      ).finalizeCompleted(contestId, actorId: actorId, metadata: metadata);
    } on Object catch (error) {
      _logger.warning(
        'Re-flights of contest ${contestId.value} were not finalized: $error',
      );
    }
  }

  /// [_finalizeReFlights] for the system, with a fresh mutation id.
  Future<void> _finalizeReFlightsAsSystem(Id contestId) => _finalizeReFlights(
    contestId,
    metadata: MutationMetadata(
      clientMutationId: 'automatic-re-flights/${_newId().value}',
      authority: Authority.system,
      clientTime: _clock(),
    ),
  );

  Future<_Slot> _requireSlot(
    Id contestId,
    Id assignmentId, {
    bool ignoreLocks = false,
  }) async {
    final assignment = await repository.matrixAssignmentRepository.findById(
      assignmentId,
    );
    if (assignment == null || assignment.contestId != contestId) {
      throw EntityNotFoundError(
        entityType: 'MatrixAssignment',
        entityId: assignmentId,
      );
    }
    if (assignment.isSuperseded) {
      throw ContestStateError(
        'assignment_superseded',
        'this assignment was moved; enter the score on the current one',
      );
    }
    final reFlightId = assignment.reFlightId;
    if (reFlightId != null) {
      final reFlight = await repository.reFlightRepository.findById(reFlightId);
      if (reFlight != null && reFlight.isCancelled) {
        throw ContestStateError(
          're_flight_cancelled',
          'this flight belongs to a cancelled re-flight; it takes no score',
        );
      }
      if (reFlight != null && reFlight.groupFinalizedAt == null) {
        throw ContestStateError(
          're_flight_not_ready',
          'the re-flight group is not finalized yet; it takes no score',
        );
      }
    }
    final round = await repository.roundRepository.findById(
      assignment.scheduledRoundId,
    );
    if (round == null || !round.isCurrent) {
      throw ContestStateError(
        'round_not_current',
        'the assignment belongs to a round that is no longer current',
      );
    }
    final groups = await repository.roundGroupRepository.listForRound(round.id);
    final lockedAbove =
        round.status == RoundStatus.locked ||
        groups.any((g) => g.groupNumber == assignment.group && g.isLocked);
    if (lockedAbove && !ignoreLocks) {
      if (round.status == RoundStatus.locked) {
        throw ContestStateError(
          'round_locked',
          'round ${round.ordinal} is locked; unlock it first',
        );
      }
      throw ContestStateError(
        'group_locked',
        'group ${assignment.group} is locked; unlock it first',
      );
    }
    final participation = await repository.contestParticipationRepository
        .findById(assignment.contestParticipationId);
    if (participation != null && participation.hasRetiredBy(round.ordinal)) {
      throw ContestStateError(
        'pilot_retired',
        'the pilot retired before this round',
      );
    }
    final placeholder = await repository.scorePlaceholderRepository
        .findForAssignmentForUpdate(assignmentId);
    if (placeholder == null) {
      throw EntityNotFoundError(
        entityType: 'ScorePlaceholder',
        entityId: assignmentId,
      );
    }
    return _Slot(
      assignment,
      placeholder,
      round: round.ordinal,
      pilotNumber: participation?.participantNumber,
      lockedAbove: lockedAbove,
    );
  }

  Future<_Configuration> _configuration(Contest contest) async {
    final revision = await repository.contestConfigurationRevisionRepository
        .latestForContest(contest.id);
    if (revision == null) {
      throw ContestStateError(
        'not_configured',
        'the contest has no configuration yet',
      );
    }
    // The discipline and rules version are validated by the profile
    // resolution in [_calculate], which uses them as well.
    return _Configuration(revision);
  }

  /// The result of the contest's scoring profile for [components]; the
  /// profile comes from the stored discipline profile and its rules
  /// version, never from the components themselves. [assignmentId] is the
  /// flight's slot, which names the round whose task the flight was flown for.
  Future<CalculatedFlight> _calculate(
    _Configuration context,
    Map<String, Object?> components,
    Id assignmentId,
  ) async {
    final profile = await resolveContestProfile(
      repository,
      context.revision,
      notSupported: (name) => 'score entry is not available for $name yet',
    );
    if (profile is! ScoringEngineProfile) {
      throw ContestStateError(
        'discipline_not_supported',
        'score entry is not available for this discipline yet',
      );
    }
    final options = context.revision.config.discipline;
    profile.validateOrThrow(components);
    final task = await _taskFor(profile, context.revision, assignmentId);
    final bonus = await resolveLandingBonus(
      repository,
      context.revision,
      components,
    );
    return CalculatedFlight.from(
      profile.calculateFlight(
        components,
        overrides: options,
        landingBonus: bonus,
        task: task,
      ),
    );
  }

  /// The task of the round the flight is credited to. A round of a profile
  /// with tasks takes no score until it has one.
  Future<TaskDefinition?> _taskFor(
    ScoringProfile profile,
    ContestConfigurationRevision revision,
    Id assignmentId,
  ) async {
    if (profile.tasks.isEmpty) return null;
    final assignment = await repository.matrixAssignmentRepository.findById(
      assignmentId,
    );
    final round = assignment == null
        ? null
        : await repository.roundRepository.findById(assignment.creditedRoundId);
    if (round == null) {
      throw EntityNotFoundError(
        entityType: 'MatrixAssignment',
        entityId: assignmentId,
      );
    }
    final task = roundTaskOf(profile, revision, round.ordinal);
    if (task == null) {
      throw ContestStateError(
        'round_has_no_task',
        'round ${round.ordinal} has no task yet; choose one first',
      );
    }
    return task;
  }

  Future<Contest> _requireContest(Id contestId) async {
    final contest = await repository.contestRepository.findById(contestId);
    if (contest == null) {
      throw EntityNotFoundError(entityType: 'Contest', entityId: contestId);
    }
    return contest;
  }
}

class _Configuration {
  const _Configuration(this.revision);

  final ContestConfigurationRevision revision;
}

class _Prepared {
  const _Prepared(
    RecordedScore this.entry,
    CalculatedFlight this.calculated,
    int this.round,
  ) : replay = null;

  const _Prepared.replay(ScoreEntryResult this.replay)
    : entry = null,
      calculated = null,
      round = null;

  final RecordedScore? entry;
  final CalculatedFlight? calculated;

  /// The ordinal of the entry's round (null for a replay).
  final int? round;

  /// The result of the earlier entry with the same mutation id.
  final ScoreEntryResult? replay;
}

class _Slot {
  const _Slot(
    this.assignment,
    this.placeholder, {
    required this.round,
    this.pilotNumber,
    this.lockedAbove = false,
  });

  final MatrixAssignment assignment;
  final ScorePlaceholder placeholder;

  /// The ordinal of the slot's round.
  final int round;

  final int? pilotNumber;

  /// Whether the slot's round or group is locked.
  final bool lockedAbove;
}

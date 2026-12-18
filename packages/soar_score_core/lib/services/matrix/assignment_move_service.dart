import '../../enums/admin_lock.dart';
import '../../enums/assignment_type.dart';
import '../../enums/existing_score_handling.dart';
import '../../enums/lifecycle_state.dart';
import '../../enums/re_flight_status.dart';
import '../../enums/round_status.dart';
import '../../enums/score_placeholder_state.dart';
import '../../errors/contest_state_error.dart';
import '../../errors/entity_not_found_error.dart';
import '../../models/contest/contest.dart';
import '../../models/id.dart';
import '../../models/matrix/current_matrix.dart';
import '../../models/matrix/matrix_assignment.dart';
import '../../models/matrix/re_flight_participant.dart';
import '../../models/matrix/round.dart';
import '../../models/scores/score_placeholder.dart';
import '../../repositories/already_stored_error.dart';
import '../../repositories/mutation_metadata.dart';
import '../../repositories/repository.dart';
import '../../repositories/stale_revision_error.dart';
import '../review_supersession.dart';
import 'matrix_service.dart';
import 'matrix_slot_rules.dart';

/// Audit reason recorded when the director clears a score.
const discardScoreReason = 'Discarded by the contest director.';

/// Moves a pilot to another group, lane or round of the current matrix.
///
/// A move never changes a stored assignment. It adds a `Moved` row that
/// replaces the old one and an empty score placeholder for it. When the old
/// assignment already had a score, the move is a reset: the old score stays
/// in the history and stops counting, and the pilot flies the new slot with an
/// empty score. See `plan/data-model/entities/matrix_assignment.md`.
class AssignmentMoveService {
  AssignmentMoveService(
    this.repository, {
    DateTime Function()? clock,
    Id Function()? newId,
  }) : _clock = clock ?? DateTime.now,
       _newId = newId ?? Id.create;

  final Repository repository;
  late final _rules = MatrixSlotRules(repository);
  final DateTime Function() _clock;
  final Id Function() _newId;

  /// Moves the pilot of assignment [sourceId] in contest [contestId] to
  /// [group] and [lane] of round [scheduledRoundId] (the source's own round
  /// when null), as new assignment [id], and returns the current matrix.
  ///
  /// Idempotent on [id]: repeating a move returns the matrix as it is.
  /// [reason] is required. [overrideLocks] lets the director move across a
  /// locked group or a locked score; the reason then records why.
  ///
  /// Throws:
  /// - `EntityNotFoundError` for an unknown contest, assignment or round;
  /// - `AlreadyStoredError` when [id] belongs to another contest;
  /// - `ContestStateError` when the contest has no matrix to edit, is locked
  ///   or completed, the assignment or round is no longer current, the pilot
  ///   retired, the lane is taken, the pilot is already in the group, a
  ///   teammate is in the group, a group or score is locked, or the move
  ///   changes nothing;
  /// - `ArgumentError` for a blank [reason], a [group] outside the round, or
  ///   a [lane] that does not fit the contest's lane mode.
  Future<CurrentMatrix> move(
    Id contestId,
    Id sourceId, {
    required Id id,
    Id? scheduledRoundId,
    required int group,
    int? lane,
    required String reason,
    bool overrideLocks = false,
    int? expectedScoreRevision,
    List<String>? cancelPendingScoreWriteIds,
    required Id actorId,
    required MutationMetadata metadata,
  }) => repository.officialScoreRepository.withContestGate(
    contestId,
    () => _move(
      contestId,
      sourceId,
      id: id,
      scheduledRoundId: scheduledRoundId,
      group: group,
      lane: lane,
      reason: reason,
      overrideLocks: overrideLocks,
      expectedScoreRevision: expectedScoreRevision,
      cancelPendingScoreWriteIds: cancelPendingScoreWriteIds,
      actorId: actorId,
      metadata: metadata,
    ),
  );

  Future<CurrentMatrix> _move(
    Id contestId,
    Id sourceId, {
    required Id id,
    Id? scheduledRoundId,
    required int group,
    int? lane,
    required String reason,
    required bool overrideLocks,
    int? expectedScoreRevision,
    List<String>? cancelPendingScoreWriteIds,
    required Id actorId,
    required MutationMetadata metadata,
  }) async {
    final contest = await _requireContest(contestId);
    final stored = await repository.matrixAssignmentRepository.findById(id);
    if (stored != null) {
      final original = await repository.matrixAssignmentRepository.findById(
        sourceId,
      );
      final targetRoundId = scheduledRoundId ?? original?.scheduledRoundId;
      // A replaced re-flight flight keeps the source it re-flies, so the
      // replacement is found through the row it replaced.
      final replacesSource =
          stored.sourceAssignmentId == sourceId ||
          original?.supersededByAssignmentId == id;
      if (stored.contestId != contestId ||
          !replacesSource ||
          stored.group != group ||
          stored.lane != lane ||
          stored.scheduledRoundId != targetRoundId ||
          stored.reason != reason.trim()) {
        throw AlreadyStoredError(entityType: 'MatrixAssignment', entityId: id);
      }
      return MatrixService(repository).current(contestId);
    }
    if (reason.trim().isEmpty) {
      throw ArgumentError('a reason is required to move a pilot');
    }
    if (contest.adminLock == AdminLock.locked) {
      throw ContestStateError(
        'contest_locked',
        'the contest is locked; unlock it to move a pilot',
      );
    }
    if (contest.lifecycleState != LifecycleState.ready &&
        contest.lifecycleState != LifecycleState.running) {
      throw ContestStateError(
        'matrix_not_editable',
        'pilots can be moved once the matrix is drawn and until the contest '
            'is completed',
      );
    }

    final source = await repository.matrixAssignmentRepository.findById(
      sourceId,
    );
    if (source == null || source.contestId != contestId) {
      throw EntityNotFoundError(
        entityType: 'MatrixAssignment',
        entityId: sourceId,
      );
    }
    if (source.isSuperseded) {
      throw ContestStateError(
        'assignment_superseded',
        'this assignment was already moved; move the pilot from the current '
            'assignment',
      );
    }
    // Closed re-flights are immutable: this is the first business rule
    // checked, before any slot, score or lock validation.
    // A replaced re-flight flight stays a re-flight flight: same re-flight,
    // same flight re-flown, and its participant follows the new row.
    final reFlightId = source.assignmentType == AssignmentType.reflight
        ? source.reFlightId
        : null;
    ReFlightParticipant? repointed;
    if (reFlightId != null) {
      final reFlight = await repository.reFlightRepository.findById(reFlightId);
      if (reFlight == null ||
          reFlight.isCancelled ||
          reFlight.status == ReFlightStatus.finalized) {
        throw ContestStateError(
          're_flight_closed',
          'this flight belongs to a re-flight that is '
              '${reFlight == null || reFlight.isCancelled ? 'cancelled' : 'finalized'}'
              ' and can no longer change',
        );
      }
      for (final participant
          in await repository.reFlightParticipantRepository.listForReFlight(
            reFlightId,
          )) {
        if (participant.assignmentId == source.id) {
          repointed = participant.withAssignment(id);
        }
      }
    }

    final rounds = {
      for (final round in await repository.roundRepository.listForContest(
        contestId,
      ))
        round.id: round,
    };
    final sourceRound = rounds[source.scheduledRoundId]!;
    if (!sourceRound.isCurrent) {
      throw ContestStateError(
        'round_not_current',
        'the assignment belongs to a round that is no longer current',
      );
    }
    final targetRound = scheduledRoundId == null
        ? sourceRound
        : rounds[scheduledRoundId] ??
              (throw EntityNotFoundError(
                entityType: 'Round',
                entityId: scheduledRoundId,
              ));
    if (!targetRound.isCurrent) {
      throw ContestStateError(
        'round_not_current',
        'the target round is no longer current',
      );
    }

    final sameSlot =
        source.scheduledRoundId == targetRound.id &&
        source.group == group &&
        source.lane == lane;
    if (expectedScoreRevision != null && !sameSlot) {
      throw ArgumentError('a score reset must remain in the same slot');
    }
    if (expectedScoreRevision != null &&
        targetRound.status == RoundStatus.locked) {
      throw ContestStateError('round_locked', 'the round is locked');
    }
    final participation = await repository.contestParticipationRepository
        .findById(source.contestParticipationId);
    if (participation == null ||
        (participation.isRetired &&
            (expectedScoreRevision == null ||
                participation.hasRetiredBy(sourceRound.ordinal)))) {
      throw ContestStateError(
        'pilot_retired',
        'a retired pilot cannot be moved',
      );
    }

    final rows = await _rules.assignmentsOfRound(targetRound);
    final live = _rules.live(rows);
    if (expectedScoreRevision == null) {
      await _rules.checkSlot(
        contestId: contestId,
        round: targetRound,
        rows: rows,
        group: group,
        lane: lane,
      );
      _checkTargetFree(source: source, live: live, group: group, lane: lane);
      await _rules.checkTeams(
        contestId: contestId,
        participationId: source.contestParticipationId,
        live: live,
        group: group,
      );
    }

    final sourcePlaceholder = await repository.scorePlaceholderRepository
        .findForAssignment(sourceId);
    if (expectedScoreRevision != null &&
        sourcePlaceholder?.scoreRevision != expectedScoreRevision) {
      throw StaleRevisionError(
        entityType: 'ScorePlaceholder',
        entityId: sourcePlaceholder?.id ?? sourceId,
        expectedRevision: expectedScoreRevision,
        storedRevision: sourcePlaceholder?.scoreRevision ?? 0,
      );
    }
    if (expectedScoreRevision != null && sourcePlaceholder != null) {
      final attempts = await repository.scoreAttemptRepository
          .listForPlaceholder(sourcePlaceholder.id);
      final officials = await repository.officialScoreRepository
          .listForPlaceholder(sourcePlaceholder.id);
      final pending = <String>{
        for (final attempt in attempts)
          if (attempt.baseScoreRevision >= sourcePlaceholder.scoreRevision)
            'attempt:${attempt.id.value}',
        for (final score in officials)
          if (score.scoreRevision > sourcePlaceholder.scoreRevision)
            'official:${score.id.value}',
      };
      final confirmed = cancelPendingScoreWriteIds?.toSet();
      if ((confirmed == null && pending.isNotEmpty) ||
          (confirmed != null &&
              (confirmed.length != pending.length ||
                  !confirmed.containsAll(pending)))) {
        throw ContestStateError(
          'score_write_in_progress',
          'A score write is still in progress. Refresh and retry.',
        );
      }
    }
    final scored =
        sourcePlaceholder != null &&
        sourcePlaceholder.state != ScorePlaceholderState.notEntered;
    if (sameSlot && !scored) {
      throw ContestStateError(
        'no_change',
        'the pilot is already in this slot; a move to the same slot only '
            'resets a score entered in the wrong place',
      );
    }
    await _checkLocks(
      source: source,
      sourcePlaceholder: sourcePlaceholder,
      targetRound: targetRound,
      group: group,
      overrideLocks: overrideLocks,
    );

    final moved = MatrixAssignment(
      id: id,
      contestId: contestId,
      matrixRevisionId: targetRound.matrixRevisionId,
      contestParticipationId: source.contestParticipationId,
      scheduledRoundId: targetRound.id,
      creditedRoundId: source.creditedRoundId,
      group: group,
      lane: lane,
      flightSequence: source.flightSequence,
      assignmentType: reFlightId == null
          ? AssignmentType.moved
          : AssignmentType.reflight,
      sourceAssignmentId: reFlightId == null
          ? source.id
          : source.sourceAssignmentId,
      reFlightId: reFlightId,
      actorId: actorId,
      reason: reason.trim(),
      existingScoreHandling: scored
          ? ExistingScoreHandling.reset
          : ExistingScoreHandling.none,
      resetScoreRevision: scored ? sourcePlaceholder.scoreRevision : null,
      createdAt: _clock(),
    );
    // The move replaces the score an open review was made on.
    final reviews = sourcePlaceholder == null
        ? null
        : await supersedeOpenReviews(
            repository,
            sourcePlaceholder,
            actorId: actorId,
            metadata: metadata,
            now: moved.createdAt,
            newId: _newId,
            code: 'superseded_by_move',
            detail: {'assignment_id': id.value},
          );
    await repository.matrixAssignmentRepository.move(
      moved,
      placeholder: ScorePlaceholder(
        id: _newId(),
        contestId: contestId,
        contestParticipationId: source.contestParticipationId,
        assignmentId: id,
      ),
      replaces: source.id,
      repointed: repointed,
      supersededReviews: reviews?.superseded ?? const [],
      audits: reviews?.audits ?? const [],
      // A move that clears a score leaves the public results behind (#1193):
      // the marker commits with the move, and a replay returned above.
      markPublicationPending: scored,
      metadata: metadata,
    );
    return MatrixService(repository).current(contestId);
  }

  void _checkTargetFree({
    required MatrixAssignment source,
    required List<MatrixAssignment> live,
    required int group,
    required int? lane,
  }) {
    for (final other in live) {
      if (other.id == source.id) continue;
      if (other.group != group) continue;
      if (other.contestParticipationId == source.contestParticipationId) {
        throw ContestStateError(
          'already_in_group',
          'the pilot already flies in this group',
        );
      }
      if (lane != null && other.lane == lane) {
        throw ContestStateError(
          'lane_taken',
          'lane $lane of group $group is taken by another pilot',
        );
      }
    }
  }

  Future<void> _checkLocks({
    required MatrixAssignment source,
    required ScorePlaceholder? sourcePlaceholder,
    required Round targetRound,
    required int group,
    required bool overrideLocks,
  }) async {
    if (overrideLocks) return;
    final groups = repository.roundGroupRepository;
    for (final (roundId, number) in [
      (source.scheduledRoundId, source.group),
      (targetRound.id, group),
    ]) {
      final locked = (await groups.listForRound(roundId))
          .any((g) => g.groupNumber == number && g.isLocked);
      if (locked) {
        throw ContestStateError(
          'group_locked',
          'group $number is locked; unlock it or override the lock',
        );
      }
    }
    if (sourcePlaceholder != null && sourcePlaceholder.isLocked) {
      throw ContestStateError(
        'score_locked',
        'the pilot\'s score is locked; unlock it or override the lock',
      );
    }
  }

  Future<Contest> _requireContest(Id contestId) async {
    final contest = await repository.contestRepository.findById(contestId);
    if (contest == null) {
      throw EntityNotFoundError(entityType: 'Contest', entityId: contestId);
    }
    return contest;
  }
}

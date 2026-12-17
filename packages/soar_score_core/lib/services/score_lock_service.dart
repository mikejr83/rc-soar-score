import 'package:equatable/equatable.dart';

import '../enums/admin_lock.dart';
import '../enums/audit_action.dart';
import '../enums/audit_outcome.dart';
import '../enums/group_status.dart';
import '../enums/round_status.dart';
import '../errors/contest_state_error.dart';
import '../errors/entity_not_found_error.dart';
import '../models/contest/contest.dart';
import '../models/id.dart';
import '../models/matrix/matrix_assignment.dart';
import '../models/matrix/round.dart';
import '../models/matrix/round_group.dart';
import '../models/scores/score_placeholder.dart';
import '../models/sync/audit_event.dart';
import '../repositories/mutation_metadata.dart';
import '../repositories/repository.dart';
import '../repositories/stale_revision_error.dart';

/// What a lock covers. The contest's own administration lock is not one of
/// these: it is the `lock`/`unlock` contest action.
enum LockScope { score, group, round }

/// What a lock or unlock did, or would do ([dryRun]).
///
/// [groups] and [scores] count what the lock covers, not only what changed:
/// locking round 3 reports its groups and the scores in them even when a
/// group was locked already. [changed] is false when the target already was
/// in the asked state, which changes and audits nothing.
class LockOutcome extends Equatable {
  const LockOutcome({
    required this.lock,
    required this.scope,
    required this.round,
    this.group,
    this.assignmentId,
    required this.changed,
    required this.groups,
    required this.scores,
    required this.targetId,
    required this.revision,
    this.coverage,
    this.dryRun = false,
    this.followUpFailed = false,
  });

  factory LockOutcome.fromJson(Map<String, Object?> json) => LockOutcome(
    lock: json['action'] == 'lock',
    scope: LockScope.values.byName(json['scope']! as String),
    round: json['round']! as int,
    group: json['group'] as int?,
    assignmentId: switch (json['assignment_id']) {
      final String text => Id.parse(text),
      _ => null,
    },
    changed: json['changed']! as bool,
    groups: json['groups']! as int,
    scores: json['scores']! as int,
    targetId: Id.parse(json['target_id']! as String),
    revision: json['revision']! as int,
    coverage: json['coverage'] as String?,
    dryRun: json['dry_run'] as bool? ?? false,
    followUpFailed: json['warning'] == followUpFailedWarning,
  );

  /// True for a lock, false for an unlock.
  final bool lock;
  final LockScope scope;

  /// The round number the target is in.
  final int round;

  /// The group number, for a group or a score.
  final int? group;

  /// The slot, for a score.
  final Id? assignmentId;
  final bool changed;
  final int groups;
  final int scores;

  /// The round, group or placeholder the lock is on.
  final Id targetId;

  /// The target's `revision` after this request (as stored now for a dry run
  /// or a request that changed nothing), to send as `expected_revision`.
  final int revision;

  /// What a group or round lock covers, as a token: which groups and score
  /// slots. Send it back as `expected_coverage`; a change in between (a
  /// re-flight, a move) is refused as `lock_coverage_changed`. Null for a
  /// score.
  final String? coverage;
  final bool dryRun;

  /// The `warning` an answer carries when the lock change is stored but the
  /// follow-up (automatic acceptance, recalculation, public update) failed.
  static const String followUpFailedWarning = 'follow_up_failed';

  /// The unlock is stored, but its follow-up failed: sending the same request
  /// again runs it. Never set for a lock or a dry run.
  final bool followUpFailed;

  /// This outcome with [revision] as the target's stored revision, for when
  /// something else changed the target after the request (an automatic
  /// acceptance that followed an unlock).
  LockOutcome withRevision(int revision) => LockOutcome(
    lock: lock,
    scope: scope,
    round: round,
    group: group,
    assignmentId: assignmentId,
    changed: changed,
    groups: groups,
    scores: scores,
    targetId: targetId,
    revision: revision,
    coverage: coverage,
    dryRun: dryRun,
    followUpFailed: followUpFailed,
  );

  /// This outcome marked as having a failed follow-up.
  LockOutcome withFollowUpFailed() => LockOutcome(
    lock: lock,
    scope: scope,
    round: round,
    group: group,
    assignmentId: assignmentId,
    changed: changed,
    groups: groups,
    scores: scores,
    targetId: targetId,
    revision: revision,
    coverage: coverage,
    dryRun: dryRun,
    followUpFailed: true,
  );

  Map<String, Object?> toJson() => {
    'action': lock ? 'lock' : 'unlock',
    'scope': scope.name,
    'round': round,
    'group': group,
    'assignment_id': assignmentId?.value,
    'changed': changed,
    'groups': groups,
    'scores': scores,
    'target_id': targetId.value,
    'revision': revision,
    if (coverage != null) 'coverage': coverage,
    'dry_run': dryRun,
    if (followUpFailed) 'warning': followUpFailedWarning,
  };

  @override
  List<Object?> get props => [
    lock,
    scope,
    round,
    group,
    assignmentId,
    changed,
    groups,
    scores,
    targetId,
    revision,
    coverage,
    dryRun,
    followUpFailed,
  ];
}

/// Locks and unlocks one score, one group or one round (ticket 151).
///
/// Each level has its own flag: `ScorePlaceholder.lockedAt`,
/// `RoundGroup.status` and `Round.status`. They are not copied downwards. A
/// locked round blocks every group and score in it, a locked group every
/// score in it, so unlocking a score inside a locked group changes nothing
/// until the group is unlocked too. Entry checks all three (see
/// `ScoresService`).
///
/// Each change and the audit event that names it are stored in one
/// transaction. The audit event reuses `StateTransition`, with the reason
/// `lock round: ...`, `unlock group: ...` and so on, then the director's
/// note. The text before the colon is never a contest action name, so the
/// contest's own lock events (`lock: ...`) stay distinct. Asking
/// for the state the target already has stores nothing.
///
/// Throws:
/// - [EntityNotFoundError] for an unknown contest, round, group or slot;
/// - [ContestStateError] `contest_locked` while the contest's administration
///   lock is on, `round_not_current` or `assignment_superseded` for a target
///   that no longer counts;
/// - [StaleRevisionError] when `expectedRevision` is not the target's
///   stored revision.
class ScoreLockService {
  ScoreLockService(
    this.repository, {
    DateTime Function()? clock,
    Id Function()? newId,
  }) : _clock = clock ?? DateTime.now,
       _newId = newId ?? Id.create;

  /// Whether [event] records a lock (not an unlock) written by this service.
  static bool isLockEvent(AuditEvent event) =>
      RegExp(r'^lock (score|group|round): ').hasMatch(event.reason ?? '');

  final Repository repository;
  final DateTime Function() _clock;
  final Id Function() _newId;

  Future<LockOutcome> apply(
    Id contestId, {
    required bool lock,
    required LockScope scope,
    Id? roundId,
    int? group,
    Id? assignmentId,
    String? reason,
    int? expectedRevision,
    String? expectedCoverage,
    bool dryRun = false,
    required Id actorId,
    required MutationMetadata metadata,
  }) => repository.officialScoreRepository.withContestGate(
    contestId,
    () => _apply(
      contestId,
      lock: lock,
      scope: scope,
      roundId: roundId,
      group: group,
      assignmentId: assignmentId,
      reason: reason?.trim(),
      expectedRevision: expectedRevision,
      expectedCoverage: expectedCoverage,
      dryRun: dryRun,
      actorId: actorId,
      metadata: metadata,
    ),
  );

  Future<LockOutcome> _apply(
    Id contestId, {
    required bool lock,
    required LockScope scope,
    Id? roundId,
    int? group,
    Id? assignmentId,
    String? reason,
    int? expectedRevision,
    String? expectedCoverage,
    required bool dryRun,
    required Id actorId,
    required MutationMetadata metadata,
  }) async {
    final contest = await repository.contestRepository.findById(contestId);
    if (contest == null) {
      throw EntityNotFoundError(entityType: 'Contest', entityId: contestId);
    }
    _requireOpenToLocks(contest, lock);

    final assignment = scope == LockScope.score
        ? await _requireAssignment(contestId, assignmentId)
        : null;
    final round = await _requireRound(
      contestId,
      scope == LockScope.score ? assignment!.scheduledRoundId : roundId,
    );
    // A cancelled re-flight keeps its stored group, but the scoring page no
    // longer shows it and its flights are not live: it is not covered by a
    // round lock and cannot be locked on its own.
    final cancelledGroups = {
      for (final reFlight
          in await repository.reFlightRepository.listForScheduledRound(
            round.id,
          ))
        if (reFlight.isCancelled) reFlight.flownGroup,
    };
    final groups = [
      for (final stored in await repository.roundGroupRepository.listForRound(
        round.id,
      ))
        if (stored.groupNumber <= round.groupCount ||
            !cancelledGroups.contains(stored.groupNumber))
          stored,
    ];
    final live = await repository.matrixAssignmentRepository.listLiveForRound(
      round.id,
    );
    final placeholders = {
      for (final p
          in await repository.scorePlaceholderRepository.listForAssignments([
            for (final a in live) a.id,
          ]))
        p.assignmentId: p,
    };

    int slotsOf(Iterable<int> groupNumbers) => live
        .where(
          (a) =>
              groupNumbers.contains(a.group) && placeholders.containsKey(a.id),
        )
        .length;

    // The groups and score slots a lock of [groupNumbers] reaches, as a token
    // that changes when any of them is added or removed (a whole-group
    // re-flight adds a group and its slots without touching the round).
    String coverageOf(Iterable<int> groupNumbers) {
      final numbers = groupNumbers.toList()..sort();
      final ids = [
        for (final a in live)
          if (numbers.contains(a.group) && placeholders.containsKey(a.id))
            a.id.value,
      ]..sort();
      var hash = 0x811c9dc5;
      for (final unit in '${numbers.join(',')}|${ids.join(',')}'.codeUnits) {
        hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
      }
      return '${numbers.length}:${ids.length}:${hash.toRadixString(16)}';
    }

    void requireCoverage(String coverage) {
      if (expectedCoverage != null && expectedCoverage != coverage) {
        throw ContestStateError(
          'lock_coverage_changed',
          'what this lock covers changed since it was shown; check it again',
        );
      }
    }

    switch (scope) {
      case LockScope.round:
        final changed = lock
            ? round.status == RoundStatus.open
            : round.status == RoundStatus.locked;
        final outcome = LockOutcome(
          lock: lock,
          scope: scope,
          round: round.ordinal,
          changed: changed,
          groups: groups.length,
          scores: slotsOf(groups.map((g) => g.groupNumber)),
          targetId: round.id,
          revision: changed && !dryRun ? round.revision + 1 : round.revision,
          coverage: coverageOf(groups.map((g) => g.groupNumber)),
          dryRun: dryRun,
        );
        if (!changed || dryRun) return outcome;
        requireCoverage(outcome.coverage!);
        _requireRevision(
          round.entityType,
          round.id,
          round.revision,
          expectedRevision,
        );
        final next = Round(
          id: round.id,
          contestId: round.contestId,
          matrixRevisionId: round.matrixRevisionId,
          ordinal: round.ordinal,
          groupCount: round.groupCount,
          status: lock ? RoundStatus.locked : RoundStatus.open,
          supersededByRoundId: round.supersededByRoundId,
          revision: round.revision,
        );
        await repository.roundRepository.save(
          next,
          metadata: metadata.forPart('lock-round-${round.id.value}'),
        );
        await _audit(
          contestId,
          entityType: round.entityType,
          entityId: round.id,
          revision: round.revision,
          text:
              '${lock ? 'lock' : 'unlock'} round: round ${round.ordinal}; '
              '${outcome.groups} groups, ${outcome.scores} scores',
          reason: reason,
          actorId: actorId,
          metadata: metadata,
        );
        return outcome;

      case LockScope.group:
        if (group == null) {
          throw ArgumentError('a group lock needs the group number');
        }
        final stored = groups.where((g) => g.groupNumber == group).firstOrNull;
        if (stored == null) {
          throw EntityNotFoundError(
            entityType: 'RoundGroup',
            entityId: round.id,
          );
        }
        final changed = lock ? !stored.isLocked : stored.isLocked;
        final outcome = LockOutcome(
          lock: lock,
          scope: scope,
          round: round.ordinal,
          group: group,
          changed: changed,
          groups: 1,
          scores: slotsOf([group]),
          targetId: stored.id,
          revision: changed && !dryRun ? stored.revision + 1 : stored.revision,
          coverage: coverageOf([group]),
          dryRun: dryRun,
        );
        if (!changed || dryRun) return outcome;
        requireCoverage(outcome.coverage!);
        _requireRevision(
          stored.entityType,
          stored.id,
          stored.revision,
          expectedRevision,
        );
        final now = _clock();
        await repository.roundGroupRepository.save(
          RoundGroup(
            id: stored.id,
            contestId: stored.contestId,
            roundId: stored.roundId,
            groupNumber: stored.groupNumber,
            status: lock ? GroupStatus.locked : GroupStatus.open,
            lockedBy: lock ? actorId : null,
            lockedAt: lock ? now : null,
            revision: stored.revision,
          ),
          metadata: metadata.forPart('lock-group-${stored.id.value}'),
        );
        await _audit(
          contestId,
          entityType: stored.entityType,
          entityId: stored.id,
          revision: stored.revision,
          text:
              '${lock ? 'lock' : 'unlock'} group: round ${round.ordinal}, '
              'group $group; ${outcome.scores} scores',
          reason: reason,
          actorId: actorId,
          metadata: metadata,
        );
        return outcome;

      case LockScope.score:
        final placeholder = placeholders[assignment!.id];
        if (placeholder == null) {
          throw EntityNotFoundError(
            entityType: 'ScorePlaceholder',
            entityId: assignment.id,
          );
        }
        final changed = lock ? !placeholder.isLocked : placeholder.isLocked;
        final outcome = LockOutcome(
          lock: lock,
          scope: scope,
          round: round.ordinal,
          group: assignment.group,
          assignmentId: assignment.id,
          changed: changed,
          groups: 1,
          scores: 1,
          targetId: placeholder.id,
          revision: changed && !dryRun
              ? placeholder.revision + 1
              : placeholder.revision,
          dryRun: dryRun,
        );
        if (!changed || dryRun) return outcome;
        _requireRevision(
          placeholder.entityType,
          placeholder.id,
          placeholder.revision,
          expectedRevision,
        );
        final now = _clock();
        final pilot = (await repository.contestParticipationRepository.findById(
          assignment.contestParticipationId,
        ))?.participantNumber;
        await repository.scorePlaceholderRepository.save(
          ScorePlaceholder(
            id: placeholder.id,
            contestId: placeholder.contestId,
            contestParticipationId: placeholder.contestParticipationId,
            assignmentId: placeholder.assignmentId,
            state: placeholder.state,
            scoreRevision: placeholder.scoreRevision,
            currentAttemptId: placeholder.currentAttemptId,
            lockedBy: lock ? actorId : null,
            lockedAt: lock ? now : null,
            reviewClosedScoreRevision: placeholder.reviewClosedScoreRevision,
            revision: placeholder.revision,
          ),
          metadata: metadata.forPart('lock-score-${placeholder.id.value}'),
        );
        await _audit(
          contestId,
          entityType: placeholder.entityType,
          entityId: placeholder.id,
          revision: placeholder.revision,
          text:
              '${lock ? 'lock' : 'unlock'} score: '
              '${pilot == null ? '' : 'pilot $pilot; '}'
              'round ${round.ordinal}, group ${assignment.group}',
          reason: reason,
          actorId: actorId,
          metadata: metadata,
        );
        return outcome;
    }
  }

  void _requireOpenToLocks(Contest contest, bool lock) {
    if (contest.adminLock == AdminLock.locked) {
      throw ContestStateError(
        'contest_locked',
        'the contest is locked; unlock it to ${lock ? 'lock' : 'unlock'} '
            'scores',
      );
    }
  }

  void _requireRevision(String entityType, Id id, int stored, int? expected) {
    if (expected != null && expected != stored) {
      throw StaleRevisionError(
        entityType: entityType,
        entityId: id,
        expectedRevision: expected,
        storedRevision: stored,
      );
    }
  }

  Future<Round> _requireRound(Id contestId, Id? roundId) async {
    if (roundId == null) throw ArgumentError('the round is required');
    final round = await repository.roundRepository.findById(roundId);
    if (round == null || round.contestId != contestId) {
      throw EntityNotFoundError(entityType: 'Round', entityId: roundId);
    }
    if (!round.isCurrent) {
      throw ContestStateError(
        'round_not_current',
        'round ${round.ordinal} is no longer current',
      );
    }
    return round;
  }

  Future<MatrixAssignment> _requireAssignment(
    Id contestId,
    Id? assignmentId,
  ) async {
    if (assignmentId == null) throw ArgumentError('the slot is required');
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
        'this assignment was moved; lock the current one',
      );
    }
    return assignment;
  }

  Future<void> _audit(
    Id contestId, {
    required String entityType,
    required Id entityId,
    required int revision,
    required String text,
    required String? reason,
    required Id actorId,
    required MutationMetadata metadata,
  }) async {
    await repository.auditEventRepository.append(
      AuditEvent(
        id: _newId(),
        entityType: entityType,
        entityId: entityId,
        contestId: contestId,
        action: AuditAction.stateTransition,
        actorId: actorId,
        authority: metadata.authority,
        installationId: metadata.sourceInstallationId,
        device: metadata.sourceDevice,
        baseRevision: revision,
        resultingRevision: revision + 1,
        serverTimestamp: _clock(),
        clientTimestamp: metadata.clientTime,
        reason: reason == null || reason.isEmpty ? text : '$text; $reason',
        outcome: AuditOutcome.success,
      ),
    );
  }
}

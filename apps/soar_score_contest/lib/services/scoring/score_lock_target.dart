import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

/// Why a lock or unlock cannot be asked for now, with the words the menus
/// show under the disabled entry.
enum LockBlock {
  /// The contest's administration lock is on; the lock routes refuse until it
  /// is lifted.
  administrationLocked,

  /// The group in view has rows with typed input that is not saved.
  unsavedRows,

  /// The row has typed input that is not saved.
  unsavedRow,
}

/// One score, group or round the director can lock or unlock, with what the
/// screen knows about it (ticket 151).
///
/// [isLocked] is the target's own flag as loaded: a score in a locked group
/// is not locked itself, and unlocking the group does not unlock it. The
/// dialog reads the covered counts and the stored revision from a dry run
/// before it asks, so [revision] here is only what the page last showed.
class ScoreLockTarget {
  const ScoreLockTarget({
    required this.scope,
    required this.isLocked,
    required this.round,
    required this.roundId,
    this.group,
    this.assignmentId,
    this.pilot,
    this.lockedAbove = false,
  });

  final LockScope scope;

  /// Whether the target's own flag is set.
  final bool isLocked;

  /// The round's number, for the words.
  final int round;
  final Id roundId;

  /// The group number, for a group or a score.
  final int? group;

  /// The slot, for a score.
  final Id? assignmentId;

  /// The pilot's name, for a score.
  final String? pilot;

  /// Whether a level above the target is locked too (the round, for a group;
  /// the group or round, for a score), so clearing the target's own lock
  /// does not open entry.
  final bool lockedAbove;

  /// What a click does: unlock a locked target, lock an unlocked one.
  bool get locks => !isLocked;

  /// The request for this target, asking for the opposite of its state.
  LockRequest request({
    String? reason,
    int? expectedRevision,
    String? expectedCoverage,
    bool dryRun = false,
  }) => LockRequest(
    action: locks ? 'lock' : 'unlock',
    scope: scope.name,
    roundId: scope == LockScope.score ? null : roundId.value,
    group: scope == LockScope.group ? group : null,
    assignmentId: scope == LockScope.score ? assignmentId?.value : null,
    reason: (reason == null || reason.trim().isEmpty) ? null : reason.trim(),
    expectedRevision: expectedRevision,
    expectedCoverage: expectedCoverage,
    dryRun: dryRun,
  );
}

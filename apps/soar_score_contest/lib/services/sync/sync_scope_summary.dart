import 'package:equatable/equatable.dart';

import 'sync_problem.dart';

/// What the director sees about the sync of one scope (a contest, or the
/// director's own data).
class SyncScopeSummary extends Equatable {
  const SyncScopeSummary({
    this.pendingChanges = 0,
    this.rejectedChanges = 0,
    this.refusedFinal = 0,
    this.conflicts = 0,
    this.waitingForNewerService = 0,
    this.lastSyncedAt,
    this.dataRevision = 0,
    this.problem,
    this.localOnly = false,
  });

  /// Changes made here that the service has not yet answered.
  final int pendingChanges;

  /// Changes the service refused for a reason the director can act on, that
  /// were neither dismissed nor replaced by a later accepted change.
  final int rejectedChanges;

  /// Changes refused for a final reason (they can never succeed), not
  /// dismissed. Shown calmly; they do not count as needing attention.
  final int refusedFinal;

  /// Conflicts that need the director's decision.
  final int conflicts;

  /// Queued changes held back because the service does not know them yet
  /// (it runs an older version); they go out once it is updated.
  final int waitingForNewerService;

  /// When the scope last synced; null before the first sync.
  final DateTime? lastSyncedAt;

  /// Moves when a sync changed local data or what the service holds, and
  /// not for a sync that changed nothing. Pages that show synced data reload
  /// when it moves (see `ReloadOnSync`).
  final int dataRevision;

  /// Why the last attempt failed; null when it did not.
  final SyncProblem? problem;

  /// True for data with no account behind it: it is not backed up.
  final bool localOnly;

  /// Actionable refusals and conflicts: what the director has to look at.
  int get needsAttention => rejectedChanges + conflicts;

  @override
  List<Object?> get props => [
    pendingChanges,
    rejectedChanges,
    refusedFinal,
    conflicts,
    waitingForNewerService,
    lastSyncedAt,
    dataRevision,
    problem,
    localOnly,
  ];
}

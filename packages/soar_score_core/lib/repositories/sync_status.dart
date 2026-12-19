import 'package:equatable/equatable.dart';

/// What the director sees about one scope's synchronization.
class SyncStatus extends Equatable {
  const SyncStatus({
    required this.pendingMutations,
    required this.conflictsNeedingAction,
    required this.lastSyncedSequence,
    this.rejectedMutations = 0,
    this.refusedFinalMutations = 0,
    this.lastSyncedAt,
  });

  /// Mutations still in the outbox.
  final int pendingMutations;

  /// Conflicts the director has to decide.
  final int conflictsNeedingAction;

  /// Mutations the service rejected for a reason the director can act on,
  /// that were not dismissed and were not superseded by a later accepted
  /// change to the same entity (#499).
  final int rejectedMutations;

  /// Mutations rejected for a final reason (it can never succeed), not
  /// dismissed and not superseded. Shown, but not counted as needing
  /// attention.
  final int refusedFinalMutations;

  final int lastSyncedSequence;
  final DateTime? lastSyncedAt;

  @override
  List<Object?> get props => [
    pendingMutations,
    conflictsNeedingAction,
    lastSyncedSequence,
    rejectedMutations,
    refusedFinalMutations,
    lastSyncedAt,
  ];
}

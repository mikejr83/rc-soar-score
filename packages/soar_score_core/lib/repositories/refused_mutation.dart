import 'package:equatable/equatable.dart';

import '../enums/sync_reason_code.dart';
import '../models/sync/mutation_record.dart';

/// One mutation the service rejected, with what the director did about it.
class RefusedMutation extends Equatable {
  const RefusedMutation({
    required this.mutation,
    this.acknowledgedAt,
    this.moot = false,
  });

  final MutationRecord mutation;

  /// When the director dismissed it; null while it is not dismissed.
  final DateTime? acknowledgedAt;

  /// True when a later accepted change to the same entity replaced the
  /// refused one, so it no longer matters.
  final bool moot;

  /// Whether the director can do something about it
  /// ([SyncReasonCode.isActionable]).
  bool get actionable => SyncReasonCode.isActionableCode(mutation.reasonCode);

  /// Whether it still counts: not dismissed and not moot.
  bool get open => acknowledgedAt == null && !moot;

  @override
  List<Object?> get props => [mutation, acknowledgedAt, moot];
}

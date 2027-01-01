import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:soar_score_core/soar_score_core.dart';

/// The round and group the Scoring page shows, for the header's breadcrumb.
class ScoringPlace extends Equatable {
  const ScoringPlace({
    required this.round,
    required this.task,
    required this.groupName,
  });

  final int round;

  /// The round's task, or null while none is chosen.
  final F3kTask? task;
  final String groupName;

  /// The place the page of this window shows: one at a time, and null for a
  /// discipline without tasks or while no scoring page is open.
  static final ValueNotifier<ScoringPlace?> current = ValueNotifier(null);

  @override
  List<Object?> get props => [round, task, groupName];
}

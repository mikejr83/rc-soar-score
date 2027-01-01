import 'package:soar_score_core/soar_score_core.dart';

import 'score_entry_area.dart';

/// The times that were typed for a pilot and cleared, as typed.
typedef ClearedAttempts = ({Id id, String pilot, List<String> times});

/// A round whose task changed while its scores were being entered.
class TaskChange {
  const TaskChange({
    required this.round,
    required this.now,
    required this.was,
    required this.cleared,
  });

  /// The round number.
  final int round;

  /// The round's fields now and before.
  final ScoreEntryArea? now;
  final ScoreEntryArea? was;

  /// The unsaved times of each pilot. They were typed for the old task, so
  /// they have to be entered again.
  final List<ClearedAttempts> cleared;
}

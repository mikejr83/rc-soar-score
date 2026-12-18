import 'package:equatable/equatable.dart';
import 'package:soar_score_core/soar_score_core.dart';

/// The contest settings the score entry screen follows: the working time,
/// what a motor restart does, and the discipline the fields belong to.
class ScoreEntrySettings extends Equatable {
  const ScoreEntrySettings({
    this.workingTimeSeconds = 600,
    this.motorRestartMode = 'allowed',
    this.disciplineType = DisciplineType.f5j,
  });

  /// Reads the options of a configuration's `discipline` map, with the
  /// official defaults for anything not set.
  ///
  /// The map carries the option values, not the discipline, so the caller
  /// supplies [disciplineType] (the profile the settings belong to).
  factory ScoreEntrySettings.fromDiscipline(
    Map<String, Object?>? discipline, {
    DisciplineType disciplineType = DisciplineType.f5j,
  }) {
    final time = discipline?['working_time'];
    final mode = discipline?['motor_restart_mode'];
    return ScoreEntrySettings(
      workingTimeSeconds: time is num && time > 0 ? time.toInt() : 600,
      motorRestartMode: mode is String ? mode : 'allowed',
      disciplineType: disciplineType,
    );
  }

  final int workingTimeSeconds;

  /// `allowed`, `non_droppable` or `not_allowed`.
  final String motorRestartMode;

  /// The discipline the score fields follow.
  final DisciplineType disciplineType;

  /// Whether the profile records a launch height. Only F5J does; the other
  /// duration disciplines score from time and landing alone, so the editor
  /// must not ask for or submit a height for them.
  bool get hasLaunchHeight => disciplineType == DisciplineType.f5j;

  bool get restartsAllowed => motorRestartMode != 'not_allowed';
  bool get restartsNonDroppable => motorRestartMode == 'non_droppable';

  /// Launch heights above this ask "Is this correct?".
  int get unusualHeight => 300;

  @override
  List<Object?> get props => [
    workingTimeSeconds,
    motorRestartMode,
    disciplineType,
  ];
}

import 'package:equatable/equatable.dart';
import 'package:soar_score_core/soar_score_core.dart';

/// The contest settings the score entry screen follows: the working time,
/// what a motor restart does, and the discipline the fields belong to.
class ScoreEntrySettings extends Equatable {
  const ScoreEntrySettings({
    this.workingTimeSeconds = 600,
    this.motorRestartMode = 'allowed',
    this.timeDecimals = 0,
    this.targetTimeSeconds = 600,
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
    final decimals = discipline?['fractional_seconds'];
    final target = discipline?['target_time'];
    return ScoreEntrySettings(
      workingTimeSeconds: time is num && time > 0 ? time.toInt() : 600,
      motorRestartMode: mode is String ? mode : 'allowed',
      timeDecimals: decimals is int && decimals >= 0 && decimals <= 3
          ? decimals
          : _profileTimeDecimals(disciplineType),
      targetTimeSeconds: target is num && target > 0 ? target.toInt() : 600,
      disciplineType: disciplineType,
    );
  }

  /// The discipline profile's official default for the `fractional_seconds`
  /// option, used when the contest's stored options omit it: F3J scores one
  /// decimal place, the other disciplines whole seconds. F3K ships no scoring
  /// profile yet and resolves to 0.
  static int _profileTimeDecimals(DisciplineType disciplineType) {
    final defaults = switch (disciplineType) {
      DisciplineType.f3j => F3jProfile().defaultOptions,
      DisciplineType.f5j => F5jProfile().defaultOptions,
      DisciplineType.ales => AlesProfile().defaultOptions,
      DisciplineType.thermalDuration => ThermalProfile().defaultOptions,
      DisciplineType.f3l => F3lProfile().defaultOptions,
      DisciplineType.f5l => F5lProfile().defaultOptions,
      DisciplineType.f3k => const <String, Object?>{},
    };
    final decimals = defaults['fractional_seconds'];
    return decimals is int && decimals >= 0 && decimals <= 3 ? decimals : 0;
  }

  final int workingTimeSeconds;

  /// `allowed`, `non_droppable` or `not_allowed`.
  final String motorRestartMode;

  /// The most decimal places a typed time may have, from the contest's
  /// `fractional_seconds` option or, when the stored options omit it, the
  /// discipline profile's default. Every discipline checks it; the working-time
  /// disciplines cap the time at the working time on top of that.
  final int timeDecimals;

  /// The target time ALES and Thermal score against, from the contest's
  /// `target_time` option. The other disciplines ignore it.
  final int targetTimeSeconds;

  /// The discipline the score fields follow.
  final DisciplineType disciplineType;

  /// Whether the profile records a launch height. Only F5J does; the other
  /// duration disciplines score from time and landing alone, so the editor
  /// must not ask for or submit a height for them.
  bool get hasLaunchHeight => disciplineType == DisciplineType.f5j;

  /// Whether the time field is capped at the working time. F5J and F3J score
  /// against a working time a flight may not reach; ALES and Thermal score
  /// against a target time and allow any length, an over-flight being its own
  /// status.
  bool get capsWorkingTime =>
      disciplineType == DisciplineType.f5j ||
      disciplineType == DisciplineType.f3j;

  /// Whether the form offers a late landing. F5J and F3J score one; ALES and
  /// Thermal have no such concept.
  bool get lateLandingAvailable =>
      disciplineType == DisciplineType.f5j ||
      disciplineType == DisciplineType.f3j;

  /// The fixed points a late landing deducts under this discipline: F3J
  /// takes 30; an F5J late landing costs the landing bonus only, and ALES
  /// and Thermal have no late-landing concept, so they deduct nothing.
  double get latePenaltyPoints =>
      disciplineType == DisciplineType.f3j ? F3jProfile.latePenaltyPoints : 0;

  /// Whether the form offers a motor restart. F5J and ALES have one; F3J is
  /// glide-only and Thermal has no engine.
  bool get motorRestartAvailable =>
      disciplineType == DisciplineType.f5j ||
      disciplineType == DisciplineType.ales;

  /// Whether the form offers the over-flight status. ALES and Thermal score
  /// a flight of more than a minute past the target with it.
  bool get overflightAvailable =>
      disciplineType == DisciplineType.ales ||
      disciplineType == DisciplineType.thermalDuration;

  bool get restartsAllowed => motorRestartMode != 'not_allowed';
  bool get restartsNonDroppable => motorRestartMode == 'non_droppable';

  /// Launch heights above this ask "Is this correct?".
  int get unusualHeight => 300;

  @override
  List<Object?> get props => [
    workingTimeSeconds,
    motorRestartMode,
    timeDecimals,
    targetTimeSeconds,
    disciplineType,
  ];
}

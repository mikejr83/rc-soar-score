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
      workingTimeSeconds: time is num && time > 0
          ? time.toInt()
          : _profileWorkingTime(disciplineType),
      motorRestartMode: mode is String ? mode : 'allowed',
      timeDecimals: decimals is int && decimals >= 0 && decimals <= 3
          ? decimals
          : _profileTimeDecimals(disciplineType),
      targetTimeSeconds: target is num && target > 0
          ? target.toInt()
          : _profileTargetTime(disciplineType),
      disciplineType: disciplineType,
    );
  }

  /// The scoring profile of each duration discipline. F3K ships none yet.
  static final Map<DisciplineType, DurationScoringProfile> _profiles = {
    for (final profile in ScoringProfileRegistry.standard().profiles)
      if (profile is DurationScoringProfile) profile.discipline: profile,
  };

  /// The keys of the score fields each discipline's profile has.
  static final Map<DisciplineType, Set<String>> _scoreFields = {
    for (final MapEntry(key: type, value: profile) in _profiles.entries)
      type: {for (final field in profile.fields) field.id},
  };

  /// The discipline profile's official default for the `fractional_seconds`
  /// option, used when the contest's stored options omit it: F3J scores one
  /// decimal place, the other disciplines whole seconds. F3K ships no scoring
  /// profile yet and resolves to 0.
  static int _profileTimeDecimals(DisciplineType disciplineType) {
    final decimals =
        _profiles[disciplineType]?.defaultOptions['fractional_seconds'];
    return decimals is int && decimals >= 0 && decimals <= 3 ? decimals : 0;
  }

  /// The discipline profile's default working time in seconds, used when the
  /// contest's stored options omit it. ALES and Thermal have no working time
  /// and never read it.
  static int _profileWorkingTime(DisciplineType disciplineType) {
    final time = _profiles[disciplineType]?.defaultOptions['working_time'];
    return time is num ? time.toInt() : 600;
  }

  /// The discipline profile's default target time in seconds, used when the
  /// contest's stored options omit it. Disciplines without one never read it.
  static int _profileTargetTime(DisciplineType disciplineType) {
    final time = _profiles[disciplineType]?.defaultOptions['target_time'];
    return time is num ? time.toInt() : 600;
  }

  bool _hasField(String key) =>
      _scoreFields[disciplineType]?.contains(key) ?? false;

  final int workingTimeSeconds;

  /// `allowed`, `non_droppable` or `not_allowed`.
  final String motorRestartMode;

  /// The most decimal places a typed time may have, from the contest's
  /// `fractional_seconds` option or, when the stored options omit it, the
  /// discipline profile's default. Every discipline checks it; the working-time
  /// disciplines cap the time at the working time on top of that.
  final int timeDecimals;

  /// The target time ALES, Thermal, F3L and F5L score against, from the
  /// contest's `target_time` option. The other disciplines ignore it.
  final int targetTimeSeconds;

  /// The discipline the score fields follow.
  final DisciplineType disciplineType;

  /// Whether the profile records a launch height. Only F5J does; the other
  /// duration disciplines score from time and landing alone, so the editor
  /// must not ask for or submit a height for them.
  bool get hasLaunchHeight => _hasField('launch_height');

  /// Whether the time field is capped at the working time, which is when the
  /// profile has one. F5J, F3J, F3L and F5L flights may not reach it; for F3L
  /// and F5L the maximum flight time is no cap, a longer flight only loses
  /// points. ALES and Thermal score against a target time and allow any
  /// length, an over-flight being its own status.
  bool get capsWorkingTime =>
      _profiles[disciplineType]?.defaultOptions.containsKey('working_time') ??
      false;

  /// Whether the discipline scores against a target time.
  bool get hasTargetTime =>
      _profiles[disciplineType]?.defaultOptions.containsKey('target_time') ??
      false;

  /// Whether the form offers a late landing. ALES and Thermal have no such
  /// concept.
  bool get lateLandingAvailable => _hasField('late_landing');

  /// Whether the form offers "no landing bonus", a landing the rules give no
  /// bonus for a reason other than distance (F3L and F5L).
  bool get noLandingBonusAvailable => _hasField('no_landing_bonus');

  /// The fixed points a late landing deducts under this discipline: F3J
  /// takes 30; an F5J late landing costs the landing bonus only, and ALES
  /// and Thermal have no late-landing concept, so they deduct nothing.
  double get latePenaltyPoints =>
      disciplineType == DisciplineType.f3j ? F3jProfile.latePenaltyPoints : 0;

  /// Whether the form offers a motor restart. F5J and ALES have one.
  bool get motorRestartAvailable => _hasField('motor_restart');

  /// Whether the form offers the over-flight status. ALES and Thermal score
  /// a flight of more than a minute past the target with it.
  bool get overflightAvailable => _hasField('overflight_gt_one_min');

  /// Whether the form offers "over 30 seconds late", the zero of a flight
  /// that landed more than 30 seconds after the working time ended (F3L and
  /// F5L).
  bool get overThirtyAvailable => _hasField('overflight_gt_30s');

  /// Whether the form offers "launch limiter invalid" (F5L).
  bool get limiterAvailable => _hasField('limiter_invalid');

  /// Whether the contest is F3L or F5L. There out of bounds is outside the
  /// landing zone the contest director set, not a fixed 75 m, and a zero
  /// condition replaces a late landing instead of being blocked by it.
  bool get isRes =>
      disciplineType == DisciplineType.f3l ||
      disciplineType == DisciplineType.f5l;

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

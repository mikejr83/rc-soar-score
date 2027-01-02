import 'package:flutter/foundation.dart' show listEquals, setEquals;

import 'landing_result.dart';
import 'pilot_round.dart';
import 'round_task.dart';
import 'score_submission.dart';

/// What the entry form needs to know about the flight it is scoring.
class EntryContext {
  const EntryContext({
    required this.pilotName,
    this.pilotNumber,
    required this.round,
    required this.roundCount,
    int? lastOpenRound,
    required this.group,
    this.lane,
    this.taskType,
    this.task,
    this.taskNotSet = false,
    this.maxAttemptSeconds,
    this.fieldKeys = const [],
    this.timeDecimals,
    this.decimalPlaces,
    this.targetTime,
    this.workingTime,
    required this.landingTable,
    this.allowsMotorRestart = true,
    this.matrixRevision = 0,
    this.alreadySubmitted = false,
    this.submittedScore,
    this.flight = 1,
    this.reFlight,
  }) : lastOpenRound = lastOpenRound ?? roundCount;

  final String pilotName;
  final int? pilotNumber;
  final int round;
  final int roundCount;

  /// The latest round the pilot can open: scored rounds and the next one to
  /// score, as on the pilot overview. Later rounds stay closed.
  final int lastOpenRound;
  final String group;

  /// Null for disciplines that fly without lanes.
  final int? lane;

  /// The code of [task], when the server says.
  final String? taskType;

  /// The round's task; null when it has none. A score is sent with its code.
  final RoundTask? task;

  /// The discipline flies a task each round and this one has none yet, so no
  /// score can be sent.
  final bool taskNotSet;

  /// The longest attempt time accepted, which is not the most that counts.
  /// Null without attempts.
  final double? maxAttemptSeconds;

  /// The score fields the server asks for. Empty means the F5J set, which is
  /// what a flight read without field information is scored as.
  final List<String> fieldKeys;

  /// The fractional digits the contest times a flight to, from the time
  /// field. Null when the server did not say; the form then allows one.
  final int? timeDecimals;

  /// The decimals the contest gives a round score, for a round with a task.
  /// Null when the server did not say.
  final int? decimalPlaces;

  /// The maximum flight time in seconds, past which each second loses points.
  /// Null when the discipline has none, or the server does not name it.
  final double? targetTime;

  /// The working time in seconds, which a flown time must stay below. Null
  /// when the server does not name it.
  final double? workingTime;

  /// The fields the form knows how to show and submit, across the duration
  /// disciplines it scores (F5J, F3J, ALES, Thermal Duration, F3L and F5L).
  static const knownFieldKeys = {
    'time_flown',
    'launch_height',
    'landing',
    'late_landing',
    'no_landing_bonus',
    'motor_restart',
    'out_of_bounds',
    'no_altitude_recorded',
    'overflight_gt_one_min',
    'overflight_gt_30s',
    'limiter_invalid',
    'flight_penalty',
  };

  /// The F5J fields, used when the server names none.
  static const _f5jFieldKeys = {
    'time_flown',
    'launch_height',
    'landing',
    'late_landing',
    'motor_restart',
    'out_of_bounds',
    'no_altitude_recorded',
    'flight_penalty',
  };

  Set<String> get _asked =>
      fieldKeys.isEmpty ? _f5jFieldKeys : fieldKeys.toSet();

  /// Whether the form can score this flight. A flight asking for a field it
  /// does not know, or one with a task this build has other rules for, would be
  /// scored wrongly, so the page says so instead. A round without a task yet
  /// is not scored at all.
  bool get formSupported => switch (task) {
    final task? => _takesAttemptsOf(task),
    null =>
      taskType == null && !taskNotSet && _asked.every(knownFieldKeys.contains),
  };

  /// Whether a review can be asked for here. The review form does not show
  /// attempts yet.
  bool get reviewSupported => formSupported && task == null;

  bool _takesAttemptsOf(RoundTask task) {
    final rules = task.rules;
    return rules != null &&
        timeDecimalPlaces <= 1 &&
        task.workingTimeSeconds == rules.definition.workingTimeSeconds &&
        listEquals(task.attemptMaxSeconds, rules.attemptMaxSeconds) &&
        setEquals(fieldKeys.toSet(), _attemptKeys(rules.attemptCount).toSet());
  }

  static List<String> _attemptKeys(int count) => [
    for (var i = 1; i <= count; i++) RoundTask.attemptKey(i),
  ];

  /// The same flight for another task, or for none yet.
  EntryContext withTask(RoundTask? task) => EntryContext(
    pilotName: pilotName,
    pilotNumber: pilotNumber,
    round: round,
    roundCount: roundCount,
    lastOpenRound: lastOpenRound,
    group: group,
    lane: lane,
    taskType: task?.code,
    task: task,
    taskNotSet: task == null,
    fieldKeys: _attemptKeys(task?.attemptCount ?? 0),
    timeDecimals: timeDecimals,
    decimalPlaces: decimalPlaces,
    landingTable: landingTable,
    allowsMotorRestart: allowsMotorRestart,
    matrixRevision: matrixRevision,
    alreadySubmitted: alreadySubmitted,
    submittedScore: submittedScore,
    flight: flight,
    reFlight: reFlight,
  );

  /// Whether the pilot records a launch height (F5J).
  bool get hasLaunchHeight => _asked.contains('launch_height');

  /// Whether a late landing can be recorded (F5J, F3J, F3L, F5L).
  bool get hasLateLanding => _asked.contains('late_landing');

  /// Whether a motor restart can be recorded: the discipline has one and the
  /// contest allows it.
  bool get hasMotorRestart =>
      _asked.contains('motor_restart') && allowsMotorRestart;

  /// Whether the flight can be marked out of bounds.
  bool get hasOutOfBounds => _asked.contains('out_of_bounds');

  /// Whether "no altitude recorded" exists (F5J).
  bool get hasNoAltitude => _asked.contains('no_altitude_recorded');

  /// Whether an over-flight of more than a minute can be marked (ALES,
  /// Thermal Duration).
  bool get hasOverflight => _asked.contains('overflight_gt_one_min');

  /// Whether a landing more than 30 seconds after the working time can be
  /// marked (F3L, F5L).
  bool get hasOver30Late => _asked.contains('overflight_gt_30s');

  /// Whether an invalid launch limiter can be marked (F5L).
  bool get hasLimiterInvalid => _asked.contains('limiter_invalid');

  /// Whether out of bounds means outside a landing zone the contest director
  /// sets, instead of 75 m from the marker. These are the classes that allow
  /// a landing up to 30 seconds late (F3L, F5L).
  bool get usesLandingZone => hasOver30Late;

  /// Whether a landing can be marked as earning no bonus, for the reasons of
  /// the rules other than distance (F3L, F5L).
  bool get hasNoLandingBonus => _asked.contains('no_landing_bonus');

  /// The decimals a typed time may have.
  int get timeDecimalPlaces => timeDecimals ?? 1;

  /// The contest's landing table; its size picks the landing control.
  final List<LandingResult> landingTable;

  /// Motor restart is hidden when the contest does not allow it.
  final bool allowsMotorRestart;

  /// The draw revision this context was read at; sent back with the score.
  final int matrixRevision;

  /// A score already exists for this flight, so the form opens read-only.
  final bool alreadySubmitted;

  /// What was entered for this flight, when the server sent it.
  final SubmittedScore? submittedScore;

  /// The flight's order within the round: 1 for the original, higher for a
  /// re-flight. The score is sent with it.
  final int flight;

  /// Set when the flight is a re-flight, so the form can say so.
  final PilotReFlight? reFlight;
}

/// The score a flight already has, as the server stored it, so the form can
/// show what was entered.
class SubmittedScore {
  const SubmittedScore({
    required this.components,
    this.flightScore,
    this.details,
  });

  /// The stored components, such as `time_flown` and `landing`.
  final Map<String, Object?> components;

  /// The server's calculation, formatted.
  final String? flightScore;
  final ScoreDetails? details;
}

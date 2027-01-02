import 'package:equatable/equatable.dart';

import '../../enums/group_score_mode.dart';
import '../../enums/rounding_mode.dart';
import '../duration/duration_rules.dart';
import '../group/group_score_options.dart';
import '../profile/option_parsing.dart';
import 'f5j_motor_restart_mode.dart';

/// The resolved F5J contest options, parsed and checked.
///
/// Keys follow `plan/data-model/examples/disciplines/f5j.md` and
/// `plan/data-model/contest-options.md`.
class F5jOptions extends Equatable {
  const F5jOptions._({
    required this.duration,
    required this.referenceLaunchHeight,
    required this.minorPenaltyPerMeter,
    required this.majorPenaltyPerMeter,
    required this.motorRestartMode,
    required this.groupScore,
  });

  /// Parses [options]; throws [ScoringValidationError] for bad values.
  factory F5jOptions.fromMap(Map<String, Object?> options) {
    final parsing = OptionParsing(options);

    final workingTime = parsing.number(
      'working_time',
      (v) => v > 0 && v < 3600,
      'above 0 and below 3600',
    );
    final pointsPerSecond = parsing.number(
      'points_per_second',
      (v) => v > 0,
      'above 0',
    );
    final fractionalSeconds = parsing.whole(
      'fractional_seconds',
      (v) => v >= 0 && v <= 3,
      '0 to 3',
    );
    final referenceHeight = parsing.number(
      'reference_launch_height',
      (v) => v > 0,
      'above 0',
    );
    final minor = parsing.number(
      'minor_penalty_per_meter',
      (v) => v >= 0,
      'at least 0',
    );
    final major = parsing.number(
      'major_penalty_per_meter',
      (v) => v >= 0,
      'at least 0',
    );
    final restart = parsing.choice(
      'motor_restart_mode',
      F5jMotorRestartMode.values,
      (m) => m.json,
    );
    final mode = parsing.choice(
      'group_score_mode',
      GroupScoreMode.values,
      (m) => m.json,
    );
    final rounding = parsing.choice(
      'rounding_mode',
      RoundingMode.values,
      (m) => m.json,
    );
    final decimals = parsing.whole(
      'decimal_places',
      (v) => v >= 0 && v <= 3,
      '0 to 3',
    );

    parsing.throwIfInvalid();
    return F5jOptions._(
      duration: DurationRules(
        pointsPerSecond: pointsPerSecond!.toDouble(),
        workingTimeSeconds: workingTime!.toDouble(),
        timeDecimals: fractionalSeconds!,
      ),
      referenceLaunchHeight: referenceHeight!,
      minorPenaltyPerMeter: minor!.toDouble(),
      majorPenaltyPerMeter: major!.toDouble(),
      motorRestartMode: restart!,
      groupScore: GroupScoreOptions(
        mode: mode!,
        roundingMode: rounding!,
        decimalPlaces: decimals!,
      ),
    );
  }

  /// Duration scoring: points per second, working time in seconds, and the
  /// number of fractional-second digits recorded.
  final DurationRules duration;

  /// The reference launch height in meters.
  final num referenceLaunchHeight;

  /// Points deducted per meter at or below the reference height.
  final double minorPenaltyPerMeter;

  /// Points deducted per meter above the reference height.
  final double majorPenaltyPerMeter;

  /// How a motor restart is handled.
  final F5jMotorRestartMode motorRestartMode;

  /// How the flight feeds into the group score.
  final GroupScoreOptions groupScore;

  /// The values that participate in value equality.
  @override
  List<Object?> get props => [
    duration,
    referenceLaunchHeight,
    minorPenaltyPerMeter,
    majorPenaltyPerMeter,
    motorRestartMode,
    groupScore,
  ];
}

import 'package:equatable/equatable.dart';

import '../../enums/group_score_mode.dart';
import '../../enums/rounding_mode.dart';
import '../duration/target_time_rules.dart';
import '../group/group_score_options.dart';
import '../profile/option_parsing.dart';
import '../profile/scoring_issue.dart';

/// The resolved F3L or F5L contest options, parsed and checked.
///
/// Keys follow `plan/data-model/examples/disciplines/f3l.md`, `f5l.md` and
/// `plan/data-model/contest-options.md`.
class ResOptions extends Equatable {
  const ResOptions._({
    required this.targetTime,
    required this.workingTimeSeconds,
    required this.groupScore,
  });

  /// Parses [options]; throws [ScoringValidationError] for bad values,
  /// including a target time above the working time.
  factory ResOptions.fromMap(Map<String, Object?> options) {
    final parsing = OptionParsing(options);

    final target = parsing.number(
      'target_time',
      (v) => v > 0 && v < 3600,
      'above 0 and below 3600',
    );
    final workingTime = parsing.number(
      'working_time',
      (v) => v > 0 && v < 3600,
      'above 0 and below 3600',
    );
    if (target != null && workingTime != null) {
      parsing.addIssues(timeIssues(target: target, workingTime: workingTime));
    }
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
    return ResOptions._(
      targetTime: TargetTimeRules(
        pointsPerSecond: pointsPerSecond!.toDouble(),
        targetTimeSeconds: target!.toDouble(),
        timeDecimals: fractionalSeconds!,
      ),
      workingTimeSeconds: workingTime!.toDouble(),
      groupScore: GroupScoreOptions(
        mode: mode!,
        roundingMode: rounding!,
        decimalPlaces: decimals!,
      ),
    );
  }

  /// The problem with a [target] time above the [workingTime], both in
  /// seconds; empty when they fit. They may be equal.
  static List<ScoringIssue> timeIssues({
    required num target,
    required num workingTime,
  }) => [
    if (target > workingTime)
      const ScoringIssue(
        code: 'invalid_option',
        fieldId: 'target_time',
        message: '"target_time" must not be above "working_time".',
      ),
  ];

  /// Target-time scoring: points per second, the target time in seconds, and
  /// the fractional-second digits.
  final TargetTimeRules targetTime;

  /// The working time in seconds: a flown time may never reach it.
  final double workingTimeSeconds;

  /// How the flight feeds into the group score.
  final GroupScoreOptions groupScore;

  /// The values that participate in value equality.
  @override
  List<Object?> get props => [targetTime, workingTimeSeconds, groupScore];
}

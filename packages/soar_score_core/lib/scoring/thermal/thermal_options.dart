import 'package:equatable/equatable.dart';

import '../../enums/group_score_mode.dart';
import '../../enums/rounding_mode.dart';
import '../duration/target_time_rules.dart';
import '../group/group_score_options.dart';
import '../profile/option_parsing.dart';

/// The resolved Thermal Duration contest options, parsed and checked.
///
/// Keys follow `plan/data-model/examples/disciplines/thermal.md` and
/// `plan/data-model/contest-options.md`.
class ThermalOptions extends Equatable {
  const ThermalOptions._({required this.targetTime, required this.groupScore});

  /// Parses [options]; throws [ScoringValidationError] for bad values.
  factory ThermalOptions.fromMap(Map<String, Object?> options) {
    final parsing = OptionParsing(options);

    final target = parsing.number(
      'target_time',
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
    return ThermalOptions._(
      targetTime: TargetTimeRules(
        pointsPerSecond: pointsPerSecond!.toDouble(),
        targetTimeSeconds: target!.toDouble(),
        timeDecimals: fractionalSeconds!,
      ),
      groupScore: GroupScoreOptions(
        mode: mode!,
        roundingMode: rounding!,
        decimalPlaces: decimals!,
      ),
    );
  }

  /// Target-time scoring: points per second, the target time in seconds, and
  /// the fractional-second digits.
  final TargetTimeRules targetTime;

  /// How the flight feeds into the group score.
  final GroupScoreOptions groupScore;

  /// The values that participate in value equality.
  @override
  List<Object?> get props => [targetTime, groupScore];
}

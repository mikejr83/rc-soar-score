import 'package:equatable/equatable.dart';

import '../../enums/group_score_mode.dart';
import '../../enums/rounding_mode.dart';
import '../duration/duration_rules.dart';
import '../group/group_score_options.dart';
import '../profile/option_parsing.dart';

/// The resolved F3J contest options, parsed and checked.
///
/// Keys follow `plan/data-model/examples/disciplines/f3j.md` and
/// `plan/data-model/contest-options.md`.
class F3jOptions extends Equatable {
  const F3jOptions._({required this.duration, required this.groupScore});

  /// Parses [options]; throws [ScoringValidationError] for bad values.
  factory F3jOptions.fromMap(Map<String, Object?> options) {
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
    return F3jOptions._(
      duration: DurationRules(
        pointsPerSecond: pointsPerSecond!.toDouble(),
        workingTimeSeconds: workingTime!.toDouble(),
        timeDecimals: fractionalSeconds!,
      ),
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

  /// How the flight feeds into the group score.
  final GroupScoreOptions groupScore;

  /// The values that participate in value equality.
  @override
  List<Object?> get props => [duration, groupScore];
}

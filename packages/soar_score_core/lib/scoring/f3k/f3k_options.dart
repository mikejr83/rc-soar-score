import 'package:equatable/equatable.dart';

import '../../enums/group_score_mode.dart';
import '../../enums/rounding_mode.dart';
import '../../errors/scoring_validation_error.dart';
import '../group/group_score_options.dart';
import '../profile/scoring_issue.dart';

/// The resolved F3K contest options, parsed and checked.
///
/// Keys follow `plan/data-model/examples/disciplines/f3k.md` and
/// `plan/data-model/contest-options.md`.
class F3kOptions extends Equatable {
  const F3kOptions._({required this.timeDecimals, required this.groupScore});

  /// Parses [options]; throws [ScoringValidationError] for bad values.
  factory F3kOptions.fromMap(Map<String, Object?> options) {
    final issues = <ScoringIssue>[];

    void bad(String key, String message) => issues.add(
      ScoringIssue(code: 'invalid_option', fieldId: key, message: message),
    );

    int? whole(String key, int max) {
      final value = options[key];
      if (value is int && value >= 0 && value <= max) return value;
      bad(key, '"$key" must be 0 to $max.');
      return null;
    }

    T? choice<T>(String key, List<T> values, String Function(T) text) {
      for (final value in values) {
        if (text(value) == options[key]) return value;
      }
      bad(key, '"$key" has a value that is not allowed.');
      return null;
    }

    final timeDecimals = whole('fractional_seconds', 1);
    final mode = choice(
      'group_score_mode',
      GroupScoreMode.values,
      (m) => m.json,
    );
    final rounding = choice(
      'rounding_mode',
      RoundingMode.values,
      (m) => m.json,
    );
    final decimals = whole('decimal_places', 3);

    if (issues.isNotEmpty) throw ScoringValidationError(issues);
    return F3kOptions._(
      timeDecimals: timeDecimals!,
      groupScore: GroupScoreOptions(
        mode: mode!,
        roundingMode: rounding!,
        decimalPlaces: decimals!,
      ),
    );
  }

  /// The most decimal places a time may carry in this contest.
  final int timeDecimals;

  /// How the flight feeds into the group score.
  final GroupScoreOptions groupScore;

  @override
  List<Object?> get props => [timeDecimals, groupScore];
}

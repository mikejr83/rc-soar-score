import 'package:soar_score_api/soar_score_api.dart' show F3kSelection;
import 'package:soar_score_core/soar_score_core.dart' show attemptField;

export 'package:soar_score_api/soar_score_api.dart' show F3kSelection;

/// The task a round is flown for (F3K), with what a pilot needs to enter it.
class RoundTask {
  const RoundTask({
    required this.code,
    required this.name,
    this.workingTimeSeconds,
    required this.attemptCount,
    this.attemptMaxSeconds,
    this.selection,
  });

  /// The task code, such as `H` or `A10`.
  final String code;

  /// The server's English name, such as `H: One, two, three, four`.
  final String name;

  /// Null when the task has no single working time (Task C).
  final int? workingTimeSeconds;

  /// The most attempts a score may hold.
  final int attemptCount;

  /// The most each attempt can score, by position; a longer time is capped.
  /// Null for poker.
  final List<int>? attemptMaxSeconds;

  /// Which attempts to enter; null for a rule this build does not know.
  final F3kSelection? selection;

  /// The task letter, `A` to `N`.
  String get letter => code.substring(0, 1);

  /// The component key of attempt [number], from 1.
  static String attemptKey(int number) => attemptField(number);
}

/// One flown attempt of a stored score, as entered and as counted.
class AttemptResult {
  const AttemptResult({
    required this.number,
    required this.enteredSeconds,
    required this.countedSeconds,
  });

  /// The attempt's number, from 1.
  final int number;

  /// 0 is an attempt that scored zero.
  final num enteredSeconds;
  final num countedSeconds;
}

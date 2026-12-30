import 'dart:math';

import 'package:soar_score_core/soar_score_core.dart';

import 'round_task_rules.dart';

/// Fills the rounds of an F3K contest with random tasks.
///
/// A suggestion never gives a round the same letter as the round before or
/// after it, never picks the fly-off task, and uses as many different
/// letters as it can. A contest of five or more rounds therefore gets at
/// least five different tasks unless the kept rounds make that impossible.
class TaskSuggester {
  TaskSuggester([Random? random]) : _random = random ?? Random();

  final Random _random;

  /// The rounds without a task.
  static List<int> emptyRounds(int rounds, Map<int, F3kTask> tasks) => [
    for (var round = 1; round <= rounds; round++)
      if (tasks[round] == null) round,
  ];

  /// The rounds "Suggest again" replaces: every round but the [fixed] ones
  /// and those with the fly-off task, which only the director chooses.
  static List<int> replaceableRounds(
    int rounds,
    Map<int, F3kTask> tasks, {
    Set<int> fixed = const {},
  }) => [
    for (var round = 1; round <= rounds; round++)
      if (!fixed.contains(round) && tasks[round]?.letter != f3kFlyOffLetter)
        round,
  ];

  /// New tasks for [open], leaving every other round of [tasks] as it is.
  /// Returns only the suggested rounds.
  Map<int, F3kTask> suggest(Iterable<int> open, Map<int, F3kTask> tasks) {
    final letters = {
      for (final MapEntry(key: round, value: task) in tasks.entries)
        if (!open.contains(round)) round: task.letter,
    };
    final uses = <String, int>{};
    for (final letter in letters.values) {
      uses[letter] = (uses[letter] ?? 0) + 1;
    }
    final suggested = <int, F3kTask>{};
    for (final round in open.toList()..sort()) {
      // A round has two neighbours and there are 13 letters to pick from, so
      // some are always left. An unused letter can't be a neighbour's, so
      // taking the least used ones first gives the most different tasks.
      final possible = [
        for (final letter in f3kTasksByLetter.keys)
          if (letter != f3kFlyOffLetter &&
              letter != letters[round - 1] &&
              letter != letters[round + 1])
            letter,
      ];
      final fewest = possible.map((l) => uses[l] ?? 0).reduce(min);
      final least = [
        for (final letter in possible)
          if ((uses[letter] ?? 0) == fewest) letter,
      ];
      final letter = least[_random.nextInt(least.length)];
      letters[round] = letter;
      uses[letter] = fewest + 1;
      suggested[round] = f3kTasksByLetter[letter]!.first;
    }
    return suggested;
  }
}

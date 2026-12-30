import 'package:soar_score_core/soar_score_core.dart';

/// What the app knows about choosing F3K tasks: the tasks grouped by letter,
/// and the F3K rules it warns about without blocking.
///
/// See "Choosing and changing tasks" in
/// `plan/business-requirements/disciplines/f3k.md`.

/// The letter of the task the rules define for fly-offs. It is never
/// suggested, and never replaced by a suggestion.
const String f3kFlyOffLetter = 'M';

/// The fewest rounds in a valid preliminary contest (F3K.10).
const int f3kMinimumRounds = 5;

/// The most rounds the app plans tasks for.
const int f3kMaximumRounds = 50;

/// The fewest different tasks in a valid preliminary contest (F3K.10).
const int f3kMinimumDifferentTasks = 5;

/// The catalogue's tasks by letter, each with its variants. The first of
/// each is the usual one: 10:00, or 3 launches for Task C.
final Map<String, List<F3kTask>> f3kTasksByLetter = () {
  final byLetter = <String, List<F3kTask>>{};
  for (final task in f3kTaskCatalogue) {
    byLetter.putIfAbsent(task.letter, () => []).add(task);
  }
  return Map<String, List<F3kTask>>.unmodifiable(byLetter);
}();

/// The warnings for a task list. None of them blocks: a fly-off or a club
/// contest may well want what they warn about.
class RoundTaskWarnings {
  const RoundTaskWarnings._({
    required this.repeats,
    required this.flyOffRounds,
    required this.differentTasks,
    required this.tooFewDifferent,
    required this.tooFewRounds,
  });

  /// The warnings for [rounds] rounds flown for [tasks], by round number.
  /// Tasks beyond the last round are ignored.
  factory RoundTaskWarnings.of(int rounds, Map<int, F3kTask> tasks) {
    final repeats = <int, List<int>>{};
    final flyOff = <int>{};
    final letters = <String>{};
    var chosen = 0;
    for (var round = 1; round <= rounds; round++) {
      final letter = tasks[round]?.letter;
      if (letter == null) {
        continue;
      }
      chosen++;
      letters.add(letter);
      if (letter == f3kFlyOffLetter) {
        flyOff.add(round);
      }
      final same = [
        for (final other in [round - 1, round + 1])
          if (other >= 1 && other <= rounds && tasks[other]?.letter == letter)
            other,
      ];
      if (same.isNotEmpty) {
        repeats[round] = same;
      }
    }
    return RoundTaskWarnings._(
      repeats: repeats,
      flyOffRounds: flyOff,
      differentTasks: letters.length,
      // Only once the list is complete: until then it says nothing about
      // the contest the director is planning.
      tooFewDifferent:
          rounds >= f3kMinimumRounds &&
          chosen == rounds &&
          letters.length < f3kMinimumDifferentTasks,
      tooFewRounds: rounds > 0 && rounds < f3kMinimumRounds,
    );
  }

  /// The rounds next to a round that fly the same letter, by round. Variants
  /// of one letter count as the same task.
  final Map<int, List<int>> repeats;

  /// The rounds flown for the fly-off task.
  final Set<int> flyOffRounds;

  /// How many different letters are chosen.
  final int differentTasks;

  /// Whether a complete list of five or more rounds has fewer than five
  /// different tasks.
  final bool tooFewDifferent;

  /// Whether there are fewer rounds than a preliminary contest needs.
  final bool tooFewRounds;
}

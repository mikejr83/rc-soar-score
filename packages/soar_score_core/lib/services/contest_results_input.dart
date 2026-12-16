import 'f5j_results_input.dart';

/// The discipline-agnostic shape of a contest's results input, shared by the
/// F5J and ALES builders.
///
/// It carries the scored flights the results view on, and the completeness
/// of the rounds the standings run over, so the results can flag themselves
/// preliminary.
abstract interface class ContestResultsInput {
  /// Every flight that has an official score.
  List<ScoredSlot> get scored;

  /// The latest round with a score; the standings run up to it.
  int get completedRounds;

  /// Rounds (by ordinal) with a flight that is not scored yet.
  Set<int> get incompleteRounds;

  /// Groups, as (round ordinal, group number), with a flight not scored yet.
  Set<(int, int)> get incompleteGroups;

  /// Whether a standing as of [round] counts a round with missing scores.
  bool isIncompleteAsOf(int round);
}

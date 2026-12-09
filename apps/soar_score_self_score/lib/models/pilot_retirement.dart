/// Why the pilot cannot retire now. Decided by the server.
enum RetirementUnavailable {
  /// The contest is complete or locked, or the director has not opened
  /// scoring to pilots.
  scoringClosed,

  /// The contest is not taking scores yet (not drawn).
  notAvailable,

  /// Every round already has an entry, so there is nothing left to retire.
  noRoundsLeft,
}

/// What retiring the pilot does, or did: the answer of the retirement routes.
class PilotRetirement {
  const PilotRetirement({
    required this.round,
    required this.roundCount,
    this.retired = false,
    this.unavailable,
  });

  /// The round the retirement starts at. Earlier rounds keep their scores;
  /// this round and every later one is retired and counts as 0.
  final int round;

  /// The number of rounds in the contest.
  final int roundCount;

  /// The pilot is retired.
  final bool retired;

  /// Set when retiring is not possible now; null when it is.
  final RetirementUnavailable? unavailable;

  /// Retiring would leave no earlier round with a score.
  bool get startsAtFirstRound => round <= 1;
}

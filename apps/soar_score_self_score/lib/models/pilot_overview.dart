import 'pilot_round.dart';

/// Whether the contest takes scores now. Decided by the server.
enum ScoringAccess { open, notStarted, closed, completed, retired }

/// Everything the pilot overview shows for one pilot.
class PilotOverview {
  const PilotOverview({
    required this.contestName,
    required this.teamName,
    required this.pilotName,
    this.pilotNumber,
    required this.rounds,
    this.access = ScoringAccess.open,
  });

  final String contestName;
  final String? teamName;
  final String pilotName;

  /// Null when the contest gives pilots no number.
  final int? pilotNumber;
  final List<PilotRound> rounds;
  final ScoringAccess access;

  /// The round that must be scored before any later one opens: the round of
  /// the first flight to score, a re-flight included.
  int get nextRound => rounds
      .firstWhere(
        (round) =>
            round.status == PilotRoundStatus.nextToScore ||
            round.reFlights.any(
              (reFlight) => reFlight.status == PilotRoundStatus.nextToScore,
            ),
        orElse: () => rounds.last,
      )
      .number;

  /// The round the pilot's retirement starts at: the first retired round.
  /// Null when the pilot is not retired.
  int? get retiredFromRound {
    for (final round in rounds) {
      if (round.status == PilotRoundStatus.retired) return round.number;
    }
    return null;
  }
}

import 'results_snapshot.dart';
import 'team_pilot.dart';

/// Everything the team overview shows for one contest and helper.
class TeamOverview {
  const TeamOverview({
    required this.contestName,
    required this.teamName,
    required this.pilots,
    required this.standings,
    this.noFurtherFlightDrawn = false,
    this.preliminary = false,
    this.heldAtRound,
  });

  final String contestName;
  final String teamName;
  final List<TeamPilot> pilots;

  /// Every team, with the helper's own marked `isYou`.
  final List<StandingLine> standings;

  /// No team pilot has a further flight drawn.
  final bool noFurtherFlightDrawn;

  /// The standings use scores that are not yet official.
  final bool preliminary;

  /// The round the standings are held at while the director hides overall
  /// results; null when nothing is hidden.
  final int? heldAtRound;
}

import 'package:equatable/equatable.dart';

import '../../enums/flight_outcome.dart';
import '../f3j/f3j_flight_result.dart';
import '../group/group_score_entry.dart';
import '../standings/pilot_ranking.dart';
import '../standings/team_place.dart';
import '../totals/contest_total.dart';
import 'recalculation_view.dart';
import 'round_flight_selection.dart';

/// One recomputed flight with its group score and whether it counts.
class F3jRoundFlight extends Equatable implements RecalcFlightView {
  /// Builds one recomputed flight.
  const F3jRoundFlight({
    required this.round,
    required this.pilotId,
    this.flightSequence = 1,
    required this.flight,
    required this.group,
    this.selected = true,
    this.selection = F5jSelectionReason.only,
  });

  /// The round ordinal.
  @override
  final int round;

  /// The id of the pilot.
  @override
  final String pilotId;

  /// The flight's order within the round: the original is 1, a re-flight
  /// takes the next number.
  @override
  final int flightSequence;

  /// The calculated result of the flight.
  @override
  final F3jFlightResult flight;

  /// The score in the flight's own group.
  @override
  final GroupScoreEntry group;

  /// Whether the flight counts for the pilot's round score and totals.
  @override
  final bool selected;

  /// Why the flight does or does not count.
  @override
  final F5jSelectionReason selection;

  /// `zero` for a forced zero or a blank score, otherwise `scored`.
  @override
  FlightOutcome get outcome => flight.outcome;

  /// The unrounded raw score of the flight.
  @override
  double get rawScore => flight.rawScore;

  /// The landing bonus awarded.
  @override
  double get landingBonus => flight.landingBonus;

  /// Whole points deducted by the flight penalty and the fixed late landing
  /// penalty.
  @override
  double get flightPenalty => flight.flightPenalty + flight.latePenalty;

  /// The group score after the single final rounding or truncation.
  @override
  double get groupScore => group.groupScore;

  /// The values that participate in value equality.
  @override
  List<Object?> get props => [
    round,
    pilotId,
    flightSequence,
    flight,
    group,
    selected,
    selection,
  ];
}

/// The standings as of one completed round.
class F3jStanding extends Equatable implements RecalcStandingView {
  /// Builds the standings as of one completed round.
  F3jStanding({
    required this.asOfRound,
    required List<ContestTotal> totals,
    required this.ranking,
    required List<TeamPlace> teams,
  }) : totals = List.unmodifiable(totals),
       teams = List.unmodifiable(teams);

  /// The round through which the standing is computed.
  @override
  final int asOfRound;

  /// Every pilot's contest total as of the round.
  @override
  final List<ContestTotal> totals;

  /// The pilot places from the totals.
  @override
  final PilotRanking ranking;

  /// The team places, when the contest uses teams.
  @override
  final List<TeamPlace> teams;

  /// The values that participate in value equality.
  @override
  List<Object?> get props => [asOfRound, totals, ranking, teams];
}

/// The derived results of a recalculation from [fromRound] onward.
///
/// The data layer stamps these with the configuration and matrix revisions
/// they were computed under; [calculationVersion] is stamped here.
class F3jRecalculation extends Equatable implements RecalculationView {
  /// Builds the derived results of a recalculation.
  F3jRecalculation({
    required this.calculationVersion,
    required this.fromRound,
    required List<F3jRoundFlight> flights,
    required List<F3jStanding> standings,
  }) : flights = List.unmodifiable(flights),
       standings = List.unmodifiable(standings);

  /// The calculation logic version these results were computed with.
  @override
  final String calculationVersion;

  /// The first round that was recomputed; 1 means everything.
  @override
  final int fromRound;

  /// Flights of every round from [fromRound] on, by round, group and pilot.
  @override
  final List<F3jRoundFlight> flights;

  /// One standing per completed round from [fromRound] on.
  @override
  final List<F3jStanding> standings;

  /// The values that participate in value equality.
  @override
  List<Object?> get props => [
    calculationVersion,
    fromRound,
    flights,
    standings,
  ];
}

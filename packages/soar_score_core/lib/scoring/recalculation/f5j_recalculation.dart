import 'package:equatable/equatable.dart';

import '../f5j/f5j_flight_result.dart';
import '../group/group_score_entry.dart';
import '../standings/pilot_ranking.dart';
import '../standings/team_place.dart';
import '../totals/contest_total.dart';
import 'round_flight_selection.dart';

/// One recomputed flight with its group score and whether it counts.
class F5jRoundFlight extends Equatable {
  /// Builds one recomputed flight.
  const F5jRoundFlight({
    required this.round,
    required this.pilotId,
    this.flightSequence = 1,
    required this.flight,
    required this.group,
    this.selected = true,
    this.selection = F5jSelectionReason.only,
  });

  /// The round ordinal.
  final int round;

  /// The id of the pilot.
  final String pilotId;

  /// The flight's order within the round: the original is 1, a re-flight
  /// takes the next number.
  final int flightSequence;

  /// The calculated result of the flight.
  final F5jFlightResult flight;

  /// The score in the flight's own group.
  final GroupScoreEntry group;

  /// Whether the flight counts for the pilot's round score and totals.
  final bool selected;

  /// Why the flight does or does not count.
  final F5jSelectionReason selection;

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
class F5jStanding extends Equatable {
  /// Builds the standings as of one completed round.
  F5jStanding({
    required this.asOfRound,
    required List<ContestTotal> totals,
    required this.ranking,
    required List<TeamPlace> teams,
  }) : totals = List.unmodifiable(totals),
       teams = List.unmodifiable(teams);

  /// The round through which the standing is computed.
  final int asOfRound;

  /// Every pilot's contest total as of the round.
  final List<ContestTotal> totals;

  /// The pilot places from the totals.
  final PilotRanking ranking;

  /// The team places, when the contest uses teams.
  final List<TeamPlace> teams;

  /// The values that participate in value equality.
  @override
  List<Object?> get props => [asOfRound, totals, ranking, teams];
}

/// The derived results of a recalculation from [fromRound] onward.
///
/// The data layer stamps these with the configuration and matrix revisions
/// they were computed under; [calculationVersion] is stamped here.
class F5jRecalculation extends Equatable {
  /// Builds the derived results of a recalculation.
  F5jRecalculation({
    required this.calculationVersion,
    required this.fromRound,
    required List<F5jRoundFlight> flights,
    required List<F5jStanding> standings,
  }) : flights = List.unmodifiable(flights),
       standings = List.unmodifiable(standings);

  /// The calculation logic version these results were computed with.
  final String calculationVersion;

  /// The first round that was recomputed; 1 means everything.
  final int fromRound;

  /// Flights of every round from [fromRound] on, by round, group and pilot.
  final List<F5jRoundFlight> flights;

  /// One standing per completed round from [fromRound] on.
  final List<F5jStanding> standings;

  /// The values that participate in value equality.
  @override
  List<Object?> get props => [
    calculationVersion,
    fromRound,
    flights,
    standings,
  ];
}

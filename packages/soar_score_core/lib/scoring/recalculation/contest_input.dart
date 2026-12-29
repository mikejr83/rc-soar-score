import 'package:equatable/equatable.dart';

import '../standings/team_entry.dart';
import '../task/task_definition.dart';

/// One pilot's entered flight in a round, as the official score holds it.
class FlightEntry extends Equatable {
  /// Builds one entered flight; [components] are kept as given.
  FlightEntry({
    required this.pilotId,
    required Map<String, Object?> components,
    this.landingBonus = 0,
    this.retired = false,
    this.cumulativePenalty = 0,
    this.underReview = false,
    this.flightSequence = 1,
    this.claimed = false,
  }) : components = Map.unmodifiable(components);

  /// The id of the pilot.
  final String pilotId;

  /// The official score components, keyed like the profile's fields.
  final Map<String, Object?> components;

  /// The landing bonus, already resolved to points from the landing table.
  final double landingBonus;

  /// The pilot retired during this round, so the flight is left out of the
  /// group's normalization.
  final bool retired;

  /// The cumulative penalties on the pilot's flights in this round.
  final double cumulativePenalty;

  /// A review request is open, so the total stays preliminary.
  final bool underReview;

  /// The flight's order within the round, from 1: the original flight is 1
  /// and a re-flight takes the next number. It tells a pilot's flights of one
  /// round apart and orders them.
  final int flightSequence;

  /// The pilot was awarded this re-flight (the claimant), so it replaces the
  /// flights before it instead of competing with them.
  final bool claimed;

  /// The values that participate in value equality.
  @override
  List<Object?> get props => [
    pilotId,
    components,
    landingBonus,
    retired,
    cumulativePenalty,
    underReview,
    flightSequence,
    claimed,
  ];
}

/// The flight groups of one round. A pilot with no entry in any group of a
/// completed round has not flown it yet.
class RoundInput extends Equatable {
  /// Builds the flight groups of one round; [groups] are kept as given.
  RoundInput({
    required this.round,
    required List<List<FlightEntry>> groups,
    Map<String, int> pendingClaims = const {},
    this.task,
  }) : pendingClaims = Map.unmodifiable(pendingClaims),
       groups = List<List<FlightEntry>>.unmodifiable([
         for (final g in groups) List<FlightEntry>.unmodifiable(g),
       ]) {
    if (round < 1) throw ArgumentError.value(round, 'round', 'starts at 1');
  }

  /// The round ordinal, starting at 1.
  final int round;

  /// The groups flown for the round, a re-flight group included. Every group
  /// is normalized on its own. A pilot may appear in more than one group,
  /// once per flight (the original and its re-flights); the round then counts
  /// one of those flights (see `selectRoundFlight`).
  final List<List<FlightEntry>> groups;

  /// The pilots awarded a re-flight of this round that has no score yet, by
  /// the flight sequence of that re-flight. Until it is scored, the pilot's
  /// earlier flights of the round stay in their own groups' normalization but
  /// none counts for the pilot's round score.
  final Map<String, int> pendingClaims;

  /// What the round is flown for. A re-flight belongs to the round it is
  /// credited to, so it uses this task too. Null for a profile without tasks.
  final TaskDefinition? task;

  /// The values that participate in value equality.
  @override
  List<Object?> get props => [round, groups, pendingClaims, task];
}

/// Everything the duration recalculation reads: the immutable official data.
class ContestInput extends Equatable {
  /// Builds the immutable official data; [rounds] must not repeat a round.
  ContestInput({
    required List<String> pilotIds,
    required List<RoundInput> rounds,
    Map<String, int> retiredAtRound = const {},
    List<TeamEntry> teams = const [],
  }) : pilotIds = List.unmodifiable(pilotIds),
       rounds = List.unmodifiable(rounds),
       retiredAtRound = Map.unmodifiable(retiredAtRound),
       teams = List.unmodifiable(teams) {
    final numbers = this.rounds.map((r) => r.round).toList();
    if (numbers.toSet().length != numbers.length) {
      throw ArgumentError.value(rounds, 'rounds', 'a round appears twice');
    }
  }

  /// The pilots who fly, in the order totals and places are listed.
  final List<String> pilotIds;

  /// The completed rounds in any order.
  final List<RoundInput> rounds;

  /// The first round each retired pilot did not fly.
  final Map<String, int> retiredAtRound;

  /// The teams and their pilots.
  final List<TeamEntry> teams;

  /// The values that participate in value equality.
  @override
  List<Object?> get props => [pilotIds, rounds, retiredAtRound, teams];
}

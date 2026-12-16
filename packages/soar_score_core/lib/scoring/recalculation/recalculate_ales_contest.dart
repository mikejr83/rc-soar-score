import '../../errors/scoring_validation_error.dart';
import '../ales/ales_flight_result.dart';
import '../ales/ales_profile.dart';
import '../group/group_score_calculator.dart';
import '../group/group_score_entry.dart';
import '../standings/rank_pilots.dart';
import '../standings/rank_teams.dart';
import '../totals/contest_total_calculator.dart';
import '../totals/contest_total_options.dart';
import '../totals/pilot_rounds.dart';
import '../totals/round_score.dart';
import 'ales_contest_input.dart';
import 'ales_recalculation.dart';
import 'calculation_version.dart';
import 'recalculation_scope.dart';
import 'round_flight_selection.dart';

/// Recomputes the ALES results of a contest from its official data.
///
/// The pipeline is the one in `plan/architecture-requirements/
/// discipline-scoring.md`: flights, group scores, contest totals with drops
/// and penalties, then pilot and team places. The same input always gives the
/// same output. Flights are recomputed for rounds from `scope.fromRound`, and
/// a standing is produced for every completed round from there on, because a
/// changed score moves every later total. Totals still read the earlier
/// rounds, so they are computed from the raw data and never from stored
/// results.
///
/// [options] is the resolved profile and core options (for example
/// `group_score_mode`, `rounding_mode`, `target_time`). [completedRounds] is
/// the last round whose standing is produced.
///
/// A pilot who flew a round more than once (a re-flight) has every flight
/// normalized in its own group; the flight that counts is chosen afterwards
/// (`selectRoundFlight`), so totals, drops and teams see one score per round.
///
/// Throws [ScoringValidationError] when an entry's components are invalid.
AlesRecalculation recalculateAlesContest(
  AlesContestInput input, {
  required Map<String, Object?> options,
  required int completedRounds,
  List<int> dropAfterRounds = const [],
  bool tieBreakerEnabled = false,
  int? teamPilotCount,
  RecalculationScope? scope,
}) {
  final fromRound = scope?.fromRound ?? 1;
  if (completedRounds < 0) {
    throw ArgumentError.value(completedRounds, 'completedRounds');
  }
  final profile = AlesProfile();
  final groupOptions = profile.options(options).groupScore;

  final scoresByPilot = {for (final id in input.pilotIds) id: <RoundScore>[]};
  final flights = <AlesRoundFlight>[];

  final rounds = [...input.rounds]..sort((a, b) => a.round.compareTo(b.round));
  for (final round in rounds) {
    // Every flight is normalized in its own group, a re-flight group included.
    final flown = <String, List<_GroupedFlight>>{};
    for (final group in round.groups) {
      final results = [
        for (final entry in group)
          profile.calculate(
            entry.components,
            overrides: options,
            landingBonus: entry.landingBonus,
          ),
      ];
      // The zero-raw rule follows the group's eligibility: a retired pilot's
      // retained raw score does not stop a group of zero-eligible pilots from
      // scoring zero.
      final allZeroRaw = [
        for (var i = 0; i < group.length; i++)
          if (!group[i].retired) results[i].rawScore,
      ].every((s) => s == 0);
      final entries = allZeroRaw
          ? [
              for (var i = 0; i < group.length; i++)
                GroupScoreEntry(
                  pilotId: group[i].pilotId,
                  rawScore: results[i].rawScore,
                  groupScore: 0,
                ),
            ]
          : calculateGroupScores([
              for (var i = 0; i < group.length; i++)
                results[i].toPilotRound(
                  group[i].pilotId,
                  retired: group[i].retired,
                ),
            ], groupOptions);
      for (var i = 0; i < group.length; i++) {
        final pilotId = group[i].pilotId;
        if (!scoresByPilot.containsKey(pilotId)) {
          throw ArgumentError.value(pilotId, 'pilotId', 'is not a pilot');
        }
        flown
            .putIfAbsent(pilotId, () => [])
            .add(_GroupedFlight(group[i], results[i], entries[i]));
      }
    }
    // Then one flight counts for each pilot's round (the re-flight rule).
    for (final MapEntry(key: pilotId, value: pilotFlights) in flown.entries) {
      final roundPenalty = pilotFlights.fold<double>(
        0,
        (sum, f) => sum + f.entry.cumulativePenalty,
      );
      final reasons = selectRoundFlight([
        for (final f in pilotFlights)
          F5jFlightCandidate(
            flightSequence: f.entry.flightSequence,
            groupScore: f.group.groupScore,
            claimed: f.entry.claimed,
          ),
      ], pendingClaimSequence: round.pendingClaims[pilotId]);
      var selectedAny = false;
      for (var i = 0; i < pilotFlights.length; i++) {
        final f = pilotFlights[i];
        final selected =
            reasons[i] == F5jSelectionReason.only ||
            reasons[i] == F5jSelectionReason.claimedReflight ||
            reasons[i] == F5jSelectionReason.higherScore;
        if (selected) {
          selectedAny = true;
          scoresByPilot[pilotId]!.add(
            RoundScore(
              round: round.round,
              groupScore: f.group.groupScore,
              rawScore: f.result.rawScore,
              nonDroppable: false,
              cumulativePenalty: roundPenalty,
              underReview: f.entry.underReview,
            ),
          );
        }
        if (round.round >= fromRound) {
          flights.add(
            AlesRoundFlight(
              round: round.round,
              pilotId: pilotId,
              flightSequence: f.entry.flightSequence,
              flight: f.result,
              group: f.group,
              selected: selected,
              selection: reasons[i],
            ),
          );
        }
      }
      if (!selectedAny) {
        // The round waits for the pilot's unscored re-flight: the penalty
        // stays in the total because penalties survive a re-flight, and the
        // zero round keeps the standing preliminary as before.
        scoresByPilot[pilotId]!.add(
          RoundScore(
            round: round.round,
            groupScore: 0,
            rawScore: 0,
            cumulativePenalty: roundPenalty,
            underReview: true,
          ),
        );
      }
    }
  }

  final pilots = [
    for (final id in input.pilotIds)
      PilotRounds(
        pilotId: id,
        scores: scoresByPilot[id]!,
        retiredAtRound: input.retiredAtRound[id],
      ),
  ];
  final totalOptions = ContestTotalOptions(dropAfterRounds: dropAfterRounds);

  final standings = <AlesStanding>[];
  for (var asOf = fromRound; asOf <= completedRounds; asOf++) {
    final totals = [
      for (final pilot in pilots)
        calculateContestTotal(pilot, asOfRound: asOf, options: totalOptions),
    ];
    final ranking = rankPilots(totals, tieBreakerEnabled: tieBreakerEnabled);
    standings.add(
      AlesStanding(
        asOfRound: asOf,
        totals: totals,
        ranking: ranking,
        teams: teamPilotCount == null || input.teams.isEmpty
            ? const []
            : rankTeams(
                input.teams,
                totals,
                ranking,
                pilotCount: teamPilotCount,
              ),
      ),
    );
  }

  return AlesRecalculation(
    calculationVersion: alesCalculationVersion,
    fromRound: fromRound,
    flights: flights,
    standings: standings,
  );
}

/// One flight with its own group's normalization, before the round's flight
/// is chosen.
class _GroupedFlight {
  const _GroupedFlight(this.entry, this.result, this.group);

  final AlesFlightEntry entry;
  final AlesFlightResult result;
  final GroupScoreEntry group;
}

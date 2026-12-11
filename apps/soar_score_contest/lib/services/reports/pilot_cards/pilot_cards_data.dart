import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../matrix/matrix_page_data.dart';
import '../../scoring/score_entry_settings.dart';
import '../../scoring/scoring_page_data.dart';
import '../../scoring/time_entry.dart';
import '../draw_matrix/draw_matrix_data.dart';
import 'card_columns.dart';
import 'pilot_invitations.dart';

/// The scores already entered for one flight, as the cells print them.
class CardScore {
  const CardScore({
    required this.text,
    required this.ticks,
    required this.official,
  });

  /// Time, Landing, Height and Penalty as printed. A missing entry prints as a
  /// dash, so a scored cell is never empty.
  final Map<CardField, String> text;

  /// Over 75 m and Motor restart: yes prints a check mark, no a dash.
  final Map<CardField, bool> ticks;

  /// False for a value that is not official yet: it prints with an asterisk.
  final bool official;
}

/// One row of a pilot's card: a flight they are drawn in.
class CardRow {
  const CardRow({
    required this.round,
    required this.group,
    this.lane,
    this.score,
  });

  final int round;

  /// "A", "B", ...
  final String group;
  final int? lane;

  /// The score entered for the flight, or `null`.
  final CardScore? score;
}

/// The flight of a round the engine counted for a pilot: its group and the
/// pilot's flight number in the round.
typedef CountedFlight = ({int group, int sequence});

/// What the cards are built from: each pilot's drawn flights with the scores
/// entered so far, and the invitations. Read once; the round range, pilots and
/// options are applied to it without another read.
///
/// A pilot has one row per round. When a re-flight stands for the round, the
/// blank card shows the re-flight's group; with the scores printed and the
/// re-flight finalized, the row shows the flight the pilot's round score
/// comes from.
class PilotCardsData {
  PilotCardsData({
    required this.rowsByPilot,
    Map<String, List<CardRow>>? scoredRowsByPilot,
    required this.hasLanes,
    required this.motorRestart,
    required this.invitations,
  }) : scoredRowsByPilot = scoredRowsByPilot ?? rowsByPilot;

  /// The rounds whose re-flight is finalized, which are the rounds the cards
  /// need the counted flights of ([counted]).
  static List<int> roundsToCount(ScoringPageData page) {
    final finalized = {
      for (final reFlight in page.reFlights)
        if (reFlight.status == ReFlightStatus.finalized)
          reFlight.creditedRoundId,
    };
    return [
      for (final round in page.base.matrix.rounds)
        if (round.isCurrent && finalized.contains(round.id)) round.ordinal,
    ];
  }

  /// Reads the counted flight of each pilot in the rounds of
  /// [roundsToCount], from the results the engine stored.
  static Future<Map<(int, String), CountedFlight>> loadCounted(
    ApiClient client,
    Id contestId,
    ScoringPageData page,
  ) async {
    final counted = <(int, String), CountedFlight>{};
    for (final ordinal in roundsToCount(page)) {
      final results = await client.roundResults(contestId, ordinal);
      for (final flight in results.flights) {
        if (flight.result.isSelected) {
          counted[(ordinal, flight.participationId.value)] = (
            group: flight.group,
            sequence: flight.flightSequence,
          );
        }
      }
    }
    return counted;
  }

  /// Reads [page]'s current matrix with [scores]; [landings] turn a landing
  /// choice into its points. [counted] says which flight counts for a pilot
  /// in a round whose re-flight is finalized, by round ordinal and
  /// participation id.
  factory PilotCardsData.of({
    required MatrixPageData page,
    required ContestScores scores,
    required List<LandingResult> landings,
    required ScoreEntrySettings settings,
    required PilotInvitationSession invitations,
    List<ReFlight> reFlights = const [],
    Map<(int, String), CountedFlight> counted = const {},
  }) {
    // A flight counts toward the round it is credited to, which is where a
    // re-flight flown in another round shows.
    final ordinals = {
      for (final round in page.matrix.rounds)
        if (round.isCurrent) round.id: round.ordinal,
    };
    final byReFlight = {
      for (final reFlight in reFlights) reFlight.id: reFlight,
    };
    final slots = {
      for (final slot in scores.slots) slot.placeholder.assignmentId: slot,
    };
    final points = {
      for (final landing in landings) landing.entryKey: landing.pointValue,
    };
    // Each pilot's standing flights by round, in flight order.
    final flights = <String, Map<int, List<MatrixAssignment>>>{};
    var lanes = false;
    for (final assignment in page.matrix.assignments) {
      final round = ordinals[assignment.creditedRoundId];
      final reFlight = byReFlight[assignment.reFlightId];
      if (assignment.isSuperseded ||
          round == null ||
          (reFlight?.status == ReFlightStatus.cancelled)) {
        continue;
      }
      lanes = lanes || assignment.lane != null;
      flights
          .putIfAbsent(assignment.contestParticipationId.value, () => {})
          .putIfAbsent(round, () => [])
          .add(assignment);
    }
    CardRow rowOf(int round, MatrixAssignment assignment) => CardRow(
      round: round,
      group: DrawMatrixData.groupLabel(assignment.group - 1),
      lane: assignment.lane,
      score: scoreOf(slots[assignment.id], points),
    );
    final blank = <String, List<CardRow>>{};
    final scored = <String, List<CardRow>>{};
    for (final MapEntry(key: pilot, value: byRound) in flights.entries) {
      for (final MapEntry(key: round, value: list) in byRound.entries) {
        list.sort((a, b) => a.flightSequence.compareTo(b.flightSequence));
        // The latest flight is the re-flight when there is one.
        final latest = list.last;
        blank.putIfAbsent(pilot, () => []).add(rowOf(round, latest));
        var source = latest;
        final reFlight = byReFlight[latest.reFlightId];
        final flight = counted[(round, pilot)];
        if (reFlight?.status == ReFlightStatus.finalized && flight != null) {
          source =
              list
                  .where(
                    (a) =>
                        a.group == flight.group &&
                        a.flightSequence == flight.sequence,
                  )
                  .firstOrNull ??
              latest;
        }
        scored.putIfAbsent(pilot, () => []).add(rowOf(round, source));
      }
    }
    for (final list in [...blank.values, ...scored.values]) {
      list.sort((a, b) => a.round.compareTo(b.round));
    }
    return PilotCardsData(
      rowsByPilot: blank,
      scoredRowsByPilot: scored,
      hasLanes: lanes,
      motorRestart: settings.restartsAllowed,
      invitations: invitations,
    );
  }

  /// A pilot's rows by participation id, in round order, as a blank card
  /// shows them.
  final Map<String, List<CardRow>> rowsByPilot;

  /// The same rows as a card with the scores printed shows them.
  final Map<String, List<CardRow>> scoredRowsByPilot;
  final bool hasLanes;

  /// The contest allows a motor restart.
  final bool motorRestart;
  final PilotInvitationSession invitations;

  /// The rows of [participation]; with [prefill] the rows of a card that
  /// prints the scores.
  List<CardRow> rowsOf(Id participation, {required bool prefill}) =>
      (prefill ? scoredRowsByPilot : rowsByPilot)[participation.value] ??
      const [];

  static CardScore? scoreOf(ScoreSlot? slot, Map<String, int> points) {
    // The official version, else the pilot's waiting submission, which
    // prints with the asterisk. A review's proposed values never print.
    final official = slot?.officialScore;
    final pending = slot?.pendingAttempt;
    final Map<String, Object?>? values = official != null
        ? official.components
        : switch (slot?.placeholder.state) {
            ScorePlaceholderState.submitted ||
            ScorePlaceholderState.inReview => pending?.rawComponents,
            _ => null,
          };
    if (slot == null || values == null) {
      return null;
    }
    final c = values;
    String number(Object? value) => value is num ? '${value.toInt()}' : '–';
    final landing = c['landing'];
    final penalty = c['flight_penalty'];
    return CardScore(
      text: {
        CardField.time: c['time_flown'] is num
            ? TimeEntry.clock(c['time_flown']! as num)
            : '–',
        CardField.landing: landing is String && points[landing] != null
            ? '${points[landing]}'
            : '–',
        CardField.height: number(c['launch_height']),
        CardField.penalty: penalty is num && penalty > 0
            ? '${penalty.toInt()}'
            : '–',
      },
      ticks: {
        CardField.over75: c['out_of_bounds'] == true,
        CardField.restart: c['motor_restart'] == true,
      },
      // The state check is a guard: an official version never sits in a
      // waiting state, so the printed values and this flag agree.
      official:
          official != null &&
          slot.placeholder.state == ScorePlaceholderState.official,
    );
  }
}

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
    this.scoreUnavailable = false,
  });

  final int round;

  /// "A", "B", ...
  final String group;
  final int? lane;

  /// The score entered for the flight, or `null`.
  final CardScore? score;

  /// The row's score is left out because which flight counts is not known.
  final bool scoreUnavailable;
}

/// The flight of a round the engine counted for a pilot: its group and the
/// pilot's flight number in the round, and the official score the result was
/// calculated from.
typedef CountedFlight = ({int group, int sequence, Id? scoreId});

/// The counted flights read for the rounds with a finalized re-flight, and the
/// rounds whose stored results are stale: a score was corrected and the
/// recalculation has not stored its result yet, so which flight counts is not
/// known for them.
class CountedFlights {
  const CountedFlights({this.flights = const {}, this.staleRounds = const {}});

  final Map<(int, String), CountedFlight> flights;
  final Set<int> staleRounds;
}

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
  static Future<CountedFlights> loadCounted(
    ApiClient client,
    Id contestId,
    ScoringPageData page,
  ) => loadCountedRounds(client, contestId, roundsToCount(page));

  /// Reads the counted flights of [rounds], all at once. A round whose
  /// results cannot be read, or not within [timeout], counts as unavailable
  /// like a stale one, so a slow or failing read never holds the cards back:
  /// they print blank, and with the scores of the other rounds.
  static Future<CountedFlights> loadCountedRounds(
    ApiClient client,
    Id contestId,
    List<int> rounds, {
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final counted = <(int, String), CountedFlight>{};
    final stale = <int>{};
    final read = await Future.wait([
      for (final ordinal in rounds)
        client
            .roundResults(contestId, ordinal)
            .timeout(timeout)
            .then<RoundResults?>((results) => results)
            .catchError((Object _) => null),
    ]);
    for (var i = 0; i < rounds.length; i++) {
      final ordinal = rounds[i];
      final results = read[i];
      if (results == null || results.isStale) {
        stale.add(ordinal);
        continue;
      }
      for (final flight in results.flights) {
        if (flight.result.isSelected) {
          counted[(ordinal, flight.participationId.value)] = (
            group: flight.group,
            sequence: flight.flightSequence,
            scoreId: flight.result.officialScoreId,
          );
        }
      }
    }
    return CountedFlights(flights: counted, staleRounds: stale);
  }

  /// Reads [page]'s current matrix with [scores]; [landings] turn a landing
  /// choice into its points. [counted] says which flight counts for a pilot
  /// in a round whose re-flight is finalized, by round ordinal and
  /// participation id; a round in [staleRounds] has no known counted flight,
  /// so a card with the scores printed leaves its row blank.
  factory PilotCardsData.of({
    required MatrixPageData page,
    required ContestScores scores,
    required List<LandingResult> landings,
    required ScoreEntrySettings settings,
    required PilotInvitationSession invitations,
    List<ReFlight> reFlights = const [],
    Map<(int, String), CountedFlight> counted = const {},
    Set<int> staleRounds = const {},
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
        // A finalized re-flight's pilot has a counted flight in fresh
        // results; none means the results moved on (another re-flight was
        // granted since the scores were read).
        var known = true;
        final reFlight = byReFlight[latest.reFlightId];
        final finalized = reFlight?.status == ReFlightStatus.finalized;
        final flight = counted[(round, pilot)];
        if (finalized && flight != null) {
          source =
              list
                  .where(
                    (a) =>
                        a.group == flight.group &&
                        a.flightSequence == flight.sequence,
                  )
                  .firstOrNull ??
              latest;
          // The result was calculated from a score that may since have been
          // corrected: print only a score that is the one counted.
          final printed = slots[source.id]?.officialScore?.id;
          known = flight.scoreId == null || printed == flight.scoreId;
        } else if (finalized) {
          known = false;
        }
        var row = rowOf(round, source);
        if (finalized && (staleRounds.contains(round) || !known)) {
          // Which flight counts is not known until the results are
          // recalculated: show the re-flight's group, with no score.
          row = CardRow(
            round: round,
            group: rowOf(round, latest).group,
            lane: latest.lane,
            scoreUnavailable: true,
          );
        }
        scored.putIfAbsent(pilot, () => []).add(row);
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
  /// The rounds among [rounds] where a card of [participations] with the
  /// scores printed leaves a score out because which flight counts is not
  /// known, in round order.
  List<int> unavailableRounds(
    Iterable<Id> participations,
    Iterable<int> rounds,
  ) {
    final shown = rounds.toSet();
    return <int>{
      for (final participation in participations)
        for (final row in scoredRowsByPilot[participation.value] ?? const [])
          if (row.scoreUnavailable && shown.contains(row.round)) row.round,
    }.toList()..sort();
  }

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

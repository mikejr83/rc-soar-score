import 'package:soar_score_core/soar_score_core.dart';

import '../matrix/draw_form_check.dart';

/// What a scoring row says about the pilot's re-flight, from the round's
/// calculated results.
///
/// A claimant's original flight reads "Re-Flight granted to pilot"; a flight
/// that does not supply the pilot's round score is struck through and greyed
/// (see `reflights.md`, Flight group view). A row of a pilot with no re-flight
/// has none of this ([of] returns `null`).
class ReFlightRowFacts {
  const ReFlightRowFacts({required this.granted, required this.counts});

  /// The pilot was awarded a re-flight of this flight.
  final bool granted;

  /// The flight supplies the pilot's round score. True while it has no result
  /// yet, so a flight is never struck through before it is calculated.
  final bool counts;

  /// Struck through and greyed: another flight is the pilot's round score.
  bool get struckThrough => !counts;

  /// Facts for the row of [assignment], or `null` when [round] has no
  /// re-flight that involves its pilot. [result] is the row's calculated
  /// flight, if any.
  static ReFlightRowFacts? of({
    required RoundResults? round,
    required MatrixAssignment assignment,
    FlightResult? result,
  }) {
    if (round == null) return null;
    final pilot = assignment.contestParticipationId;
    final granted = round.reFlights.any(
      (reFlight) =>
          !reFlight.isCancelled &&
          reFlight.claimedSources.contains(assignment.id),
    );
    // A cancelled re-flight still has its history in the detail view, so a
    // pilot who only claimed one keeps the facts (never `granted`).
    final involved =
        granted ||
        round.reFlights.any((reFlight) => reFlight.claimants.contains(pilot)) ||
        round.flights.any((f) => f.participationId == pilot && f.isReFlight);
    if (!involved) return null;
    return ReFlightRowFacts(
      granted: granted,
      counts: result == null || result.isSelected,
    );
  }
}

/// One flight in a pilot's round, for the detail view.
class ReFlightDetailFlight {
  const ReFlightDetailFlight({
    required this.group,
    required this.flightSequence,
    required this.isReFlight,
    required this.claimed,
    required this.score,
    required this.counts,
  });

  final int group;
  final int flightSequence;
  final bool isReFlight;
  final bool claimed;

  /// The flight's normalized score in its own group.
  final double score;

  /// The flight supplies the pilot's round score.
  final bool counts;

  String get groupLetter => DrawFormCheck.groupLetter(group - 1);
}

/// The detail view of a pilot's round when a re-flight is involved: both
/// normalized scores, which flight counted and whether the pilot claimed the
/// re-flight, and every re-flight of the round, pending and cancelled ones
/// included.
class ReFlightDetail {
  const ReFlightDetail({
    required this.round,
    required this.flights,
    required this.reFlights,
    required this.claimedBy,
  });

  /// The detail of [pilot]'s round in [results].
  factory ReFlightDetail.of(RoundResults results, Id pilot) => ReFlightDetail(
    round: results.ordinal,
    flights: [
      for (final f in results.flights)
        if (f.participationId == pilot)
          ReFlightDetailFlight(
            group: f.group,
            flightSequence: f.flightSequence,
            isReFlight: f.isReFlight,
            claimed: f.claimed,
            score: f.result.groupScore,
            counts: f.result.isSelected,
          ),
    ]..sort((a, b) => a.flightSequence.compareTo(b.flightSequence)),
    reFlights: results.reFlights,
    claimedBy: {
      for (final reFlight in results.reFlights)
        if (reFlight.claimants.contains(pilot)) reFlight.id,
    },
  );

  final int round;
  final List<ReFlightDetailFlight> flights;

  /// Every re-flight that credits the round, by source group and number.
  final List<RoundReFlight> reFlights;

  /// The re-flights of [reFlights] the pilot was awarded.
  final Set<Id> claimedBy;
}

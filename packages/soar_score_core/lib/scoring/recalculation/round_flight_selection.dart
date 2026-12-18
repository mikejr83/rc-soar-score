/// Why a flight does or does not count for its pilot's round score.
enum FlightSelectionReason {
  /// The pilot flew the round once, so the flight counts.
  only,

  /// Counts: the pilot was awarded this re-flight (the claimant), so it
  /// replaces the flights before it whatever it scored.
  claimedReflight,

  /// Counts: the pilot flew the round more than once without claiming the
  /// later flight, and this flight has the higher normalized score (the
  /// earlier flight when they are equal).
  higherScore,

  /// Does not count: the pilot was awarded a later re-flight.
  replacedByClaim,

  /// Does not count yet: the pilot was awarded a re-flight that has no score
  /// yet, so the round score waits for it. The flight still counts in its own
  /// group's normalization.
  awaitingClaim,

  /// Does not count: another flight of the round has the higher normalized
  /// score.
  lowerScore,
}

/// One flight a pilot flew for a round, after its own group's normalization.
class FlightCandidate {
  /// Builds one flight candidate.
  const FlightCandidate({
    required this.flightSequence,
    required this.groupScore,
    required this.claimed,
  });

  /// The order the flight was flown, 1-based within the round.
  final int flightSequence;

  /// The normalized score in the flight's own group.
  final double groupScore;

  /// The pilot was awarded this re-flight.
  final bool claimed;
}

/// Picks the one flight that counts for a pilot's round, by the re-flight rule
/// (decision #80, `plan/business-requirements/flight-group-management/
/// reflights.md`).
///
/// Every flight is already normalized in its own group. The flights from the
/// pilot's latest claimed re-flight on compete: a pilot who claimed the last
/// flight takes it whatever it scored, and a pilot who flew a later re-flight
/// without claiming it keeps the higher normalized score, the earlier flight
/// winning a tie. Flights before the latest claim are replaced. A pilot with
/// no claim competes with every flight.
///
/// [pendingClaimSequence] is the sequence of a re-flight the pilot was awarded
/// that has no score yet. While it is later than every scored flight, nothing
/// counts: the claim supersedes the flights before it, and the round score
/// waits for the re-flight.
///
/// Returns the reason of each of [flights], in the same order, with exactly
/// one entry that counts, or none while a claim is pending. Throws an
/// [ArgumentError] when [flights] is empty or two flights share a sequence
/// number.
List<FlightSelectionReason> selectRoundFlight(
  List<FlightCandidate> flights, {
  int? pendingClaimSequence,
}) {
  if (flights.isEmpty) {
    throw ArgumentError.value(flights, 'flights', 'is empty');
  }
  if (flights.map((f) => f.flightSequence).toSet().length != flights.length) {
    throw ArgumentError.value(
      flights,
      'flights',
      'two flights of a round share a sequence number',
    );
  }
  final claims = [
    for (final f in flights)
      if (f.claimed) f.flightSequence,
    ?pendingClaimSequence,
  ];
  if (flights.length == 1 && pendingClaimSequence == null) {
    return [
      flights.single.claimed
          ? FlightSelectionReason.claimedReflight
          : FlightSelectionReason.only,
    ];
  }
  final from = claims.isEmpty ? 0 : claims.reduce((a, b) => a > b ? a : b);
  if (pendingClaimSequence != null && pendingClaimSequence == from) {
    return [for (final _ in flights) FlightSelectionReason.awaitingClaim];
  }
  final competing = flights.where((f) => f.flightSequence >= from).toList()
    ..sort((a, b) => a.flightSequence.compareTo(b.flightSequence));

  var winner = competing.first;
  for (final flight in competing.skip(1)) {
    if (flight.groupScore > winner.groupScore) winner = flight;
  }
  // A claimed flight that is the only competitor takes the claim reason;
  // when later flights compete it is still a better-of between them.
  final claimedWin = competing.length == 1 && winner.claimed;

  return [
    for (final flight in flights)
      if (flight.flightSequence < from)
        FlightSelectionReason.replacedByClaim
      else if (!identical(flight, winner))
        FlightSelectionReason.lowerScore
      else if (claimedWin)
        FlightSelectionReason.claimedReflight
      else
        FlightSelectionReason.higherScore,
  ];
}

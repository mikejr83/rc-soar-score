import 'package:equatable/equatable.dart';

import '../../enums/flight_outcome.dart';
import '../group/pilot_round.dart';
import '../profile/duration_scoring_profile.dart';
import 'f3j_zero_reason.dart';

/// The calculated result of one F3J flight, with its audit values.
class F3jFlightResult extends Equatable implements DurationFlightResult {
  /// Builds an F3J flight result. All point values are in points;
  /// [zeroReasons] is empty for an ordinary zero.
  F3jFlightResult({
    required this.outcome,
    List<F3jZeroReason> zeroReasons = const [],
    this.lateLanding = false,
    this.flightPoints = 0,
    this.landingBonus = 0,
    this.latePenalty = 0,
    this.flightPenalty = 0,
  }) : zeroReasons = List.unmodifiable(zeroReasons);

  /// `zero` for a forced zero or a blank score, otherwise `scored`. A scored
  /// flight can still have a raw score of zero when the penalties exceed it.
  @override
  final FlightOutcome outcome;

  /// Why the flight scored zero; empty for an ordinary zero.
  @override
  final List<F3jZeroReason> zeroReasons;

  /// True when the pilot landed after the round ended.
  @override
  final bool lateLanding;

  /// Points earned for time flown.
  @override
  final double flightPoints;

  /// The landing bonus awarded; zero after a late landing or a forced zero.
  @override
  final double landingBonus;

  /// The fixed late landing penalty; zero for any other flight.
  @override
  final double latePenalty;

  /// The flight penalty entered with the score.
  @override
  final double flightPenalty;

  /// F3J has no launch height penalty.
  @override
  double get heightPenalty => 0;

  /// F3J has no non-droppable zero.
  @override
  bool get nonDroppable => false;

  /// Flight points plus bonus less both penalties, never below zero.
  @override
  double get rawScore {
    final score = flightPoints + landingBonus - latePenalty - flightPenalty;
    return score < 0 ? 0 : score;
  }

  /// This flight as input to the group score. The late landing penalty and
  /// the flight penalty stay with the round as deductions.
  PilotRound toPilotRound(String pilotId, {bool retired = false}) => PilotRound(
    pilotId: pilotId,
    flightPoints: flightPoints,
    landingBonus: landingBonus,
    deductions: latePenalty + flightPenalty,
    retired: retired,
  );

  /// The values that participate in value equality.
  @override
  List<Object?> get props => [
    outcome,
    zeroReasons,
    lateLanding,
    flightPoints,
    landingBonus,
    latePenalty,
    flightPenalty,
  ];
}

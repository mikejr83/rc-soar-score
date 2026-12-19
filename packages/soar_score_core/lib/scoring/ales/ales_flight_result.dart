import 'package:equatable/equatable.dart';

import '../../enums/flight_outcome.dart';
import '../group/pilot_round.dart';
import '../profile/duration_scoring_profile.dart';
import 'ales_zero_reason.dart';

/// The calculated result of one ALES flight, with its audit values.
class AlesFlightResult extends Equatable implements DurationFlightResult {
  /// Builds an ALES flight result. All point values are in points;
  /// [zeroReasons] is empty for an ordinary zero.
  AlesFlightResult({
    required this.outcome,
    List<AlesZeroReason> zeroReasons = const [],
    this.flightPoints = 0,
    this.landingBonus = 0,
    this.overflightSeconds = 0,
    this.flightPenalty = 0,
  }) : zeroReasons = List.unmodifiable(zeroReasons);

  /// `zero` for a forced zero or a blank score, otherwise `scored`.
  @override
  final FlightOutcome outcome;

  /// Why the flight scored zero; empty for an ordinary zero.
  @override
  final List<AlesZeroReason> zeroReasons;

  /// Target-time flight points, already floored at zero.
  @override
  final double flightPoints;

  /// The landing bonus awarded; zero after a forced zero.
  @override
  final double landingBonus;

  /// Seconds flown past the target time, kept for audit; zero at or under it.
  final double overflightSeconds;

  /// The flight penalty entered with the score.
  @override
  final double flightPenalty;

  /// ALES has no late landing.
  @override
  bool get lateLanding => false;

  /// ALES has no late landing penalty.
  @override
  double get latePenalty => 0;

  /// ALES has no launch height penalty.
  @override
  double get heightPenalty => 0;

  /// ALES has no non-droppable zero.
  @override
  bool get nonDroppable => false;

  /// Flight points plus the landing bonus less the flight penalty, never
  /// below zero.
  @override
  double get rawScore {
    final score = flightPoints + landingBonus - flightPenalty;
    return score < 0 ? 0 : score;
  }

  /// This flight as input to the group score.
  PilotRound toPilotRound(String pilotId, {bool retired = false}) => PilotRound(
    pilotId: pilotId,
    flightPoints: flightPoints,
    landingBonus: landingBonus,
    deductions: flightPenalty,
    retired: retired,
  );

  /// The values that participate in value equality.
  @override
  List<Object?> get props => [
    outcome,
    zeroReasons,
    flightPoints,
    landingBonus,
    overflightSeconds,
    flightPenalty,
  ];
}

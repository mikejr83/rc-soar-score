import 'package:equatable/equatable.dart';

import '../../enums/flight_outcome.dart';
import '../group/pilot_round.dart';
import '../profile/duration_scoring_profile.dart';
import 'res_zero_reason.dart';

/// The calculated result of one F3L or F5L flight, with its audit values.
class ResFlightResult extends Equatable implements DurationFlightResult {
  /// Builds a flight result. All point values are in points; [zeroReasons]
  /// is empty for an ordinary zero.
  ResFlightResult({
    required this.outcome,
    List<ResZeroReason> zeroReasons = const [],
    this.lateLanding = false,
    this.flightPoints = 0,
    this.landingBonus = 0,
    this.overflightSeconds = 0,
    this.flightPenalty = 0,
  }) : zeroReasons = List.unmodifiable(zeroReasons);

  /// `zero` for a forced zero or a blank score, otherwise `scored`. A scored
  /// flight can still have a raw score of zero.
  @override
  final FlightOutcome outcome;

  /// Why the flight scored zero; empty for an ordinary zero.
  @override
  final List<ResZeroReason> zeroReasons;

  /// True when the pilot landed after the working time, within 30 seconds.
  @override
  final bool lateLanding;

  /// Points for the time flown, after the time over the target is taken off.
  @override
  final double flightPoints;

  /// The landing bonus awarded; zero after a late landing, a landing marked as
  /// earning no bonus, or a forced zero.
  @override
  final double landingBonus;

  /// Seconds flown past the target time.
  final double overflightSeconds;

  /// The flight penalty entered with the score.
  @override
  final double flightPenalty;

  /// A late landing loses the landing bonus and has no fixed penalty.
  @override
  double get latePenalty => 0;

  /// F3L and F5L have no launch height penalty.
  @override
  double get heightPenalty => 0;

  /// F3L and F5L have no non-droppable zero.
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
    lateLanding,
    flightPoints,
    landingBonus,
    overflightSeconds,
    flightPenalty,
  ];
}

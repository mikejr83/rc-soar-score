import 'package:equatable/equatable.dart';

import '../../enums/flight_outcome.dart';
import '../group/pilot_round.dart';
import '../profile/duration_scoring_profile.dart';
import 'f5j_motor_restart_mode.dart';
import 'f5j_zero_reason.dart';

/// The calculated result of one F5J flight, with its audit values.
class F5jFlightResult extends Equatable implements DurationFlightResult {
  /// Builds an F5J flight result. All point values are in points;
  /// [zeroReasons] is empty for an ordinary zero.
  F5jFlightResult({
    required this.outcome,
    List<F5jZeroReason> zeroReasons = const [],
    this.lateLanding = false,
    this.flightPoints = 0,
    this.landingBonus = 0,
    this.heightPenalty = 0,
    this.flightPenalty = 0,
    required this.motorRestartMode,
    this.nonDroppable = false,
  }) : zeroReasons = List.unmodifiable(zeroReasons);

  /// `zero` for a forced zero or a blank score, otherwise `scored`. A scored
  /// flight can still have a raw score of zero when the penalties exceed it.
  @override
  final FlightOutcome outcome;

  /// Why the flight scored zero; empty for an ordinary zero.
  @override
  final List<F5jZeroReason> zeroReasons;

  /// True when the pilot landed after the round ended.
  @override
  final bool lateLanding;

  /// Points earned for time flown; zero on a forced zero.
  @override
  final double flightPoints;

  /// The landing bonus awarded; zero after a late landing or a forced zero.
  @override
  final double landingBonus;

  /// An F5J late landing costs the landing bonus only, with no point
  /// deduction.
  @override
  double get latePenalty => 0;

  /// Points deducted for launch height above the reference height.
  @override
  final double heightPenalty;

  /// Whole points deducted by a flight penalty.
  @override
  final double flightPenalty;

  /// The motor restart option the calculation used.
  final F5jMotorRestartMode motorRestartMode;

  /// A zero from a motor restart that may never be dropped.
  @override
  final bool nonDroppable;

  /// Flight points plus bonus less both penalties, never below zero.
  @override
  double get rawScore {
    final score = flightPoints + landingBonus - heightPenalty - flightPenalty;
    return score < 0 ? 0 : score;
  }

  /// This flight as input to the group score.
  PilotRound toPilotRound(String pilotId, {bool retired = false}) => PilotRound(
    pilotId: pilotId,
    flightPoints: flightPoints,
    landingBonus: landingBonus,
    deductions: heightPenalty + flightPenalty,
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
    heightPenalty,
    flightPenalty,
    motorRestartMode,
    nonDroppable,
  ];
}

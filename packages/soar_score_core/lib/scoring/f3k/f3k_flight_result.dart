import 'package:equatable/equatable.dart';

import '../../enums/flight_outcome.dart';
import '../group/pilot_round.dart';
import '../recalculation/recalculation_view.dart';
import '../task/flight_attempt.dart';

/// The calculated result of one F3K flight: its attempts and the points they
/// make, one point for each counted second.
class F3kFlightResult extends Equatable implements AttemptedFlightResult {
  F3kFlightResult({
    required List<FlightAttempt> attempts,
    required this.rawScore,
  }) : attempts = List.unmodifiable(attempts);

  @override
  final List<FlightAttempt> attempts;

  /// The counted seconds after the limit on the total.
  @override
  final double rawScore;

  /// `zero` for a flight with no attempts or only zero attempts.
  @override
  FlightOutcome get outcome =>
      rawScore > 0 ? FlightOutcome.scored : FlightOutcome.zero;

  /// F3K has no zero reasons.
  @override
  List<RecalcZeroReason> get zeroReasons => const [];

  /// F3K has no landing bonus.
  @override
  double get landingBonus => 0;

  /// F3K has no flight penalty; every penalty is a cumulative one.
  @override
  double get flightPenalty => 0;

  /// F3K has no non-droppable zero.
  @override
  bool get nonDroppable => false;

  /// This flight as input to the group score.
  PilotRound toPilotRound(String pilotId, {bool retired = false}) =>
      PilotRound(pilotId: pilotId, flightPoints: rawScore, retired: retired);

  @override
  List<Object?> get props => [attempts, rawScore];
}

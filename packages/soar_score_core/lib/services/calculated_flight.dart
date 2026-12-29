import 'package:equatable/equatable.dart';

import '../enums/flight_outcome.dart';
import '../scoring/profile/duration_scoring_profile.dart';
import '../scoring/recalculation/recalculation_view.dart';
import '../scoring/task/flight_attempt.dart';

/// What the scoring engine made of one flight's components: the points that
/// go into a pilot's raw score, before group normalization.
///
/// These are calculated values, never entered ones.
class CalculatedFlight extends Equatable {
  const CalculatedFlight({
    required this.outcome,
    required this.rawScore,
    this.flightPoints = 0,
    this.landingBonus = 0,
    this.heightPenalty = 0,
    this.latePenalty = 0,
    this.flightPenalty = 0,
    this.lateLanding = false,
    this.zeroReasons = const [],
    this.attempts = const [],
  });

  /// The points a flight's result makes, before group normalization. A
  /// result with no flight points of its own, as of a profile with attempts,
  /// has its raw score as flight points.
  factory CalculatedFlight.from(RecalcFlightResult result) {
    final duration = result is DurationFlightResult ? result : null;
    return CalculatedFlight(
      outcome: result.outcome,
      rawScore: result.rawScore,
      flightPoints: duration?.flightPoints ?? result.rawScore,
      landingBonus: result.landingBonus,
      heightPenalty: duration?.heightPenalty ?? 0,
      latePenalty: duration?.latePenalty ?? 0,
      flightPenalty: result.flightPenalty,
      lateLanding: duration?.lateLanding ?? false,
      zeroReasons: [for (final reason in result.zeroReasons) reason.code],
      attempts: result is AttemptedFlightResult ? result.attempts : const [],
    );
  }

  factory CalculatedFlight.fromJson(Map<String, Object?> json) =>
      CalculatedFlight(
        outcome: FlightOutcome.values.firstWhere(
          (outcome) => _outcomeText(outcome) == json['outcome'],
        ),
        rawScore: (json['raw_score']! as num).toDouble(),
        flightPoints: (json['flight_points']! as num).toDouble(),
        landingBonus: (json['landing_bonus']! as num).toDouble(),
        heightPenalty: (json['height_penalty']! as num).toDouble(),
        latePenalty: (json['late_penalty'] as num?)?.toDouble() ?? 0,
        flightPenalty: (json['flight_penalty']! as num).toDouble(),
        lateLanding: json['late_landing']! as bool,
        zeroReasons: [
          for (final reason in json['zero_reasons']! as List<Object?>)
            reason! as String,
        ],
        attempts: [
          for (final attempt in json['attempts'] as List<Object?>? ?? const [])
            FlightAttempt.fromJson(attempt! as Map<String, Object?>),
        ],
      );

  static String _outcomeText(FlightOutcome outcome) => switch (outcome) {
    FlightOutcome.scored => 'Scored',
    FlightOutcome.zero => 'Zero',
  };

  final FlightOutcome outcome;

  /// Flight points plus the landing bonus, less the penalties, never below 0.
  final double rawScore;
  final double flightPoints;
  final double landingBonus;
  final double heightPenalty;

  /// The fixed late landing penalty; 0 for the disciplines that have none.
  final double latePenalty;
  final double flightPenalty;
  final bool lateLanding;

  /// Why the flight scored zero, as the profile's reason codes.
  final List<String> zeroReasons;

  /// The attempts of a flight that holds several; empty otherwise.
  final List<FlightAttempt> attempts;

  Map<String, Object?> toJson() => {
    'outcome': _outcomeText(outcome),
    'raw_score': rawScore,
    'flight_points': flightPoints,
    'landing_bonus': landingBonus,
    'height_penalty': heightPenalty,
    'late_penalty': latePenalty,
    'flight_penalty': flightPenalty,
    'late_landing': lateLanding,
    'zero_reasons': zeroReasons,
    if (attempts.isNotEmpty)
      'attempts': [for (final attempt in attempts) attempt.toJson()],
  };

  @override
  List<Object?> get props => [
    outcome,
    rawScore,
    flightPoints,
    landingBonus,
    heightPenalty,
    latePenalty,
    flightPenalty,
    lateLanding,
    zeroReasons,
    attempts,
  ];
}

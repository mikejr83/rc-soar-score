import 'score_components.dart';

/// The values of a duration-discipline score as the form shows them, read from
/// the stored component map and turned back into one. Used to start a review
/// request from the score as entered, to tell which values the pilot changed,
/// and to show a request read-only.
class ScoreValues {
  const ScoreValues({
    this.seconds,
    this.height,
    this.landingId,
    this.lateLanding = false,
    this.motorRestart = false,
    this.outOfBounds = false,
    this.noAltitude = false,
    this.overflight = false,
    this.over30Late = false,
    this.limiterInvalid = false,
    this.penalty = 0,
  });

  /// Reads the keys the form knows; anything else is ignored.
  factory ScoreValues.fromComponents(Map<String, Object?> components) {
    final seconds = components['time_flown'];
    final height = components['launch_height'];
    final penalty = components['flight_penalty'];
    final landing = components['landing'];
    return ScoreValues(
      seconds: seconds is num ? seconds.toDouble() : null,
      height: height is num ? height.round() : null,
      landingId: landing is String ? landing : null,
      lateLanding: components['late_landing'] == true,
      motorRestart: components['motor_restart'] == true,
      outOfBounds: components['out_of_bounds'] == true,
      noAltitude: components['no_altitude_recorded'] == true,
      overflight: components['overflight_gt_one_min'] == true,
      over30Late: components['overflight_gt_30s'] == true,
      limiterInvalid: components['limiter_invalid'] == true,
      penalty: penalty is num ? penalty.round() : 0,
    );
  }

  final double? seconds;
  final int? height;
  final String? landingId;
  final bool lateLanding;
  final bool motorRestart;
  final bool outOfBounds;
  final bool noAltitude;
  final bool overflight;
  final bool over30Late;
  final bool limiterInvalid;
  final int penalty;

  /// Whether these are the values of a flight that was timed but stored
  /// without a landing, although neither a late landing nor a zero reason took
  /// it away: the landing earned no bonus.
  bool get noLandingBonus =>
      seconds != null &&
      landingId == null &&
      !lateLanding &&
      !motorRestart &&
      !outOfBounds &&
      !noAltitude &&
      !overflight &&
      !over30Late &&
      !limiterInvalid;

  /// The component map the API takes, with the zeroing rules applied.
  Map<String, Object?> get components => buildScoreComponents(
    seconds: seconds,
    height: height,
    landingId: landingId,
    lateLanding: lateLanding,
    motorRestart: motorRestart,
    outOfBounds: outOfBounds,
    noAltitude: noAltitude,
    overflight: overflight,
    over30Late: over30Late,
    limiterInvalid: limiterInvalid,
    penalty: penalty,
  );

  @override
  bool operator ==(Object other) =>
      other is ScoreValues &&
      other.seconds == seconds &&
      other.height == height &&
      other.landingId == landingId &&
      other.lateLanding == lateLanding &&
      other.motorRestart == motorRestart &&
      other.outOfBounds == outOfBounds &&
      other.noAltitude == noAltitude &&
      other.overflight == overflight &&
      other.over30Late == over30Late &&
      other.limiterInvalid == limiterInvalid &&
      other.penalty == penalty;

  @override
  int get hashCode => Object.hash(
    seconds,
    height,
    landingId,
    lateLanding,
    motorRestart,
    outOfBounds,
    noAltitude,
    overflight,
    over30Late,
    limiterInvalid,
    penalty,
  );
}

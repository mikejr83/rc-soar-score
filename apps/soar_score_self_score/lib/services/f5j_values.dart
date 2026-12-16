import 'score_components.dart';

/// The values of an F5J score as the form shows them, read from the stored
/// component map and turned back into one. Used to start a review request
/// from the score as entered, to tell which values the pilot changed, and to
/// show a request read-only.
class F5jValues {
  const F5jValues({
    this.seconds,
    this.height,
    this.landingId,
    this.lateLanding = false,
    this.motorRestart = false,
    this.outOfBounds = false,
    this.noAltitude = false,
    this.penalty = 0,
  });

  /// Reads the keys the F5J form knows; anything else is ignored.
  factory F5jValues.fromComponents(Map<String, Object?> components) {
    final seconds = components['time_flown'];
    final height = components['launch_height'];
    final penalty = components['flight_penalty'];
    final landing = components['landing'];
    return F5jValues(
      seconds: seconds is num ? seconds.toDouble() : null,
      height: height is num ? height.round() : null,
      landingId: landing is String ? landing : null,
      lateLanding: components['late_landing'] == true,
      motorRestart: components['motor_restart'] == true,
      outOfBounds: components['out_of_bounds'] == true,
      noAltitude: components['no_altitude_recorded'] == true,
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
  final int penalty;

  /// The component map the API takes, with the zeroing rules applied.
  Map<String, Object?> get components => buildF5jComponents(
    seconds: seconds,
    height: height,
    landingId: landingId,
    lateLanding: lateLanding,
    motorRestart: motorRestart,
    outOfBounds: outOfBounds,
    noAltitude: noAltitude,
    penalty: penalty,
  );

  @override
  bool operator ==(Object other) =>
      other is F5jValues &&
      other.seconds == seconds &&
      other.height == height &&
      other.landingId == landingId &&
      other.lateLanding == lateLanding &&
      other.motorRestart == motorRestart &&
      other.outOfBounds == outOfBounds &&
      other.noAltitude == noAltitude &&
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
    penalty,
  );
}

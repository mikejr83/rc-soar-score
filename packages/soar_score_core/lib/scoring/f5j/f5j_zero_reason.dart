import '../recalculation/recalculation_view.dart';

/// A reportable reason a flight scored zero.
///
/// [code] matches the `zero_reason_code` of the profile's score fields.
enum F5jZeroReason implements RecalcZeroReason {
  /// The pilot restarted the motor.
  motorRestart('motor_restart'),

  /// The pilot flew out of bounds.
  outOfBounds('out_of_bounds'),

  /// No altitude was recorded, so the flight is a forced zero.
  noAltitudeRecorded('no_altitude_recorded');

  /// Creates a zero reason from its [code].
  const F5jZeroReason(this.code);

  /// The `zero_reason_code` of the profile's score fields.
  @override
  final String code;
}

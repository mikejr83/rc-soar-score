import '../recalculation/recalculation_view.dart';

/// A reportable reason an ALES flight scored zero.
///
/// [code] matches the `zero_reason_code` of the profile's score fields.
enum AlesZeroReason implements RecalcZeroReason {
  /// The pilot restarted the motor.
  motorRestart('motor_restart'),

  /// The pilot flew out of bounds.
  outOfBounds('out_of_bounds'),

  /// The flight landed more than a minute past the target time.
  overflightOverOneMinute('overflight_gt_one_min');

  /// Creates a zero reason from its [code].
  const AlesZeroReason(this.code);

  /// The `zero_reason_code` of the profile's score fields.
  @override
  final String code;
}

import '../recalculation/recalculation_view.dart';

/// A reportable reason a Thermal flight scored zero.
///
/// [code] matches the `zero_reason_code` of the profile's score fields.
enum ThermalZeroReason implements RecalcZeroReason {
  /// The pilot flew out of bounds.
  outOfBounds('out_of_bounds'),

  /// The flight landed more than a minute past the target time.
  overflightOverOneMinute('overflight_gt_one_min');

  /// Creates a zero reason from its [code].
  const ThermalZeroReason(this.code);

  /// The `zero_reason_code` of the profile's score fields.
  @override
  final String code;
}

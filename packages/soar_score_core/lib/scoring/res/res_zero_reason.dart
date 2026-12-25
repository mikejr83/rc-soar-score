import '../recalculation/recalculation_view.dart';

/// A reportable reason an F3L or F5L flight scored zero.
///
/// [code] matches the `zero_reason_code` of the profile's score fields, and
/// is also the key of the status flag that sets it.
enum ResZeroReason implements RecalcZeroReason {
  /// The model came to rest outside the landing zone.
  outOfBounds('out_of_bounds'),

  /// The model landed more than 30 seconds after the working time ended.
  overflightOver30Seconds('overflight_gt_30s'),

  /// The launch limiter settings were not the required ones (F5L only).
  limiterInvalid('limiter_invalid');

  /// Creates a zero reason from its [code].
  const ResZeroReason(this.code);

  /// The `zero_reason_code` of the profile's score fields.
  @override
  final String code;
}

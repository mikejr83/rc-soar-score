import '../recalculation/recalculation_view.dart';

/// A reportable reason a flight scored zero.
///
/// [code] matches the `zero_reason_code` of the profile's score fields.
enum F3jZeroReason implements RecalcZeroReason {
  /// The pilot flew out of bounds.
  outOfBounds('out_of_bounds');

  /// Creates a zero reason from its [code].
  const F3jZeroReason(this.code);

  /// The `zero_reason_code` of the profile's score fields.
  @override
  final String code;
}

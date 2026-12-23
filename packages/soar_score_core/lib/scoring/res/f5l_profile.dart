import '../../enums/discipline_type.dart';
import '../recalculation/calculation_version.dart';
import 'res_profile.dart';
import 'res_zero_reason.dart';

/// The official F5L scoring profile, rules version 1.
///
/// Rules: `plan/business-requirements/disciplines/f5l.md`.
class F5lProfile extends ResProfile {
  /// Creates the official F5L profile.
  F5lProfile()
    : super(
        zeroConditions: const [
          ResZeroReason.outOfBounds,
          ResZeroReason.overflightOver30Seconds,
          ResZeroReason.limiterInvalid,
        ],
      );

  /// The discipline this profile implements.
  @override
  DisciplineType get discipline => DisciplineType.f5l;

  /// The F5L rules version implemented by this profile.
  @override
  int get rulesVersion => 1;

  /// The official defaults: 6:30 inside a 9:00 working time.
  @override
  Map<String, Object?> get defaultOptions => const {
    'target_time': 390,
    'working_time': 540,
    'points_per_second': 2.0,
    'fractional_seconds': 0,
    'group_score_mode': 'Normalized',
    'rounding_mode': 'Round',
    'decimal_places': 0,
  };

  @override
  String get calculationVersion => f5lCalculationVersion;
}

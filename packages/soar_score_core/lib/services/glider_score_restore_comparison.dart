import '../enums/discipline_type.dart';
import '../models/imports/contest_import_plan.dart';
import '../models/imports/restore_plan.dart';
import '../scoring/ales/ales_profile.dart';
import '../scoring/f3j/f3j_profile.dart';
import '../scoring/f5j/f5j_profile.dart';

/// The outcome of recalculating every restored flight.
class RestoreComparisonResult {
  const RestoreComparisonResult({
    required this.checked,
    required this.mismatchCount,
    required this.mismatches,
  });

  /// Flights compared with GliderScore's `RawScore`.
  final int checked;

  /// How many flights differ.
  final int mismatchCount;

  /// The first few that differ.
  final List<RestoreMismatch> mismatches;

  bool get passed => mismatchCount == 0;
}

/// The gate of a restore: Soar Score's calculator against GliderScore's
/// `RawScore`, flight by flight (ADR 0006, amendment 2).
///
/// Pure. A flight the calculator refuses counts as a difference.
class GliderScoreRestoreComparison {
  const GliderScoreRestoreComparison();

  /// GliderScore stores the score as a number with a few decimals; two scores
  /// are the same when they agree to this much.
  static const tolerance = 1e-6;

  /// How many differing flights the result lists.
  static const listed = 5;

  /// Recalculates [flights] with the profile of [discipline]. [overrides] are
  /// the contest's discipline options; [landingPoints] gives the points of
  /// each landing entry key of the pinned landing table.
  ///
  /// Throws an [ArgumentError] when no scoring profile is implemented for
  /// [discipline] yet; the gate has no contest to refuse, so it does not
  /// throw a state error.
  RestoreComparisonResult check(
    List<RestoredFlight> flights, {
    required DisciplineType discipline,
    required Map<String, Object?> overrides,
    required Map<String, double> landingPoints,
  }) {
    // One profile for the gate; a flight's raw score is read through it.
    final double Function(Map<String, Object?> components, double landingBonus)
    rawScore;
    switch (discipline) {
      case DisciplineType.f5j:
        final f5j = F5jProfile();
        rawScore = (components, bonus) => f5j
            .calculate(components, overrides: overrides, landingBonus: bonus)
            .rawScore;
      case DisciplineType.f3j:
        final f3j = F3jProfile();
        rawScore = (components, bonus) => f3j
            .calculate(components, overrides: overrides, landingBonus: bonus)
            .rawScore;
      case DisciplineType.ales:
        final ales = AlesProfile();
        rawScore = (components, bonus) => ales
            .calculate(components, overrides: overrides, landingBonus: bonus)
            .rawScore;
      default:
        throw ArgumentError.value(
          discipline,
          'discipline',
          'no scoring profile is implemented for it yet',
        );
    }
    var checked = 0;
    var count = 0;
    final listedMismatches = <RestoreMismatch>[];
    for (final flight in flights) {
      final expected = flight.sourceRawScore;
      if (expected == null) continue;
      checked++;
      double? actual;
      String? error;
      try {
        final entry = flight.components['landing'];
        final bonus = entry == null ? 0.0 : landingPoints['$entry'];
        if (bonus == null) {
          error = 'landing "$entry" is not in the landing table';
        } else {
          actual = rawScore(flight.components, bonus);
        }
      } on Object catch (e) {
        error = '$e';
      }
      final same =
          error == null && (actual! - expected.toDouble()).abs() <= tolerance;
      if (same) continue;
      count++;
      if (listedMismatches.length < listed) {
        listedMismatches.add(
          RestoreMismatch(
            roundNo: flight.roundNo,
            groupNo: flight.sourceGroupNo,
            sourcePilotNo: flight.sourcePilotNo,
            reflightNo: flight.reflightNo,
            expected: expected,
            actual: actual,
            error: error,
          ),
        );
      }
    }
    return RestoreComparisonResult(
      checked: checked,
      mismatchCount: count,
      mismatches: listedMismatches,
    );
  }
}

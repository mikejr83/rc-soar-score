import '../../enums/discipline_type.dart';
import '../../enums/flight_outcome.dart';
import '../../enums/score_field_kind.dart';
import '../../enums/score_field_type.dart';
import '../group/group_score_options.dart';
import '../group/pilot_round.dart';
import '../profile/duration_scoring_profile.dart';
import '../profile/scoring_field_definition.dart';
import '../recalculation/calculation_version.dart';
import 'f3j_flight_result.dart';
import 'f3j_options.dart';
import 'f3j_zero_reason.dart';

/// The official F3J scoring profile, rules version 1.
///
/// Field keys and option keys follow
/// `plan/data-model/examples/disciplines/f3j.md`.
class F3jProfile extends DurationScoringProfile {
  /// Creates the official F3J profile.
  F3jProfile();

  /// The fixed late landing penalty. It is a rule, not a contest option.
  static const latePenaltyPoints = 30.0;

  /// The discipline this profile implements.
  @override
  DisciplineType get discipline => DisciplineType.f3j;

  /// The F3J rules version implemented by this profile.
  @override
  int get rulesVersion => 1;

  /// Official F3J defaults: working time in seconds, points per second of
  /// flight, and fractional-second digits.
  @override
  Map<String, Object?> get defaultOptions => const {
    'working_time': 600,
    'points_per_second': 1.0,
    'fractional_seconds': 1,
    'group_score_mode': 'Normalized',
    'rounding_mode': 'Truncate',
    'decimal_places': 1,
  };

  /// The score fields for an F3J flight: time flown in seconds and
  /// whole-point flight and cumulative penalties.
  @override
  final List<ScoringFieldDefinition> fields = List.unmodifiable([
    ScoringFieldDefinition(
      id: 'time_flown',
      label: 'Time Flown',
      type: ScoreFieldType.time,
      unit: 's',
      precision: 3,
      min: 0,
    ),
    ScoringFieldDefinition(
      id: 'landing',
      label: 'Landing',
      type: ScoreFieldType.landing,
      dependsOn: ['late_landing'],
    ),
    ScoringFieldDefinition(
      id: 'late_landing',
      label: 'Late Landing',
      type: ScoreFieldType.bool,
      kind: ScoreFieldKind.statusFlag,
      dependsOn: ['out_of_bounds'],
    ),
    ScoringFieldDefinition(
      id: 'out_of_bounds',
      label: 'Out of Bounds',
      type: ScoreFieldType.bool,
      kind: ScoreFieldKind.statusFlag,
    ),
    ScoringFieldDefinition(
      id: 'flight_penalty',
      label: 'Flight Penalty',
      type: ScoreFieldType.int,
      min: 0,
    ),
    ScoringFieldDefinition(
      id: 'cumulative_penalty',
      label: 'Cumulative Penalty',
      type: ScoreFieldType.int,
      min: 0,
    ),
    ScoringFieldDefinition(
      id: 'raw_score',
      label: 'Raw Score',
      type: ScoreFieldType.float,
      kind: ScoreFieldKind.derived,
    ),
  ]);

  /// Whether a late landing takes the [latePenaltyPoints] deduction: the
  /// scorer returns zero before applying it for an out-of-bounds flight or a
  /// missing time, so breakdowns must skip the deduction for those too.
  static bool appliesLatePenalty(Map<String, Object?> components) =>
      components['late_landing'] == true &&
      components['out_of_bounds'] != true &&
      components['time_flown'] is num;

  /// Calculates one flight.
  ///
  /// [overrides] are the contest's option overrides over the official
  /// defaults. [landingBonus] is the point value of the landing table entry
  /// the pilot selected, which the caller resolves from the stored table.
  ///
  /// Out of bounds is a forced zero: time, landing and a late landing flag
  /// are ignored. A late landing keeps the flight points, loses the landing
  /// bonus and takes the fixed 30 point penalty. A blank score is an ordinary
  /// zero with no reason. Anything invalid throws `ScoringValidationError`
  /// and nothing is repaired.
  @override
  F3jFlightResult calculate(
    Map<String, Object?> components, {
    Map<String, Object?>? overrides,
    double landingBonus = 0,
  }) {
    if (!landingBonus.isFinite || landingBonus < 0) {
      throw ArgumentError.value(landingBonus, 'landingBonus');
    }
    final options = this.options(overrides);
    validateOrThrow(components);

    final flightPenalty = (components['flight_penalty'] as int? ?? 0)
        .toDouble();

    if (components['out_of_bounds'] == true) {
      return F3jFlightResult(
        outcome: FlightOutcome.zero,
        zeroReasons: const [F3jZeroReason.outOfBounds],
        flightPenalty: flightPenalty,
      );
    }
    final time = components['time_flown'] as num?;
    if (time == null) {
      return F3jFlightResult(
        outcome: FlightOutcome.zero,
        flightPenalty: flightPenalty,
      );
    }

    final late = appliesLatePenalty(components);
    return F3jFlightResult(
      outcome: FlightOutcome.scored,
      lateLanding: late,
      flightPoints: options.duration.flightPoints(time.toDouble()),
      landingBonus: late ? 0 : landingBonus,
      latePenalty: late ? latePenaltyPoints : 0,
      flightPenalty: flightPenalty,
    );
  }

  /// The parsed options of a contest's [overrides] over the defaults.
  F3jOptions options([Map<String, Object?>? overrides]) =>
      F3jOptions.fromMap(resolveOptions(overrides));

  @override
  PilotRound toPilotRound(
    DurationFlightResult result,
    String pilotId, {
    bool retired = false,
  }) => (result as F3jFlightResult).toPilotRound(pilotId, retired: retired);

  @override
  GroupScoreOptions groupScoreOptions(Map<String, Object?> options) =>
      this.options(options).groupScore;

  @override
  String get calculationVersion => f3jCalculationVersion;

  @override
  EntryFormHints entryFormHints(Map<String, Object?> overrides) {
    final options = this.options(overrides);
    return EntryFormHints(
      // F3J has no motor-restart concept, so the form never offers it.
      motorRestartAllowed: false,
      timeDecimals: options.duration.timeDecimals,
    );
  }
}

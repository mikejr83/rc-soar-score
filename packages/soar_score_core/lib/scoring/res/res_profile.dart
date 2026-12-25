import '../../enums/flight_outcome.dart';
import '../../enums/score_field_kind.dart';
import '../../enums/score_field_type.dart';
import '../../errors/scoring_validation_error.dart';
import '../group/group_score_entry.dart';
import '../group/group_score_options.dart';
import '../group/pilot_round.dart';
import '../profile/duration_scoring_profile.dart';
import '../profile/scoring_field_definition.dart';
import '../profile/scoring_issue.dart';
import 'res_flight_result.dart';
import 'res_options.dart';
import 'res_zero_reason.dart';

/// The scoring F3L and F5L share: a target time inside a longer working time
/// (`docs/adr/0008-res-scoring-profiles.md`).
///
/// A class supplies its discipline, versions, default options and zero
/// conditions. Field keys and option keys follow
/// `plan/data-model/examples/disciplines/f3l.md` and `f5l.md`.
abstract class ResProfile extends DurationScoringProfile {
  /// Creates a profile whose flights score zero for any of [zeroConditions].
  ResProfile({required List<ResZeroReason> zeroConditions})
    : zeroConditions = List.unmodifiable(zeroConditions);

  /// The conditions that force a zero, in display order. Each is a status
  /// flag whose key is its [ResZeroReason.code].
  final List<ResZeroReason> zeroConditions;

  static const _zeroLabels = {
    ResZeroReason.outOfBounds: 'Out of Bounds',
    ResZeroReason.overflightOver30Seconds: 'Over 30 Seconds Late',
    ResZeroReason.limiterInvalid: 'Launch Limiter Invalid',
  };

  /// The score fields for a flight: time flown in seconds, the landing, the
  /// status flags and whole-point flight and cumulative penalties.
  @override
  late final List<ScoringFieldDefinition> fields = List.unmodifiable([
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
      dependsOn: ['late_landing', 'no_landing_bonus'],
    ),
    ScoringFieldDefinition(
      id: 'late_landing',
      label: 'Late Landing',
      type: ScoreFieldType.bool,
      kind: ScoreFieldKind.statusFlag,
      dependsOn: [
        'no_landing_bonus',
        for (final zero in zeroConditions) zero.code,
      ],
    ),
    ScoringFieldDefinition(
      id: 'no_landing_bonus',
      label: 'No Landing Bonus',
      type: ScoreFieldType.bool,
      kind: ScoreFieldKind.statusFlag,
      dependsOn: ['late_landing', for (final zero in zeroConditions) zero.code],
    ),
    for (final condition in zeroConditions)
      ScoringFieldDefinition(
        id: condition.code,
        label: _zeroLabels[condition]!,
        type: ScoreFieldType.bool,
        kind: ScoreFieldKind.statusFlag,
        dependsOn: [
          'late_landing',
          'no_landing_bonus',
          for (final other in zeroConditions)
            if (other != condition) other.code,
        ],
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

  List<ResZeroReason> _selectedZeros(Map<String, Object?> components) => [
    for (final condition in zeroConditions)
      if (components[condition.code] == true) condition,
  ];

  /// The zero conditions are mutually exclusive, and none of them can be
  /// combined with a late landing or a landing without a bonus. A landing is
  /// late or has no bonus, not both.
  @override
  List<ScoringIssue> validateCombination(Map<String, Object?> components) {
    final zeros = _selectedZeros(components);
    return [
      if (zeros.length > 1)
        const ScoringIssue(
          code: 'exclusive_status',
          message: 'Select only one zero condition.',
        ),
      if (zeros.isNotEmpty && components['late_landing'] == true)
        const ScoringIssue(
          code: 'exclusive_status',
          message: 'Late landing cannot be combined with a zero condition.',
        ),
      if (components['no_landing_bonus'] == true &&
          (zeros.isNotEmpty || components['late_landing'] == true))
        const ScoringIssue(
          code: 'exclusive_status',
          message:
              'No landing bonus cannot be combined with a late landing or a '
              'zero condition.',
        ),
    ];
  }

  /// The target time must not be above the working time. A contest that breaks
  /// this is refused when it is configured, not first when it is scored.
  @override
  List<ScoringIssue> validateOptionCombination(Map<String, Object?> options) =>
      ResOptions.timeIssues(
        target: options['target_time']! as num,
        workingTime: options['working_time']! as num,
      );

  /// Calculates one flight.
  ///
  /// [overrides] are the contest's option overrides over the official
  /// defaults. [landingBonus] is the point value of the landing table entry
  /// the pilot selected, which the caller resolves from the stored table.
  ///
  /// A zero condition is a forced zero with the reason kept: time and landing
  /// are ignored. A time over the target loses the excess and is never a zero
  /// condition by itself, however long it is. A late landing, or one marked as
  /// earning no bonus, keeps the flight points and loses the landing bonus. A
  /// blank score is an ordinary zero with no reason. Anything invalid throws
  /// [ScoringValidationError] and nothing is repaired.
  @override
  ResFlightResult calculate(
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

    final zeros = _selectedZeros(components);
    if (zeros.isNotEmpty) {
      return ResFlightResult(
        outcome: FlightOutcome.zero,
        zeroReasons: zeros,
        flightPenalty: flightPenalty,
      );
    }
    final time = (components['time_flown'] as num?)?.toDouble();
    if (time == null) {
      return ResFlightResult(
        outcome: FlightOutcome.zero,
        flightPenalty: flightPenalty,
      );
    }
    if (time >= options.workingTimeSeconds) {
      throw ScoringValidationError(const [
        ScoringIssue(
          code: 'out_of_range',
          fieldId: 'time',
          message: 'Time must be less than the working time.',
        ),
      ]);
    }

    final late = components['late_landing'] == true;
    final noBonus = late || components['no_landing_bonus'] == true;
    return ResFlightResult(
      outcome: FlightOutcome.scored,
      lateLanding: late,
      flightPoints: options.targetTime.flightPoints(time),
      landingBonus: noBonus ? 0 : landingBonus,
      overflightSeconds: options.targetTime.overflightSeconds(time),
      flightPenalty: flightPenalty,
    );
  }

  /// The parsed options of a contest's [overrides] over the defaults.
  ResOptions options([Map<String, Object?>? overrides]) =>
      ResOptions.fromMap(resolveOptions(overrides));

  @override
  PilotRound toPilotRound(
    DurationFlightResult result,
    String pilotId, {
    bool retired = false,
  }) => (result as ResFlightResult).toPilotRound(pilotId, retired: retired);

  /// If all pilots of a group receive a zero raw score, they are awarded 0
  /// for the round, whatever the group's score mode.
  @override
  List<GroupScoreEntry> groupScores(
    List<PilotRound> pilots,
    GroupScoreOptions options,
  ) {
    final allZeroRaw = pilots
        .where((p) => !p.retired)
        .every((p) => p.rawScore == 0);
    if (!allZeroRaw) return super.groupScores(pilots, options);
    return [
      for (final p in pilots)
        GroupScoreEntry(
          pilotId: p.pilotId,
          rawScore: p.rawScore,
          groupScore: 0,
        ),
    ];
  }

  @override
  GroupScoreOptions groupScoreOptions(Map<String, Object?> options) =>
      this.options(options).groupScore;

  @override
  EntryFormHints entryFormHints(Map<String, Object?> overrides) {
    final options = this.options(overrides);
    return EntryFormHints(
      // Neither class records a motor restart, so the form never offers it.
      motorRestartAllowed: false,
      timeDecimals: options.targetTime.timeDecimals,
      targetTimeSeconds: options.targetTime.targetTimeSeconds,
      workingTimeSeconds: options.workingTimeSeconds,
    );
  }
}

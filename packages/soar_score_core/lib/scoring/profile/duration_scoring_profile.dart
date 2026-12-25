import '../group/group_score_calculator.dart';
import '../group/group_score_entry.dart';
import '../group/group_score_options.dart';
import '../group/pilot_round.dart';
import '../recalculation/recalculation_view.dart';
import 'scoring_profile.dart';

/// The calculated result of one flight of a duration discipline.
///
/// [RecalcFlightResult] is what the shared recalculation view and stored
/// results read; the extra members are what the duration pipeline and the
/// score entry need on top of it.
abstract interface class DurationFlightResult implements RecalcFlightResult {
  /// Points earned for the flight before any bonus or penalty.
  double get flightPoints;

  /// True when the pilot landed after the round ended.
  bool get lateLanding;

  /// Points deducted because the pilot landed after the round ended;
  /// 0 for the disciplines that have no late landing penalty.
  double get latePenalty;

  /// Points deducted for a launch height above the reference height;
  /// 0 for the disciplines that have no launch height.
  double get heightPenalty;

  /// A zero that may never be dropped from the contest total.
  bool get nonDroppable;
}

/// The contract of the shared duration-scoring pipeline (F5J, ALES, and the
/// duration disciplines that follow): the profile owns its flight
/// calculation, its pre-group round, its group-score policy, and the
/// calculation version its results are stamped with.
///
/// [ScoringProfile] stays the generic contract; a multi-task profile (F3K)
/// extends it directly and never reaches this level.
abstract class DurationScoringProfile extends ScoringProfile {
  /// One flight, computed under this profile's rules and [overrides].
  ///
  /// [landingBonus] is the point value of the landing table entry the
  /// pilot selected, which the caller resolves from the stored table.
  DurationFlightResult calculate(
    Map<String, Object?> components, {
    Map<String, Object?>? overrides,
    double landingBonus = 0,
  });

  /// The shared pre-group round of [result] for [pilotId]; the single place
  /// that defines how this discipline's flight points, bonus and penalties
  /// feed the group score.
  PilotRound toPilotRound(
    DurationFlightResult result,
    String pilotId, {
    bool retired = false,
  });

  /// Group scores for one group's flights under [options].
  ///
  /// The default is the shared [calculateGroupScores]; a discipline
  /// overrides it when its rules differ from the shared calculation.
  List<GroupScoreEntry> groupScores(
    List<PilotRound> pilots,
    GroupScoreOptions options,
  ) => calculateGroupScores(pilots, options);

  /// The group-score options of the resolved [options].
  GroupScoreOptions groupScoreOptions(Map<String, Object?> options);

  /// The calculation logic version stamped on the results this profile's
  /// engine computes.
  String get calculationVersion;

  /// Hints for the score-entry form, resolved under [overrides].
  EntryFormHints entryFormHints(Map<String, Object?> overrides);
}

/// What the score-entry form needs to know before the pilot types values.
class EntryFormHints {
  const EntryFormHints({
    required this.motorRestartAllowed,
    required this.timeDecimals,
    this.targetTimeSeconds,
    this.workingTimeSeconds,
  });

  /// Whether a motor restart may be recorded; null when the discipline
  /// always allows one and has no mode to forbid it.
  final bool? motorRestartAllowed;

  /// The number of fractional digits the flight-time field accepts.
  final int timeDecimals;

  /// The time a flight aims for, past which each second loses points. Only a
  /// discipline whose form explains that deduction names it (F3L, F5L).
  final double? targetTimeSeconds;

  /// The working time, which a flown time must stay below. Only a discipline
  /// whose form names it to the pilot sets it (F3L, F5L).
  final double? workingTimeSeconds;
}

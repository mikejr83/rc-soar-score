import '../group/group_score_calculator.dart';
import '../group/group_score_entry.dart';
import '../group/group_score_options.dart';
import '../group/pilot_round.dart';
import '../recalculation/recalculation_view.dart';
import '../task/task_definition.dart';
import 'entry_form_hints.dart';
import 'scoring_engine_profile.dart';

export 'entry_form_hints.dart';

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
}

/// The contract of the shared duration-scoring pipeline (F5J, ALES, and the
/// duration disciplines that follow): the profile owns its flight
/// calculation, its pre-group round, its group-score policy, and the
/// calculation version its results are stamped with.
///
/// [ScoringEngineProfile] is the wider contract the services use; a
/// multi-task profile (F3K) extends it directly and never reaches this level.
/// Duration profiles have no tasks, so they ignore the one the engine passes.
abstract class DurationScoringProfile extends ScoringEngineProfile {
  /// One flight, computed under this profile's rules and [overrides].
  ///
  /// [landingBonus] is the point value of the landing table entry the
  /// pilot selected, which the caller resolves from the stored table.
  DurationFlightResult calculate(
    Map<String, Object?> components, {
    Map<String, Object?>? overrides,
    double landingBonus = 0,
  });

  @override
  DurationFlightResult calculateFlight(
    Map<String, Object?> components, {
    Map<String, Object?>? overrides,
    double landingBonus = 0,
    TaskDefinition? task,
  }) => calculate(components, overrides: overrides, landingBonus: landingBonus);

  @override
  List<GroupScoreEntry> scoreGroup(
    List<PilotRound> pilots,
    GroupScoreOptions options, {
    TaskDefinition? task,
  }) => groupScores(pilots, options);

  @override
  EntryFormHints formHints(
    Map<String, Object?> overrides, {
    TaskDefinition? task,
  }) => entryFormHints(overrides);

  /// The shared pre-group round of [result] for [pilotId]; the single place
  /// that defines how this discipline's flight points, bonus and penalties
  /// feed the group score.
  @override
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
  @override
  GroupScoreOptions groupScoreOptions(Map<String, Object?> options);

  /// The calculation logic version stamped on the results this profile's
  /// engine computes.
  @override
  String get calculationVersion;

  /// Hints for the score-entry form, resolved under [overrides].
  EntryFormHints entryFormHints(Map<String, Object?> overrides);
}

import '../group/group_score_entry.dart';
import '../group/group_score_options.dart';
import '../group/pilot_round.dart';
import '../recalculation/recalculation_view.dart';
import '../task/task_definition.dart';
import 'entry_form_hints.dart';
import 'scoring_profile.dart';

/// What the recalculation, the score entry and the results need from a
/// profile to score with it (ADR 0009). A profile that is only a
/// [ScoringProfile] has no scoring support and is refused.
///
/// Every method that depends on what a round is flown for takes the round's
/// [TaskDefinition]. It is null for a profile without [ScoringProfile.tasks].
abstract class ScoringEngineProfile extends ScoringProfile {
  const ScoringEngineProfile();

  /// One flight, computed under this profile's rules and [overrides].
  ///
  /// [landingBonus] is the point value of the landing table entry the pilot
  /// selected, which the caller resolves from the stored table.
  RecalcFlightResult calculateFlight(
    Map<String, Object?> components, {
    Map<String, Object?>? overrides,
    double landingBonus = 0,
    TaskDefinition? task,
  });

  /// The pre-group round of [result] for [pilotId].
  PilotRound toPilotRound(
    covariant RecalcFlightResult result,
    String pilotId, {
    bool retired = false,
  });

  /// Group scores for one group's flights under [options].
  ///
  /// The profile decides which result is best. A flight with no valid result
  /// ([PilotRound.hasResult] is false) must never be the best, also where
  /// the lowest result wins.
  List<GroupScoreEntry> scoreGroup(
    List<PilotRound> pilots,
    GroupScoreOptions options, {
    TaskDefinition? task,
  });

  /// The group-score options of the resolved [options].
  GroupScoreOptions groupScoreOptions(Map<String, Object?> options);

  /// The calculation logic version stamped on the results this profile
  /// computes.
  String get calculationVersion;

  /// Hints for the score-entry form, resolved under [overrides].
  EntryFormHints formHints(
    Map<String, Object?> overrides, {
    TaskDefinition? task,
  });
}

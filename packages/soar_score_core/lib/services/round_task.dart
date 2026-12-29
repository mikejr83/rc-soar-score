import '../models/contest/contest_configuration_revision.dart';
import '../scoring/profile/scoring_profile.dart';
import '../scoring/task/task_definition.dart';

/// The task of round [ordinal] under [revision], from the `round_tasks`
/// option. Null when the round has none or [profile] has no such task, which
/// includes every profile without tasks.
TaskDefinition? roundTaskOf(
  ScoringProfile profile,
  ContestConfigurationRevision revision,
  int ordinal,
) {
  if (profile.tasks.isEmpty) return null;
  final code = revision.config.coreOptions.taskForRound(ordinal);
  return code == null ? null : profile.taskForCode(code);
}

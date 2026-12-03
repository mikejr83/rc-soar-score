import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/scoring/scoring_page_data.dart';
import '../../services/workspace/next_step/next_step_text.dart';

/// What follows the word "Group" for [group] of [round]: its letter, or for a
/// re-flight group the source group's letter and the re-flight number
/// ("B, Re-Flight 1").
String scoringGroupName(
  AppLocalizations words,
  ScoringPageData data,
  Round round,
  int group,
) {
  final reFlight = data.reFlightGroup(round, group);
  return reFlight == null
      ? NextStepText.group(group)
      : words.reFlightGroupName(
          NextStepText.group(reFlight.sourceGroup),
          reFlight.sequence,
        );
}

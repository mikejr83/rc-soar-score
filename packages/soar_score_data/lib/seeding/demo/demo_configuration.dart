import 'package:soar_score_core/soar_score_core.dart' as core;

import 'demo_contest_plan.dart';

/// The contest configuration the demo gives a [DemoContestPlan]: the wizard's
/// defaults plus the options the plan turns on.
abstract final class DemoConfiguration {
  static core.ContestConfig of(DemoContestPlan plan) {
    final teams = plan.teamSize != null;
    final profile = _profile(plan);
    return core.ContestConfig(
      core: {
        'teams_enabled': teams,
        'team_pilot_count': ?plan.teamSize,
        'team_protection': teams,
        'roles_enabled': plan.helpers > 0,
        'draw_mode': core.DrawMode.standardManOnMan.json,
        'lane_mode': core.LaneMode.none.json,
        // The profile can carry the discipline's own default for an option,
        // as ALES does with the Time group score, Thermal with whole points
        // and F3L and F5L with their dropped round; the wizard's own defaults
        // are Normalized, one decimal and no dropped round.
        'group_score_mode':
            profile.profile.defaultOptions?['group_score_mode'] ??
            core.GroupScoreMode.normalized.json,
        'rounding_mode': core.RoundingMode.round.json,
        'decimal_places':
            profile.profile.defaultOptions?['decimal_places'] ?? 1,
        'drop_after_rounds':
            profile.profile.defaultOptions?['drop_after_rounds'] ?? <int>[],
        'tiebreaker_enabled': false,
        'classes_enabled': plan.classes,
        'models_enabled': plan.models,
        'participant_numbers_enabled': plan.classes || teams,
        'review_requests_enabled': true,
        'public_update_mode': core.PublicUpdateMode.roundCompletion.json,
        // Demo directors accept scores themselves, so the demo shows manual
        // acceptance and keeps its pending submissions pending.
        'scores_become_official': core.OfficializationMode.manual.json,
      },
      discipline: _disciplineDefaults(profile),
    );
  }

  static core.DisciplineProfileWithRules _profile(DemoContestPlan plan) => core
      .SystemDisciplineProfiles
      .all
      .firstWhere((p) => p.profile.id == plan.disciplineProfileId);

  static Map<String, Object?> _disciplineDefaults(
    core.DisciplineProfileWithRules profile,
  ) {
    return {
      for (final field in profile.configFields)
        if (field.fieldType != core.ConfigFieldType.landing &&
            field.defaultValue != null)
          field.fieldKey: field.defaultValue,
    };
  }
}

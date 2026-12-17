import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/scoring/scoring_completeness.dart';
import '../../services/scoring/scoring_controller.dart';
import '../../services/workspace/next_step/next_step_text.dart';
import '../matrix/matrix_colors.dart';
import 'status_chips.dart';

/// The group's status line under the toolbar: chips for the round state and
/// the lock, a chip for unsaved rows, and the count of entered and official.
class ScoringContextStrip extends StatelessWidget {
  const ScoringContextStrip({super.key, required this.controller});

  final ScoringController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = MatrixColors.of(context);
    final words = AppLocalizations.of(context);
    final data = controller.data!;
    final round = controller.currentRound;
    // An unscored flight of a retired pilot, or one a re-flight was granted
    // for, is not missing, so it is not counted.
    final rows = controller.rows.where((r) => r.isCounted).toList();
    final entered = rows.where((r) => r.isEntered).length;
    final official = rows.where((r) => r.isOfficial).length;
    final dirty = controller.unsavedCount;
    // Scores locked on their own, which a group or round lock does not show.
    final lockedScores = controller.rows
        .where((r) => r.slot?.placeholder.isLocked ?? false)
        .length;
    final block = controller.block;
    final roundState = round == null
        ? CompletenessState.empty
        : data.roundCompleteness(round).state;
    final roundText = switch (roundState) {
      CompletenessState.empty => words.scoreRoundNotFlown,
      CompletenessState.partial => words.scoreRoundInProgress,
      CompletenessState.entered ||
      CompletenessState.official ||
      CompletenessState.locked => words.scoreRoundScored,
    };
    final roundIcon = switch (roundState) {
      CompletenessState.empty => Icons.radio_button_unchecked,
      CompletenessState.partial => Icons.timelapse,
      _ => Icons.check_circle,
    };
    final reGroup = round == null
        ? null
        : data.reFlightGroup(round, controller.group);
    final movedIn = round == null ? 0 : data.movedInto(round, controller.group);
    final about = reGroup != null
        ? [
            reGroup.type == ReFlightType.randomDraw
                ? words.reFlyStripDraw(NextStepText.group(reGroup.sourceGroup))
                : words.reFlyStripWhole(
                    NextStepText.group(reGroup.sourceGroup),
                  ),
            words.reFlyStripReason(reGroup.reason),
          ].join(' · ')
        : movedIn > 0
        ? words.reFlyStripIncludes(movedIn)
        : null;
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Wrap(
          key: const ValueKey('scoring-context-strip'),
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatusChip(
              icon: roundIcon,
              label: roundText,
              background: roundState == CompletenessState.partial
                  ? scheme.tertiaryContainer
                  : null,
              foreground: roundState == CompletenessState.partial
                  ? scheme.onTertiaryContainer
                  : scheme.onSurface,
            ),
            if (block != null)
              StatusChip(
                icon: Icons.lock,
                label: block.chip,
                background: scheme.inverseSurface,
                foreground: scheme.onInverseSurface,
              )
            else
              StatusChip(
                icon: Icons.lock_open,
                label: words.scoreOpenForEntry,
                foreground: scheme.onSurface,
              ),
            if (lockedScores > 0)
              StatusChip(
                key: const ValueKey('scoring-locked-scores'),
                icon: Icons.lock_outline,
                label: words.scoreLockedScoresChip(lockedScores),
                foreground: scheme.onSurface,
              ),
            if (reGroup != null) ReFlightStatusChip(status: reGroup.status),
            if (about != null)
              Row(
                key: const ValueKey('scoring-context-reflight'),
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.replay, size: 18),
                  const SizedBox(width: 6),
                  Flexible(child: Text(about)),
                ],
              ),
            if (dirty > 0)
              StatusChip(
                icon: Icons.edit_note,
                label: words.scoreUnsavedRows(dirty),
                background: scheme.tertiaryContainer,
                foreground: scheme.onTertiaryContainer,
              ),
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Text(
                words.scoringEnteredOfficialCount(
                  entered,
                  rows.length,
                  official,
                ),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: dirty > 0 ? colors.warn : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

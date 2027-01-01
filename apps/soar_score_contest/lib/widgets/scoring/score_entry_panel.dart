import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

import '../../services/scoring/row_save.dart';
import '../../services/scoring/score_check.dart';
import '../../services/scoring/score_entry_draft.dart';
import '../../services/scoring/scoring_page_data.dart';
import '../../services/scoring/scoring_row.dart';
import '../page_states/page_banner.dart';
import 'entry/score_entry_fields.dart';
import 'focus_step.dart';
import 'score_penalty_cards.dart';
import 'score_row_banners.dart';
import 'score_row_tile.dart';

/// The band under the active row: messages, the entry area's own part ([fields],
/// such as the landing choice), the penalties and Save row. What is typed on
/// the quick path stays in the row.
class ScoreEntryPanel extends StatelessWidget {
  const ScoreEntryPanel({
    super.key,
    required this.row,
    required this.draft,
    required this.save,
    required this.block,
    required this.fields,
    required this.theirs,
    required this.findings,
    required this.actions,
    required this.penaltyController,
    required this.penaltyNode,
    required this.cumulativePenaltyController,
    required this.cumulativePenaltyNode,
    required this.readOnly,
    required this.keyOf,
    this.flightPenalty = true,
    this.focusOrder = false,
  });

  /// Whether a flight can have a penalty of its own.
  final bool flightPenalty;

  final ScoringRow row;
  final ScoreEntryDraft draft;
  final RowSave save;
  final EntryBlock? block;
  final ScoreEntryFields fields;
  final Map<String, Object?>? theirs;
  final List<ScoreFinding> findings;
  final ScoreRowActions actions;
  final TextEditingController penaltyController;
  final FocusNode penaltyNode;
  final TextEditingController cumulativePenaltyController;
  final FocusNode cumulativePenaltyNode;
  final bool readOnly;
  final String Function(String name) keyOf;

  /// Draws the keyboard path numbers over the controls.
  final bool focusOrder;

  /// A failed, refused or stale save leaves a banner that Revert clears, even
  /// when the form still holds its starting values.
  bool get _hasSaveError => const {
    RowSaveKind.failed,
    RowSaveKind.refused,
    RowSaveKind.stale,
  }.contains(save.kind);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final words = AppLocalizations.of(context);
    final busy = save.isBusy;
    final enabled = !readOnly && !busy;
    final problems = draft.problems;
    final canSave =
        enabled &&
        problems.isEmpty &&
        (draft.isDirty || !row.isOfficial) &&
        (!draft.needsZeroConfirmation || draft.zeroConfirmed);
    final awaitingZeroConfirm =
        enabled &&
        problems.isEmpty &&
        (draft.isDirty || !row.isOfficial) &&
        draft.needsZeroConfirmation &&
        !draft.zeroConfirmed;
    final penalties = ScorePenaltyCards(
      fieldKey: ValueKey(keyOf('penalty')),
      focusOrder: focusOrder,
      controller: penaltyController,
      focusNode: penaltyNode,
      enabled: enabled,
      errorText: problems
          .where((p) => p.field == 'flight_penalty')
          .map((p) => p.message)
          .firstOrNull,
      onChanged: draft.setPenalty,
      onSubmitted: () {
        if (canSave) actions.onSave();
      },
      cumulativeController: cumulativePenaltyController,
      cumulativeFocusNode: cumulativePenaltyNode,
      cumulativeOnChanged: draft.setCumulativePenalty,
      cumulativeErrorText: problems
          .where((p) => p.field == 'cumulative_penalty')
          .map((p) => p.message)
          .firstOrNull,
      showFlight: flightPenalty,
      guidance: fields.penaltyGuidance(context),
    );
    final extraButtons = fields.buttons(context, enabled: enabled);
    final main = <Widget>[
      FocusStep(
        order: 10,
        badge: focusOrder ? '10 → next pilot 1' : null,
        enterPath: true,
        child: FilledButton.icon(
          key: ValueKey(keyOf('save')),
          onPressed: canSave
              ? actions.onSave
              : awaitingZeroConfirm && !fields.zeroAsked
              ? fields.askZero
              : null,
          icon: busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.save, size: 20),
          label: Text(busy ? words.scoreSaving : words.scoreSaveRow),
          style: FilledButton.styleFrom(minimumSize: const Size(0, 48)),
        ),
      ),
      const SizedBox(width: 8),
      FocusStep(
        order: 11,
        child: TextButton(
          key: ValueKey(keyOf('revert')),
          onPressed: enabled && (draft.canRevert || _hasSaveError)
              ? actions.onRevert
              : null,
          child: Text(words.scoreRevert),
        ),
      ),
    ];

    return Container(
      key: ValueKey(keyOf('band')),
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8, bottom: 4),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...fields.notes(context, enabled: enabled),
          for (final finding in findings)
            ScoreInlineNote(
              icon: finding.isInformation
                  ? Icons.info_outline
                  : Icons.fact_check_outlined,
              kind: finding.isInformation
                  ? PageBannerKind.neutral
                  : PageBannerKind.status,
              text: finding.textIn(words),
            ),
          if (draft.needsZeroConfirmation &&
              fields.zeroAsked &&
              !readOnly &&
              (draft.isDirty || !row.isOfficial))
            _zeroConfirm(context, enabled),
          if (save.kind != RowSaveKind.idle && !busy)
            ScoreSaveBanner(
              save: save,
              theirs: theirs,
              mine: draft.components,
              comparison: save.kind == RowSaveKind.stale
                  ? fields.comparison(
                      context,
                      mine: draft.components,
                      theirs: theirs,
                    )
                  : null,
              onRetry: save.promotion
                  ? actions.onRetryPromotion
                  : actions.onSave,
              onRefresh: actions.onRefresh,
              onKeepMine: actions.onKeepMine,
              onTakeTheirs: actions.onTakeTheirs,
            ),
          if (block != null)
            ScoreInlineNote(
              icon: Icons.lock_outline,
              kind: PageBannerKind.neutral,
              text: block!.message,
            ),
          if (row.retired)
            ScoreInlineNote(
              icon: Icons.person_off_outlined,
              kind: PageBannerKind.neutral,
              text: words.scoreRetiredFromRound(
                row.pilot.name,
                row.pilot.retiredAtRound!,
              ),
            ),
          if (fields.panelBesidePenalties)
            _beside(fields.panel(context, enabled: enabled), penalties)
          else ...[
            ...fields.panel(context, enabled: enabled),
            const SizedBox(height: 14),
            penalties,
          ],
          const SizedBox(height: 14),
          if (awaitingZeroConfirm && fields.zeroAsked)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                words.scoreSaveNeedsZeroConfirm,
                key: ValueKey(keyOf('save-needs-confirm')),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (extraButtons.isEmpty)
                  Row(mainAxisSize: MainAxisSize.min, children: main)
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final button in [...main, ...extraButtons])
                        if (button is! SizedBox) button,
                    ],
                  ),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Text(
                    fields.enterHint(words),
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The entry area's part and the penalties, side by side where both fit.
  Widget _beside(List<Widget> panel, Widget penalties) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: LayoutBuilder(
      builder: (context, box) {
        final part = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: panel,
        );
        return box.maxWidth >= 680
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: part),
                  const SizedBox(width: 12),
                  Expanded(flex: 2, child: penalties),
                ],
              )
            : Column(children: [part, const SizedBox(height: 12), penalties]);
      },
    ),
  );

  Widget _zeroConfirm(BuildContext context, bool enabled) {
    final words = AppLocalizations.of(context);
    if (draft.zeroConfirmed) {
      return ScoreInlineNote(
        icon: Icons.check_circle_outline,
        kind: PageBannerKind.success,
        text: words.scoreZeroConfirmed,
      );
    }
    return ScoreInlineNote(
      icon: Icons.help_outline,
      kind: PageBannerKind.status,
      text: fields.zeroReason(words),
      actionLabel: words.scoreConfirmZero,
      onAction: enabled ? draft.confirmZero : null,
      actionKey: ValueKey(keyOf('confirm-zero')),
    );
  }
}

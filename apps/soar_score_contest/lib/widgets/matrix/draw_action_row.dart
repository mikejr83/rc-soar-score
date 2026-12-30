import 'package:material_ui/material_ui.dart';
import 'package:soar_score_api/soar_score_api.dart';

import '../../l10n/app_localizations.dart';
import '../../services/configuration/draw_readiness.dart';
import '../../services/matrix/matrix_rounds_plan.dart';

/// The `Draw matrix` button, always visible, with the reason it is off beside
/// it (icon, one sentence and a link to the fix). While a draw runs the
/// button shows progress and ignores taps, and a progress bar with a Cancel
/// button appears below.
class DrawActionRow extends StatelessWidget {
  const DrawActionRow({
    super.key,
    required this.busy,
    required this.blocker,
    required this.onDraw,
    required this.onFix,
    this.reloadReason,
    this.progress,
    this.cancelling = false,
    this.cancelFailed = false,
    this.onCancel,
    this.intent,
    this.tasksReason,
    this.firstMissingTask,
    this.onGoToTask,
    this.waiting = false,
  });

  final bool busy;

  /// Names the button for adding or redrawing rounds; `null` for the first
  /// draw.
  final MatrixIntent? intent;
  final DrawBlocker? blocker;
  final VoidCallback onDraw;
  final void Function(BlockerFix fix) onFix;

  /// What the server reported about the running draw, or `null` before its
  /// first report.
  final DrawStatusDto? progress;

  /// Whether Cancel was pressed and the draw has not stopped yet.
  final bool cancelling;

  /// Cancel did not reach the server; it can be pressed again.
  final bool cancelFailed;

  /// Cancels the running draw.
  final VoidCallback? onCancel;

  /// Shown instead of a blocker after a conflict, until the page reloads.
  final String? reloadReason;

  /// Which rounds to draw still need a task, or `null` when none does, and
  /// the way to the first of them.
  final String? tasksReason;
  final int? firstMissingTask;
  final VoidCallback? onGoToTask;

  /// Whether something else than a draw is running, so the button is off.
  final bool waiting;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reasonText = reloadReason ?? blocker?.text ?? tasksReason;
    final disabled = reasonText != null || waiting;
    final forTask = reloadReason == null && blocker == null;
    final l10n = AppLocalizations.of(context);
    final buttons = Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FilledButton.icon(
          key: const ValueKey('draw-button'),
          onPressed: disabled || busy ? null : onDraw,
          icon: busy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.grid_view, size: 18),
          label: Text(switch (intent) {
            MatrixIntent.addRounds =>
              busy ? l10n.matrixAddActionBusy : l10n.matrixAddAction,
            MatrixIntent.redraw =>
              busy ? l10n.matrixRedrawActionBusy : l10n.matrixRedrawAction,
            null => busy ? l10n.matrixDrawActionBusy : l10n.matrixDrawAction,
          }),
        ),
        if (reasonText != null)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Semantics(
              container: true,
              liveRegion: true,
              child: DecoratedBox(
                key: const ValueKey('draw-reason'),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 8, 6),
                  child: Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Icon(
                        reloadReason != null
                            ? Icons.sync_problem
                            : blocker?.icon ?? Icons.assignment_late_outlined,
                        size: 20,
                        color: scheme.onSurfaceVariant,
                      ),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 360),
                        child: Text(reasonText),
                      ),
                      if (forTask && firstMissingTask != null)
                        TextButton.icon(
                          key: const ValueKey('go-to-task'),
                          style: TextButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          onPressed: onGoToTask,
                          icon: const Icon(Icons.arrow_upward, size: 16),
                          label: Text(
                            l10n.matrixTasksGoToRound(firstMissingTask!),
                          ),
                        ),
                      if (reloadReason == null && blocker?.fix != null)
                        TextButton.icon(
                          onPressed: () => onFix(blocker!.fix!),
                          iconAlignment: IconAlignment.end,
                          icon: const Icon(Icons.open_in_new, size: 16),
                          label: Text(blocker!.linkLabel ?? l10n.matrixOpen),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    if (!busy) {
      return buttons;
    }
    final percent = progress?.percent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        buttons,
        Semantics(
          liveRegion: true,
          child: Text(
            progress == null
                ? l10n.drawProgressStarting
                : l10n.drawProgress(
                    progress!.percent,
                    progress!.seed,
                    progress!.seedCount,
                  ),
            key: const ValueKey('draw-progress-text'),
            style: theme.textTheme.bodyMedium,
          ),
        ),
        LinearProgressIndicator(
          key: const ValueKey('draw-progress-bar'),
          value: percent == null ? null : percent / 100,
        ),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OutlinedButton(
              key: const ValueKey('cancel-draw'),
              onPressed: cancelling ? null : onCancel,
              child: Text(
                cancelling ? l10n.drawCancelling : l10n.drawCancelButton,
              ),
            ),
            Text(
              cancelFailed ? l10n.drawCancelFailed : l10n.drawRunningNote,
              key: cancelFailed ? const ValueKey('draw-cancel-failed') : null,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: cancelFailed ? scheme.error : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

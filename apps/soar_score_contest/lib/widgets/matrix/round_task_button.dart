import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/tasks/round_task_text.dart';
import '../tasks/task_letter_badge.dart';
import '../tasks/task_note.dart';

/// The task of a round in its column heading. Pressing it shows what the task
/// asks for and lets the director change it.
class RoundTaskButton extends StatelessWidget {
  const RoundTaskButton({
    super.key,
    required this.round,
    required this.task,
    required this.fixed,
    required this.onPressed,
  });

  final int round;

  /// The round's task, or `null` when it has none yet.
  final F3kTask? task;

  /// Whether the task can't be changed now.
  final bool fixed;
  final VoidCallback onPressed;

  /// The height it needs in the heading, for text at its normal size.
  static const double height = 72;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final task = this.task;
    final title = task == null ? l10n.roundTaskNeeded : taskTitle(l10n, task);
    final warning = TaskNote.warningColor(context);
    return Tooltip(
      message: title,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: task == null
            ? l10n.roundTaskOpenMissing(round)
            : fixed
            ? l10n.roundTaskOpenFixed(round, title, taskTimeSpoken(l10n, task))
            : l10n.roundTaskOpen(round, title, taskTimeSpoken(l10n, task)),
        onTap: onPressed,
        excludeSemantics: true,
        child: Material(
          color: scheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: task == null
                ? BorderSide(color: warning, width: 2)
                : BorderSide(color: scheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('round-task-$round'),
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                spacing: 8,
                children: [
                  TaskLetterBadge(letter: task?.letter, size: 32, muted: fixed),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 13,
                            height: 1.2,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (task != null)
                          Text(
                            taskTime(l10n, task),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.2,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    fixed
                        ? Icons.lock_outline
                        : task == null
                        ? Icons.warning_amber
                        : Icons.edit_outlined,
                    size: 16,
                    color: task == null && !fixed
                        ? warning
                        : scheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

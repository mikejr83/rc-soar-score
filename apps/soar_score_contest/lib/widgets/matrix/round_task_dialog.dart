import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/tasks/round_task_text.dart';
import '../tasks/task_letter_badge.dart';

/// Shows the task of [round] with what it asks for. Returns whether the
/// director wants to change it.
///
/// [block] says why the contest's tasks can't change; [scored] that this
/// round's can't, because it has a score.
Future<bool> showRoundTaskDialog(
  BuildContext context, {
  required int round,
  required F3kTask? task,
  required bool scored,
  String? block,
}) async {
  final change = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      final theme = Theme.of(context);
      final scheme = theme.colorScheme;
      final fixed = scored || block != null;
      return AlertDialog(
        key: const ValueKey('round-task-dialog'),
        title: Text(l10n.taskRound(round)),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                Row(
                  spacing: 12,
                  children: [
                    TaskLetterBadge(letter: task?.letter, muted: fixed),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task == null
                                ? l10n.roundTaskNeeded
                                : taskTitle(l10n, task),
                            style: theme.textTheme.titleMedium,
                          ),
                          if (task != null)
                            Text(
                              taskTimeSpoken(l10n, task),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (task != null) Text(taskDescription(l10n, task)),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      Icon(
                        fixed ? Icons.lock_outline : Icons.info_outline,
                        size: 20,
                        color: scheme.onSurfaceVariant,
                      ),
                      Expanded(
                        child: Text(
                          block ??
                              (scored
                                  ? '${l10n.taskFixed}. '
                                        '${l10n.roundTaskFixedBody(round)}'
                                  : l10n.roundTaskChangeNote),
                          key: const ValueKey('round-task-note'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            autofocus: fixed,
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.roundTaskClose),
          ),
          if (!fixed)
            FilledButton(
              key: const ValueKey('change-round-task'),
              style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
              autofocus: true,
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(l10n.roundTaskChangeButton),
            ),
        ],
      );
    },
  );
  return change ?? false;
}

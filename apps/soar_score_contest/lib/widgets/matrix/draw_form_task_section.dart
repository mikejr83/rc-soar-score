import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/matrix/draw_form_tasks.dart';
import '../../services/matrix/matrix_rounds_plan.dart';
import '../tasks/task_list_editor.dart';
import 'task_lines.dart';

/// The tasks of the rounds a draw form draws (F3K only): what goes when there
/// are fewer rounds, the task list, and before the first draw a button that
/// saves the tasks without drawing.
class DrawFormTaskSection extends StatelessWidget {
  const DrawFormTaskSection({
    super.key,
    required this.tasks,
    required this.fixedRounds,
    required this.hasSaved,
    required this.showErrors,
    required this.onChanged,
    required this.editorKey,
    this.intent,
    this.onSave,
    this.saving = false,
  });

  final DrawFormTasks tasks;
  final Set<int> fixedRounds;

  /// Whether the contest has any stored task.
  final bool hasSaved;
  final bool showErrors;
  final ValueChanged<Map<int, F3kTask>> onChanged;

  /// Reaches the list, to move focus to a round.
  final GlobalKey<TaskListEditorState> editorKey;
  final MatrixIntent? intent;

  /// Saves the tasks without drawing; `null` turns the button off.
  final VoidCallback? onSave;
  final bool saving;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(switch (intent) {
          null => l10n.matrixTasksIntroDraw,
          MatrixIntent.addRounds => l10n.matrixTasksIntroAdd,
          MatrixIntent.redraw => l10n.matrixTasksIntroRedraw,
        }, style: muted),
        if (tasks.removed.isNotEmpty)
          Semantics(
            container: true,
            liveRegion: true,
            child: Container(
              key: const ValueKey('removed-tasks'),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  Icon(
                    Icons.warning_amber,
                    size: 20,
                    color: scheme.onTertiaryContainer,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 6,
                      children: [
                        Text(
                          intent == null
                              ? l10n.matrixTasksRemovedDraw(
                                  tasks.removed.length,
                                )
                              : l10n.matrixTasksRemovedRedraw(
                                  tasks.removed.length,
                                ),
                          style: TextStyle(
                            color: scheme.onTertiaryContainer,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        TaskLines(
                          tasks: tasks.removed,
                          color: scheme.onTertiaryContainer,
                        ),
                        Text(
                          l10n.matrixTasksRemovedHint,
                          style: TextStyle(color: scheme.onTertiaryContainer),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: tasks.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(l10n.matrixTasksNeedRounds, style: muted),
                  )
                : TaskListEditor(
                    key: editorKey,
                    firstRound: tasks.firstRound,
                    rounds: tasks.lastRound,
                    tasks: tasks.tasks,
                    fixedRounds: fixedRounds,
                    showErrors: showErrors,
                    onChanged: onChanged,
                  ),
          ),
        ),
        if (intent == null)
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                key: const ValueKey('save-tasks'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(48, 48),
                ),
                onPressed: tasks.dirty && !tasks.isEmpty ? onSave : null,
                icon: saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined, size: 18),
                label: Text(
                  saving ? l10n.matrixTasksSaving : l10n.matrixTasksSave,
                ),
              ),
              if (tasks.dirty || hasSaved)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    Icon(
                      tasks.dirty ? Icons.edit_note : Icons.check,
                      size: 20,
                      color: scheme.onSurfaceVariant,
                    ),
                    Flexible(
                      child: Text(
                        tasks.dirty
                            ? l10n.matrixTasksUnsaved
                            : l10n.matrixTasksStored,
                        key: const ValueKey('tasks-saved-state'),
                        style: muted,
                      ),
                    ),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

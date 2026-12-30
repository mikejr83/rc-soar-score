import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../services/new_contest/contest_draft.dart';
import '../../services/new_contest/draft_tasks.dart';
import '../tasks/task_list_editor.dart';
import '../tasks/task_note.dart';

/// Step 7 for a discipline whose rounds have tasks: the task of each round
/// planned in Draw options.
class TasksStep extends StatelessWidget {
  const TasksStep({
    super.key,
    required this.draft,
    required this.onChanged,
    required this.showErrors,
    this.editorKey,
  });

  final ContestDraft draft;
  final ValueChanged<ContestDraft> onChanged;

  /// Whether rounds without a task are errors, after trying to continue.
  final bool showErrors;

  /// Reaches the editor, to move focus to a round.
  final GlobalKey<TaskListEditorState>? editorKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      container: true,
      label: l10n.wizardStepTasks,
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 1,
        clipBehavior: Clip.antiAlias,
        child: draft.taskRounds == 0
            ? Padding(
                padding: const EdgeInsets.all(20),
                child: TaskNote.error(l10n.wizardTasksNeedRounds),
              )
            : TaskListEditor(
                key: editorKey,
                rounds: draft.taskRounds,
                tasks: draft.tasksInEffect,
                showErrors: showErrors,
                onChanged: (tasks) => onChanged(draft.withTasks(tasks)),
              ),
      ),
    );
  }
}

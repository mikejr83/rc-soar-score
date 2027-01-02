import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart' show F3kTask;

import '../../l10n/app_localizations.dart';
import '../../services/task_text.dart';
import '../status_chip.dart';

/// Opens the description of [task] over the page. Completes when it closes.
Future<void> showTaskSheet(BuildContext context, F3kTask task) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => TaskSheet(task: task),
    );

/// What a task asks for, in two to four sentences.
class TaskSheet extends StatelessWidget {
  const TaskSheet({required this.task, super.key});

  final F3kTask task;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Semantics(
                    header: true,
                    child: Text(
                      taskTitle(l10n, task),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontSize: 22,
                      ),
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.taskSheetClose,
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          if (isFlyOffTask(task)) ...[
            const SizedBox(height: 8),
            const FlyOffChip(),
          ],
          const SizedBox(height: 10),
          Text(
            taskDescription(l10n, task),
            style: theme.textTheme.bodyLarge?.copyWith(
              fontSize: 17,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Marks a task that is meant for fly-off rounds.
class FlyOffChip extends StatelessWidget {
  const FlyOffChip({super.key});

  @override
  Widget build(BuildContext context) => StatusChip(
    label: AppLocalizations.of(context).taskForFlyOffs,
    icon: Icons.emoji_events_outlined,
    style: StatusChipStyle.tonal,
  );
}

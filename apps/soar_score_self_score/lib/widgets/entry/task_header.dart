import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/round_task.dart';
import '../../services/task_text.dart';
import '../tasks/task_name_button.dart';

/// Above the attempts: which ones to type and in what order, the task, the
/// most each can score and the working time.
///
/// The app never sees the other attempts, so the instruction is what keeps a
/// wrong one from being typed.
class TaskHeader extends StatelessWidget {
  const TaskHeader({
    required this.task,
    required this.showInstruction,
    required this.onDescribe,
    super.key,
  });

  /// A task this build knows.
  final RoundTask task;

  /// False once there is nothing to type.
  final bool showInstruction;
  final VoidCallback onDescribe;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final rules = task.rules!;
    final working = rules.definition.workingTimeSeconds;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 14,
      color: scheme.onSurfaceVariant,
    );
    Widget fact(String label, String value) => Text.rich(
      TextSpan(
        text: '$label ',
        children: [
          TextSpan(
            text: value,
            style: TextStyle(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
      style: muted,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showInstruction)
              Text(
                taskInstruction(l10n, rules),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontSize: 19,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                ),
              ),
            // Opening the description leaves the field being typed in alone.
            TextFieldTapRegion(
              child: Align(
                alignment: Alignment.centerLeft,
                child: TaskNameButton(task: task, onPressed: onDescribe),
              ),
            ),
            Wrap(
              spacing: 20,
              runSpacing: 2,
              children: [
                fact(
                  rules.attemptCount == 1
                      ? l10n.taskMostOne
                      : l10n.taskMostEach,
                  taskMost(l10n, rules),
                ),
                if (working == null)
                  Text(l10n.taskWorkingTimeNone, style: muted)
                else
                  fact(l10n.taskWorkingTime, wholeClock(working)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

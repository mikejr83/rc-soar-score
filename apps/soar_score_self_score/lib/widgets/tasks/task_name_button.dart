import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/round_task.dart';
import '../../services/task_text.dart';
import 'task_sheet.dart';

/// A round's task by name. Tapping it opens what the task asks for.
///
/// A task this build does not know shows the server's name and opens nothing.
class TaskNameButton extends StatelessWidget {
  const TaskNameButton({
    required this.task,
    this.short = false,
    this.onPressed,
    super.key,
  });

  final RoundTask task;

  /// Only the letter, where there is little room.
  final bool short;

  /// Replaces opening the description, for a page that has to do more.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final style = theme.textTheme.bodyLarge?.copyWith(
      fontSize: short ? 15 : 16,
      fontWeight: FontWeight.w600,
    );
    final rules = task.rules;
    if (rules == null) {
      return ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Align(
          alignment: Alignment.centerLeft,
          widthFactor: 1,
          heightFactor: 1,
          child: Text(task.name, style: style),
        ),
      );
    }
    final title = taskTitle(l10n, rules);
    final button = Semantics(
      // A button of its own, also inside a card that is read as one.
      container: true,
      button: true,
      label: l10n.taskAbout(short ? rules.letter : title),
      excludeSemantics: true,
      onTap: onPressed ?? () => showTaskSheet(context, rules),
      child: TextButton(
        style: TextButton.styleFrom(
          foregroundColor: scheme.onSurface,
          minimumSize: const Size(44, 44),
          padding: EdgeInsets.symmetric(horizontal: short ? 8 : 0),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onPressed: onPressed ?? () => showTaskSheet(context, rules),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                short ? l10n.taskShort(rules.letter) : title,
                style: style,
              ),
            ),
            SizedBox(width: short ? 6 : 8),
            Icon(Icons.info_outline, size: 20, color: scheme.primary),
          ],
        ),
      ),
    );
    return short || !isFlyOffTask(rules)
        ? button
        : Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [button, const FlyOffChip()],
          );
  }
}

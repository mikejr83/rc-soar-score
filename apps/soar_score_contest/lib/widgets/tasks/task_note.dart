import 'package:material_ui/material_ui.dart';
import 'package:soar_score_ui/soar_score_ui.dart';

/// A short line with an icon: a warning or error about a round's task. The
/// icon and the words carry the meaning, not the colour alone.
class TaskNote extends StatelessWidget {
  const TaskNote.warning(this.text, {super.key}) : error = false;
  const TaskNote.error(this.text, {super.key}) : error = true;

  final String text;
  final bool error;

  /// The colour that marks a warning in the current theme.
  static Color warningColor(BuildContext context) => AppStatusColors.getWarning(
    Theme.of(context).brightness == Brightness.dark,
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = error ? theme.colorScheme.error : warningColor(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(error ? Icons.error : Icons.warning_amber, size: 20, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: error ? color : null,
              fontWeight: error ? FontWeight.w500 : null,
            ),
          ),
        ),
      ],
    );
  }
}

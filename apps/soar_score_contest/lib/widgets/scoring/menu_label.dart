import 'package:material_ui/material_ui.dart';

/// A menu entry's label, with the reason it is off under it.
class MenuLabel extends StatelessWidget {
  const MenuLabel({
    super.key,
    required this.label,
    this.note,
    this.noteKey,
    this.locked = false,
  });

  final String label;
  final String? note;
  final Key? noteKey;

  /// Shows a lock beside the note instead of the information sign.
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final note = this.note;
    if (note == null) return Text(label);
    final color = theme.colorScheme.onSurfaceVariant;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              locked ? Icons.lock_outline : Icons.info_outline,
              size: 16,
              color: color,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                note,
                key: noteKey,
                style: theme.textTheme.bodySmall?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

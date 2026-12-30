import 'package:material_ui/material_ui.dart';

/// The letter of a task in a rounded square, or a question mark for a round
/// without one. Decoration only: the task's title next to it says the same.
class TaskLetterBadge extends StatelessWidget {
  const TaskLetterBadge({
    super.key,
    required this.letter,
    this.size = 40,
    this.muted = false,
  });

  final String? letter;
  final double size;

  /// Drawn quietly, for a task that can't be changed.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final letter = this.letter;
    final (background, foreground) = letter == null
        ? (Colors.transparent, scheme.onSurfaceVariant)
        : muted
        ? (scheme.surfaceContainerHighest, scheme.onSurface)
        : (scheme.primary, scheme.onPrimary);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(size / 4),
          border: letter == null ? Border.all(color: scheme.outline) : null,
        ),
        child: FittedBox(
          child: Text(
            letter ?? '?',
            style: theme.textTheme.titleMedium?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

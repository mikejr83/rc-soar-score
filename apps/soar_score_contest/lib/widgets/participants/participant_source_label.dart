import 'package:material_ui/material_ui.dart';

/// A compact Local/Remote chip for a participant row: the icon and label the
/// caller passes (the text comes from the caller's localizations, not from
/// here).
class ParticipantSourceLabel extends StatelessWidget {
  const ParticipantSourceLabel({
    super.key,
    required this.icon,
    required this.label,
  });

  final IconData icon;

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ClipRect(
      child: Container(
        height: 24,
        padding: const EdgeInsetsDirectional.only(start: 8, end: 10),
        decoration: BoxDecoration(
          color: scheme.tertiaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: scheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

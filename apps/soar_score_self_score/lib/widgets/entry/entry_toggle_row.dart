import 'package:material_ui/material_ui.dart';

import 'changed_label.dart';

/// One on/off flag of the entry form, with an optional explanation.
class EntryToggleRow extends StatelessWidget {
  const EntryToggleRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.hint,
    this.changed = false,
    super.key,
  });

  final String label;
  final String? hint;
  final bool value;

  /// Marks the value as different from the score as entered (a review
  /// request).
  final bool changed;

  /// Null makes the row read-only.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        minTileHeight: 56,
        title: ChangedLabel(
          label: label,
          changed: changed,
          style: theme.textTheme.bodyLarge,
        ),
        subtitle: hint == null
            ? null
            : Text(
                hint!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}

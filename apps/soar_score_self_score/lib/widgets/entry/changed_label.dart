import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../status_chip.dart';

/// A field label that says, with an icon and a word as well as its semantics,
/// when the value differs from the score as entered (a review request).
class ChangedLabel extends StatelessWidget {
  const ChangedLabel({
    required this.label,
    required this.changed,
    this.style,
    super.key,
  });

  final String label;
  final bool changed;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    if (!changed) return Text(label, style: style);
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.reviewChangedSemantics(label),
      excludeSemantics: true,
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [
          Text(label, style: style),
          StatusChip(
            label: l10n.reviewChangedMarker,
            icon: Icons.edit_outlined,
            style: StatusChipStyle.tonal,
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Asks, above Submit, whether a score of zero is meant. Submit itself is the
/// yes; this card has the way back.
class ZeroConfirmation extends StatelessWidget {
  const ZeroConfirmation({
    required this.question,
    required this.onBack,
    super.key,
  });

  final String question;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: scheme.onSurface, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.block, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    question,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
                foregroundColor: scheme.onSurface,
                side: BorderSide(color: scheme.onSurface, width: 1.5),
              ),
              onPressed: onBack,
              child: Text(AppLocalizations.of(context).scoreZeroBack),
            ),
          ],
        ),
      ),
    );
  }
}

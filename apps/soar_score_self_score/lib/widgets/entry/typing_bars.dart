import 'package:material_ui/material_ui.dart';

/// What stays in reach while a field is typed in and the keyboard covers half
/// the page. An entry area fills it in; the form shows it.
class TypingAid {
  const TypingAid({
    required this.instruction,
    required this.about,
    required this.status,
    required this.hasError,
    required this.nextLabel,
    required this.nextSemantics,
    required this.nextIcon,
    required this.onNext,
  });

  final String instruction;

  /// Opens more about what to type.
  final Widget about;

  /// How the score stands.
  final String status;

  /// [status] says what is wrong.
  final bool hasError;
  final String nextLabel;
  final String nextSemantics;
  final IconData nextIcon;

  /// Goes on to the next field. It never submits.
  final VoidCallback onNext;
}

/// The instruction, pinned under the app bar.
class TypingStrip extends StatelessWidget {
  const TypingStrip(this.aid, {super.key});

  final TypingAid aid;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return TextFieldTapRegion(
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                aid.instruction,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 8),
            aid.about,
          ],
        ),
      ),
    );
  }
}

/// The score so far and the way to the next field, above the keyboard.
class TypingBar extends StatelessWidget {
  const TypingBar(this.aid, {super.key});

  final TypingAid aid;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return TextFieldTapRegion(
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        child: Row(
          children: [
            if (aid.hasError) ...[
              Icon(Icons.error_outline, size: 20, color: scheme.error),
              const SizedBox(width: 6),
            ],
            Expanded(
              child: Text(
                aid.status,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 15,
                  height: 1.25,
                  fontWeight: FontWeight.w600,
                  color: aid.hasError ? scheme.error : scheme.onSurface,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Semantics(
              container: true,
              button: true,
              label: aid.nextSemantics,
              excludeSemantics: true,
              onTap: aid.onNext,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(148, 48),
                  foregroundColor: scheme.onSurface,
                  side: BorderSide(color: scheme.onSurface, width: 1.5),
                  textStyle: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onPressed: aid.onNext,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(aid.nextLabel),
                    const SizedBox(width: 6),
                    Icon(aid.nextIcon, size: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

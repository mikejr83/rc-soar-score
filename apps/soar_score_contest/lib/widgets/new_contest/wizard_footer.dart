import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Why the primary action can't run yet, with a way to fix it.
class WizardBlockedReason {
  const WizardBlockedReason({
    required this.text,
    this.fixLabel,
    this.onFix,
    this.waiting = false,
  });

  final String text;
  final String? fixLabel;
  final VoidCallback? onFix;

  /// True when nothing is wrong and the action only has to wait.
  final bool waiting;
}

/// The bar under the wizard content: Back, and the step's one primary
/// action.
///
/// A blocked primary action stays focusable so keyboard and screen-reader
/// users reach it; it reads as disabled and its [WizardBlockedReason] is
/// shown beside it and linked as its hint.
class WizardFooter extends StatelessWidget {
  const WizardFooter({
    super.key,
    required this.primaryLabel,
    required this.onPrimary,
    this.onBack,
    this.blocked,
    this.showArrow = true,
    this.busy = false,
    this.backLabel,
    this.backIcon = Icons.arrow_back,
    this.note,
    this.leadingIcon,
    this.sidePadding = 32,
    this.secondaryLabel,
    this.onSecondary,
  });

  /// An outlined button before the primary one, shown when both are given.
  /// It is off while the primary action is blocked or running.
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  final String primaryLabel;
  final VoidCallback onPrimary;

  /// `null` hides Back (the first step).
  final VoidCallback? onBack;

  /// Set while the primary action is unavailable.
  final WizardBlockedReason? blocked;

  final bool showArrow;

  /// The words and icon of the back action; Back when not given.
  final String? backLabel;
  final IconData? backIcon;

  /// Words before the primary action, such as what it will act on.
  final String? note;

  /// An icon before the primary label.
  final IconData? leadingIcon;

  final double sidePadding;

  /// While the primary action runs: a spinner, and neither button reacts
  /// (a second press can't submit twice).
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final blocked = this.blocked;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: sidePadding, vertical: 12),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          if (onBack != null)
            TextButton.icon(
              key: const ValueKey('wizard-back'),
              onPressed: busy ? null : onBack,
              icon: backIcon == null ? null : Icon(backIcon, size: 18),
              label: Text(backLabel ?? l10n.wizardBack),
            )
          else
            const SizedBox.shrink(),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (note != null)
                Text(
                  note!,
                  key: const ValueKey('wizard-note'),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              if (blocked != null) ...[
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      blocked.waiting ? Icons.hourglass_top : Icons.error,
                      size: 20,
                      color: blocked.waiting
                          ? scheme.onSurfaceVariant
                          : scheme.error,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        blocked.text,
                        key: const ValueKey('wizard-blocked-reason'),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
                if (blocked.fixLabel != null && blocked.onFix != null)
                  TextButton(
                    key: const ValueKey('wizard-fix'),
                    onPressed: blocked.onFix,
                    child: Text(blocked.fixLabel!),
                  ),
              ],
              if (secondaryLabel != null && onSecondary != null)
                OutlinedButton(
                  key: const ValueKey('wizard-secondary'),
                  onPressed: blocked == null && !busy ? onSecondary : null,
                  child: Text(secondaryLabel!),
                ),
              Semantics(
                enabled: blocked == null && !busy,
                hint: blocked?.text,
                liveRegion: busy,
                child: FilledButton(
                  key: const ValueKey('wizard-primary'),
                  style: blocked == null
                      ? null
                      : FilledButton.styleFrom(
                          backgroundColor: scheme.onSurface.withValues(
                            alpha: 0.12,
                          ),
                          foregroundColor: scheme.onSurface.withValues(
                            alpha: 0.38,
                          ),
                          overlayColor: Colors.transparent,
                          enabledMouseCursor: SystemMouseCursors.forbidden,
                        ),
                  onPressed: blocked == null && !busy ? onPrimary : () {},
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (busy) ...[
                        SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: scheme.onPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ] else if (leadingIcon != null) ...[
                        Icon(leadingIcon, size: 18),
                        const SizedBox(width: 8),
                      ],
                      Text(primaryLabel),
                      if (showArrow) ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward, size: 18),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

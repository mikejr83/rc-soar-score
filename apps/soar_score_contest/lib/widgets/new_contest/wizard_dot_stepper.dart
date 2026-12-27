import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'wizard_step_indicator.dart';
import 'wizard_step_status.dart';

/// The horizontal step markers above the wizard content on narrow windows.
/// The content header names the current step; each marker carries the full
/// step name and state as its tooltip and accessible label.
class WizardDotStepper extends StatelessWidget {
  const WizardDotStepper({
    super.key,
    required this.steps,
    required this.onSelect,
    this.caption,
  });

  final List<WizardStepEntry> steps;
  final ValueChanged<int> onSelect;

  /// Words under the markers, naming the current step.
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final caption = this.caption;
    return Semantics(
      container: true,
      label: l10n.wizardStepListLabel,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                for (final step in steps) ...[
                  _Dot(step: step, total: steps.length, onSelect: onSelect),
                  if (step.number < steps.length)
                    Expanded(
                      child: Container(
                        height: 2,
                        constraints: const BoxConstraints(minWidth: 6),
                        color: step.status == WizardStepStatus.complete
                            ? scheme.primary
                            : scheme.outlineVariant,
                      ),
                    ),
                ],
              ],
            ),
            if (caption != null) ...[
              const SizedBox(height: 6),
              // Each marker already says this.
              ExcludeSemantics(
                child: Text(
                  caption,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.step, required this.total, required this.onSelect});

  final WizardStepEntry step;
  final int total;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final status = step.status;
    final enabled = !step.isLocked && !status.isCurrent;
    final label = step.semanticLabel(l10n, total);
    return Semantics(
      button: true,
      enabled: !step.isLocked,
      selected: status.isCurrent,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: Material(
          color: status.isCurrent
              ? scheme.secondaryContainer
              : Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: ValueKey('wizard-dot-${step.number}'),
            onTap: enabled ? () => onSelect(step.number) : null,
            child: SizedBox.square(
              dimension: 44,
              child: Center(
                child: WizardStepIndicator(number: step.number, status: status),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

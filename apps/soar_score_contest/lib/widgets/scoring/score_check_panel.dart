import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../services/scoring/score_check.dart';
import '../matrix/matrix_colors.dart';

/// The result of a Score check: findings grouped by pilot, each jumping to
/// its field, or a clean result.
class ScoreCheckPanel extends StatelessWidget {
  const ScoreCheckPanel({
    super.key,
    required this.result,
    required this.onJump,
    required this.onClose,
  });

  final ScoreCheckResult result;
  final void Function(ScoreFinding finding) onJump;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final colors = MatrixColors.of(context);
    final clean = result.isClean;
    // Information asks for nothing, so it doesn't look like a warning.
    final informs = result.information > 0;
    final quiet = !clean && result.toResolve == 0;
    final outline = theme.colorScheme.outline;
    final byPilot = <String, List<ScoreFinding>>{};
    for (final finding in result.findings) {
      byPilot.putIfAbsent(finding.pilot, () => []).add(finding);
    }
    return Container(
      key: const ValueKey('score-check-panel'),
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(
          color: clean
              ? colors.success
              : quiet
              ? outline
              : colors.warn,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                clean
                    ? Icons.check_circle
                    : quiet
                    ? Icons.info_outline
                    : Icons.fact_check_outlined,
                color: clean
                    ? colors.success
                    : quiet
                    ? theme.colorScheme.onSurfaceVariant
                    : colors.warn,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  clean
                      ? l10n.scoreCheckClean(result.checked)
                      : informs
                      ? l10n.scoreCheckSummary(
                          result.toResolve,
                          result.information,
                        )
                      : l10n.scoreCheckFindings(
                          result.findings.length,
                          byPilot.length,
                          result.checked,
                        ),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              TextButton(onPressed: onClose, child: Text(l10n.scoreCheckClose)),
            ],
          ),
          if (informs)
            Text(
              l10n.scoreCheckInformationNote,
              style: theme.textTheme.bodySmall,
            ),
          for (final entry in byPilot.entries) ...[
            const SizedBox(height: 8),
            Text(entry.key, style: theme.textTheme.labelLarge),
            for (final finding in entry.value)
              ListTile(
                key: ValueKey('finding-${finding.rowKey}-${finding.field}'),
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  finding.isInformation
                      ? Icons.info_outline
                      : Icons.arrow_forward,
                ),
                title: Text(
                  finding.isInformation
                      ? '${l10n.scoreCheckInformation}: '
                            '${finding.textIn(l10n)}'
                      : finding.message,
                ),
                onTap: () => onJump(finding),
              ),
          ],
        ],
      ),
    );
  }
}

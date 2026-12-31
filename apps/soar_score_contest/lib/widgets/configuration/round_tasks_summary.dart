import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/configuration/configuration_data.dart';
import '../matrix/task_lines.dart';
import '../page_states/page_banner.dart';

/// The task of each round, read-only: they are chosen on the Matrix page,
/// which the link opens. Shown only when the discipline has round tasks.
class RoundTasksSummary extends StatelessWidget {
  const RoundTasksSummary({
    super.key,
    required this.data,
    required this.onGoToMatrix,
    required this.onRemoveBeyondLimit,
  });

  final ConfigurationData data;
  final VoidCallback onGoToMatrix;

  /// Removes the tasks stored for rounds that can't have one.
  final VoidCallback onRemoveBeyondLimit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final scheme = theme.colorScheme;
    final tasks = data.roundTasks;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(height: 1, color: scheme.outlineVariant),
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text(
              l10n.configTasksTitle,
              style: theme.textTheme.titleSmall,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.configTasksHelp,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          if (data.tasksBeyondLimit > 0 && !data.readOnly) ...[
            PageBanner(
              key: const ValueKey('config-tasks-beyond'),
              kind: PageBannerKind.alert,
              shape: PageBannerShape.card,
              icon: Icons.error_outline,
              title: l10n.configTasksBeyondTitle(f3kMaximumRounds),
              text: l10n.configTasksBeyondText(data.tasksBeyondLimit),
              actions: [
                PageBannerAction(
                  l10n.configTasksBeyondRemove,
                  onRemoveBeyondLimit,
                  key: const ValueKey('config-tasks-beyond-remove'),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          if (tasks.isEmpty)
            Text(l10n.configTasksNone, style: theme.textTheme.bodyMedium)
          else
            TaskLines(tasks: tasks),
          const SizedBox(height: 8),
          TextButton.icon(
            key: const ValueKey('config-tasks-matrix'),
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              tapTargetSize: MaterialTapTargetSize.padded,
            ),
            onPressed: onGoToMatrix,
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.arrow_forward, size: 18),
            // A locked or completed contest has nothing to change.
            label: Text(
              data.readOnly ? l10n.configGoToMatrix : l10n.configTasksChange,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/matrix/matrix_page_data.dart';
import '../../services/matrix/matrix_rounds_plan.dart';
import 'round_span.dart';
import 'task_lines.dart';

/// The confirmation before a draw: the only dialog on the page. It names the
/// pilots, rounds, groups and configuration revision, and says the matrix
/// can't be undone. It lists the [tasks] of the rounds and the tasks that are
/// [removed], when there are any. Returns whether the director confirmed.
Future<bool> confirmDraw(
  BuildContext context, {
  required MatrixPageData data,
  required int rounds,
  required List<int> sizes,
  required bool seeded,
  Map<int, F3kTask?> tasks = const {},
  Map<int, F3kTask?> removed = const {},
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      final scheme = Theme.of(context).colorScheme;
      Widget item(IconData icon, String text) => Row(
        spacing: 10,
        children: [
          Icon(icon, size: 20, color: scheme.onSurfaceVariant),
          Expanded(child: Text(text)),
        ],
      );
      return AlertDialog(
        icon: Icon(Icons.grid_view, color: scheme.primary),
        title: Text(l10n.matrixDrawConfirmTitle, textAlign: TextAlign.center),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                item(
                  Icons.groups_outlined,
                  l10n.matrixConfirmPilots(data.scoringPilots),
                ),
                item(
                  Icons.replay,
                  l10n.matrixDrawConfirmRounds(
                    rounds,
                    seeded
                        ? l10n.matrixDrawConfirmSeededRounds
                        : l10n.matrixDrawConfirmRoundsWord,
                  ),
                ),
                item(
                  Icons.grid_view,
                  l10n.matrixDrawConfirmGroups(sizes.length, sizes.join(', ')),
                ),
                item(
                  Icons.history,
                  l10n.matrixConfirmConfiguration(
                    '${data.configuration?.revisionNumber ?? '–'}',
                  ),
                ),
                if (data.showNumbers)
                  item(Icons.pin_outlined, l10n.matrixDrawConfirmNumbers),
                if (tasks.isNotEmpty)
                  _TaskBlock(
                    key: const ValueKey('confirm-tasks'),
                    icon: Icons.assignment_outlined,
                    title: l10n.matrixTasksConfirmList,
                    tasks: tasks,
                  ),
                if (removed.isNotEmpty)
                  _TaskBlock(
                    key: const ValueKey('confirm-removed-tasks'),
                    icon: Icons.delete_outline,
                    title: l10n.matrixTasksRemovedDraw(removed.length),
                    tasks: removed,
                  ),
                const SizedBox(height: 4),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        Icon(
                          Icons.warning_amber,
                          size: 20,
                          color: scheme.onTertiaryContainer,
                        ),
                        Expanded(
                          child: Text(
                            l10n.matrixDrawConfirmWarning,
                            style: TextStyle(color: scheme.onTertiaryContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.matrixConfirmCancel),
          ),
          FilledButton(
            key: const ValueKey('confirm-draw'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.matrixDrawConfirmAction),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}

/// The confirmation before rounds are added or redrawn. It names the rounds,
/// groups, configuration revision and the matrix revision it changes, and
/// lists the [tasks] of the rounds and the ones [removed] when there are any.
/// Returns whether the director confirmed.
Future<bool> confirmRounds(
  BuildContext context, {
  required MatrixPageData data,
  required MatrixIntent intent,
  required int firstRound,
  required int rounds,
  required List<int> sizes,
  Map<int, F3kTask?> tasks = const {},
  Map<int, F3kTask?> removed = const {},
}) async {
  final adding = intent == MatrixIntent.addRounds;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      final scheme = Theme.of(context).colorScheme;
      final last = firstRound + rounds - 1;
      Widget item(IconData icon, String text) => Row(
        spacing: 10,
        children: [
          Icon(icon, size: 20, color: scheme.onSurfaceVariant),
          Expanded(child: Text(text)),
        ],
      );
      return AlertDialog(
        icon: Icon(Icons.grid_view, color: scheme.primary),
        title: Text(
          adding ? l10n.matrixAddConfirmTitle : l10n.matrixRedrawConfirmTitle,
          textAlign: TextAlign.center,
        ),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                item(
                  Icons.groups_outlined,
                  l10n.matrixConfirmPilots(data.scoringPilots),
                ),
                item(
                  Icons.replay,
                  adding
                      ? l10n.matrixConfirmAdds(
                          roundSpan(l10n, firstRound, last),
                        )
                      : l10n.matrixConfirmReplaces(
                          roundSpan(l10n, firstRound, last),
                        ),
                ),
                item(
                  Icons.grid_view,
                  l10n.matrixConfirmGroups(sizes.length, sizes.join(', ')),
                ),
                item(
                  Icons.history,
                  l10n.matrixConfirmConfiguration(
                    '${data.configuration?.revisionNumber ?? '–'}',
                  ),
                ),
                item(
                  Icons.layers_outlined,
                  l10n.matrixConfirmRevision(
                    data.matrix.revision!.revisionNumber,
                  ),
                ),
                if (tasks.isNotEmpty)
                  _TaskBlock(
                    key: const ValueKey('confirm-tasks'),
                    icon: Icons.assignment_outlined,
                    title: adding
                        ? l10n.matrixTasksConfirmList
                        : l10n.matrixTasksConfirmStay,
                    tasks: tasks,
                  ),
                if (removed.isNotEmpty)
                  _TaskBlock(
                    key: const ValueKey('confirm-removed-tasks'),
                    icon: Icons.delete_outline,
                    title: l10n.matrixTasksRemovedRedraw(removed.length),
                    tasks: removed,
                  ),
                const SizedBox(height: 4),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: scheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        Icon(
                          Icons.warning_amber,
                          size: 20,
                          color: scheme.onTertiaryContainer,
                        ),
                        Expanded(
                          child: Text(
                            adding
                                ? l10n.matrixConfirmAddNote
                                : l10n.matrixConfirmRedrawNote,
                            style: TextStyle(color: scheme.onTertiaryContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.matrixConfirmCancel),
          ),
          FilledButton(
            key: const ValueKey('confirm-rounds'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              adding ? l10n.matrixAddAction : l10n.matrixRedrawAction,
            ),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}

/// A titled list of rounds and their tasks in a confirmation.
class _TaskBlock extends StatelessWidget {
  const _TaskBlock({
    super.key,
    required this.icon,
    required this.title,
    required this.tasks,
  });

  final IconData icon;
  final String title;
  final Map<int, F3kTask?> tasks;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 10,
    children: [
      Icon(
        icon,
        size: 20,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            Text(title),
            TaskLines(tasks: tasks),
          ],
        ),
      ),
    ],
  );
}

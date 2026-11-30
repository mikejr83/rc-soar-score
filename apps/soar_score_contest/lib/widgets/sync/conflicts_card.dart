import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/preferences/director_time.dart';
import '../../services/sync/open_conflict.dart';

String _label(BuildContext context, OpenConflict conflict) {
  final number = conflict.acceptedPayload?['source_pilot_no'];
  if (conflict.entityType == discardReceiptEntityType) {
    return AppLocalizations.of(context).scoreDiscardMenu;
  }
  return conflict.entityType == 'PilotImportLink' && number is int
      ? AppLocalizations.of(context).pilotLinkReviewTitle(number)
      : conflict.entityType;
}

/// The conflicts that wait for a decision, each with a button to review it.
class ConflictsCard extends StatelessWidget {
  const ConflictsCard({
    super.key,
    required this.conflicts,
    required this.onReview,
  });

  /// Null while they load.
  final List<OpenConflict>? conflicts;
  final void Function(OpenConflict conflict) onReview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final conflicts = this.conflicts;
    return Card(
      key: const ValueKey('conflicts-card'),
      margin: EdgeInsets.zero,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.syncConflictsToDecide,
                style: theme.textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 8),
            if (conflicts == null)
              Text(l10n.syncConflictsLoading)
            else if (conflicts.isEmpty)
              Text(l10n.syncConflictsNone)
            else
              for (final conflict in conflicts)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_label(context, conflict)}, found '
                              '${DirectorTime.of(context)(conflict.createdAt)}',
                              style: theme.textTheme.titleSmall,
                            ),
                            Text(conflict.explanation),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton(
                        key: ValueKey('conflict-review-${conflict.id}'),
                        onPressed: () => onReview(conflict),
                        child: Text(l10n.syncReview),
                      ),
                    ],
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

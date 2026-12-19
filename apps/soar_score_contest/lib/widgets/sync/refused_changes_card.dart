import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/preferences/director_time.dart';
import '../../services/sync/refused_change.dart';

/// The changes the service refused: what was changed, when and why.
///
/// Refusals the director can act on come first, final ones (the service will
/// never accept them) follow in a calmer tone, and dismissed or replaced
/// refusals sit in a collapsed section. Dismissing hides a refusal from the
/// counts; nothing is deleted (#499).
class RefusedChangesCard extends StatelessWidget {
  const RefusedChangesCard({super.key, required this.changes, this.onDismiss});

  /// Null while they load.
  final List<RefusedChange>? changes;

  /// Dismisses the refusals with these mutation ids; null hides the buttons.
  final void Function(Set<Id> mutationIds)? onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final changes = this.changes;
    final open = [
      for (final c in changes ?? const <RefusedChange>[])
        if (c.isOpen) c,
    ];
    final actionable = [
      for (final c in open)
        if (c.actionable) c,
    ];
    final final_ = [
      for (final c in open)
        if (!c.actionable) c,
    ];
    final closed = [
      for (final c in changes ?? const <RefusedChange>[])
        if (!c.isOpen) c,
    ];
    final dismissAll = {
      for (final c in open)
        if (c.mutationId != null) c.mutationId!,
    };
    return Card(
      key: const ValueKey('refused-changes-card'),
      margin: EdgeInsets.zero,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.syncRefusedTitle,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                ),
                if (onDismiss != null && dismissAll.isNotEmpty)
                  TextButton(
                    key: const ValueKey('refused-dismiss-all'),
                    onPressed: () => onDismiss!(dismissAll),
                    child: Text(l10n.syncRefusedDismissAll),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (changes == null)
              Text(l10n.syncRefusedLoading)
            else if (changes.isEmpty)
              Text(l10n.syncRefusedNone)
            else ...[
              for (final change in actionable) _row(context, change),
              if (final_.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  l10n.syncRefusedFinalHeading,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  l10n.syncRefusedFinalExplain,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                for (final change in final_) _row(context, change),
              ],
              if (closed.isNotEmpty)
                ExpansionTile(
                  key: const ValueKey('refused-dismissed'),
                  tilePadding: EdgeInsets.zero,
                  title: Text(l10n.syncRefusedDismissedTitle(closed.length)),
                  children: [
                    for (final change in closed.reversed)
                      _row(context, change, closed: true),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    RefusedChange change, {
    bool closed = false,
  }) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final id = change.mutationId;
    final note = closed
        ? (change.acknowledgedAt != null
              ? l10n.syncRefusedDismissedAt(
                  DirectorTime.of(context)(change.acknowledgedAt!),
                )
              : l10n.syncRefusedReplaced)
        : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_name(context, change.entityType)}, changed '
                  '${DirectorTime.of(context)(change.madeAt)}',
                  style: theme.textTheme.titleSmall,
                ),
                Text(change.reason),
                if (note != null)
                  Text(
                    note,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (!closed && onDismiss != null && id != null)
            TextButton(
              key: ValueKey('refused-dismiss-${id.value}'),
              onPressed: () => onDismiss!({id}),
              child: Text(l10n.syncRefusedDismiss),
            ),
        ],
      ),
    );
  }

  /// What the director knows the change as; other types keep their name.
  static String _name(
    BuildContext context,
    String entityType,
  ) => switch (entityType) {
    'ScorePromotion' => AppLocalizations.of(context).syncRefusedScorePromotion,
    discardReceiptEntityType => AppLocalizations.of(context).scoreDiscardMenu,
    _ => entityType,
  };
}

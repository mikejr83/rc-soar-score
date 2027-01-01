import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../session/score_draft_store.dart';
import 'score_entry_area.dart';

/// A round whose task the contest director has not chosen yet: there is
/// nothing to type, so the page says why.
class NoTaskEntryArea extends ScoreEntryArea {
  NoTaskEntryArea(super.data, super.host);

  @override
  bool get takesScore => false;

  @override
  bool get isComplete => false;

  @override
  Map<String, Object?> get components => const {};

  @override
  void restore(ScoreDraft draft) {}

  @override
  void showStored(Map<String, Object?> components) {}

  @override
  ScoreDraft draft({PendingSubmission? pending}) => const ScoreDraft();

  @override
  List<Widget> buildFields(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.hourglass_empty, color: muted),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.taskNotSetTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(l10n.taskNotSetBody, style: theme.textTheme.bodyLarge),
                    const SizedBox(height: 6),
                    Text(
                      l10n.taskNotSetNote,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontSize: 15,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ];
  }

  @override
  List<Widget> buildSummary(BuildContext context, {ScoreDetails? stored}) =>
      const [];

  @override
  void dispose() {}
}

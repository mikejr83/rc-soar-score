import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/competition_import/competition_import.dart';
import '../gliderscore_import/import_ui.dart';
import 'competition_import_texts.dart';

/// The widths of the columns beside a competition's name.
abstract final class CompetitionColumns {
  static const double pilots = 64;
  static const double flights = 96;
  static const double result = 168;
}

/// One competition of the file: a checkbox when it can be imported, what
/// importing it does, and what the director can decide about it.
class CompetitionImportRow extends StatelessWidget {
  const CompetitionImportRow({
    super.key,
    required this.controller,
    required this.plan,
    required this.columns,
    required this.notesOpen,
    required this.onToggleNotes,
  });

  final CompetitionImportController controller;
  final RestorePlan plan;

  /// Whether the numbers sit in columns beside the name.
  final bool columns;
  final bool notesOpen;
  final VoidCallback onToggleNotes;

  int get _no => plan.sourceCompNo;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = CompetitionImportTexts.name(plan);
    final refusal = controller.refusalOf(_no);
    final selectable = plan.isImportable && refusal == null;
    final chosen = controller.chosen.contains(_no);
    final pilots = plan.contest.participants.length;
    final flights = plan.flights.length;
    final meta = [
      CompetitionImportTexts.date(context, plan),
      plan.contest.sourceClass,
      if (!columns) ...[
        l10n.importWizardFilePilots(pilots),
        l10n.competitionImportRowFlights(flights),
      ],
    ].join(' · ');
    final numbers = theme.textTheme.bodyMedium?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          name,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: selectable ? null : scheme.onSurfaceVariant,
          ),
        ),
        Text(meta, style: importMuted(context)),
      ],
    );
    final chip = _chip(l10n, refusal);
    final detail = _detail(context, l10n, refusal, chosen);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: name,
      child: Material(
        key: ValueKey('competition-import-comp-$_no'),
        color: chosen ? scheme.secondaryContainer : Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                // The checkbox is the control for keyboard and screen reader.
                canRequestFocus: false,
                excludeFromSemantics: true,
                onTap: selectable ? () => controller.toggle(_no) : null,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 48,
                      child: selectable
                          ? Checkbox(
                              key: ValueKey('competition-import-row-$_no'),
                              semanticLabel: l10n.importWizardChooseCompetition(
                                name,
                              ),
                              value: chosen,
                              onChanged: (_) => controller.toggle(_no),
                            )
                          : null,
                    ),
                    if (columns) ...[
                      Expanded(child: words),
                      const SizedBox(width: 16),
                      _number(
                        l10n.importWizardColumnPilots,
                        pilots,
                        CompetitionColumns.pilots,
                        numbers,
                      ),
                      const SizedBox(width: 16),
                      _number(
                        l10n.importWizardColumnFlights,
                        flights,
                        CompetitionColumns.flights,
                        numbers,
                      ),
                      const SizedBox(width: 16),
                      SizedBox(
                        width: CompetitionColumns.result,
                        child: Align(
                          alignment: AlignmentDirectional.topStart,
                          child: chip,
                        ),
                      ),
                    ] else
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [words, const SizedBox(height: 6), chip],
                        ),
                      ),
                  ],
                ),
              ),
              if (detail.isNotEmpty)
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 48),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final part in detail) ...[
                        const SizedBox(height: 10),
                        part,
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _number(
    String label,
    int value,
    double width,
    TextStyle? style,
  ) => Semantics(
    label: '$label: $value',
    excludeSemantics: true,
    child: SizedBox(
      width: width,
      child: Text('$value', textAlign: TextAlign.end, style: style),
    ),
  );

  Widget _chip(AppLocalizations l10n, String? refusal) {
    final (icon, label, error) = !plan.isImportable
        ? (Icons.block, l10n.importWizardResultSkipped, false)
        : refusal != null
        ? (Icons.error, l10n.importWizardResultRefused, true)
        : controller.isUnchanged(plan)
        ? (Icons.check_circle, l10n.importWizardResultUnchanged, false)
        : controller.replacedBy(_no) != null
        ? (Icons.sync, l10n.importWizardResultReplaces, false)
        : (Icons.add_circle, l10n.importWizardResultNew, false);
    return ImportStatusChip(
      key: ValueKey('competition-import-state-$_no'),
      field: l10n.importWizardColumnResult,
      icon: icon,
      label: label,
      error: error,
    );
  }

  List<Widget> _detail(
    BuildContext context,
    AppLocalizations l10n,
    String? refusal,
    bool chosen,
  ) {
    final scheme = Theme.of(context).colorScheme;
    if (!plan.isImportable) {
      return [
        ImportNote(
          icon: Icons.info_outline,
          text: CompetitionImportTexts.reason(l10n, plan),
          style: importMuted(context),
        ),
      ];
    }
    final target = controller.targetOf(_no);
    final asks = target?.kind == RestoreTargetKind.numberMatch;
    final contestName = target?.contestName ?? '';
    final notes = CompetitionImportTexts.notes(l10n, plan);
    return [
      if (asks) _numberMatch(context, l10n, target!),
      if (refusal != null)
        ImportNote(
          icon: Icons.error_outline,
          iconColor: scheme.error,
          text: CompetitionImportTexts.refusal(l10n, refusal, contestName),
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: scheme.error),
        )
      else ...[
        if (controller.isUnchanged(plan))
          ImportNote(
            icon: Icons.info_outline,
            text: l10n.importWizardUnchangedReason(contestName),
            style: importMuted(context),
          )
        else if (controller.replacedBy(_no) != null)
          _replaces(context, l10n, target!),
        if (chosen && plan.hasScoredFlights) _completed(context, l10n),
        if (notes.isNotEmpty) _notes(context, l10n, notes),
      ],
    ];
  }

  Widget _numberMatch(
    BuildContext context,
    AppLocalizations l10n,
    RestoreTarget target,
  ) {
    final theme = Theme.of(context);
    final same = controller.isSameAs(_no);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ImportNote(
            icon: Icons.help_outline,
            text: l10n.importWizardNumberMatch(
              plan.identity.compNo,
              target.contestName ?? '',
              CompetitionImportTexts.earlierDate(l10n, target.sourceDate),
            ),
          ),
          const SizedBox(height: 10),
          MergeSemantics(
            child: Row(
              children: [
                Switch(
                  key: ValueKey('competition-import-same-$_no'),
                  value: same,
                  onChanged: (value) => controller.setSameAs(_no, value),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.importWizardSame(target.contestName ?? ''),
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(
                        same
                            ? l10n.importWizardSameOn
                            : l10n.importWizardSameOff,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _replaces(
    BuildContext context,
    AppLocalizations l10n,
    RestoreTarget target,
  ) {
    final theme = Theme.of(context);
    final will = l10n.importWizardWillReplace(target.contestName ?? '');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ImportNote(
            icon: Icons.sync,
            text: target.changes.any
                ? will
                : '$will ${l10n.importWizardNothingSince}',
          ),
          if (target.changes.any) ...[
            const SizedBox(height: 4),
            ImportNote(
              icon: Icons.edit_note,
              text: l10n.importWizardChangedSince(
                CompetitionImportTexts.changes(l10n, target.changes).join(', '),
              ),
              style: theme.textTheme.titleSmall,
            ),
          ],
        ],
      ),
    );
  }

  Widget _completed(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final completed = controller.completed(_no);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Checkbox(
          key: ValueKey('competition-import-completed-$_no'),
          semanticLabel: l10n.importWizardMarkCompleted(
            CompetitionImportTexts.name(plan),
          ),
          value: completed,
          onChanged: (value) => controller.setCompleted(_no, value ?? false),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 6),
              ExcludeSemantics(
                child: Text(
                  l10n.competitionImportCompleted,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              Text(
                [
                  plan.partlyFlownRounds.isEmpty
                      ? l10n.importWizardAllScored
                      : l10n.importWizardNotAllScored,
                  completed
                      ? l10n.importWizardCompletedOn
                      : l10n.importWizardCompletedOff,
                ].join(' '),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _notes(
    BuildContext context,
    AppLocalizations l10n,
    List<CompetitionNote> notes,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          expanded: notesOpen,
          child: TextButton.icon(
            key: ValueKey('competition-import-notes-$_no'),
            style: TextButton.styleFrom(
              foregroundColor: scheme.onSurface,
              iconColor: scheme.onSurfaceVariant,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            onPressed: onToggleNotes,
            icon: const Icon(Icons.warning_amber, size: 18),
            label: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    notesOpen
                        ? l10n.importWizardNotesHide(notes.length)
                        : l10n.importWizardNotes(notes.length),
                  ),
                ),
                const SizedBox(width: 6),
                Icon(
                  notesOpen ? Icons.expand_less : Icons.expand_more,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
        if (notesOpen)
          Container(
            margin: const EdgeInsets.only(top: 6),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(color: scheme.outlineVariant, width: 2),
              ),
            ),
            child: Column(
              children: [
                for (final (i, note) in notes.indexed) ...[
                  if (i > 0) const SizedBox(height: 8),
                  ImportNote(
                    icon: note.icon,
                    title: note.title,
                    text: note.text,
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

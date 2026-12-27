import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/competition_import/competition_import.dart';
import '../gliderscore_import/import_ui.dart';
import 'competition_import_row.dart';
import 'competition_import_texts.dart';

/// From how many competitions the list can be filtered.
const _filterFrom = 13;

/// The bar over the competitions, which stays in view: how many there are and
/// are chosen, choosing all or none, and the filter of a long list.
class CompetitionsBar extends StatelessWidget {
  const CompetitionsBar({
    super.key,
    required this.controller,
    required this.filter,
    required this.onFilter,
  });

  final CompetitionImportController controller;

  /// The group shown, or null for all.
  final CompetitionGroup? filter;
  final ValueChanged<CompetitionGroup?> onFilter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final all = controller.listed;
    final importable = controller.importable.length;
    final chosen = controller.chosenTotal;
    int count(CompetitionGroup g) =>
        all.where((p) => CompetitionGroup.of(controller, p) == g).length;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              Text(
                l10n.importWizardCompetitionTotal(
                  all.length,
                  controller.fileName ?? '',
                ),
                style: importMuted(context),
              ),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      chosen == 0
                          ? l10n.importWizardNoneChosen
                          : l10n.competitionImportChosenCount(chosen),
                      key: const ValueKey('competition-import-chosen'),
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    key: const ValueKey('competition-import-select-all'),
                    onPressed: chosen == importable
                        ? null
                        : () => controller.setAll(true),
                    child: Text(l10n.importWizardSelectAll(importable)),
                  ),
                  TextButton(
                    key: const ValueKey('competition-import-select-none'),
                    onPressed: chosen == 0
                        ? null
                        : () => controller.setAll(false),
                    child: Text(l10n.competitionImportSelectNone),
                  ),
                ],
              ),
            ],
          ),
          if (all.length >= _filterFrom) ...[
            const SizedBox(height: 8),
            Semantics(
              container: true,
              explicitChildNodes: true,
              label: l10n.importWizardFilterLabel,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _filter(
                    null,
                    Icons.list,
                    l10n.importWizardFilterAll(all.length),
                  ),
                  for (final (group, icon, label) in [
                    (
                      CompetitionGroup.ready,
                      Icons.add_circle_outline,
                      l10n.importWizardFilterReady(
                        count(CompetitionGroup.ready),
                      ),
                    ),
                    (
                      CompetitionGroup.before,
                      Icons.sync,
                      l10n.importWizardFilterBefore(
                        count(CompetitionGroup.before),
                      ),
                    ),
                    (
                      CompetitionGroup.cannot,
                      Icons.block,
                      l10n.importWizardFilterCant(
                        count(CompetitionGroup.cannot),
                      ),
                    ),
                  ])
                    _filter(group, icon, label),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _filter(CompetitionGroup? group, IconData icon, String label) =>
      Semantics(
        inMutuallyExclusiveGroup: true,
        child: ChoiceChip(
          key: ValueKey('competition-import-filter-${group?.name ?? 'all'}'),
          avatar: filter == group ? null : Icon(icon, size: 18),
          label: Text(label),
          selected: filter == group,
          onSelected: (_) => onFilter(group),
        ),
      );
}

/// The competitions of the file, in the groups that say what can be done with
/// them.
class CompetitionsStep extends StatefulWidget {
  const CompetitionsStep({
    super.key,
    required this.controller,
    required this.layout,
    required this.filter,
    required this.onChooseFile,
  });

  final CompetitionImportController controller;
  final ImportLayout layout;
  final CompetitionGroup? filter;
  final VoidCallback onChooseFile;

  @override
  State<CompetitionsStep> createState() => _CompetitionsStepState();
}

class _CompetitionsStepState extends State<CompetitionsStep> {
  /// The competitions whose notes are shown.
  final Set<int> _open = {};

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = widget.controller;
    final all = c.listed;
    final groups = [
      for (final group in CompetitionGroup.values)
        if (widget.filter == null || widget.filter == group)
          (
            group,
            [
              for (final plan in all)
                if (CompetitionGroup.of(c, plan) == group) plan,
            ],
          ),
    ];
    final parts = [
      if (c.importable.isEmpty)
        ImportEmptyCard(
          key: const ValueKey('competition-import-empty'),
          icon: Icons.inventory_2_outlined,
          title: l10n.importWizardNothingTitle,
          body: l10n.importWizardNothingBody(all.length, c.fileName ?? ''),
          action: OutlinedButton.icon(
            onPressed: widget.onChooseFile,
            icon: const Icon(Icons.folder_open, size: 18),
            label: Text(l10n.importWizardChooseDifferent),
          ),
        ),
      for (final (group, plans) in groups)
        if (plans.isNotEmpty) _group(context, l10n, group, plans),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, part) in parts.indexed) ...[
          if (i > 0) const SizedBox(height: 20),
          part,
        ],
      ],
    );
  }

  Widget _group(
    BuildContext context,
    AppLocalizations l10n,
    CompetitionGroup group,
    List<RestorePlan> plans,
  ) {
    final columns = !widget.layout.isNarrow;
    final (title, hint) = switch (group) {
      CompetitionGroup.ready => (
        l10n.importWizardGroupReady,
        l10n.importWizardGroupReadyHint,
      ),
      CompetitionGroup.before => (
        l10n.importWizardGroupBefore,
        l10n.importWizardGroupBeforeHint,
      ),
      CompetitionGroup.cannot => (
        l10n.importWizardGroupCant,
        l10n.importWizardGroupCantHint,
      ),
    };
    return Column(
      key: ValueKey('competition-import-group-${group.name}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ImportGroupHeading(title: title, count: plans.length, hint: hint),
        const SizedBox(height: 8),
        ImportCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (columns) ...[_heads(context, l10n), const Divider(height: 1)],
              for (final (i, plan) in plans.indexed) ...[
                if (i > 0) const Divider(height: 1),
                CompetitionImportRow(
                  controller: widget.controller,
                  plan: plan,
                  columns: columns,
                  notesOpen: _open.contains(plan.sourceCompNo),
                  onToggleNotes: () => setState(() {
                    if (!_open.remove(plan.sourceCompNo)) {
                      _open.add(plan.sourceCompNo);
                    }
                  }),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// The column headings; each value is spoken with its own.
  Widget _heads(BuildContext context, AppLocalizations l10n) {
    final style = importLabel(context);
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(56, 8, 16, 8),
        child: Row(
          children: [
            Expanded(
              child: Text(l10n.importWizardColumnCompetition, style: style),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: CompetitionColumns.pilots,
              child: Text(
                l10n.importWizardColumnPilots,
                textAlign: TextAlign.end,
                style: style,
              ),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: CompetitionColumns.flights,
              child: Text(
                l10n.importWizardColumnFlights,
                textAlign: TextAlign.end,
                style: style,
              ),
            ),
            const SizedBox(width: 16),
            SizedBox(
              width: CompetitionColumns.result,
              child: Text(l10n.importWizardColumnResult, style: style),
            ),
          ],
        ),
      ),
    );
  }
}

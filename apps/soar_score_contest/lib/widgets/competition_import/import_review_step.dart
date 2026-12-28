import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/competition_import/competition_import.dart';
import '../../services/pilot_import/pilot_import.dart';
import '../gliderscore_import/import_ui.dart';
import '../pilot_import/pilot_review_texts.dart';
import 'competition_import_texts.dart';

/// The names of the pilots the review shows, by GliderScore number.
Map<int, String> importPilotNames(PilotImportController pilots) => {
  for (final p in pilots.review?.draft.pilots ?? const <PilotDraft>[])
    if (p.sourcePilotNo != null)
      p.sourcePilotNo!: PilotReviewTexts.draftName(p),
};

/// What the import will do, before anything is written; the progress of each
/// competition once it runs.
class ImportReviewStep extends StatelessWidget {
  const ImportReviewStep({
    super.key,
    required this.controller,
    required this.layout,
    required this.targets,
  });

  /// The confirmation, for [ImportFocusTargets.show].
  static const confirmation = 'confirmation';

  final CompetitionImportController controller;
  final ImportLayout layout;
  final ImportFocusTargets targets;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = controller;
    if (c.step == CompetitionImportStep.applying) {
      return _Progress(controller: c);
    }
    final parts = c.nothingToWrite
        ? [
            ImportEmptyCard(
              key: const ValueKey('competition-import-nothing'),
              icon: Icons.check_circle_outline,
              title: l10n.importWizardNothingToDoTitle,
              body: l10n.importWizardNothingToDoBody,
            ),
          ]
        : [
            _tiles(l10n),
            if (_linksOnly) const ImportLinksOnlyNote(),
            ..._sections(context, l10n),
            _stays(context, l10n),
            ImportHintBox(
              icon: Icons.history,
              child: Text(
                '${l10n.importWizardRestoreNote} '
                '${l10n.competitionImportSummaryCheck}',
              ),
            ),
            if (c.needsReplaceConfirmation) _confirm(context, l10n),
          ];
    return Column(
      key: const ValueKey('competition-import-review'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, part) in parts.indexed) ...[
          if (i > 0) const SizedBox(height: 20),
          part,
        ],
      ],
    );
  }

  /// Whether all the import saves is who the GliderScore pilots are.
  bool get _linksOnly {
    final s = controller.summary;
    return s.created + s.replaced + s.newPilots + s.updatedPilots == 0;
  }

  Widget _tiles(AppLocalizations l10n) {
    final s = controller.summary;
    return ImportTileGrid(
      columns: layout.tileColumns,
      tiles: [
        if (s.created > 0)
          ImportTile(
            Icons.add_circle_outline,
            l10n.importWizardTileCreated,
            '${s.created}',
            hint: l10n.importWizardTileCreatedSub,
            id: 'created',
          ),
        if (s.replaced > 0)
          ImportTile(
            Icons.sync,
            l10n.importWizardTileReplaced,
            '${s.replaced}',
            hint: l10n.importWizardTileReplacedSub,
            id: 'replaced',
          ),
        if (s.unchanged > 0)
          ImportTile(
            Icons.check_circle_outline,
            l10n.importWizardResultUnchanged,
            '${s.unchanged}',
            hint: l10n.importWizardTileUnchangedSub,
            id: 'unchanged',
          ),
        ImportTile(
          Icons.person_add_outlined,
          l10n.importWizardTileAdded,
          '${s.newPilots}',
          hint: l10n.importWizardTileAddedSub,
          id: 'added',
        ),
        ImportTile(
          Icons.edit_outlined,
          l10n.importWizardTileUpdated,
          '${s.updatedPilots}',
          hint: l10n.importWizardTileUpdatedSub,
          id: 'updated',
        ),
        ImportTile(
          Icons.scoreboard_outlined,
          l10n.importWizardColumnFlights,
          '${s.flights}',
          hint: l10n.importWizardTileFlightsSub,
          id: 'flights',
        ),
        if (s.completed > 0)
          ImportTile(
            Icons.lock_outline,
            l10n.importWizardTileCompleted,
            '${s.completed}',
            hint: l10n.importWizardTileCompletedSub,
            id: 'completed',
          ),
      ],
    );
  }

  List<Widget> _sections(BuildContext context, AppLocalizations l10n) {
    final c = controller;
    final scheme = Theme.of(context).colorScheme;
    final names = importPilotNames(c.pilots);
    final skipped = {
      for (final s in c.pilots.selections)
        if (s.choice == PilotImportChoice.skip) s.match.draft.sourcePilotNo,
    };
    String facts(RestorePlan plan) => [
      CompetitionImportTexts.date(context, plan),
      plan.contest.sourceClass,
      l10n.importWizardParticipants(
        plan.contest.participants
            .where((p) => !skipped.contains(p.sourcePilotNo))
            .length,
      ),
      l10n.competitionImportRowFlights(plan.flights.length),
    ].join(' · ');
    String state(RestorePlan plan) => CompetitionImportTexts.state(
      l10n,
      plan.finalState(completed: c.completed(plan.sourceCompNo)),
    );

    final created = <_ReviewRow>[];
    final replaced = <_ReviewRow>[];
    final unchanged = <_ReviewRow>[];
    for (final plan in c.effectivePlans) {
      final target = c.replacedBy(plan.sourceCompNo);
      final name = CompetitionImportTexts.name(plan);
      if (c.isUnchanged(plan)) {
        unchanged.add((
          name: name,
          lines: [l10n.importWizardSameAs(target?.contestName ?? '')],
        ));
      } else if (target == null) {
        created.add((name: name, lines: ['${facts(plan)} · ${state(plan)}']));
      } else {
        replaced.add((
          name: name,
          lines: [
            facts(plan),
            l10n.importWizardReplacesLine(
              target.contestName ?? '',
              state(plan),
            ),
            if (target.changes.any)
              l10n.importWizardDiscards(
                CompetitionImportTexts.changes(l10n, target.changes).join(', '),
              ),
          ],
        ));
      }
    }
    final others = c.listed.length - c.chosenPlans.length;
    final dropped = [
      for (final plan in c.droppedPlans)
        (
          name: CompetitionImportTexts.name(plan),
          lines: [
            l10n.importWizardWontPilot(
              c.skippedNeeded(plan).map((no) => names[no] ?? '$no').join(', '),
            ),
          ],
        ),
      if (others > 0)
        (
          name: l10n.importWizardOthersTitle,
          lines: [l10n.importWizardOthers(others)],
        ),
    ];
    return [
      if (created.isNotEmpty)
        _section(
          context,
          'create',
          Icons.add_circle,
          l10n.importWizardWillCreate,
          created.length,
          created,
        ),
      if (replaced.isNotEmpty)
        _section(
          context,
          'replace',
          Icons.sync,
          l10n.importWizardWillReplaceTitle,
          replaced.length,
          replaced,
        ),
      if (unchanged.isNotEmpty)
        _section(
          context,
          'unchanged',
          Icons.check_circle,
          l10n.importWizardResultUnchanged,
          unchanged.length,
          unchanged,
        ),
      if (dropped.isNotEmpty)
        _section(
          context,
          'wont',
          Icons.block,
          l10n.importWizardWontImport,
          c.droppedPlans.length + others,
          dropped,
          color: c.droppedPlans.isEmpty ? null : scheme.error,
        ),
    ];
  }

  Widget _section(
    BuildContext context,
    String id,
    IconData icon,
    String title,
    int count,
    List<_ReviewRow> rows, {
    Color? color,
  }) => ImportCard(
    key: ValueKey('competition-import-review-$id'),
    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _title(context, icon, title, count: count, color: color),
        for (final row in rows)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 12, start: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(row.name, style: Theme.of(context).textTheme.titleSmall),
                for (final line in row.lines)
                  Text(line, style: importMuted(context)),
              ],
            ),
          ),
      ],
    ),
  );

  static Widget _title(
    BuildContext context,
    IconData icon,
    String title, {
    int? count,
    Color? color,
  }) => Row(
    children: [
      Icon(
        icon,
        size: 20,
        color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
      ),
      const SizedBox(width: 8),
      Expanded(
        child: ImportCountTitle(title: title, count: count),
      ),
    ],
  );

  Widget _stays(BuildContext context, AppLocalizations l10n) {
    final draft = controller.pilots.review?.draft;
    final columns = draft == null
        ? const <String>[]
        : PilotReviewTexts.droppedColumns(draft);
    final teams = controller.effectivePlans.any(
      (p) => p.contest.warnings.any(
        (w) => w.code == ContestImportWarning.teamNamesGenerated,
      ),
    );
    return ImportCard(
      key: const ValueKey('competition-import-stays'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title(
            context,
            Icons.do_not_disturb_on_outlined,
            l10n.importWizardStaysTitle,
          ),
          const SizedBox(height: 8),
          Text(l10n.importWizardStaysHint, style: importMuted(context)),
          const SizedBox(height: 4),
          ImportBullets(
            items: [
              l10n.importWizardStaysSeeds,
              if (teams) l10n.importWizardStaysTeams,
              if (columns.isNotEmpty)
                l10n.importWizardStaysColumns(columns.join(', ')),
              if ((draft?.excludedTestUsers ?? 0) > 0)
                l10n.importWizardStaysTest,
            ],
          ),
        ],
      ),
    );
  }

  Widget _confirm(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final c = controller;
    final contests = [
      for (final plan in c.changedPlans)
        '“${c.replacedBy(plan.sourceCompNo)?.contestName ?? ''}”',
    ];
    final changes = {
      for (final plan in c.changedPlans)
        ...CompetitionImportTexts.changes(
          l10n,
          c.replacedBy(plan.sourceCompNo)!.changes,
        ),
    };
    final text = l10n.importWizardConfirmText(
      contests.join(', '),
      changes.join(', '),
    );
    return Material(
      color: scheme.tertiaryContainer,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.warning,
                  size: 22,
                  color: scheme.onTertiaryContainer,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      l10n.importWizardConfirmTitle,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: scheme.onTertiaryContainer,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Checkbox(
                  key: const ValueKey('competition-import-confirm-replace'),
                  focusNode: targets.node(confirmation),
                  semanticLabel: '$text ${l10n.importWizardRequired}',
                  activeColor: scheme.onTertiaryContainer,
                  checkColor: scheme.tertiaryContainer,
                  side: BorderSide(color: scheme.onTertiaryContainer, width: 2),
                  value: c.replaceConfirmed,
                  onChanged: (value) => c.setReplaceConfirmed(value ?? false),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: GestureDetector(
                      onTap: () => c.setReplaceConfirmed(!c.replaceConfirmed),
                      child: ExcludeSemantics(
                        child: Text.rich(
                          TextSpan(
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: scheme.onTertiaryContainer,
                            ),
                            children: [
                              TextSpan(text: '$text '),
                              TextSpan(
                                text: l10n.importWizardRequired,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

typedef _ReviewRow = ({String name, List<String> lines});

/// The import while it writes, one row per competition.
class _Progress extends StatelessWidget {
  const _Progress({required this.controller});

  final CompetitionImportController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final c = controller;
    final plans = c.effectivePlans;
    final done = plans.where((p) {
      final progress = c.progressOf(p.sourceCompNo);
      return progress == CompetitionProgress.written ||
          progress == CompetitionProgress.failed;
    }).length;
    return ImportProgressCard(
      title: c.savingPilots || plans.isEmpty
          ? l10n.pilotImportSaving
          : l10n.importWizardProgress(
              done < plans.length ? done + 1 : plans.length,
              plans.length,
            ),
      note: l10n.importWizardProgressNote,
      children: [
        for (final plan in plans) ...[
          const Divider(height: 1),
          _row(l10n, theme, plan, c.progressOf(plan.sourceCompNo)),
        ],
      ],
    );
  }

  Widget _row(
    AppLocalizations l10n,
    ThemeData theme,
    RestorePlan plan,
    CompetitionProgress progress,
  ) {
    final scheme = theme.colorScheme;
    final (icon, text, color) = switch (progress) {
      CompetitionProgress.waiting => (
        Icons.schedule,
        l10n.importWizardWaiting,
        scheme.onSurfaceVariant,
      ),
      CompetitionProgress.writing => (
        Icons.pending_outlined,
        l10n.importWizardWriting(plan.flights.length),
        scheme.onSurfaceVariant,
      ),
      CompetitionProgress.written => (
        Icons.check_circle,
        l10n.importWizardWritten,
        scheme.onSurfaceVariant,
      ),
      CompetitionProgress.failed => (
        Icons.error,
        l10n.importWizardNotWritten,
        scheme.error,
      ),
    };
    return Padding(
      key: ValueKey('competition-import-progress-${plan.sourceCompNo}'),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        children: [
          MergeSemantics(
            child: Row(
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    CompetitionImportTexts.name(plan),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  text,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (progress == CompetitionProgress.writing)
            const Padding(
              padding: EdgeInsetsDirectional.only(top: 6, start: 32),
              child: LinearProgressIndicator(minHeight: 4),
            ),
        ],
      ),
    );
  }
}

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/competition_import/competition_import.dart';
import '../../services/competition_import/competition_import_report.dart';
import '../gliderscore_import/import_ui.dart';
import '../pilot_import/pilot_review_texts.dart';
import 'competition_import_texts.dart';
import 'import_review_step.dart';

/// The full report of a finished import. Nothing here leads anywhere: the
/// footer's Finish is the only action.
class ImportSummaryStep extends StatelessWidget {
  const ImportSummaryStep({
    super.key,
    required this.controller,
    required this.layout,
  });

  final CompetitionImportController controller;
  final ImportLayout layout;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final report = CompetitionImportReport.of(controller);
    final names = importPilotNames(controller.pilots);
    final parts = [
      _headline(l10n, report),
      ImportTileGroup(
        title: l10n.importWizardTilesContests,
        columns: layout.tileColumns,
        tiles: _contestTiles(l10n, report),
      ),
      ImportTileGroup(
        title: l10n.importWizardTilesPeople,
        columns: layout.tileColumns,
        tiles: _peopleTiles(l10n, report),
      ),
      if (report.competitions.isNotEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: Semantics(
            header: true,
            child: Text(
              l10n.importWizardEach,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
      for (final competition in report.competitions)
        _CompetitionCard(report: competition, layout: layout, pilots: names),
      _notImported(context, l10n, report, names),
    ];
    return Column(
      key: const ValueKey('competition-import-summary'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, part) in parts.indexed) ...[
          if (i > 0) const SizedBox(height: 20),
          part,
        ],
      ],
    );
  }

  Widget _headline(AppLocalizations l10n, CompetitionImportReport report) {
    // What was tried and did not work; a competition that could not even be
    // chosen is no failure of this import.
    final tried = {for (final r in controller.results) r.sourceCompNo};
    final failed = [
      for (final c in report.competitions)
        if ((c.outcome == CompetitionOutcome.failed ||
                c.outcome == CompetitionOutcome.refused) &&
            tried.contains(c.plan.sourceCompNo))
          CompetitionImportTexts.name(c.plan),
    ];
    if (failed.isNotEmpty) {
      return ImportHeadline(
        error: true,
        title: l10n.importWizardDoneFailed(failed.length),
        body: [
          l10n.importWizardDoneFailedBody(failed.length, failed.join(', ')),
          if (report.written > 0) l10n.importWizardDoneOthers(report.written),
        ].join(' '),
      );
    }
    return ImportHeadline(
      title: l10n.importWizardDoneTitle,
      body: report.dropped.isEmpty
          ? l10n.importWizardDoneAll
          : l10n.importWizardDoneSome,
    );
  }

  static List<ImportTile> _contestTiles(
    AppLocalizations l10n,
    CompetitionImportReport report,
  ) {
    final refused = report.count(CompetitionOutcome.refused);
    final failed = report.count(CompetitionOutcome.failed);
    return [
      ImportTile(
        Icons.add_circle_outline,
        l10n.importWizardTileCreatedShort,
        '${report.count(CompetitionOutcome.imported)}',
        id: 'created',
      ),
      ImportTile(
        Icons.sync,
        l10n.importWizardTileReplacedShort,
        '${report.count(CompetitionOutcome.replaced)}',
        id: 'replaced',
      ),
      ImportTile(
        Icons.check_circle_outline,
        l10n.importWizardResultUnchanged,
        '${report.count(CompetitionOutcome.unchanged)}',
        id: 'unchanged',
      ),
      ImportTile(
        Icons.block,
        l10n.importWizardResultRefused,
        '$refused',
        id: 'refused',
      ),
      ImportTile(
        Icons.error_outline,
        l10n.importWizardTileFailed,
        '$failed',
        error: failed > 0,
        id: 'failed',
      ),
    ];
  }

  static List<ImportTile> _peopleTiles(
    AppLocalizations l10n,
    CompetitionImportReport report,
  ) => [
    ImportTile(
      Icons.person_add_outlined,
      l10n.importWizardTileAdded,
      '${report.participantsAdded}',
      id: 'added',
    ),
    ImportTile(
      Icons.edit_outlined,
      l10n.importWizardTileUpdated,
      '${report.participantsUpdated}',
      id: 'updated',
    ),
    ImportTile(
      Icons.person_off_outlined,
      l10n.importWizardTileLeftOutLong,
      '${report.participantsLeftOut}',
      id: 'left-out',
    ),
    ImportTile(
      Icons.scoreboard_outlined,
      l10n.importWizardTileFlightsLong,
      '${report.flights}',
      id: 'flights',
    ),
    ImportTile(
      Icons.lock_outline,
      l10n.importWizardTileCompleted,
      '${report.completed}',
      id: 'completed',
    ),
  ];

  Widget _notImported(
    BuildContext context,
    AppLocalizations l10n,
    CompetitionImportReport report,
    Map<int, String> pilots,
  ) {
    final draft = controller.pilots.review?.draft;
    final columns = draft == null
        ? const <String>[]
        : PilotReviewTexts.droppedColumns(draft);
    final teams = report.competitions.any(
      (c) =>
          c.restored != null &&
          c.plan.contest.warnings.any(
            (w) => w.code == ContestImportWarning.teamNamesGenerated,
          ),
    );
    return ImportCard(
      key: const ValueKey('competition-import-not-imported'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                Icons.do_not_disturb_on_outlined,
                size: 20,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ImportCountTitle(
                  title: l10n.importWizardNotImportedTitle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          ImportBullets(
            items: [
              for (final plan in report.dropped)
                l10n.importWizardSummaryDropped(
                  CompetitionImportTexts.name(plan),
                  controller
                      .skippedNeeded(plan)
                      .map((no) => pilots[no] ?? '$no')
                      .join(', '),
                ),
              if (report.skipped.isNotEmpty)
                l10n.importWizardSummarySkipped(
                  report.skipped.length,
                  CompetitionImportTexts.names(l10n, [
                    for (final plan in report.skipped)
                      CompetitionImportTexts.name(plan),
                  ]),
                ),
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
}

/// What became of one competition: the outcome, the facts, what was adjusted
/// and how its scores compared.
class _CompetitionCard extends StatelessWidget {
  const _CompetitionCard({
    required this.report,
    required this.layout,
    required this.pilots,
  });

  final CompetitionReport report;
  final ImportLayout layout;
  final Map<int, String> pilots;

  RestorePlan get _plan => report.plan;

  bool get _failed => report.outcome == CompetitionOutcome.failed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = CompetitionImportTexts.name(_plan);
    final (icon, outcome) = switch (report.outcome) {
      CompetitionOutcome.imported => (
        Icons.check_circle,
        l10n.importWizardOutcomeImported,
      ),
      CompetitionOutcome.replaced => (
        Icons.sync,
        l10n.importWizardTileReplacedShort,
      ),
      CompetitionOutcome.unchanged => (
        Icons.check_circle_outline,
        l10n.importWizardResultUnchanged,
      ),
      CompetitionOutcome.refused => (
        Icons.block,
        l10n.importWizardResultRefused,
      ),
      CompetitionOutcome.failed => (Icons.error, l10n.importWizardTileFailed),
    };
    final facts = _facts(context, l10n);
    final notes = report.restored == null
        ? const <CompetitionNote>[]
        : CompetitionImportTexts.notes(l10n, _plan);
    final adjustments = report.restored == null
        ? const <String>[]
        : CompetitionImportTexts.adjustments(l10n, _plan);
    final mismatches = report.failure?.mismatches ?? const [];
    final (cmpIcon, cmp, cmpColor) = _comparison(l10n, scheme);
    final parts = [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                name,
                style: theme.textTheme.titleMedium?.copyWith(fontSize: 18),
              ),
            ),
          ),
          const SizedBox(width: 12),
          ImportStatusChip(
            field: l10n.importWizardOutcome,
            icon: icon,
            label: outcome,
            error: _failed,
            errorBorder: _failed,
          ),
        ],
      ),
      Text(_lead(l10n), style: theme.textTheme.bodyMedium),
      if (facts.isNotEmpty)
        ImportGrid(
          columns: layout.isNarrow ? 1 : 3,
          spacing: 24,
          children: [
            for (final (label, value) in facts)
              MergeSemantics(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: importLabel(context)),
                    const SizedBox(height: 2),
                    Text(value, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
          ],
        ),
      if (notes.isNotEmpty)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.importWizardAdjustments, style: importLabel(context)),
            for (final note in notes)
              // The settings are named one by one here.
              if (note.icon == Icons.tune)
                for (final text in adjustments) _note(Icons.tune, null, text)
              else
                _note(note.icon, note.title, note.text),
          ],
        ),
      if (mismatches.isNotEmpty)
        MismatchTable(mismatches: mismatches, pilots: pilots),
      ImportNote(
        icon: cmpIcon,
        iconColor: cmpColor,
        text: cmp,
        style: theme.textTheme.bodyMedium?.copyWith(color: cmpColor),
      ),
    ];
    return ImportCard(
      key: ValueKey('competition-import-result-${_plan.sourceCompNo}'),
      label: name,
      errorEdge: _failed,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, part) in parts.indexed) ...[
            if (i > 0) const SizedBox(height: 12),
            part,
          ],
        ],
      ),
    );
  }

  static Widget _note(IconData icon, String? title, String text) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: ImportNote(icon: icon, title: title, text: text),
  );

  String get _contestName =>
      report.target?.contestName ?? CompetitionImportTexts.name(_plan);

  String _lead(AppLocalizations l10n) => switch (report.outcome) {
    CompetitionOutcome.imported => l10n.importWizardLeadImported(
      CompetitionImportTexts.name(_plan),
    ),
    CompetitionOutcome.replaced => [
      l10n.importWizardLeadReplaced(_contestName),
      if (report.target?.changes case final changes? when changes.any)
        l10n.importWizardLeadDiscarded(
          CompetitionImportTexts.changes(l10n, changes).join(', '),
        ),
    ].join(' '),
    CompetitionOutcome.unchanged => l10n.importWizardLeadUnchanged(
      _contestName,
    ),
    CompetitionOutcome.refused => CompetitionImportTexts.refusal(
      l10n,
      report.refusalCode,
      _contestName,
    ),
    CompetitionOutcome.failed =>
      '${CompetitionImportTexts.failure(l10n, report.failure!)} '
          '${l10n.importWizardOthersFine}',
  };

  List<(String, String)> _facts(BuildContext context, AppLocalizations l10n) {
    String people(List<String> names) => names.isEmpty
        ? l10n.importWizardNone
        : CompetitionImportTexts.names(l10n, names);
    final date = (
      l10n.importWizardFactDate,
      CompetitionImportTexts.date(context, _plan),
    );
    final className = (l10n.importWizardFactClass, _plan.contest.sourceClass);
    final restored = report.restored;
    if (restored != null) {
      final left = [
        if (report.leftOut.isNotEmpty) people(report.leftOut),
        if (report.unusable > 0) l10n.importWizardUnusable(report.unusable),
      ];
      return [
        (l10n.importWizardFactContest, CompetitionImportTexts.name(_plan)),
        date,
        className,
        (
          l10n.importWizardFactParticipants,
          '${_plan.contest.participants.length - report.leftOut.length}',
        ),
        (l10n.importWizardColumnFlights, '${restored.flightCount}'),
        (
          l10n.importWizardFactStatus,
          CompetitionImportTexts.state(l10n, restored.finalState),
        ),
        (l10n.importWizardFactAdded, people(report.added)),
        (l10n.importWizardFactUpdated, people(report.updated)),
        (
          l10n.importWizardTileLeftOut,
          left.isEmpty ? l10n.importWizardNone : left.join(', '),
        ),
      ];
    }
    if (_failed) {
      return [
        date,
        className,
        (
          l10n.importWizardFactInFile,
          '${l10n.importWizardParticipants(_plan.contest.participants.length)}'
              ' · ${l10n.competitionImportRowFlights(_plan.flights.length)}',
        ),
      ];
    }
    return const [];
  }

  (IconData, String, Color) _comparison(
    AppLocalizations l10n,
    ColorScheme scheme,
  ) {
    final restored = report.restored;
    if (restored != null) {
      return (
        Icons.verified_outlined,
        l10n.importWizardCompared(restored.flightCount),
        scheme.onSurface,
      );
    }
    final failure = report.failure;
    if (failure == null) {
      return (
        Icons.remove_circle_outline,
        l10n.importWizardNotComparedNothing,
        scheme.onSurfaceVariant,
      );
    }
    return failure.code == RestoreFailure.comparisonFailed
        ? (
            Icons.error,
            l10n.importWizardComparedDiffer(
              failure.mismatchCount,
              _plan.flights.length,
            ),
            scheme.error,
          )
        : (
            Icons.remove_circle_outline,
            l10n.importWizardNotComparedStopped,
            scheme.onSurfaceVariant,
          );
  }
}

/// Every flight whose score differs from GliderScore's. It scrolls sideways
/// when it does not fit.
class MismatchTable extends StatelessWidget {
  const MismatchTable({
    super.key,
    required this.mismatches,
    required this.pilots,
  });

  final List<RestoreMismatch> mismatches;

  /// The names of the pilots, by GliderScore number.
  final Map<int, String> pilots;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final number = NumberFormat('0.####', l10n.localeName);
    String score(num? value) =>
        value == null ? l10n.importWizardMismatchNone : number.format(value);
    final head = theme.textTheme.titleSmall;
    return Container(
      key: const ValueKey('import-mismatches'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Text(l10n.importWizardMismatchTitle, style: head),
          ),
          LayoutBuilder(
            builder: (context, constraints) => _SidewaysScroll(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: constraints.maxWidth < 520
                      ? 520
                      : constraints.maxWidth,
                ),
                child: DataTable(
                  headingRowColor: WidgetStatePropertyAll(
                    scheme.surfaceContainer,
                  ),
                  headingTextStyle: head,
                  dataTextStyle: theme.textTheme.bodyMedium?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                  headingRowHeight: 40,
                  dataRowMinHeight: 36,
                  dataRowMaxHeight: double.infinity,
                  horizontalMargin: 12,
                  columnSpacing: 24,
                  columns: [
                    DataColumn(label: Text(l10n.importWizardMismatchRound)),
                    DataColumn(label: Text(l10n.importWizardMismatchGroup)),
                    DataColumn(label: Text(l10n.importWizardMismatchPilot)),
                    const DataColumn(numeric: true, label: Text('GliderScore')),
                    const DataColumn(numeric: true, label: Text('Soar Score')),
                  ],
                  rows: [
                    for (final m in mismatches)
                      DataRow(
                        cells: [
                          DataCell(Text('${m.roundNo}')),
                          DataCell(
                            Text(
                              m.reflightNo > 0
                                  ? l10n.importWizardMismatchReflight(
                                      '${m.groupNo}',
                                      m.reflightNo,
                                    )
                                  : '${m.groupNo}',
                            ),
                          ),
                          DataCell(
                            Text(
                              pilots[m.sourcePilotNo] == null
                                  ? '${m.sourcePilotNo}'
                                  : '${pilots[m.sourcePilotNo]} '
                                        '(${m.sourcePilotNo})',
                            ),
                          ),
                          DataCell(Text(score(m.expected))),
                          DataCell(Text(score(m.actual))),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A sideways scroll area with a scrollbar of its own.
class _SidewaysScroll extends StatefulWidget {
  const _SidewaysScroll({required this.child});

  final Widget child;

  @override
  State<_SidewaysScroll> createState() => _SidewaysScrollState();
}

class _SidewaysScrollState extends State<_SidewaysScroll> {
  final ScrollController _controller = ScrollController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scrollbar(
    controller: _controller,
    thumbVisibility: true,
    child: SingleChildScrollView(
      controller: _controller,
      scrollDirection: Axis.horizontal,
      child: widget.child,
    ),
  );
}

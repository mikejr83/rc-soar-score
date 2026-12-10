import 'package:material_ui/material_ui.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../api_client_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../services/pilot_import/pilot_account_finder.dart';
import '../../services/pilot_import/pilot_import.dart';
import '../api_error_text.dart';
import '../participants/directory_source.dart';
import '../settings/about_setting.dart'
    show AboutSetting, ExternalLinkOpener, openInBrowser;

/// Where the CSV pilot file format is described, and its template.
const pilotCsvSchemaUrl =
    '${AboutSetting.sourceCodeUrl}/blob/master/docs/import-pilots-from-csv.md';
const pilotCsvTemplateUrl =
    '${AboutSetting.sourceCodeUrl}/raw/master/docs/pilots-template.csv';

/// Imports pilots from a [source] into the director's participants: choose the
/// file, review what was found, then save. A GliderScore database is read
/// through the API; a CSV file is read in the app.
///
/// Returns true when participants were added or updated, so the caller can
/// reload its list. Does nothing when the build has no pilot import for the
/// source.
Future<bool> importPilots(
  BuildContext context, {
  PilotImportSource source = PilotImportSource.gliderScore,
}) async {
  final store = PilotImportStore.current;
  if (store == null || !store.sources.contains(source)) return false;
  final PilotImportController controller;
  if (source == PilotImportSource.csv) {
    controller = PilotImportController.csv(store: store);
  } else {
    final client = apiClientOf(context);
    if (client == null) return false;
    controller = PilotImportController(
      store: store,
      readFile: (path) {
        final read = GliderScoreFiles.current.read;
        return read != null
            ? read(client, path)
            : client.importGliderScore(path, tables: const ['Pilots']);
      },
    );
  }
  final accounts = source == PilotImportSource.csv
      ? directoryUpdatesOf(context)
      : null;
  final changed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PilotImportDialog(
      controller: controller,
      // The directory step is for a CSV import of a signed-in director who
      // is online.
      accountFinder: accounts == null ? null : PilotAccountFinder(accounts),
    ),
  );
  controller.dispose();
  return changed ?? false;
}

/// The pilot import dialog; [controller] holds the state.
class PilotImportDialog extends StatefulWidget {
  const PilotImportDialog({
    super.key,
    required this.controller,
    this.opener = openInBrowser,
    this.accountFinder,
  });

  final PilotImportController controller;

  /// Finds pilot accounts for the pilots a CSV import saved, or null when
  /// the director cannot use the directory (signed out or offline).
  final PilotAccountFinder? accountFinder;

  /// Opens the schema and template links; replaced in tests.
  final ExternalLinkOpener opener;

  @override
  State<PilotImportDialog> createState() => _PilotImportDialogState();
}

class _PilotImportDialogState extends State<PilotImportDialog> {
  PilotImportController get _c => widget.controller;

  PilotAccountStep? _accounts;

  /// The "Find pilot accounts" step, made once the import is saved.
  PilotAccountStep? get _accountStep {
    final finder = widget.accountFinder;
    final outcome = _c.outcome;
    if (_accounts != null || finder == null || outcome == null) {
      return _accounts;
    }
    final step = PilotAccountStep(
      finder: finder,
      profiles: [...outcome.added, ...outcome.updated],
    );
    if (!step.offered) return null;
    step.addListener(() {
      if (mounted) setState(() {});
    });
    return _accounts = step;
  }

  @override
  void dispose() {
    _accounts?.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // A CSV import waits on its explanation and a Choose file button: a
    // browser only opens its file dialog for a click.
    if (_c.source == PilotImportSource.csv) return;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final chosen = await _c.chooseAndRead();
      if (!chosen && mounted) Navigator.of(context).pop(false);
    });
  }

  bool get _saved {
    final outcome = _c.outcome;
    return outcome != null &&
        (outcome.added.isNotEmpty || outcome.updated.isNotEmpty);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _c,
    builder: (context, _) {
      final l10n = AppLocalizations.of(context);
      return AlertDialog(
        key: const ValueKey('pilot-import-dialog'),
        title: Text(
          _c.source == PilotImportSource.csv
              ? l10n.pilotImportCsvTitle
              : l10n.pilotImportTitle,
        ),
        content: SizedBox(width: 640, child: _content(context, l10n)),
        actions: _actions(context, l10n),
      );
    },
  );

  Widget _content(BuildContext context, AppLocalizations l10n) =>
      switch (_c.step) {
        PilotImportStep.idle =>
          _c.source == PilotImportSource.csv
              ? _csvIntro(context, l10n)
              : _busy(l10n.pilotImportChoosing),
        PilotImportStep.reading => _busy(
          l10n.pilotImportReading(_c.fileName ?? ''),
        ),
        PilotImportStep.applying => _busy(l10n.pilotImportSaving),
        PilotImportStep.review => PilotImportReviewList(controller: _c),
        PilotImportStep.done => _done(l10n),
        PilotImportStep.failed => _failed(l10n),
      };

  /// What a CSV import is, and where its file format is described.
  Widget _csvIntro(BuildContext context, AppLocalizations l10n) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(l10n.pilotImportCsvIntro, key: const ValueKey('pilot-import-intro')),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        children: [
          TextButton.icon(
            key: const ValueKey('pilot-import-schema-link'),
            onPressed: () => _open(pilotCsvSchemaUrl),
            icon: const Icon(Icons.description_outlined, size: 18),
            label: Text(l10n.pilotImportCsvSchemaLink),
          ),
          TextButton.icon(
            key: const ValueKey('pilot-import-template-link'),
            onPressed: () => _open(pilotCsvTemplateUrl),
            icon: const Icon(Icons.download_outlined, size: 18),
            label: Text(l10n.pilotImportCsvTemplateLink),
          ),
        ],
      ),
    ],
  );

  Future<void> _open(String url) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context).pilotImportCsvLinkFailed;
    var opened = false;
    try {
      opened = await widget.opener(Uri.parse(url));
    } on Object {
      opened = false;
    }
    if (!opened) messenger.showSnackBar(SnackBar(content: Text(failed)));
  }

  Widget _busy(String label) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Row(
      children: [
        const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
        const SizedBox(width: 16),
        Expanded(child: Text(label)),
      ],
    ),
  );

  Widget _done(AppLocalizations l10n) {
    final o = _c.outcome!;
    final accounts = _accountStep;
    final result = Text(
      l10n.pilotImportDone(
        o.added.length,
        o.updated.length,
        o.unchanged,
        o.skipped,
      ),
      key: const ValueKey('pilot-import-result'),
    );
    if (accounts == null) return result;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        result,
        const SizedBox(height: 16),
        PilotAccountsPanel(step: accounts),
      ],
    );
  }

  Widget _failed(AppLocalizations l10n) {
    final error = _c.error!;
    final String text;
    if (_c.managedElsewhereRefused) {
      text = l10n.pilotImportManagedElsewhereNow;
    } else if (_c.linkReviewPending) {
      text = l10n.pilotImportLinkReviewPending;
    } else if (_c.changedDuringReview) {
      text = l10n.pilotImportChangedDuringReview;
    } else if (error is ApiHttpError &&
        error.error?.code == 'import_unavailable') {
      text = l10n.pilotImportUnavailable;
    } else {
      text = l10n.pilotImportFailed(apiErrorText(error));
    }
    return Text(
      text,
      key: const ValueKey('pilot-import-error'),
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    );
  }

  List<Widget> _actions(BuildContext context, AppLocalizations l10n) {
    void close() => Navigator.of(context).pop(_saved);
    switch (_c.step) {
      case PilotImportStep.idle:
        if (_c.source != PilotImportSource.csv) return const [];
        return [
          TextButton(onPressed: close, child: Text(l10n.cancelButton)),
          FilledButton(
            key: const ValueKey('pilot-import-choose-file'),
            onPressed: _c.chooseAndRead,
            child: Text(l10n.pilotImportChooseButton),
          ),
        ];
      case PilotImportStep.reading:
      case PilotImportStep.applying:
        return const [];
      case PilotImportStep.review:
        final plan = _c.plan;
        final any = plan.added + plan.updated + plan.unchanged > 0;
        return [
          Text(
            l10n.pilotImportPlan(
              plan.added,
              plan.updated,
              plan.unchanged,
              plan.skipped,
            ),
            key: const ValueKey('pilot-import-plan'),
          ),
          TextButton(onPressed: close, child: Text(l10n.cancelButton)),
          FilledButton(
            key: const ValueKey('pilot-import-confirm'),
            onPressed: any && !_c.needsOneTimeChoice ? _c.apply : null,
            child: Text(l10n.pilotImportConfirm),
          ),
        ];
      case PilotImportStep.done:
        final accounts = _accounts;
        return [
          FilledButton(
            key: const ValueKey('pilot-import-done'),
            // A request to the directory finishes first.
            onPressed: accounts != null && accounts.busy ? null : close,
            child: Text(l10n.pilotImportDoneButton),
          ),
        ];
      case PilotImportStep.failed:
        return [
          TextButton(onPressed: close, child: Text(l10n.cancelButton)),
          if (_c.changedDuringReview)
            FilledButton(
              key: const ValueKey('pilot-import-review-again'),
              onPressed: _c.reviewAgain,
              child: Text(l10n.pilotImportReviewAgain),
            )
          else if (_c.canChooseAgain)
            FilledButton(
              key: const ValueKey('pilot-import-choose-again'),
              onPressed: _c.reviewAgain,
              child: Text(l10n.pilotImportChooseAgain),
            ),
        ];
    }
  }
}

/// The review of the pilots a file holds: new, updated and "maybe" ones,
/// each with its choice. Shared by the pilot and the competition import.
class PilotImportReviewList extends StatelessWidget {
  const PilotImportReviewList({super.key, required this.controller});

  final PilotImportController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final review = controller.review!;
    final draft = review.draft;
    final news = <int>[], updates = <int>[], maybes = <int>[];
    for (var i = 0; i < review.matches.length; i++) {
      final match = review.matches[i];
      if (match.isDuplicateInFile || match.kind == PilotMatchKind.likely) {
        maybes.add(i);
      } else if (match.kind == PilotMatchKind.exact) {
        updates.add(i);
      } else {
        news.add(i);
      }
    }
    final csv = controller.source == PilotImportSource.csv;
    final notes = _notes(context, l10n, draft, csv: csv);
    if (review.matches.isEmpty) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (csv ? _csvRefusal(l10n, draft) : null) ?? l10n.pilotImportNoPilots,
            key: const ValueKey('pilot-import-empty'),
          ),
          ...notes,
        ],
      );
    }
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 460),
      child: ListView(
        shrinkWrap: true,
        children: [
          Text(l10n.pilotImportReviewIntro),
          if (controller.linksManagedElsewhere) _managedElsewhere(l10n),
          ...notes,
          if (maybes.isNotEmpty) ...[
            _heading(context, l10n.pilotImportMaybeHeading(maybes.length)),
            Text(
              csv ? l10n.pilotImportCsvMaybeHint : l10n.pilotImportMaybeHint,
              key: const ValueKey('pilot-import-maybe-hint'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            for (final i in maybes) _MaybeRow(controller: controller, index: i),
          ],
          if (updates.isNotEmpty) ...[
            _heading(context, l10n.pilotImportUpdateHeading(updates.length)),
            for (final i in updates)
              if (review.matches[i].remembered)
                _MaybeRow(controller: controller, index: i)
              else
                _CheckRow(controller: controller, index: i),
          ],
          if (news.isNotEmpty) ...[
            _heading(context, l10n.pilotImportNewHeading(news.length)),
            for (final i in news) _CheckRow(controller: controller, index: i),
          ],
        ],
      ),
    );
  }

  /// Another installation manages the remembered links: say so, and offer
  /// the import that leaves them alone.
  Widget _managedElsewhere(AppLocalizations l10n) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      key: const ValueKey('pilot-import-managed-elsewhere'),
      children: [
        Text(
          controller.importingWithoutLinks
              ? l10n.pilotImportWithoutLinksActive
              : l10n.pilotImportManagedElsewhere,
        ),
        if (!controller.importingWithoutLinks)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: OutlinedButton(
              key: const ValueKey('pilot-import-without-links'),
              onPressed: controller.importWithoutRememberedLinks,
              child: Text(l10n.pilotImportWithoutLinks),
            ),
          ),
      ],
    ),
  );

  static Widget _heading(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 4),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );

  /// Why a CSV file was refused outright, or null when it was readable.
  static String? _csvRefusal(AppLocalizations l10n, PilotImportDraft draft) {
    for (final w in draft.warnings) {
      switch (w.code) {
        case PilotImportWarning.csvEmpty:
          return l10n.pilotImportCsvEmpty;
        case PilotImportWarning.csvMissingColumn:
          return l10n.pilotImportCsvMissingColumn(w.detail ?? '');
        case PilotImportWarning.csvTooManyRows:
          return l10n.pilotImportCsvTooManyRows(
            int.tryParse(w.detail ?? '') ?? 0,
            CsvPilotReader.maxRows,
          );
        case PilotImportWarning.csvTooLarge:
          return l10n.pilotImportCsvTooLarge(CsvPilotReader.maxBytes ~/ 1024);
        case PilotImportWarning.csvUnreadable:
          return l10n.pilotImportCsvUnreadable;
      }
    }
    return null;
  }

  /// Row numbers for a sentence: the first few, then an ellipsis.
  static String _rows(Iterable<int?> rows) {
    final list = [for (final r in rows) ?r];
    final shown = list.take(10).join(', ');
    return list.length > 10 ? '$shown, …' : shown;
  }

  List<Widget> _notes(
    BuildContext context,
    AppLocalizations l10n,
    PilotImportDraft draft, {
    bool csv = false,
  }) {
    final style = Theme.of(context).textTheme.bodySmall;
    if (csv) {
      final badEmails = [
        for (final p in draft.pilots)
          for (final w in p.warnings)
            if (w.code == PilotImportWarning.emailInvalid) w.sourceRow,
      ];
      final noCountry = draft.pilots
          .where((p) => p.warnings.any((w) => w.code.startsWith('country_')))
          .length;
      final unused = [
        for (final w in draft.warnings)
          if (w.code == PilotImportWarning.csvUnknownColumns) w.detail ?? '',
      ];
      final lines = <String>[
        if (draft.skipped.isNotEmpty)
          l10n.pilotImportCsvSkippedRows(
            draft.skipped.length,
            _rows(draft.skipped.map((s) => s.sourceRow)),
          ),
        if (badEmails.isNotEmpty)
          l10n.pilotImportCsvBadEmails(badEmails.length, _rows(badEmails)),
        if (noCountry > 0) l10n.pilotImportCountryNote(noCountry),
        for (final columns in unused) l10n.pilotImportCsvUnusedColumns(columns),
      ];
      return [
        for (final line in lines)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(line, style: style),
          ),
      ];
    }
    final skipped = draft.skipped.length;
    final noCountry = draft.pilots
        .where((p) => p.warnings.any((w) => w.code.startsWith('country_')))
        .length;
    final dropped = [
      for (final entry in draft.droppedFieldCounts.entries)
        if (entry.value > 0) entry.key,
    ];
    final lines = <String>[
      if (draft.warnings.any((w) => w.code == PilotImportWarning.rowsTruncated))
        l10n.pilotImportTruncated,
      if (draft.excludedTestUsers > 0)
        l10n.pilotImportTestPilots(draft.excludedTestUsers),
      if (skipped > 0) l10n.pilotImportSkippedRows(skipped),
      if (noCountry > 0) l10n.pilotImportCountryNote(noCountry),
      if (dropped.isNotEmpty)
        l10n.pilotImportDroppedDetails(dropped.join(', ')),
    ];
    return [
      for (final line in lines)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(line, style: style),
        ),
    ];
  }
}

String _details(PilotDraft p) => [
  if (p.email != null) p.email!,
  if (p.club != null) p.club!,
  [?p.city, ?p.state].join(', '),
  if (p.country != null) p.country!,
].where((s) => s.isNotEmpty).join(' · ');

String _fieldName(AppLocalizations l10n, String field) => switch (field) {
  'firstName' => l10n.pilotImportFieldFirstName,
  'lastName' => l10n.pilotImportFieldLastName,
  'email' => l10n.pilotImportFieldEmail,
  'faiNumber' => l10n.pilotImportFieldFai,
  'nationalOrgId' => l10n.pilotImportFieldNationalId,
  'club' => l10n.pilotImportFieldClub,
  'city' => l10n.pilotImportFieldCity,
  'state' => l10n.pilotImportFieldState,
  'country' => l10n.pilotImportFieldCountry,
  _ => field,
};

/// A new pilot or one that matches a participant: include or leave out.
class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.controller, required this.index});

  final PilotImportController controller;
  final int index;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selection = controller.selections[index];
    final match = selection.match;
    final draft = match.draft;
    final no = draft.sourcePilotNo ?? draft.sourceRow;
    final exact = match.kind == PilotMatchKind.exact;
    final included = selection.choice != PilotImportChoice.skip;
    final details = _details(draft);
    final linked = match.remembered && match.candidateIds.length == 1
        ? controller.review!.profile(match.candidateIds.single)
        : null;
    final note = !exact
        ? null
        : match.changes.isEmpty
        ? l10n.pilotImportNothingNew
        : l10n.pilotImportWillUpdate(
            match.changes.map((c) => _fieldName(l10n, c.field)).join(', '),
          );
    return CheckboxListTile(
      key: ValueKey('pilot-import-row-$no'),
      controlAffinity: ListTileControlAffinity.leading,
      dense: true,
      value: included,
      onChanged: (value) => controller.choose(
        index,
        value == true
            ? (exact ? PilotImportChoice.update : PilotImportChoice.add)
            : PilotImportChoice.skip,
      ),
      title: Text('${draft.firstName} ${draft.lastName}'),
      subtitle: Text(
        [
          if (linked != null)
            l10n.pilotImportLinkedTo('${linked.firstName} ${linked.lastName}'),
          if (match.sourceChanged) l10n.pilotImportSourceChanged,
          for (final change in match.sourceChanges)
            l10n.pilotImportSourceFieldChange(
              _fieldName(l10n, change.field),
              change.from ?? '—',
              change.to,
            ),
          ?note,
          if (details.isNotEmpty) details,
        ].join('\n'),
      ),
    );
  }
}

/// A pilot who might be a participant already: a person decides.
class _MaybeRow extends StatelessWidget {
  const _MaybeRow({required this.controller, required this.index});

  final PilotImportController controller;
  final int index;

  static const _skip = 'skip';
  static const _add = 'add';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final selection = controller.selections[index];
    final match = selection.match;
    final draft = match.draft;
    final review = controller.review!;
    final no = draft.sourcePilotNo ?? draft.sourceRow;
    final current = switch (selection.choice) {
      PilotImportChoice.skip => _skip,
      PilotImportChoice.add => _add,
      PilotImportChoice.update => 'update:${selection.targetProfileId?.value}',
    };
    final linked = match.remembered && match.candidateIds.isNotEmpty
        ? review.profile(match.candidateIds.first)
        : null;
    final notes = [
      if (linked != null)
        l10n.pilotImportLinkedTo('${linked.firstName} ${linked.lastName}'),
      if (match.sourceChanged) l10n.pilotImportSourceChanged,
      if (match.linkReview) l10n.pilotImportLinkReview,
      if (match.conflict) l10n.pilotImportConflict,
      if (match.duplicateOfSourceRow != null)
        l10n.pilotImportCsvDuplicateOfRow(match.duplicateOfSourceRow!)
      else if (match.isDuplicateInFile)
        l10n.pilotImportDuplicateInFile,
      for (final change in match.sourceChanges)
        l10n.pilotImportSourceFieldChange(
          _fieldName(l10n, change.field),
          change.from ?? '—',
          change.to,
        ),
      _details(draft),
    ].where((s) => s.isNotEmpty).join('\n');
    return ListTile(
      key: ValueKey('pilot-import-row-$no'),
      dense: true,
      title: Text('${draft.firstName} ${draft.lastName}'),
      subtitle: notes.isEmpty ? null : Text(notes),
      // A pilot whose link waits for a decision cannot be chosen for.
      trailing: match.linkReview
          ? Text(
              l10n.pilotImportChoiceSkip,
              key: ValueKey('pilot-import-held-$no'),
            )
          : SizedBox(
              width: 180,
              child: DropdownButton<String>(
                key: ValueKey('pilot-import-choice-$no'),
                isExpanded: true,
                value: current,
                onChanged: (value) {
                  if (value == null) return;
                  if (value == _skip) {
                    controller.choose(index, PilotImportChoice.skip);
                  } else if (value == _add) {
                    controller.choose(index, PilotImportChoice.add);
                  } else {
                    controller.choose(
                      index,
                      PilotImportChoice.update,
                      target: Id.parse(value.substring('update:'.length)),
                    );
                  }
                },
                items: [
                  DropdownMenuItem(
                    value: _skip,
                    child: Text(
                      l10n.pilotImportChoiceSkip,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  DropdownMenuItem(
                    value: _add,
                    child: Text(
                      l10n.pilotImportChoiceAdd,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  for (final id in _options(match, review))
                    DropdownMenuItem(
                      value: 'update:${id.value}',
                      child: Tooltip(
                        message: l10n.pilotImportChoiceUpdate(
                          _name(review.profile(id)),
                        ),
                        child: Text(
                          l10n.pilotImportChoiceUpdate(
                            _name(review.profile(id)),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  /// The participants the pilot can be linked to. A remembered match offers
  /// every participant, so a wrong link can be corrected; the others offer
  /// the candidates the file matched.
  static List<Id> _options(PilotMatch match, PilotImportReview review) {
    if (!match.remembered) return match.candidateIds;
    final others = [
      for (final p in review.existing)
        if (!match.candidateIds.contains(p.id)) p,
    ]..sort((a, b) => _name(a).compareTo(_name(b)));
    return [...match.candidateIds, for (final p in others) p.id];
  }

  static String _name(ParticipantProfile? p) =>
      p == null ? '?' : '${p.firstName} ${p.lastName}';
}

/// The optional "Find pilot accounts" step on the done screen of a CSV
/// import: an offer, the accounts found with a choice each, and the outcome
/// of linking them.
class PilotAccountsPanel extends StatelessWidget {
  const PilotAccountsPanel({super.key, required this.step});

  final PilotAccountStep step;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: step,
    builder: (context, _) {
      final l10n = AppLocalizations.of(context);
      return Column(
        key: const ValueKey('pilot-accounts'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: switch (step.stage) {
          PilotAccountStage.offer => [
            Text(l10n.pilotAccountsOffer),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              key: const ValueKey('pilot-accounts-find'),
              onPressed: step.search,
              icon: const Icon(Icons.person_search_outlined, size: 18),
              label: Text(l10n.pilotAccountsFindButton),
            ),
          ],
          PilotAccountStage.searching => [_busy(l10n.pilotAccountsSearching)],
          PilotAccountStage.linking => [_busy(l10n.pilotAccountsLinking)],
          PilotAccountStage.found ||
          PilotAccountStage.linked => _found(context, l10n),
        },
      );
    },
  );

  static Widget _busy(String label) => Row(
    children: [
      const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(strokeWidth: 3),
      ),
      const SizedBox(width: 12),
      Expanded(child: Text(label)),
    ],
  );

  List<Widget> _found(BuildContext context, AppLocalizations l10n) {
    final small = Theme.of(context).textTheme.bodySmall;
    final error = TextStyle(color: Theme.of(context).colorScheme.error);
    final result = step.linkResult;
    final matches = step.matches;
    return [
      if (result != null && result.linked.isNotEmpty)
        Text(
          l10n.pilotAccountsLinked(result.linked.length),
          key: const ValueKey('pilot-accounts-linked'),
        ),
      if (result != null && result.failed.isNotEmpty)
        Text(
          l10n.pilotAccountsLinkFailed(result.failed.length),
          key: const ValueKey('pilot-accounts-link-failed'),
          style: error,
        ),
      if (result != null && result.notTried.isNotEmpty)
        Text(
          l10n.pilotAccountsRateLimited(result.notTried.length),
          key: const ValueKey('pilot-accounts-link-limited'),
          style: error,
        ),
      if (step.unavailable)
        Text(
          l10n.pilotAccountsUnavailable,
          key: const ValueKey('pilot-accounts-unavailable'),
          style: error,
        )
      else if (matches.isEmpty && (result == null || result.linked.isEmpty))
        Text(
          l10n.pilotAccountsNoneFound,
          key: const ValueKey('pilot-accounts-none'),
        ),
      if (matches.isNotEmpty) ...[
        Text(
          l10n.pilotAccountsFoundHeading(matches.length),
          style: Theme.of(context).textTheme.titleSmall,
        ),
        Text(l10n.pilotAccountsFoundHint, style: small),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 260),
          child: ListView(
            shrinkWrap: true,
            children: [
              for (final m in matches)
                CheckboxListTile(
                  key: ValueKey('pilot-accounts-row-${m.profile.id.value}'),
                  controlAffinity: ListTileControlAffinity.leading,
                  dense: true,
                  value: step.isChosen(m),
                  onChanged: (v) => step.choose(m, chosen: v == true),
                  title: Text('${m.profile.firstName} ${m.profile.lastName}'),
                  subtitle: Text(
                    [
                      ?m.entry.club,
                      ?m.entry.city,
                      ?m.entry.country,
                    ].where((s) => s.isNotEmpty).join(' · '),
                  ),
                ),
            ],
          ),
        ),
        FilledButton(
          key: const ValueKey('pilot-accounts-link'),
          // Held back until every row is checked: an account that fits two
          // rows is withheld only once both have been looked up.
          onPressed: step.chosenCount == 0 || step.notChecked > 0
              ? null
              : step.link,
          child: Text(l10n.pilotAccountsLinkButton(step.chosenCount)),
        ),
      ],
      if (step.skipped > 0)
        Text(
          l10n.pilotAccountsSkipped(step.skipped),
          key: const ValueKey('pilot-accounts-skipped'),
          style: small,
        ),
      if (step.notChecked > 0) ...[
        Text(
          step.rateLimited
              ? l10n.pilotAccountsRateLimited(step.notChecked)
              : l10n.pilotAccountsNotChecked(step.notChecked),
          key: const ValueKey('pilot-accounts-not-checked'),
          style: error,
        ),
        TextButton(
          key: const ValueKey('pilot-accounts-check-rest'),
          onPressed: step.search,
          child: Text(l10n.pilotAccountsCheckRest),
        ),
      ],
    ];
  }
}

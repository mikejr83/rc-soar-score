import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../services/pilot_import/pilot_account_finder.dart';
import '../../services/pilot_import/pilot_import.dart';
import '../api_error_text.dart';
import '../participants/directory_source.dart';
import 'pilot_review_list.dart';
import '../settings/about_setting.dart'
    show AboutSetting, ExternalLinkOpener, openInBrowser;

/// Where the CSV pilot file format is described, and its template.
const pilotCsvSchemaUrl =
    '${AboutSetting.sourceCodeUrl}/blob/master/docs/import-pilots-from-csv.md';
const pilotCsvTemplateUrl =
    '${AboutSetting.sourceCodeUrl}/raw/master/docs/pilots-template.csv';

/// Imports pilots from a CSV file into the director's participants: choose the
/// file, review what was found, then save. The file is read in the app.
///
/// Returns true when participants were added or updated, so the caller can
/// reload its list. Does nothing when the build has no CSV import.
Future<bool> importPilotsFromCsv(BuildContext context) async {
  final store = PilotImportStore.current;
  if (store == null || !store.sources.contains(PilotImportSource.csv)) {
    return false;
  }
  final controller = PilotImportController.csv(store: store);
  final accounts = directoryUpdatesOf(context);
  final changed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PilotImportDialog(
      controller: controller,
      // The directory step is for a signed-in director who is online.
      accountFinder: accounts == null ? null : PilotAccountFinder(accounts),
    ),
  );
  controller.dispose();
  return changed ?? false;
}

/// The dialog of the CSV pilot import; [controller] holds the state.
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
        title: Text(l10n.pilotImportCsvTitle),
        content: SizedBox(width: 760, child: _content(context, l10n)),
        actions: _actions(context, l10n),
      );
    },
  );

  Widget _content(BuildContext context, AppLocalizations l10n) =>
      switch (_c.step) {
        PilotImportStep.idle => _csvIntro(context, l10n),
        PilotImportStep.reading => _busy(
          l10n.pilotImportReading(_c.fileName ?? ''),
        ),
        PilotImportStep.applying => _busy(l10n.pilotImportSaving),
        PilotImportStep.review => SingleChildScrollView(
          padding: const EdgeInsets.all(4),
          child: PilotImportReviewList(controller: _c),
        ),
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
    if (_c.changedDuringReview) {
      text = l10n.pilotImportChangedDuringReview;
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
          TextButton(onPressed: close, child: Text(l10n.cancelButton)),
          FilledButton(
            key: const ValueKey('pilot-import-confirm'),
            onPressed: any ? _c.apply : null,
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

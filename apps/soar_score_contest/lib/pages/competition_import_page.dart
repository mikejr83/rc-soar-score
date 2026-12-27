import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../api_client_provider.dart';
import '../l10n/app_localizations.dart';
import '../router.dart';
import '../services/competition_import/competition_import.dart';
import '../services/gliderscore_import/import_wizard_status.dart';
import '../services/pilot_import/pilot_import.dart';
import '../widgets/api_error_text.dart';
import '../widgets/competition_import/competition_import_texts.dart';
import '../widgets/competition_import/competitions_step.dart';
import '../widgets/competition_import/import_review_step.dart';
import '../widgets/competition_import/import_summary_step.dart';
import '../widgets/gliderscore_import/import_file_step.dart';
import '../widgets/gliderscore_import/import_ui.dart';
import '../widgets/gliderscore_import/import_wizard_state.dart';
import '../widgets/new_contest/wizard_banner.dart';
import '../widgets/new_contest/wizard_confirm_dialog.dart';
import '../widgets/new_contest/wizard_footer.dart';
import '../widgets/new_contest/wizard_scaffold.dart';
import '../widgets/pilot_import/pilot_review_list.dart';
import '../widgets/unsaved_changes_guard.dart';

/// Imports competitions of a GliderScore database as contests, in five steps:
/// choose the file, choose competitions, review their pilots, look over what
/// will happen, and read what did.
///
/// Nothing is written before Import on the fourth step. The router opens the
/// page only in a build with a [CompetitionImportStore].
class CompetitionImportPage extends StatefulWidget {
  const CompetitionImportPage({
    super.key,
    required this.store,
    this.guard,
    this.controller,
  });

  final CompetitionImportStore store;

  /// Lets the route's `onExit` ask before choices are lost.
  final UnsavedChangesGuard? guard;

  /// Replaces the page's own controller in tests; the page disposes it.
  final CompetitionImportController? controller;

  @override
  State<CompetitionImportPage> createState() => _CompetitionImportPageState();
}

class _CompetitionImportPageState extends State<CompetitionImportPage>
    with ImportWizardState<CompetitionImportPage> {
  static const _file = 1, _competitions = 2, _pilots = 3, _review = 4;
  static const _summary = 5;

  late final CompetitionImportController _c =
      widget.controller ?? _newController();

  CompetitionImportController _newController() => CompetitionImportController(
    store: widget.store,
    readFile: (path) {
      final client = apiClientOf(context);
      if (client == null) throw StateError('no server to read the file');
      return CompetitionImportController.read(client, path);
    },
  );

  CompetitionGroup? _filter;

  @override
  Listenable get wizard => _c;
  @override
  PilotImportStore get wizardStore => widget.store;
  @override
  UnsavedChangesGuard? get wizardGuard => widget.guard;
  @override
  String get parentPath => homePath;
  @override
  DateTime? get finishedAt => _c.finishedAt;

  @override
  int get stepNumber => switch (_c.step) {
    CompetitionImportStep.idle ||
    CompetitionImportStep.reading ||
    CompetitionImportStep.failed => _file,
    CompetitionImportStep.competitions => _competitions,
    CompetitionImportStep.pilots => _pilots,
    CompetitionImportStep.confirm || CompetitionImportStep.applying => _review,
    CompetitionImportStep.done => _summary,
  };

  @override
  ImportWizardPhase get phase => switch (_c.step) {
    CompetitionImportStep.applying => ImportWizardPhase.writing,
    CompetitionImportStep.done => ImportWizardPhase.finished,
    _ => ImportWizardPhase.preparing,
  };

  @override
  bool get hasChoices =>
      _c.chosenTotal > 0 &&
      // Closing a review with nothing to import loses nothing.
      !(_c.step == CompetitionImportStep.confirm && _c.nothingToWrite);

  @override
  List<WizardConfirmItem> lostChoices(AppLocalizations l10n) => [
    WizardConfirmItem(
      Icons.checklist,
      l10n.importWizardLeaveCompetitions(_c.chosenTotal),
    ),
    if (_c.pilots.answersChanged)
      WizardConfirmItem(
        Icons.how_to_reg_outlined,
        l10n.importWizardLeaveAnswers,
      ),
  ];

  @override
  String finishedMessage(AppLocalizations l10n) => l10n.importWizardFinished;

  @override
  void dispose() {
    super.dispose();
    _c.dispose();
  }

  void _choose() => unawaited(() async {
    await chooseFile(_c.chooseAndRead, fileRead: _c.fileRead);
    // Another file has other groups.
    if (mounted) setState(() => _filter = null);
  }());

  void _open(int step) {
    switch (step) {
      case _file:
        _c.backToFile();
      case _competitions:
        _c.backToCompetitions();
      case _pilots when _c.pilotsReviewed:
        _c.backToPilots();
      case _review:
        _c.continueToConfirm();
    }
  }

  bool _reached(int step) => switch (step) {
    _file => true,
    _competitions => _c.visited(CompetitionImportStep.competitions),
    _pilots => _c.visited(CompetitionImportStep.pilots),
    _review => _c.visited(CompetitionImportStep.confirm) && _c.canConfirm,
    _ => false,
  };

  ImportFileState get _fileState => switch (_c.step) {
    CompetitionImportStep.reading => ImportFileState.reading,
    CompetitionImportStep.failed => ImportFileState.failed,
    _ when readerMissing => ImportFileState.readerMissing,
    _ when _c.fileRead => ImportFileState.read,
    _ => ImportFileState.none,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final layout = ImportLayout.of(context);
    final step = stepNumber;
    final steps = stepEntries(
      l10n,
      [
        l10n.importWizardStepFile,
        l10n.importWizardStepCompetitions,
        l10n.importWizardStepPilots,
        l10n.importWizardStepReview,
        l10n.importWizardStepSummary,
      ],
      reached: _reached,
      attention:
          _fileState == ImportFileState.failed && step == _file ||
          _c.changedDuringReview && step == _pilots,
      currentText: switch (_c.step) {
        CompetitionImportStep.reading => l10n.importWizardStatusReading,
        CompetitionImportStep.applying => l10n.importWizardStatusImporting,
        _ => null,
      },
    );
    return WizardScaffold(
      steps: steps,
      step: step,
      onSelect: _open,
      wide: layout == ImportLayout.wide,
      scroll: scroll,
      headingFocus: headingFocus,
      navigationLocked: phase != ImportWizardPhase.preparing,
      maxContentWidth: 960,
      maxIntroWidth: 680,
      contentPadding: layout.contentPadding,
      listTitle: l10n.importWizardTitle,
      listSubtitle: _c.fileName ?? l10n.importWizardNoFile,
      listSubtitleIcon: Icons.description_outlined,
      listNote: phase == ImportWizardPhase.finished
          ? l10n.importWizardRailNoteDone
          : l10n.importWizardRailNote,
      dotCaption: caption(l10n, steps),
      intro: switch (step) {
        _file => l10n.importWizardIntroFile,
        _competitions => l10n.importWizardIntroCompetitions,
        _pilots => l10n.importWizardIntroPilots,
        _review => l10n.importWizardIntroReview,
        _ => l10n.importWizardIntroSummary,
      },
      banners: _banners(l10n, step),
      pinned: step == _competitions && _c.importable.isNotEmpty
          ? CompetitionsBar(
              controller: _c,
              filter: _filter,
              onFilter: (group) => setState(() => _filter = group),
            )
          : null,
      footer: _footer(context, l10n, layout, step),
      child: _content(l10n, layout, step),
    );
  }

  Widget _content(AppLocalizations l10n, ImportLayout layout, int step) =>
      switch (step) {
        _file => ImportFileStep(
          state: _fileState,
          layout: layout,
          fileName: _c.fileName,
          facts: _c.fileFacts,
          readAt: _c.readAt,
          competitions: _c.fileRead ? _c.listed.length : null,
          pilots: _c.fileRead ? _c.pilotTotal : null,
          readingStage: switch (_c.readStage) {
            CompetitionReadStage.opening => l10n.importWizardReadOpening,
            CompetitionReadStage.mapping => l10n.importWizardReadMapping,
            CompetitionReadStage.checking => l10n.importWizardReadChecking,
          },
          onChoose: _choose,
          onCancelReading: () => stopReading(_c.cancelReading),
        ),
        _competitions => CompetitionsStep(
          controller: _c,
          layout: layout,
          filter: _filter,
          onChooseFile: _choose,
        ),
        _pilots => _pilotList(),
        _review => ImportReviewStep(
          controller: _c,
          layout: layout,
          targets: focusTargets,
        ),
        _ => ImportSummaryStep(controller: _c, layout: layout),
      };

  Widget _pilotList() {
    final flew = <int, List<String>>{};
    final drawn = <int, List<String>>{};
    final dropped = <int, List<String>>{};
    for (final plan in _c.chosenPlans) {
      final name = CompetitionImportTexts.name(plan);
      final scored = {for (final f in plan.flights) f.sourcePilotNo};
      for (final no in plan.neededPilots) {
        (scored.contains(no) ? flew : drawn)
            .putIfAbsent(no, () => [])
            .add(name);
      }
      for (final no in _c.skippedNeeded(plan)) {
        dropped.putIfAbsent(no, () => []).add(name);
      }
    }
    return PilotImportReviewList(
      controller: _c.pilots,
      targets: focusTargets,
      useOf: (no) => (
        flew: flew[no] ?? const [],
        drawn: drawn[no] ?? const [],
        dropped: dropped[no] ?? const [],
      ),
    );
  }

  List<Widget> _banners(AppLocalizations l10n, int step) => switch (step) {
    _file => [
      ?ImportFileStep.banner(
        l10n,
        state: _fileState,
        fileName: _c.fileName,
        error: _c.error,
        onChoose: _choose,
      ),
    ],
    _competitions => [
      if (_c.error != null)
        WizardBanner(
          key: const ValueKey('competition-import-error'),
          tone: WizardBannerTone.error,
          icon: Icons.error,
          title: l10n.importWizardPilotsFailedTitle,
          body: [
            l10n.importWizardPilotsFailedBody,
            l10n.importWizardErrorDetail(apiErrorText(_c.error!)),
          ].join('\n'),
        ),
    ],
    _pilots => _pilotBanners(l10n),
    _review => [
      if (_c.error != null)
        WizardBanner(
          key: const ValueKey('competition-import-error'),
          tone: WizardBannerTone.error,
          icon: Icons.error,
          title: l10n.importWizardSaveFailedTitle,
          body: [
            _pilotsSaved
                ? l10n.importWizardSaveFailedAfter
                : l10n.importWizardSaveFailedBody,
            l10n.importWizardErrorDetail(apiErrorText(_c.error!)),
          ].join('\n'),
        ),
    ],
    _ => const [],
  };

  /// Whether the import stopped after it had saved the pilots. Their review is
  /// then out of date, so it is made again before another try.
  bool get _pilotsSaved => _c.error != null && _c.pilots.outcome != null;

  List<Widget> _pilotBanners(AppLocalizations l10n) {
    final names = importPilotNames(_c.pilots);
    final dropped = _c.droppedPlans;
    return [
      ...PilotImportReviewList.banners(
        l10n,
        _c.pilots,
        onReviewAgain: () => unawaited(_c.reviewAgain()),
      ),
      if (_c.error != null && !_c.changedDuringReview)
        WizardBanner(
          key: const ValueKey('competition-import-error'),
          tone: WizardBannerTone.error,
          icon: Icons.error,
          title: l10n.importWizardPilotsFailedTitle,
          body: l10n.importWizardErrorDetail(apiErrorText(_c.error!)),
          actions: [
            WizardBannerAction(
              label: l10n.pilotImportReviewAgain,
              onPressed: () => unawaited(_c.reviewAgain()),
            ),
          ],
        ),
      if (dropped.isNotEmpty)
        WizardBanner(
          key: const ValueKey('competition-import-dropped'),
          tone: WizardBannerTone.error,
          icon: Icons.error,
          title: l10n.importWizardDroppedTitle(dropped.length),
          body: [
            l10n.importWizardNeedPilotsBody,
            for (final plan in dropped)
              l10n.importWizardDroppedLine(
                CompetitionImportTexts.name(plan),
                CompetitionImportTexts.names(l10n, [
                  for (final no in _c.skippedNeeded(plan)) names[no] ?? '$no',
                ]),
              ),
          ].join('\n'),
          links: [
            for (final no in {
              for (final plan in dropped) ..._c.skippedNeeded(plan),
            }.take(5))
              WizardBannerLink(
                text: l10n.importWizardShowName(names[no] ?? '$no'),
                onTap: () => focusTargets.show(no),
              ),
          ],
        )
      else
        WizardBanner(
          key: const ValueKey('competition-import-needed'),
          tone: WizardBannerTone.info,
          icon: Icons.info,
          title: l10n.importWizardNeedPilotsTitle,
          body: l10n.importWizardNeedPilotsBody,
        ),
    ];
  }

  WizardBlockedReason? _pilotsBlocked(AppLocalizations l10n) {
    if (_c.changedDuringReview || _c.error != null) {
      return WizardBlockedReason(text: l10n.importWizardChangedReason);
    }
    if (_c.pilots.needsOneTimeChoice) {
      return WizardBlockedReason(text: l10n.importWizardLinksReason);
    }
    if (_c.effectivePlans.isEmpty) {
      final first = [
        for (final plan in _c.droppedPlans) ..._c.skippedNeeded(plan),
      ].firstOrNull;
      return WizardBlockedReason(
        text: l10n.importWizardAllDropped,
        fixLabel: first == null ? null : l10n.importWizardShow,
        onFix: first == null ? null : () => focusTargets.show(first),
      );
    }
    return null;
  }

  /// `2 new contests, 1 replaces a contest`.
  String? _chosenNote(AppLocalizations l10n) {
    var created = 0, replaced = 0, unchanged = 0;
    for (final plan in _c.chosenPlans) {
      if (_c.isUnchanged(plan)) {
        unchanged++;
      } else if (_c.replacedBy(plan.sourceCompNo) == null) {
        created++;
      } else {
        replaced++;
      }
    }
    final parts = [
      if (created > 0) l10n.importWizardFooterNew(created),
      if (replaced > 0) l10n.importWizardFooterReplace(replaced),
      if (unchanged > 0) l10n.importWizardFooterUnchanged(unchanged),
    ];
    return parts.isEmpty ? null : parts.join(', ');
  }

  Widget _footer(
    BuildContext context,
    AppLocalizations l10n,
    ImportLayout layout,
    int step,
  ) {
    final side = layout.contentPadding.left;
    switch (step) {
      case _file:
        final state = _fileState;
        final read = state == ImportFileState.read;
        final reading = state == ImportFileState.reading;
        return WizardFooter(
          sidePadding: side,
          backLabel: l10n.cancelButton,
          backIcon: null,
          onBack: reading ? () => stopReading(_c.cancelReading) : leave,
          primaryLabel: read || reading
              ? l10n.competitionImportContinue
              : state == ImportFileState.failed
              ? l10n.importWizardChooseDifferent
              : l10n.pilotImportChooseButton,
          leadingIcon: read || reading ? null : Icons.folder_open,
          showArrow: read || reading,
          onPrimary: read ? _c.backToCompetitions : _choose,
          blocked: reading
              ? WizardBlockedReason(
                  text: l10n.importWizardReadWait,
                  waiting: true,
                )
              : state == ImportFileState.readerMissing
              ? WizardBlockedReason(text: l10n.importWizardReaderMissingReason)
              : null,
        );
      case _competitions:
        return WizardFooter(
          sidePadding: side,
          onBack: _c.backToFile,
          primaryLabel: l10n.competitionImportContinue,
          note: _chosenNote(l10n),
          busy: _c.loadingPilots,
          onPrimary: () => unawaited(_c.continueToPilots()),
          blocked: _c.importable.isEmpty
              ? WizardBlockedReason(
                  text: l10n.competitionImportNothingImportable,
                )
              : _c.chosenTotal == 0
              ? WizardBlockedReason(text: l10n.importWizardChooseOne)
              : null,
        );
      case _pilots:
        return WizardFooter(
          sidePadding: side,
          onBack: _c.backToCompetitions,
          primaryLabel: l10n.competitionImportContinue,
          onPrimary: _c.continueToConfirm,
          busy: _c.loadingPilots,
          blocked: _pilotsBlocked(l10n),
        );
      case _review:
        if (_c.step == CompetitionImportStep.confirm && _c.nothingToWrite) {
          return WizardFooter(
            sidePadding: side,
            onBack: _c.backToPilots,
            primaryLabel: l10n.importWizardClose,
            showArrow: false,
            onPrimary: leave,
          );
        }
        final unconfirmed = _c.needsReplaceConfirmation && !_c.replaceConfirmed;
        return WizardFooter(
          sidePadding: side,
          onBack: _c.backToPilots,
          primaryLabel: l10n.competitionImportConfirm,
          leadingIcon: Icons.download,
          showArrow: false,
          busy: phase == ImportWizardPhase.writing || _c.loadingPilots,
          onPrimary: () => unawaited(_c.apply()),
          blocked: phase == ImportWizardPhase.writing
              ? null
              : _pilotsSaved
              ? WizardBlockedReason(
                  text: l10n.importWizardChangedReason,
                  fixLabel: l10n.pilotImportReviewAgain,
                  onFix: () => unawaited(_c.reviewAgain()),
                )
              : unconfirmed
              ? WizardBlockedReason(
                  text: l10n.importWizardConfirmReason,
                  fixLabel: l10n.importWizardShow,
                  onFix: () => focusTargets.show(ImportReviewStep.confirmation),
                )
              : null,
        );
      default:
        return WizardFooter(
          sidePadding: side,
          primaryLabel: l10n.importWizardFinish,
          showArrow: false,
          onPrimary: finish,
        );
    }
  }
}

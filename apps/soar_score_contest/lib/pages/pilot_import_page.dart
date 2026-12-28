import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../api_client_provider.dart';
import '../l10n/app_localizations.dart';
import '../router.dart';
import '../services/gliderscore_import/import_wizard_status.dart';
import '../services/pilot_import/pilot_import.dart';
import '../widgets/api_error_text.dart';
import '../widgets/gliderscore_import/import_file_step.dart';
import '../widgets/gliderscore_import/import_ui.dart';
import '../widgets/gliderscore_import/import_wizard_state.dart';
import '../widgets/new_contest/wizard_banner.dart';
import '../widgets/new_contest/wizard_confirm_dialog.dart';
import '../widgets/new_contest/wizard_footer.dart';
import '../widgets/new_contest/wizard_scaffold.dart';
import '../widgets/pilot_import/pilot_import_steps.dart';
import '../widgets/pilot_import/pilot_review_list.dart';
import '../widgets/pilot_import/pilot_review_texts.dart';
import '../widgets/unsaved_changes_guard.dart';

/// Imports only the pilots of a GliderScore database into the director's
/// participants, in four steps: choose the file, review the pilots, look over
/// what will happen, and read what did.
///
/// The router opens the page only in a build whose [PilotImportStore] reads
/// GliderScore files.
class PilotImportPage extends StatefulWidget {
  const PilotImportPage({
    super.key,
    required this.store,
    this.guard,
    this.controller,
  });

  final PilotImportStore store;

  /// Lets the route's `onExit` ask before answers are lost.
  final UnsavedChangesGuard? guard;

  /// Replaces the page's own controller in tests; the page disposes it.
  final PilotImportController? controller;

  @override
  State<PilotImportPage> createState() => _PilotImportPageState();
}

class _PilotImportPageState extends State<PilotImportPage>
    with ImportWizardState<PilotImportPage> {
  static const _file = 1, _pilots = 2, _review = 3, _summary = 4;

  late final PilotImportController _c = widget.controller ?? _newController();

  PilotImportController _newController() => PilotImportController(
    store: widget.store,
    readFile: (path) {
      final client = apiClientOf(context);
      if (client == null) throw StateError('no server to read the file');
      final read = GliderScoreFiles.current.read;
      return read != null
          ? read(client, path)
          : client.importGliderScore(path, tables: const ['Pilots']);
    },
  );

  /// The step the director is on while the controller waits for them.
  int _at = _file;

  /// Whether the review step was opened for the file read now.
  bool _reviewed = false;

  PilotImportStep _before = PilotImportStep.idle;
  DateTime? _finishedAt;

  @override
  Listenable get wizard => _c;
  @override
  PilotImportStore get wizardStore => widget.store;
  @override
  UnsavedChangesGuard? get wizardGuard => widget.guard;
  @override
  String get parentPath => participantsPath;
  @override
  DateTime? get finishedAt => _finishedAt;

  /// Whether the file is being read, not the participants read again for the
  /// same file.
  bool get _reading => _c.step == PilotImportStep.reading && _c.review == null;

  bool get _fileFailed =>
      _c.step == PilotImportStep.failed && (_c.review == null || _at == _file);

  @override
  int get stepNumber => switch (_c.step) {
    PilotImportStep.idle => _file,
    PilotImportStep.applying => _review,
    PilotImportStep.done => _summary,
    _ => _reading || _fileFailed ? _file : _at,
  };

  @override
  ImportWizardPhase get phase => switch (_c.step) {
    PilotImportStep.applying => ImportWizardPhase.writing,
    PilotImportStep.done => ImportWizardPhase.finished,
    _ => ImportWizardPhase.preparing,
  };

  @override
  bool get hasChoices =>
      _c.answersChanged && !(stepNumber == _review && _nothingToWrite);

  @override
  List<WizardConfirmItem> lostChoices(AppLocalizations l10n) => [
    WizardConfirmItem(Icons.how_to_reg_outlined, l10n.importWizardLeaveAnswers),
  ];

  @override
  String finishedMessage(AppLocalizations l10n) =>
      l10n.importWizardFinishedPilots;

  @override
  void refresh(VoidCallback change) => super.refresh(() {
    change();
    final step = _c.step;
    if (step == _before) return;
    if (step == PilotImportStep.review) {
      // Read, or read again after the participants changed.
      _at = _pilots;
      _reviewed = false;
    } else if (step == PilotImportStep.failed && _c.changedDuringReview) {
      _at = _pilots;
    } else if (step == PilotImportStep.done) {
      _finishedAt = DateTime.now();
    }
    _before = step;
  });

  @override
  void dispose() {
    super.dispose();
    _c.dispose();
  }

  void _choose() =>
      unawaited(chooseFile(_c.chooseAndRead, fileRead: _c.review != null));

  void _open(int step) => refresh(() {
    _at = step;
    if (step == _review) _reviewed = true;
  });

  bool get _anyChosen =>
      _c.selections.any((s) => s.choice != PilotImportChoice.skip);

  bool get _nothingToWrite => !_c.savesAnything();

  /// Whether the participants could not be read again.
  bool get _reviewFailed => _c.step == PilotImportStep.failed && _at == _pilots;

  bool get _settled =>
      _c.review != null &&
      !_reviewFailed &&
      _anyChosen &&
      !_c.needsOneTimeChoice &&
      !_c.changedDuringReview;

  bool _reached(int step) => switch (step) {
    _file => true,
    _pilots => _c.review != null,
    _review => _reviewed && _settled,
    _ => false,
  };

  ImportFileState get _fileState => _reading
      ? ImportFileState.reading
      : _fileFailed
      ? ImportFileState.failed
      : readerMissing
      ? ImportFileState.readerMissing
      : _c.review != null
      ? ImportFileState.read
      : ImportFileState.none;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final layout = ImportLayout.of(context);
    final step = stepNumber;
    final steps = stepEntries(
      l10n,
      [
        l10n.importWizardStepFile,
        l10n.importWizardStepPilots,
        l10n.importWizardStepReview,
        l10n.importWizardStepSummary,
      ],
      reached: _reached,
      attention:
          _fileFailed && step == _file ||
          _c.changedDuringReview && step == _pilots,
      currentText: _reading
          ? l10n.importWizardStatusReading
          : phase == ImportWizardPhase.writing
          ? l10n.importWizardStatusImporting
          : null,
    );
    return WizardScaffold(
      steps: steps,
      step: step,
      onSelect: _open,
      wide: layout == ImportLayout.wide,
      scroll: scroll,
      headingFocus: headingFocus,
      navigationLocked: phase != ImportWizardPhase.preparing || _reading,
      maxContentWidth: 960,
      maxIntroWidth: 680,
      contentPadding: layout.contentPadding,
      listTitle: l10n.importWizardPilotsTitle,
      listSubtitle: _c.fileName ?? l10n.importWizardNoFile,
      listSubtitleIcon: Icons.description_outlined,
      listNote: phase == ImportWizardPhase.finished
          ? l10n.importWizardRailNoteDonePilots
          : l10n.importWizardRailNote,
      dotCaption: caption(l10n, steps),
      intro: switch (step) {
        _file => l10n.importWizardIntroFilePilots,
        _pilots => l10n.importWizardIntroPilotsOnly,
        _review => l10n.importWizardIntroReview,
        _ => l10n.importWizardIntroSummaryPilots,
      },
      banners: _banners(l10n, step),
      footer: _footer(l10n, layout, step),
      child: switch (step) {
        _file => ImportFileStep(
          pilotsOnly: true,
          state: _fileState,
          layout: layout,
          fileName: _c.fileName,
          facts: _c.fileFacts,
          readAt: _c.readAt,
          pilots: _c.review?.draft.pilots.length,
          readingStage: l10n.importWizardReadPilots,
          onChoose: _choose,
          onCancelReading: () => stopReading(_c.cancelReading),
        ),
        _pilots => PilotImportReviewList(controller: _c, targets: focusTargets),
        _review => PilotReviewStep(controller: _c, layout: layout),
        _ => PilotSummaryStep(controller: _c, layout: layout),
      },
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
    _pilots => [
      ...PilotImportReviewList.banners(
        l10n,
        _c,
        onReviewAgain: () => unawaited(_c.reviewAgain()),
      ),
      if (_reviewFailed && !_c.changedDuringReview)
        WizardBanner(
          key: const ValueKey('pilot-import-error'),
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
      if (_c.review!.matches.isNotEmpty &&
          _c.review!.matches.every((m) => m.isUnchanged) &&
          _nothingToWrite)
        WizardBanner(
          key: const ValueKey('pilot-import-nothing-new'),
          tone: WizardBannerTone.info,
          icon: Icons.info,
          title: l10n.importWizardNothingToDoTitle,
          body: l10n.importWizardNothingNewBody,
        ),
    ],
    _review => [
      if (_c.step == PilotImportStep.failed)
        WizardBanner(
          key: const ValueKey('pilot-import-error'),
          tone: WizardBannerTone.error,
          icon: Icons.error,
          title: l10n.importWizardSaveFailedTitle,
          body: [
            l10n.importWizardSaveFailedBody,
            l10n.importWizardErrorDetail(apiErrorText(_c.error!)),
          ].join('\n'),
        ),
    ],
    _ => const [],
  };

  Widget _footer(AppLocalizations l10n, ImportLayout layout, int step) {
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
          onPrimary: read ? () => _open(_pilots) : _choose,
          blocked: reading
              ? WizardBlockedReason(
                  text: l10n.importWizardReadWait,
                  waiting: true,
                )
              : state == ImportFileState.readerMissing
              ? WizardBlockedReason(text: l10n.importWizardReaderMissingReason)
              : null,
        );
      case _pilots:
        final reason = _c.changedDuringReview || _reviewFailed
            ? l10n.importWizardChangedReason
            : _c.needsOneTimeChoice
            ? l10n.importWizardLinksReason
            : _c.review!.matches.isEmpty
            ? PilotReviewTexts.csvRefusal(l10n, _c.review!.draft) ??
                  l10n.pilotImportNoPilots
            : _anyChosen
            ? null
            : l10n.importWizardNoPilotChosen;
        return WizardFooter(
          sidePadding: side,
          onBack: () => _open(_file),
          primaryLabel: l10n.competitionImportContinue,
          onPrimary: () => _open(_review),
          busy: _c.step == PilotImportStep.reading,
          blocked: reason == null ? null : WizardBlockedReason(text: reason),
        );
      case _review:
        final writing = phase == ImportWizardPhase.writing;
        final nothing = !writing && _nothingToWrite;
        return WizardFooter(
          sidePadding: side,
          onBack: () => _open(_pilots),
          primaryLabel: nothing
              ? l10n.importWizardClose
              : l10n.importWizardPilotsTitle,
          leadingIcon: nothing ? null : Icons.download,
          showArrow: false,
          busy: writing,
          onPrimary: nothing ? leave : () => unawaited(_c.apply()),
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

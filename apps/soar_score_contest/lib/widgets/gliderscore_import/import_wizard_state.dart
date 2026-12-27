import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../services/gliderscore_import/import_wizard_status.dart';
import '../../services/pilot_import/pilot_import.dart';
import '../new_contest/wizard_confirm_dialog.dart';
import '../new_contest/wizard_step_status.dart';
import '../unsaved_changes_guard.dart';
import 'import_ui.dart';

/// What both GliderScore import pages do the same way: check for the reader,
/// tell the shell header where the import is, move the focus with the step,
/// and ask before choices are lost.
mixin ImportWizardState<T extends StatefulWidget> on State<T> {
  /// The controller of the import.
  Listenable get wizard;
  PilotImportStore get wizardStore;
  UnsavedChangesGuard? get wizardGuard;

  /// The page the wizard belongs to and leaves to.
  String get parentPath;

  /// The number of the step shown.
  int get stepNumber;
  ImportWizardPhase get phase;
  DateTime? get finishedAt;

  /// What leaving now would lose, in words; empty when nothing is.
  List<WizardConfirmItem> lostChoices(AppLocalizations l10n);

  /// Whether [lostChoices] would name anything.
  bool get hasChoices;

  /// Said on the parent page after Finish.
  String finishedMessage(AppLocalizations l10n);

  final ScrollController scroll = ScrollController();
  final FocusNode headingFocus = FocusNode(debugLabel: 'import-heading');
  final ImportFocusTargets focusTargets = ImportFocusTargets();

  bool _readerMissing = false;
  bool get readerMissing => _readerMissing;

  late int _shownStep;

  @override
  void initState() {
    super.initState();
    _shownStep = stepNumber;
    wizardGuard?.attach(confirmLeave, hasChanges: _hasChanges);
    wizard.addListener(_changed);
    _tellHeader();
    unawaited(_checkReader());
  }

  @override
  void dispose() {
    wizard.removeListener(_changed);
    wizardGuard?.detach(confirmLeave);
    // The next import starts over.
    scheduleMicrotask(
      () => ImportWizardStatus.current.set(ImportWizardPhase.preparing),
    );
    scroll.dispose();
    headingFocus.dispose();
    focusTargets.dispose();
    super.dispose();
  }

  Future<void> _checkReader() async {
    bool available;
    try {
      available = await GliderScoreFiles.current.readerAvailable(wizardStore);
    } on Object {
      // Reading the file will tell.
      available = true;
    }
    if (mounted && !available) setState(() => _readerMissing = true);
  }

  void _changed() {
    if (mounted) refresh(() {});
  }

  /// Applies [change]; on another step it starts at the top, with the focus on
  /// the step's title.
  void refresh(VoidCallback change) {
    setState(change);
    _tellHeader();
    if (stepNumber == _shownStep) return;
    _shownStep = stepNumber;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (scroll.hasClients) scroll.jumpTo(0);
      headingFocus.requestFocus();
    });
  }

  /// The header is another part of the tree, so it is told after this build.
  void _tellHeader() {
    final phase = this.phase;
    final finishedAt = this.finishedAt;
    scheduleMicrotask(() {
      if (mounted) {
        ImportWizardStatus.current.set(phase, finishedAt: finishedAt);
      }
    });
  }

  bool _hasChanges() => switch (phase) {
    ImportWizardPhase.writing => true,
    ImportWizardPhase.finished => false,
    ImportWizardPhase.preparing => hasChoices,
  };

  /// Whether the wizard may be left: always once it finished, never while it
  /// writes, and otherwise after asking when there are choices to lose.
  Future<bool> confirmLeave() async {
    if (!mounted || !_hasChanges()) return true;
    final l10n = AppLocalizations.of(context);
    if (phase == ImportWizardPhase.writing) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.importWizardBusy)));
      return false;
    }
    final leave = await showWizardConfirmDialog(
      context,
      icon: Icons.logout,
      title: UnsavedChangesGuard.closingApp
          ? UnsavedChangesGuard.closeTitle
          : l10n.importWizardLeaveTitle,
      body: l10n.importWizardLeaveBody,
      items: lostChoices(l10n),
      cancelLabel: l10n.importWizardKeepReviewing,
      confirmLabel: UnsavedChangesGuard.closingApp
          ? l10n.importWizardClose
          : l10n.wizardLeave,
    );
    // The import may have been started before the answer.
    return leave && phase != ImportWizardPhase.writing;
  }

  void leave() => GoRouter.of(context).go(parentPath);

  /// Leaves the finished import, and says so on the page that lists the
  /// result.
  void finish() {
    final messenger = ScaffoldMessenger.of(context);
    final message = finishedMessage(AppLocalizations.of(context));
    leave();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  /// Opens the chooser through [choose]. Cancelling it goes back to the parent
  /// page, unless a file was read before.
  Future<void> chooseFile(
    Future<bool> Function() choose, {
    required bool fileRead,
  }) async {
    if (_readerMissing) return;
    final chosen = await choose();
    if (!chosen && !fileRead && mounted) leave();
  }

  /// Leaves after the read in progress was dropped by [cancel].
  void stopReading(VoidCallback cancel) {
    final messenger = ScaffoldMessenger.of(context);
    final message = AppLocalizations.of(context).importWizardReadStopped;
    cancel();
    leave();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  /// The step list entries for [titles]. [reached] says which steps can be
  /// opened, and [currentText] and [attention] describe the current one.
  List<WizardStepEntry> stepEntries(
    AppLocalizations l10n,
    List<String> titles, {
    required bool Function(int number) reached,
    String? currentText,
    bool attention = false,
  }) {
    final finished = phase == ImportWizardPhase.finished;
    return [
      for (final (i, title) in titles.indexed)
        if (i + 1 == stepNumber)
          WizardStepEntry(
            number: i + 1,
            title: title,
            status: attention
                ? WizardStepStatus.currentNeedsAttention
                : WizardStepStatus.current,
            statusText: finished
                ? l10n.importWizardStatusFinished
                : currentText,
            finished: finished,
          )
        else if (finished)
          WizardStepEntry(
            number: i + 1,
            title: title,
            status: WizardStepStatus.complete,
            statusText: l10n.importWizardStatusApplied,
            locked: true,
          )
        else
          WizardStepEntry(
            number: i + 1,
            title: title,
            status: !reached(i + 1)
                ? WizardStepStatus.notStarted
                : i + 1 < stepNumber
                ? WizardStepStatus.complete
                : WizardStepStatus.visited,
            locked: phase == ImportWizardPhase.writing,
          ),
    ];
  }

  /// The line under the step markers on narrow windows.
  String caption(AppLocalizations l10n, List<WizardStepEntry> steps) =>
      l10n.importWizardDotCaption(
        stepNumber,
        steps.length,
        steps[stepNumber - 1].title,
        steps[stepNumber - 1].statusLabel(l10n),
      );
}

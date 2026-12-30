import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:go_router/go_router.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../api_client_provider.dart';
import '../connectivity_provider.dart';
import '../l10n/app_localizations.dart';
import '../contest_draft_provider.dart';
import '../router.dart';
import '../services/new_contest/contest_creator.dart';
import '../services/new_contest/contest_draft.dart';
import '../services/new_contest/contest_draft_store.dart';
import '../services/new_contest/draft_persistence.dart';
import '../services/new_contest/draft_tasks.dart';
import '../services/new_contest/draft_validation.dart';
import '../services/new_contest/draw_settings.dart';
import '../services/participants/participant_option.dart';
import '../services/new_contest/participant_rules.dart';
import '../services/new_contest/wizard_discipline.dart';
import '../services/new_contest/wizard_discipline_text.dart';
import '../services/new_contest/wizard_step.dart';
import '../services/tasks/round_task_text.dart';
import '../widgets/api_error_text.dart';
import '../widgets/new_contest/contest_details_section.dart';
import '../widgets/new_contest/copy_source_section.dart';
import '../widgets/new_contest/discipline_step.dart';
import '../widgets/new_contest/draw_step.dart';
import '../widgets/new_contest/participant_options_step.dart';
import '../widgets/new_contest/participants/participants_step.dart';
import '../widgets/new_contest/scoring_step.dart';
import '../widgets/new_contest/resume_draft_dialog.dart';
import '../widgets/new_contest/summary_step.dart';
import '../widgets/new_contest/tasks_step.dart';
import '../widgets/new_contest/wizard_banner.dart';
import '../widgets/new_contest/wizard_confirm_dialog.dart';
import '../widgets/new_contest/wizard_footer.dart';
import '../widgets/new_contest/wizard_scaffold.dart';
import '../widgets/new_contest/wizard_step_status.dart';
import '../widgets/tasks/task_list_editor.dart';
import '../widgets/unsaved_changes_guard.dart';

/// The New Contest wizard (`/contest-administration/contests/new`).
///
/// It replaces the shell's content area; the rail, header and status bar
/// stay, because connectivity changes what the copy source can do. Wide
/// windows show a vertical step list, narrow ones a row of step markers.
/// Every change is saved to the user's single draft, so going back, jumping
/// to a visited step or leaving loses nothing; leaving only warns when
/// something is actually unsaved.
///
/// `Create contest and draw matrix` and `Create contest` create it through
/// the API (guarded against a second press and safe to retry).
class NewContestWizardPage extends StatefulWidget {
  const NewContestWizardPage({super.key, this.guard});

  /// Lets the route's `onExit` ask before leaving with unsaved changes.
  final UnsavedChangesGuard? guard;

  /// The window width from which the step list sits beside the content.
  static const double wideWidth = 1100;

  static String draftNotDeletedMessage(AppLocalizations l10n) =>
      l10n.wizardDraftNotDeleted;

  static String leftMessage(AppLocalizations l10n) => l10n.wizardLeftMessage;

  @override
  State<NewContestWizardPage> createState() => _NewContestWizardPageState();
}

class _NewContestWizardPageState extends State<NewContestWizardPage> {
  ContestDraftStore? _ownStore;
  late ContestDraftStore _store;
  late WizardStep _step;
  bool _initialized = false;
  bool _restoring = false;
  final Set<WizardStep> _tried = {};
  final GlobalKey<TaskListEditorState> _taskEditor = GlobalKey();

  /// The number of rounds when the director last saw the Tasks step, and the
  /// one before it, to say what a change in Draw options did to the list.
  int? _taskRoundsSeen;
  int? _taskRoundsBefore;

  /// The tasks the list had when the Tasks step opened. A task given since
  /// then is new, not one that came back.
  Map<int, String> _tasksOnEntry = const {};

  final Map<DetailsField, FocusNode> _detailsFocus = {
    for (final field in DetailsField.values) field: FocusNode(),
  };
  final FocusNode _teamCountFocus = FocusNode();
  bool _creating = false;
  Object? _createError;
  bool _createAndDraw = false;
  Contest? _created;
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    widget.guard?.attach(
      _confirmLeave,
      hasChanges: () => _created == null && !_creating && _unsaved,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) {
      return;
    }
    _initialized = true;
    final shared = contestDraftStoreOf(context);
    _store = shared ?? (_ownStore = ContestDraftStore());
    _openDraft();
    if (_store.needsRestore) {
      _restoring = true;
      unawaited(_restore());
    } else {
      _startDraft();
    }
  }

  /// The steps for the draft's discipline.
  List<WizardStep> get _steps => WizardStep.of(_draft.discipline);

  /// The number shown for [step], from 1.
  int _number(WizardStep step) => _steps.indexOf(step) + 1;

  WizardStep get _resumeStep =>
      _steps[_draft.visitedThrough.clamp(1, _steps.length) - 1];

  /// Resumes the draft where the director got to. If that includes the Tasks
  /// step, they have seen its rounds, so a later change is compared to them.
  void _openDraft() {
    _step = _resumeStep;
    final tasks = _steps.indexOf(WizardStep.tasks);
    if (tasks >= 0 && tasks < _draft.visitedThrough) {
      _taskRoundsSeen = _draft.taskRounds;
    }
  }

  void _startDraft() {
    if (_store.savedAt == null) {
      // Start the draft once the first frame is built; saving notifies the
      // header, which is building now.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _store.savedAt == null) {
          unawaited(_store.update(_store.draft));
        }
      });
    }
  }

  /// Offers the draft stored by an earlier run, then shows the wizard.
  Future<void> _restore() async {
    final stored = await _store.restore();
    if (!mounted) {
      return;
    }
    if (stored != null) {
      final resume = await showResumeDraftDialog(context, stored);
      // The choice is the director's even if they left the wizard while the
      // dialog was open, so it is applied to the store either way.
      if (resume && stored is FoundStoredDraft) {
        _store.continueWith(stored);
      } else {
        await _store.discard();
      }
      if (!mounted) {
        return;
      }
    }
    setState(() {
      _restoring = false;
      _openDraft();
    });
    _startDraft();
  }

  @override
  void dispose() {
    widget.guard?.detach(_confirmLeave);
    _ownStore?.dispose();
    for (final node in _detailsFocus.values) {
      node.dispose();
    }
    _teamCountFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  ContestDraft get _draft => _store.draft;

  void _update(ContestDraft draft) => unawaited(_store.update(draft));

  void _message(String text) {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  bool get _offline =>
      appConnectivityOf(context)?.internetStatus ==
      ConnectivityStatus.unavailable;

  // --- Validation ---------------------------------------------------------

  /// Whether step [step] is valid, or `null` for the summary,
  /// which has nothing of its own to check.
  bool? _valid(WizardStep step) {
    final l10n = AppLocalizations.of(context);
    return switch (step) {
      WizardStep.details => DraftValidation.details(_draft, l10n).isEmpty,
      WizardStep.discipline => DraftValidation.discipline(_draft, l10n) == null,
      WizardStep.participantOptions =>
        DraftValidation.teamPilotCount(_draft, l10n) == null,
      WizardStep.participants => DraftValidation.participants(_draft),
      WizardStep.scoring => DraftValidation.scoring(_draft, l10n),
      WizardStep.drawOptions => DraftValidation.drawOptions(_draft, l10n),
      WizardStep.tasks => DraftValidation.tasks(_draft),
      WizardStep.summary => null,
    };
  }

  /// Whether step [step] shows its errors (after trying to continue, or as
  /// soon as a typed team count is invalid).
  bool _showErrors(WizardStep step) =>
      _tried.contains(step) ||
      switch (step) {
        WizardStep.participantOptions =>
          _draft.teamPilotCount.trim().isNotEmpty,
        WizardStep.participants => _draft.participantsNeedingFixes.isNotEmpty,
        WizardStep.scoring || WizardStep.drawOptions => true,
        _ => false,
      };

  List<WizardStepEntry> get _entries {
    final l10n = AppLocalizations.of(context);
    return [
      for (final (index, step) in _steps.indexed)
        WizardStepEntry(
          number: index + 1,
          title: step.title(l10n),
          status: _status(step),
        ),
    ];
  }

  WizardStepStatus _status(WizardStep step) {
    final current = step == _step;
    final visited = _number(step) <= _draft.visitedThrough;
    final valid = _valid(step);
    final error = visited && valid == false && (!current || _showErrors(step));
    if (error) {
      return current
          ? WizardStepStatus.currentNeedsAttention
          : WizardStepStatus.needsAttention;
    }
    if (current) {
      return WizardStepStatus.current;
    }
    if (visited && valid == true) {
      return WizardStepStatus.complete;
    }
    return visited ? WizardStepStatus.visited : WizardStepStatus.notStarted;
  }

  // --- Navigation ---------------------------------------------------------

  void _go(WizardStep step) {
    setState(() {
      _step = step;
      if (step == WizardStep.tasks) {
        _taskRoundsBefore = _taskRoundsSeen;
        _taskRoundsSeen = _draft.taskRounds;
        _tasksOnEntry = _draft.roundTasks;
      }
    });
    final number = _number(step);
    if (number > _draft.visitedThrough) {
      _update(_draft.copyWith(visitedThrough: number));
    }
    if (_scroll.hasClients) {
      _scroll.jumpTo(0);
    }
    final l10n = AppLocalizations.of(context);
    final view = View.of(context);
    unawaited(
      SemanticsService.sendAnnouncement(
        view,
        l10n.wizardStepOf(number, _steps.length, step.title(l10n)),
        Directionality.of(context),
      ),
    );
  }

  void _next() {
    if (_valid(_step) == false) {
      setState(() => _tried.add(_step));
      return;
    }
    _go(_steps[_number(_step)]);
  }

  bool get _unsaved =>
      _store.saveFailed || (_showErrors(_step) && _valid(_step) == false);

  Future<bool> _confirmLeave() async {
    if (!mounted || _created != null) {
      return true;
    }
    final l10n = AppLocalizations.of(context);
    if (_creating) {
      _message(l10n.wizardCreatingContest);
      return false;
    }
    if (_unsaved) {
      final closing = UnsavedChangesGuard.closingApp;
      final leave = await showWizardConfirmDialog(
        context,
        icon: Icons.logout,
        title: closing ? UnsavedChangesGuard.closeTitle : l10n.wizardLeaveTitle,
        body: l10n.wizardLeaveBody,
        warning: _store.saveFailed
            ? l10n.wizardLeaveSaveFailed
            : l10n.wizardLeaveErrors,
        cancelLabel: l10n.wizardKeepEditing,
        confirmLabel: closing ? 'Close' : l10n.wizardLeave,
      );
      if (!leave) {
        return false;
      }
    }
    if (mounted) {
      _message(NewContestWizardPage.leftMessage(l10n));
    }
    return true;
  }

  // --- Step actions -------------------------------------------------------

  Future<void> _selectDiscipline(WizardDiscipline discipline) async {
    final l10n = AppLocalizations.of(context);
    final current = _draft.discipline;
    if (current == null) {
      _update(_draft.withDiscipline(discipline));
      return;
    }
    final losesTasks = current.usesTasks && !discipline.usesTasks;
    // Only the rounds the contest has now. The director already gave up the
    // others by lowering the number of rounds.
    final chosen = _draft.tasksInEffect.length;
    final losesSeeded = discipline.usesTasks && _draft.drawSettings.seeded;
    final losesLanes =
        !discipline.usesLanes && _draft.drawSettings.laneMode != LaneMode.none;
    final change = await showWizardConfirmDialog(
      context,
      icon: Icons.swap_horiz,
      title: l10n.wizardChangeDisciplineTitle(discipline.name),
      body: l10n.wizardChangeDisciplineBody(current.name, discipline.name),
      items: [
        for (final text in [
          if (losesTasks) ...[
            if (chosen > 0) l10n.wizardChangeDisciplineTasks(chosen),
            l10n.wizardChangeDisciplineTasksStep(discipline.name),
          ],
          if (losesSeeded) l10n.wizardChangeDisciplineSeeded(discipline.name),
          if (losesLanes) l10n.wizardChangeDisciplineLanes(discipline.name),
          if (current.landing != null)
            l10n.wizardChangeDisciplineLanding(current.name),
          l10n.wizardChangeDisciplineRules(
            current.name,
            current.rulesText(l10n).first,
          ),
          l10n.wizardChangeDisciplineGroupScore,
        ])
          WizardConfirmItem(Icons.remove_circle_outline, text),
      ],
      footnote: losesSeeded || losesLanes
          ? l10n.wizardChangeDisciplineFootnoteDraw
          : l10n.wizardChangeDisciplineFootnote,
      cancelLabel: l10n.wizardChangeDisciplineCancel(current.name),
      confirmLabel: l10n.wizardChangeDisciplineConfirm,
    );
    if (change && mounted) {
      _update(_draft.withDiscipline(discipline));
      // The task list, if any, starts over.
      _tried.remove(WizardStep.tasks);
      _taskRoundsSeen = _taskRoundsBefore = null;
      _message(l10n.wizardDisciplineChanged(discipline.name));
    }
  }

  Future<void> _toggleOption(ParticipantOption option, bool value) async {
    final l10n = AppLocalizations.of(context);
    final options = {..._draft.options};
    if (value) {
      options.add(option);
      _update(_draft.copyWith(options: options));
      return;
    }
    options.remove(option);
    if (option != ParticipantOption.teams) {
      _update(_draft.copyWith(options: options));
      return;
    }
    final participants = _draft.participants;
    if (participants.isNotEmpty) {
      final assigned = participants.where((p) => p.team.trim().isNotEmpty);
      final teams = {for (final p in assigned) p.team.trim().toLowerCase()}
          .length;
      final nonPilots = participants.where((p) => !p.isPilot).length;
      final turnOff = await showWizardConfirmDialog(
        context,
        icon: Icons.group_off,
        title: l10n.wizardTurnOffTeams,
        items: [
          WizardConfirmItem(
            Icons.group_off,
            l10n.wizardTurnOffTeamsAssignments(
              assigned.length,
              assigned.length == 1 ? '' : 's',
              teams,
              teams == 1 ? '' : 's',
            ),
          ),
          WizardConfirmItem(
            Icons.person_remove,
            l10n.wizardTurnOffTeamsNonPilots(nonPilots),
          ),
          WizardConfirmItem(Icons.grid_view, l10n.wizardTurnOffTeamsGroupSize),
        ],
        cancelLabel: l10n.wizardKeepTeams,
        confirmLabel: l10n.wizardTurnOffAndRemove,
      );
      if (!turnOff || !mounted) {
        return;
      }
      _message(l10n.wizardTeamsTurnedOff);
    }
    _update(
      _draft.copyWith(
        options: options,
        teamPilotCount: '',
        draw: _draft.draw.withoutTeamProtection(),
        participants: [
          for (final p in participants)
            if (p.isPilot) p.copyWith(team: ''),
        ],
      ),
    );
  }

  // --- Building -----------------------------------------------------------

  List<Widget> _banners() {
    final l10n = AppLocalizations.of(context);
    final banners = <Widget>[];
    if (_store.saveFailed) {
      banners.add(
        WizardBanner(
          key: const ValueKey('banner-save-failed'),
          tone: WizardBannerTone.error,
          icon: Icons.sync_problem,
          title: l10n.wizardDraftNotSaved,
          body: l10n.wizardDraftNotSavedBody,
          actions: [
            WizardBannerAction(
              key: const ValueKey('draft-retry'),
              label: l10n.wizardRetrySave,
              onPressed: () async {
                await _store.retry();
                if (mounted && !_store.saveFailed) {
                  _message(l10n.wizardDraftSaved);
                }
              },
            ),
            WizardBannerAction(
              label: l10n.wizardCancel,
              onPressed: _store.dismissFailure,
            ),
          ],
        ),
      );
    }
    if (_step == WizardStep.scoring) {
      banners.add(
        WizardBanner(
          key: const ValueKey('banner-unpublished'),
          tone: WizardBannerTone.info,
          icon: Icons.lock,
          title: l10n.wizardCreatedUnpublished,
          body: l10n.wizardCreatedUnpublishedBody,
        ),
      );
    }
    if (_step == WizardStep.summary && _createError != null) {
      banners.add(
        WizardBanner(
          key: const ValueKey('banner-create-failed'),
          tone: WizardBannerTone.error,
          icon: Icons.error,
          title: l10n.wizardNotCreated,
          body: l10n.wizardNotCreatedBody(apiErrorText(_createError!)),
          actions: [
            WizardBannerAction(
              key: const ValueKey('create-retry'),
              label: l10n.wizardRetry,
              onPressed: () => unawaited(_create(draw: _createAndDraw)),
            ),
            WizardBannerAction(
              label: l10n.wizardCancel,
              onPressed: () => setState(() => _createError = null),
            ),
          ],
        ),
      );
    }
    if (_step == WizardStep.tasks) {
      banners.addAll(_taskBanners());
    }
    if (_step == WizardStep.drawOptions) {
      banners.add(
        WizardBanner(
          key: const ValueKey('banner-no-matrix'),
          tone: WizardBannerTone.info,
          icon: Icons.grid_view,
          title: l10n.wizardMatrixNotDrawn,
          body: l10n.wizardMatrixNotDrawnBody,
        ),
      );
    }
    if (!_showErrors(_step)) {
      return banners;
    }
    final links = <WizardBannerLink>[];
    switch (_step) {
      case WizardStep.details:
        for (final MapEntry(key: field, value: error)
            in DraftValidation.details(_draft, l10n).entries) {
          links.add(
            WizardBannerLink(
              text: '${field.label(l10n)}: $error',
              onTap: () => _detailsFocus[field]!.requestFocus(),
            ),
          );
        }
      case WizardStep.discipline:
        final error = DraftValidation.discipline(_draft, l10n);
        if (error != null) {
          links.add(WizardBannerLink(text: error, onTap: () {}));
        }
      case WizardStep.scoring:
        final drops = DraftValidation.drops(_draft, l10n);
        for (final (label, error) in [
          (l10n.wizardDropAfterRound, drops.first),
          (l10n.wizardSecondDropAfterRound, drops.second),
        ]) {
          if (error != null) {
            links.add(WizardBannerLink(text: '$label: $error', onTap: () {}));
          }
        }
      case WizardStep.drawOptions:
        final draw = DraftValidation.draw(_draft, l10n);
        for (final (label, error) in [
          (l10n.wizardGroupsPerRound, draw.groups),
          (l10n.wizardRounds, draw.rounds),
          (l10n.wizardSeededRounds, draw.seededRounds),
        ]) {
          if (error != null) {
            links.add(WizardBannerLink(text: '$label: $error', onTap: () {}));
          }
        }
      case WizardStep.participantOptions:
        final teamError = DraftValidation.teamPilotCount(_draft, l10n);
        if (teamError != null) {
          links.add(
            WizardBannerLink(
              text: '${l10n.wizardTeamPilotCountLabel}: $teamError',
              onTap: _teamCountFocus.requestFocus,
            ),
          );
        }
      case WizardStep.tasks:
        for (final round in _draft.roundsWithoutTask) {
          links.add(
            WizardBannerLink(
              text: l10n.taskMissingError(round),
              onTap: () => _taskEditor.currentState?.focusRound(round),
            ),
          );
        }
      case WizardStep.participants || WizardStep.summary:
        break;
    }
    if (links.isNotEmpty) {
      final n = links.length;
      banners.add(
        WizardBanner(
          key: const ValueKey('banner-validation'),
          tone: WizardBannerTone.error,
          icon: Icons.error,
          title: l10n.wizardFieldsNeedAttention(n),
          links: links,
        ),
      );
    }
    return banners;
  }

  /// What the director should know about where the tasks came from, and what
  /// changing the number of rounds did to them.
  List<Widget> _taskBanners() {
    final l10n = AppLocalizations.of(context);
    final copiedFrom = _draft.tasksCopiedFrom;
    final before = _taskRoundsBefore;
    final added = [
      if (before != null && before > 0)
        for (var round = before + 1; round <= _draft.taskRounds; round++) round,
    ];
    final tasks = _draft.tasksInEffect;
    final restored = [
      for (final round in added)
        if (tasks.containsKey(round) &&
            _draft.roundTasks[round] == _tasksOnEntry[round])
          round,
    ];
    final empty = added.where((round) => !tasks.containsKey(round)).toList();
    return [
      if (copiedFrom != null)
        WizardBanner(
          key: const ValueKey('banner-tasks-copied'),
          tone: WizardBannerTone.info,
          icon: Icons.content_copy,
          title: l10n.wizardTasksCopied(copiedFrom),
          body: l10n.wizardTasksCopiedBody,
          actions: [
            WizardBannerAction(
              key: const ValueKey('clear-tasks'),
              label: l10n.wizardTasksClear,
              onPressed: _clearTasks,
            ),
          ],
        ),
      if (restored.isNotEmpty)
        WizardBanner(
          key: const ValueKey('banner-tasks-restored'),
          tone: WizardBannerTone.info,
          icon: Icons.history,
          title: l10n.wizardTasksRestored(
            restored.length,
            roundNumbers(l10n, restored),
          ),
        ),
      if (empty.isNotEmpty && !_showErrors(WizardStep.tasks))
        WizardBanner(
          key: const ValueKey('banner-tasks-added'),
          tone: WizardBannerTone.warning,
          icon: Icons.playlist_add,
          title: l10n.wizardTasksAdded(empty.length, roundNumbers(l10n, empty)),
          body: l10n.wizardTasksAddedBody,
        ),
    ];
  }

  void _clearTasks() {
    final l10n = AppLocalizations.of(context);
    final before = _draft;
    _update(before.withoutTasks());
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.wizardTasksCleared),
          action: SnackBarAction(
            label: l10n.wizardTasksUndo,
            onPressed: () {
              // Only the tasks come back, and only while there are none:
              // anything chosen since is the director's newer decision.
              if (mounted && _draft.usesTasks && _draft.roundTasks.isEmpty) {
                _update(
                  _draft.copyWith(
                    roundTasks: before.roundTasks,
                    tasksCopiedFrom: before.tasksCopiedFrom,
                  ),
                );
              }
            },
          ),
        ),
      );
  }

  Widget _stepContent(bool narrow) => switch (_step) {
    WizardStep.details => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ContestDetailsSection(
          draft: _draft,
          onChanged: _update,
          focusNodes: _detailsFocus,
          showErrors: _showErrors(WizardStep.details),
          narrow: narrow,
        ),
        const SizedBox(height: 20),
        CopySourceSection(
          draft: _draft,
          onChanged: _update,
          offline: _offline,
          onMessage: _message,
        ),
      ],
    ),
    WizardStep.discipline => DisciplineStep(
      selected: _draft.discipline,
      onSelect: (discipline) => unawaited(_selectDiscipline(discipline)),
    ),
    WizardStep.participantOptions => ParticipantOptionsStep(
      draft: _draft,
      onToggle: (option, value) => unawaited(_toggleOption(option, value)),
      onTeamPilotCount: (value) =>
          _update(_draft.copyWith(teamPilotCount: value)),
      teamPilotCountFocus: _teamCountFocus,
      showErrors: _showErrors(WizardStep.participantOptions),
    ),
    WizardStep.participants => ParticipantsStep(
      draft: _draft,
      onChanged: _update,
      showErrors: _showErrors(WizardStep.participants),
      offline: _offline,
      narrow: narrow,
      onMessage: _message,
    ),
    WizardStep.scoring => ScoringStep(draft: _draft, onChanged: _update),
    WizardStep.drawOptions => DrawStep(draft: _draft, onChanged: _update),
    WizardStep.tasks => TasksStep(
      draft: _draft,
      onChanged: _update,
      showErrors: _showErrors(WizardStep.tasks),
      editorKey: _taskEditor,
    ),
    WizardStep.summary => SummaryStep(
      draft: _draft,
      onEdit: _go,
      busy: _creating,
    ),
  };

  /// The first step that blocks creating, if any.
  WizardStep? get _firstInvalidStep =>
      _steps.where((step) => _valid(step) == false).firstOrNull;

  WizardBlockedReason? get _createBlocked {
    final l10n = AppLocalizations.of(context);
    final step = _firstInvalidStep;
    if (step == null || _creating) {
      return null;
    }
    final title = step.title(l10n);
    final needing = _draft.participantsNeedingFixes.length;
    final what = step != WizardStep.participants
        ? l10n.wizardNeedsAttention(title)
        : _draft.scoringCount < DraftValidation.minScoringPilots
        ? l10n.wizardAddScoringPilots
        : l10n.wizardParticipantsNeedFixing(needing);
    return WizardBlockedReason(
      text: l10n.wizardCannotCreate(what),
      fixLabel: l10n.wizardGoToStep(title),
      onFix: () => _go(step),
    );
  }

  Future<void> _create({required bool draw}) async {
    if (_creating || _firstInvalidStep != null) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final client = apiClientOf(context);
    final draft = _draft;
    // Retry repeats the button the director pressed.
    _createAndDraw = draw;
    setState(() {
      _creating = true;
      _createError = null;
    });
    final view = View.of(context);
    final direction = Directionality.of(context);
    unawaited(
      SemanticsService.sendAnnouncement(
        view,
        l10n.wizardCreatingAnnouncement,
        direction,
      ),
    );
    try {
      if (client == null) {
        throw StateError('No API client is available.');
      }
      final contest = await ContestCreator(client)
          .create(draft, _store.creationIdsFor(draft));
      _store.drawSuggestions[contest.id] = draft.drawSettings.copyWith(
        groups: '${GroupPlan.of(draft).groups}',
        rounds: draft.roundsText,
      );
      if (draw) {
        _store.pendingDraws.add(contest.id);
      }
      await _store.discard();
      if (!mounted) {
        return;
      }
      if (_store.saveFailed) {
        _message(NewContestWizardPage.draftNotDeletedMessage(l10n));
      }
      setState(() {
        _creating = false;
        _created = contest;
      });
      unawaited(
        SemanticsService.sendAnnouncement(
          view,
          l10n.wizardCreatedAnnouncement,
          direction,
        ),
      );
      context.go(
        draw
            ? contestMatrixPath(contest.id.value)
            : contestConfigurationPath(contest.id.value),
      );
    } on Object catch (error) {
      if (mounted) {
        setState(() {
          _creating = false;
          _createError = error;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _store,
    builder: (context, _) {
      final l10n = AppLocalizations.of(context);
      final wide =
          MediaQuery.sizeOf(context).width >= NewContestWizardPage.wideWidth;
      if (_restoring || _created != null) {
        return const SizedBox.shrink();
      }
      final number = _number(_step);
      final last = _step == WizardStep.summary;
      return WizardScaffold(
        steps: _entries,
        step: number,
        onSelect: (n) => _go(_steps[n - 1]),
        wide: wide,
        intro: _step.intro(l10n),
        banners: _banners(),
        scroll: _scroll,
        navigationLocked: _creating,
        footer: WizardFooter(
          onBack: number > 1 ? () => _go(_steps[number - 2]) : null,
          primaryLabel: !last
              ? l10n.wizardNext(_steps[number].title(l10n))
              : _creating
              ? l10n.wizardCreating
              : l10n.wizardCreateContestAndDraw,
          showArrow: !last,
          busy: _creating,
          onPrimary: last ? () => unawaited(_create(draw: true)) : _next,
          secondaryLabel: last ? l10n.wizardCreateContest : null,
          onSecondary: () => unawaited(_create(draw: false)),
          blocked: last ? _createBlocked : null,
        ),
        child: _stepContent(!wide),
      );
    },
  );
}

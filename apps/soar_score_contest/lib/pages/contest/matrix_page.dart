import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../api_client_provider.dart';
import '../../contest_draft_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../router.dart';
import '../../services/configuration/configuration_problem.dart';
import '../../services/configuration/draw_readiness.dart';
import '../../services/matrix/draw_form_check.dart';
import '../../services/api_failure.dart';
import '../../services/matrix/draw_form_controller.dart';
import '../../services/matrix/draw_form_tasks.dart';
import '../../services/matrix/matrix_tasks.dart';
import '../../services/tasks/round_task_text.dart';
import '../../services/matrix/matrix_page_data.dart';
import '../../services/matrix/matrix_rounds_plan.dart';
import '../../services/matrix/move_plan.dart';
import '../../widgets/api_error_text.dart';
import '../../widgets/contest_scope.dart';
import '../../widgets/matrix/draw_confirm_dialog.dart';
import '../../widgets/matrix/draw_form_panel.dart';
import '../../widgets/matrix/matrix_banner.dart';
import '../../widgets/matrix/matrix_drawn_view.dart';
import '../../widgets/matrix/move_pilot_dialog.dart';
import '../../widgets/matrix/round_task_dialog.dart';
import '../../widgets/discard_changes_dialog.dart';
import '../../widgets/tasks/task_list_editor.dart';
import '../../widgets/tasks/task_picker_dialog.dart';
import '../../widgets/unsaved_changes_guard.dart';
import '../../widgets/page_states/page_states.dart';
import '../../widgets/sync/reload_on_sync.dart';

/// The matrix of one contest (`plan/ui/contest-administration/matrix.md`):
/// the first-draw form until a matrix exists, then the grid with its
/// fairness summary. Rounds can then be added and the rounds without scores
/// redrawn, in the same form. A failed draw never changes the page or loses
/// the form values.
class MatrixPage extends StatefulWidget {
  const MatrixPage({
    super.key,
    required this.contestId,
    this.initialIntent,
    this.guard,
  });

  final String contestId;

  /// The form to open once the matrix is loaded (the next-step card sets it).
  final MatrixIntent? initialIntent;

  /// Asks before the page is left with tasks that are not saved (F3K).
  final UnsavedChangesGuard? guard;

  @override
  State<MatrixPage> createState() => _MatrixPageState();
}

class _MatrixPageState extends State<MatrixPage> {
  Future<MatrixPageData>? _loading;
  MatrixPageData? _data;
  DrawFormController? _form;
  bool _busy = false;

  /// Whether a sync brought changes while the page could not take them (see
  /// [_refreshIfDue]). It then loads them once it can.
  bool _refreshDue = false;

  /// How many steps that must finish on the shown data are running: asking
  /// about a draw and sending it, or moving a pilot.
  int _holds = 0;
  String? _rejection;
  bool _networkFailure = false;
  bool _conflict = false;

  /// Reaches the task list of the form, to move focus to a round.
  final _editorKey = GlobalKey<TaskListEditorState>();

  /// Whether the tasks are being saved on their own, without a draw.
  bool _savingTasks = false;
  TasksKept? _tasksKept;
  TasksProblem? _tasksProblem;

  /// What came of the last task change in the drawn matrix.
  _TaskNotice? _taskNotice;

  /// The add rounds or redraw form being shown, or `null` for the matrix.
  MatrixIntent? _intent;
  bool _initialApplied = false;

  /// Set when the New Contest wizard sent the director here to draw: a
  /// successful draw then goes on to the workspace.
  bool _fromWizard = false;

  /// Whether the wizard's draw ended without a matrix, so the page says the
  /// contest is already saved.
  bool _wizardDrawFailed = false;

  /// The id of the draw request being sent. Repeating a request with the same
  /// id and numbers returns the matrix it drew, so a retry cannot draw twice.
  Id? _requestId;
  String? _requestKey;

  /// What the server says about the draw being sent, polled while [_busy].
  DrawStatusDto? _progress;
  Timer? _poll;
  Future<void> Function()? _tickNow;
  bool _polling = false;

  /// Whether Cancel was pressed for the draw being sent.
  bool _cancelRequested = false;

  /// Cancel could not reach the server on several tries in a row; the
  /// director can press it again.
  bool _cancelFailed = false;
  int _cancelFailures = 0;

  /// How many failed tries of Cancel in a row are shown to the director.
  static const int _cancelAttempts = 3;

  /// The refusals of add rounds and redraw that mean the matrix or the
  /// contest changed since the page loaded: the director reloads.
  static const _changedCodes = {
    'stale_matrix',
    'rounds_have_scores',
    'round_locked',
    'group_locked',
    'matrix_not_editable',
    'contest_locked',
    'no_matrix',
  };

  static const Duration _pollEvery = Duration(milliseconds: 400);

  @override
  void initState() {
    super.initState();
    widget.guard?.attach(_confirmLeave, hasChanges: () => _tasksDirty);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loading ??= _load();
  }

  @override
  void didUpdateWidget(MatrixPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // A link to the page that is already open (the next-step card).
    final intent = widget.initialIntent;
    final data = _data;
    if (intent != null &&
        intent != oldWidget.initialIntent &&
        data != null &&
        !data.matrix.isEmpty &&
        !_busy) {
      unawaited(_openFromLink(intent));
    }
  }

  Future<void> _openFromLink(MatrixIntent intent) async {
    // Lets this build finish before a question may open.
    await Future<void>.delayed(Duration.zero);
    if (!mounted || !await _confirmLeave() || !mounted) {
      return;
    }
    setState(() => _openForm(intent, _data!));
  }

  @override
  void dispose() {
    widget.guard?.detach(_confirmLeave);
    _poll?.cancel();
    _form?.dispose();
    super.dispose();
  }

  /// Loads the data and shows it.
  ///
  /// With [synced], what it loads is shown only when the page can still be
  /// replaced and shows the same data as when the load began. Otherwise the
  /// page loads again later.
  Future<MatrixPageData> _load({bool synced = false}) async {
    final client = apiClientOf(context);
    if (client == null) {
      throw StateError('No API client is available.');
    }
    final Id id;
    try {
      id = Id.parse(widget.contestId);
    } on ArgumentError {
      throw StateError('"${widget.contestId}" is not an id.');
    }
    // Taken before the first await and used by this load only, so leaving the
    // page or a failed load drops the request: neither Retry nor a later
    // visit draws by itself.
    final drawRequested =
        contestDraftStoreOf(context)?.pendingDraws.remove(id) ?? false;
    _refreshDue = false;
    final shown = _data;
    final MatrixPageData data;
    try {
      data = await MatrixPageData.load(client, id);
    } on Object {
      _refreshDue = true;
      rethrow;
    }
    if (!mounted) {
      return data;
    }
    if (synced && (!_replaceable || !identical(_data, shown))) {
      _refreshDue = true;
      _refreshIfDue();
      return data;
    }
    _show(data);
    if (!_initialApplied) {
      _initialApplied = true;
      final intent = widget.initialIntent;
      if (intent != null && mounted) {
        _openForm(intent, data);
      }
      if (mounted && drawRequested && data.matrix.isEmpty) {
        _fromWizard = true;
        // After this load has finished, so the page is built and can show
        // the progress.
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => unawaited(_drawForWizard(data)),
        );
      }
    }
    return data;
  }

  /// Why adding rounds and redrawing are off for the whole contest, or
  /// `null`. [l10n] is `null` when only the yes or no is needed.
  String? _actionBlock(MatrixPageData data, AppLocalizations? l10n) {
    if (data.matrix.isEmpty) {
      return '';
    }
    final contest = data.contest;
    if (contest.adminLock == AdminLock.locked) {
      return l10n?.matrixActionLocked ?? '';
    }
    if (contest.lifecycleState != LifecycleState.ready &&
        contest.lifecycleState != LifecycleState.running) {
      return l10n?.matrixActionNotEditable ?? '';
    }
    return null;
  }

  /// Why moving a pilot is off for the whole contest, or `null`.
  String? _moveBlock(MatrixPageData data, AppLocalizations l10n) {
    final contest = data.contest;
    if (contest.adminLock == AdminLock.locked) {
      return l10n.matrixMoveLocked;
    }
    if (contest.lifecycleState != LifecycleState.ready &&
        contest.lifecycleState != LifecycleState.running) {
      return l10n.matrixMoveNotEditable;
    }
    return null;
  }

  /// Opens the form for [intent], filled in from the current matrix.
  void _openForm(MatrixIntent intent, MatrixPageData data) {
    final plan = MatrixRoundsPlan.of(data.matrix);
    // A link can ask for a form the buttons would show disabled.
    if (_actionBlock(data, null) != null || !plan.allows(intent)) {
      return;
    }
    final options = data.options;
    final preliminary = options?.drawMode == DrawMode.seededManOnMan
        ? options?.preliminaryRounds
        : null;
    final first = plan.firstRound(intent);
    var rounds = intent == MatrixIntent.addRounds ? 1 : plan.unscoredRounds;
    if (preliminary != null && intent == MatrixIntent.redraw) {
      // Preliminary rounds are drawn together; a seeded round is drawn from
      // the standings, one at a time.
      rounds = first <= preliminary
          ? (preliminary - first + 1).clamp(1, rounds < 1 ? 1 : rounds)
          : 1;
    } else if (preliminary != null && first > preliminary) {
      rounds = 1;
    }
    final groups = intent == MatrixIntent.addRounds
        ? plan.lastGroups
        : plan.groupsPerRound;
    _form?.dispose();
    _form = DrawFormController(tasks: data.usesTasks ? data.tasks : const {})
      ..rounds.text = '$rounds'
      ..groups.text = '$groups'
      ..addListener(_onForm);
    _intent = intent;
    _taskNotice = null;
    _clearProblems();
    _requestId = null;
    _requestKey = null;
  }

  void _clearProblems() {
    _rejection = null;
    _networkFailure = false;
    _conflict = false;
    _tasksKept = null;
    _tasksProblem = null;
  }

  Future<void> _closeForm() async {
    if (_busy || !await _confirmLeave() || !mounted) {
      return;
    }
    setState(() {
      _intent = null;
      _form?.dispose();
      _form = null;
      _clearProblems();
    });
    _refreshIfDue();
  }

  /// The tasks of the form being shown, or `null` when there is no form or
  /// the contest has no tasks.
  DrawFormTasks? _formTasks(MatrixPageData data) {
    final form = _form;
    final intent = _intent;
    if (form == null ||
        !data.usesTasks ||
        (intent == null && !data.matrix.isEmpty)) {
      return null;
    }
    return DrawFormTasks.of(
      chosen: form.tasks,
      saved: data.tasks,
      rounds: _check(data, form).usableRounds,
      intent: intent,
      plan: intent == null ? null : MatrixRoundsPlan.of(data.matrix),
    );
  }

  bool get _tasksDirty {
    final data = _data;
    return data != null &&
        data.tasksEditable &&
        (_formTasks(data)?.unsaved ?? false);
  }

  /// Whether the form or the page may be left: asks when tasks would be lost.
  Future<bool> _confirmLeave() async {
    if (!_tasksDirty) {
      return true;
    }
    final l10n = AppLocalizations.of(context);
    return confirmDiscard(
      context,
      title: UnsavedChangesGuard.closingApp
          ? UnsavedChangesGuard.closeTitle
          : l10n.matrixTasksLeaveTitle,
      body: l10n.matrixTasksLeaveBody,
      keepLabel: l10n.matrixTasksLeaveKeep,
      discardLabel: l10n.matrixTasksLeaveDiscard,
    );
  }

  DrawFormCheck _check(
    MatrixPageData data,
    DrawFormController form, {
    bool submitted = false,
  }) => DrawFormCheck.evaluate(
    roundsText: form.rounds.text,
    groupsText: form.groups.text,
    pilots: data.scoringPilots,
    minimumGroups: data.options?.teamProtection ?? false ? data.largestTeam : 0,
    submitted: submitted,
    maxRounds: data.roundsLeftFrom(
      _intent == null
          ? 1
          : MatrixRoundsPlan.of(data.matrix).firstRound(_intent!),
    ),
  );

  /// Lets go of the first-draw form once there is a matrix. The page takes
  /// changes from other devices only while no form is open.
  void _dropDrawnForm() {
    if (_intent == null && !_data!.matrix.isEmpty) {
      _form?.dispose();
      _form = null;
    }
  }

  /// Whether [data] is shown with a first-draw form nobody has changed. The
  /// page opens that form by itself, so it holds nothing to lose.
  bool _untouchedFirstDraw(MatrixPageData data) =>
      _intent == null &&
      (_form?.untouched(data.usesTasks ? data.tasks : const {}) ?? false);

  /// Makes [data] the shown data. A form that was changed stays, so a reload
  /// with no matrix keeps what was typed; an untouched one is filled in again.
  void _show(MatrixPageData data) {
    final before = _data;
    if (before != null && _untouchedFirstDraw(before)) {
      _form?.dispose();
      _form = null;
    }
    _data = data;
    _dropDrawnForm();
    if (_form case final form? when before != null && data.usesTasks) {
      form.rebaseTasks(before.tasks, data.tasks);
      if (_intent == null && before.taskRounds != data.taskRounds) {
        final edited = form.roundsEdited;
        form.configuredRounds = data.taskRounds;
        if (!edited && data.taskRounds != null) {
          form.rounds.text = '${data.taskRounds}';
        }
      }
    }
    if (data.matrix.isEmpty && _form == null) {
      final options = data.options;
      final seeded = options?.drawMode == DrawMode.seededManOnMan;
      // A contest created in the wizard this session carries the draw values
      // the director chose there; after a restart they are gone and the form
      // asks.
      final suggestion = contestDraftStoreOf(context)
          ?.drawSuggestions[data.contest.id];
      final fromConfiguration = seeded ? options?.preliminaryRounds : null;
      final l10n = AppLocalizations.of(context);
      _form = DrawFormController(
        configuredRounds:
            fromConfiguration ??
            (data.usesTasks ? data.taskRounds : null) ??
            int.tryParse(suggestion?.rounds?.trim() ?? ''),
        tasks: data.usesTasks ? data.tasks : const {},
        roundsSource: fromConfiguration != null
            ? l10n.matrixSourceConfiguration
            : l10n.matrixSourceWizard,
        configuredGroups: int.tryParse(suggestion?.groups?.trim() ?? ''),
      )..addListener(_onForm);
    }
  }

  void _onForm() {
    if (mounted) {
      setState(() {});
      if (_refreshDue) {
        // Undoing the last change makes the form safe to replace. Not from
        // inside its own notification, though.
        scheduleMicrotask(_refreshIfDue);
      }
    }
  }

  /// Loads what a sync brought, or leaves it to [_refreshIfDue] while that
  /// would lose something typed or replace data a request works on.
  void _onSynced() {
    _refreshDue = true;
    _refreshIfDue();
  }

  /// Call after closing a form and after a request has ended.
  void _refreshIfDue() {
    if (mounted && _refreshDue && _replaceable) {
      _retry(synced: true);
    }
  }

  /// Whether newer data can be shown without losing something typed or
  /// replacing data a request works on.
  bool get _replaceable {
    final data = _data;
    return !_busy &&
        _holds == 0 &&
        (_form == null || (data != null && _untouchedFirstDraw(data)));
  }

  /// Runs [step] on the shown data: what a sync brings meanwhile shows after
  /// it, so the answer to a request never replaces newer data.
  Future<void> _holding(Future<void> Function() step) async {
    _holds++;
    try {
      await step();
    } finally {
      _holds--;
      _refreshIfDue();
    }
  }

  void _retry({bool synced = false}) {
    final loading = _load(synced: synced);
    setState(() {
      _loading = loading;
      _conflict = false;
    });
  }

  /// Loads the page again. Returns whether that worked.
  Future<bool> _reload() async {
    try {
      final data = await _load();
      if (mounted) {
        setState(() {
          _conflict = false;
          _tasksKept = null;
          _tasksProblem = null;
          _show(data);
        });
      }
      return true;
    } on Object catch (error) {
      if (mounted) {
        setState(() => _rejection = apiErrorText(error));
      }
      return false;
    }
  }

  void _openConfiguration() =>
      context.go(contestConfigurationPath(widget.contestId));

  void _fix(BlockerFix fix) => context.go(switch (fix) {
    BlockerFix.configuration => contestConfigurationPath(widget.contestId),
    BlockerFix.workspace => contestWorkspacePath(widget.contestId),
    BlockerFix.participants => contestParticipantsPath(widget.contestId),
  });

  String? _configurationProblem(MatrixPageData data) => ConfigurationProblem.of(
    configuration: data.configuration,
    options: data.options,
  );

  DrawBlocker? _blocker(MatrixPageData data) => DrawReadiness.evaluate(
    contest: data.contest,
    configurationProblem: _configurationProblem(data),
    scoringPilots: data.scoringPilots,
    matrixDrawn: false,
    forRounds: _intent != null,
  ).first;

  /// The draw of `Create contest and draw matrix`: the wizard's button was
  /// the confirmation, so no dialog is shown.
  Future<void> _drawForWizard(MatrixPageData data) async {
    if (!mounted) {
      return;
    }
    if (_blocker(data) == null) {
      await _draw(confirmed: true);
    }
    if (mounted && (_data?.matrix.isEmpty ?? false)) {
      setState(() => _wizardDrawFailed = true);
    }
  }

  Future<void> _draw({bool confirmed = false}) =>
      _holding(() => _confirmAndSend(confirmed: confirmed));

  Future<void> _confirmAndSend({required bool confirmed}) async {
    final data = _data!;
    final form = _form!;
    if (_busy) {
      return;
    }
    form.submitted = true;
    final options = data.options;
    final intent = _intent;
    final plan = intent == null ? null : MatrixRoundsPlan.of(data.matrix);
    final check = _check(data, form, submitted: true);
    final tasks = _formTasks(data);
    setState(() {
      _rejection = null;
      _networkFailure = false;
      _tasksKept = null;
      _tasksProblem = null;
    });
    if (!check.valid || (tasks?.missing.isNotEmpty ?? false)) {
      return;
    }
    if (confirmed) {
      await _send(data, check);
      return;
    }
    final bool accepted;
    if (intent == null) {
      accepted = await confirmDraw(
        context,
        data: data,
        rounds: check.rounds!,
        sizes: check.sizes,
        seeded: options?.drawMode == DrawMode.seededManOnMan,
        tasks: tasks?.drawn ?? const {},
        removed: tasks?.removed ?? const {},
      );
    } else {
      final firstRound = plan!.firstRound(intent);
      final preliminary = options?.drawMode == DrawMode.seededManOnMan
          ? options?.preliminaryRounds
          : null;
      if (preliminary != null &&
          firstRound > preliminary &&
          check.rounds! > 1) {
        // The form shows why.
        return;
      }
      accepted = await confirmRounds(
        context,
        data: data,
        intent: intent,
        firstRound: firstRound,
        rounds: check.rounds!,
        sizes: check.sizes,
        tasks: tasks?.drawn ?? const {},
        removed: tasks?.removed ?? const {},
      );
    }
    if (!accepted || !mounted || _form == null) {
      return;
    }
    await _send(data, check);
  }

  /// Saves the tasks of the first draw form without drawing.
  Future<void> _saveTasks() async {
    final data = _data!;
    final tasks = _formTasks(data);
    if (_busy || tasks == null || tasks.isEmpty) {
      return;
    }
    setState(() {
      _busy = true;
      _savingTasks = true;
      _tasksKept = null;
      _tasksProblem = null;
    });
    final saved = await _storeTasks(data, tasks, drawing: false);
    if (!mounted) {
      return;
    }
    setState(() {
      _busy = false;
      _savingTasks = false;
    });
    if (saved != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).matrixTasksSavedOnly),
        ),
      );
    }
    _refreshIfDue();
  }

  /// Stores the form's [tasks] when they changed, and shows why when that
  /// fails. Returns the data with them, or `null` when it failed.
  ///
  /// A redraw with fewer rounds keeps the tasks of the removed rounds for
  /// now: until the redraw succeeds those rounds are still in the matrix.
  Future<MatrixPageData?> _storeTasks(
    MatrixPageData data,
    DrawFormTasks tasks, {
    required bool drawing,
  }) async {
    final client = apiClientOf(context);
    final intent = _intent;
    if (client == null) {
      return null;
    }
    final request = data.taskRequest(
      changed: tasks.drawn,
      remove: intent == null ? (round) => round > tasks.lastRound : null,
    );
    if (request == null) {
      return data;
    }
    try {
      final saved = await client.saveConfiguration(data.contest.id, request);
      final next = data.withConfiguration(saved);
      if (mounted) {
        ContestScope.maybeOf(context)?.reload().ignore();
        setState(() {
          _data = next;
          if (intent == null) {
            _form?.tasksSaved(tasks.lastRound, configured: next.taskRounds);
          }
        });
      }
      return next;
    } on Object catch (error) {
      if (mounted) {
        setState(
          () => _tasksProblem = (
            drawing: drawing,
            stale: error is ApiHttpError && error.statusCode == 409,
            reason: ApiFailure.of(error).sentence,
          ),
        );
      }
      return null;
    }
  }

  /// Removes the tasks of the rounds a redraw took out of the matrix.
  /// Returns whether they are gone.
  Future<bool> _dropTasks(
    ApiClient client,
    MatrixPageData data,
    Set<int> rounds,
  ) async {
    final request = data.taskRequest(remove: rounds.contains);
    if (request == null) {
      return true;
    }
    try {
      await client.saveConfiguration(data.contest.id, request);
      return true;
    } on Object {
      return false;
    }
  }

  /// Shows the task of [round] and changes it when the director wants to.
  /// A round without a task goes straight to choosing one.
  Future<void> _openTask(int round) async {
    final data = _data;
    if (data == null || _busy) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final before = data.tasks[round];
    final scored = data.scoredRounds.contains(round);
    final block = data.contest.adminLock == AdminLock.locked
        ? l10n.roundTaskLocked
        : !data.tasksEditable
        ? l10n.roundTaskCompleted
        : null;
    if (before != null || scored || block != null) {
      final change = await showRoundTaskDialog(
        context,
        round: round,
        task: before,
        scored: scored,
        block: block,
      );
      if (!change || !mounted) {
        return;
      }
    }
    final picked = await showTaskPicker(
      context,
      round: round,
      rounds: MatrixRoundsPlan.of(data.matrix).lastRound,
      tasks: data.tasks,
    );
    if (picked == null || picked == before || !mounted) {
      return;
    }
    // A sync can reload the page while the picker is open. The save would then
    // go out on the new revision and replace a task the director never saw.
    final now = _data?.tasks[round];
    if (now != before && now != picked) {
      setState(
        () => _taskNotice = (
          failed: true,
          title: l10n.roundTaskNotChanged(round),
          text: now == null
              ? l10n.roundTaskRefused
              : l10n.roundTaskChangedMeanwhile(_taskNamed(l10n, now)),
        ),
      );
      return;
    }
    await _changeTask(round, picked);
  }

  String _taskNamed(AppLocalizations l10n, F3kTask task) =>
      '${taskTitle(l10n, task)} (${taskTime(l10n, task)})';

  /// Saves [task] as the task of the drawn round [round]. The groups stay.
  Future<void> _changeTask(int round, F3kTask task) async {
    final data = _data!;
    final client = apiClientOf(context);
    if (client == null || _busy) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final before = data.tasks[round];
    final request = data.taskRequest(changed: {round: task});
    if (request == null) {
      return;
    }
    setState(() {
      _busy = true;
      _taskNotice = null;
    });
    try {
      final saved = await client.saveConfiguration(data.contest.id, request);
      if (!mounted) {
        return;
      }
      ContestScope.maybeOf(context)?.reload().ignore();
      final warning = saved.recalculationWarning;
      setState(() {
        _busy = false;
        // A load may have finished meanwhile; keep the matrix it brought.
        _data = _data!.withConfiguration(saved);
        _taskNotice = (
          failed: false,
          title: l10n.roundTaskChanged(round, _taskNamed(l10n, task)),
          text: [
            before == null
                ? l10n.roundTaskChosenBody
                : l10n.roundTaskChangedBody(_taskNamed(l10n, before)),
            ?warning,
          ].join(' '),
        );
      });
      _refreshIfDue();
    } on Object catch (error) {
      if (!mounted) {
        return;
      }
      final changed = error is ApiHttpError && error.statusCode == 409;
      setState(() {
        _busy = false;
        if (!changed) {
          _taskNotice = (
            failed: true,
            title: l10n.roundTaskNotChanged(round),
            text: ApiFailure.of(error).sentence,
          );
        }
      });
      if (!changed) {
        _refreshIfDue();
      } else {
        // The page holds an old version: show why only once it is current.
        final fresh = await _reload();
        if (mounted) {
          setState(
            () => _taskNotice = (
              failed: true,
              title: l10n.roundTaskNotChanged(round),
              text: fresh
                  ? l10n.roundTaskRefused
                  : ApiFailure.of(error).sentence,
            ),
          );
        }
      }
    }
  }

  Widget? _noticeBanner(AppLocalizations l10n) {
    final notice = _taskNotice;
    if (notice == null) {
      return null;
    }
    return PageBanner(
      key: const ValueKey('banner-task-change'),
      kind: notice.failed ? PageBannerKind.alert : PageBannerKind.success,
      shape: PageBannerShape.card,
      icon: notice.failed ? Icons.error_outline : Icons.check_circle_outline,
      title: notice.title,
      text: notice.text,
      actions: [
        PageBannerAction(
          l10n.roundTaskDismiss,
          () => setState(() => _taskNotice = null),
          key: const ValueKey('dismiss-task-change'),
        ),
      ],
    );
  }

  Future<void> _send(MatrixPageData shown, DrawFormCheck check) async {
    final client = apiClientOf(context);
    if (client == null) {
      return;
    }
    final form = _form!;
    var data = shown;
    final tasks = _formTasks(data);
    if (tasks != null) {
      setState(() => _busy = true);
      final saved = await _storeTasks(data, tasks, drawing: true);
      if (!mounted) {
        return;
      }
      if (saved == null || _cancelRequested) {
        setState(() {
          _busy = false;
          _tasksKept = saved == null ? null : TasksKept.cancelled;
          _unwatch();
        });
        return;
      }
      data = saved;
    }
    final intent = _intent;
    final plan = intent == null ? null : MatrixRoundsPlan.of(data.matrix);
    final key =
        '$intent/${plan?.firstRound(intent!)}/'
        '${data.matrix.revision?.revisionNumber}/${check.rounds}/${check.groups}/${form.seed.text}/'
        '${form.attempts.text}/${form.seedCount.text}/${form.reason.text}';
    final id = _idFor(key);
    final reason = form.reason.text.trim();
    setState(() => _busy = true);
    _watch(client, data.contest.id, id);
    try {
      final CurrentMatrix drawn;
      if (intent == null) {
        drawn = await client.drawMatrix(
          data.contest.id,
          DrawMatrixRequest(
            id: id,
            rounds: check.rounds!,
            groupsPerRound: check.groups!,
            randomSeed: DrawFormController.optionalNumber(form.seed),
            attemptsPerRound: DrawFormController.optionalNumber(form.attempts),
            seedCount: DrawFormController.optionalNumber(form.seedCount),
          ),
        );
      } else {
        // No seed typed: the server draws a fresh one, so a second redraw
        // gives another matrix.
        drawn = await client.redrawMatrix(
          data.contest.id,
          RedrawMatrixRequest(
            id: id,
            firstRound: plan!.firstRound(intent),
            rounds: check.rounds!,
            groupsPerRound: check.groups!,
            randomSeed: DrawFormController.optionalNumber(form.seed),
            attemptsPerRound: DrawFormController.optionalNumber(form.attempts),
            seedCount: DrawFormController.optionalNumber(form.seedCount),
            reason: reason.isEmpty ? null : reason,
            // A confirm is drawn from the revision the form shows.
            baseMatrixRevision: data.matrix.revision!.revisionNumber,
          ),
        );
      }
      if (!mounted) {
        return;
      }
      _unwatch();
      final dropped = intent == MatrixIntent.redraw && tasks != null
          ? await _dropTasks(client, data, tasks.removed.keys.toSet())
          : true;
      if (!mounted) {
        return;
      }
      // The draw changes the contest too (the first one makes it Ready), and
      // the shell and the workspace act on the revision the shell holds.
      ContestScope.maybeOf(context)?.reload().ignore();
      // The draw assigns pilot numbers, so reload to show them.
      MatrixPageData fresh;
      try {
        fresh = await MatrixPageData.load(client, data.contest.id);
      } on Object {
        fresh = data.withMatrix(drawn);
      }
      if (!mounted) {
        return;
      }
      // The next request is a new one even with the same numbers.
      _requestId = null;
      _requestKey = null;
      final l10n = AppLocalizations.of(context);
      setState(() {
        _busy = false;
        _data = fresh.matrix.isEmpty ? fresh.withMatrix(drawn) : fresh;
        _intent = null;
        _dropDrawnForm();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(switch (intent) {
            _ when !dropped => l10n.matrixTasksRemovalFailed,
            null => l10n.matrixDrawn,
            MatrixIntent.addRounds => l10n.matrixRoundsAdded,
            MatrixIntent.redraw => l10n.matrixRoundsRedrawn,
          }),
        ),
      );
      if (_fromWizard && intent == null) {
        context.go(contestWorkspacePath(widget.contestId));
      }
    } on ApiNetworkError {
      _unwatch();
      if (mounted) {
        setState(() {
          _busy = false;
          _networkFailure = true;
          _tasksKept = tasks == null ? null : TasksKept.noAnswer;
        });
      }
    } on ApiHttpError catch (error) {
      _unwatch();
      if (mounted) {
        final cancelled = error.error?.code == 'draw_cancelled';
        if (cancelled) {
          // The next draw is a new request.
          _requestId = null;
          _requestKey = null;
          if (tasks == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context).drawCancelled),
              ),
            );
          }
        }
        setState(() {
          _busy = false;
          _tasksKept = tasks == null
              ? null
              : cancelled
              ? TasksKept.cancelled
              : TasksKept.failed;
          if (cancelled) {
            // Nothing to show: the form and the page are as they were.
          } else if (error.statusCode == 409 &&
              (intent == null || _changedCodes.contains(error.error?.code))) {
            _conflict = true;
          } else {
            _rejection = apiErrorText(error);
          }
        });
      }
    } on Object catch (error) {
      _unwatch();
      if (mounted) {
        setState(() {
          _busy = false;
          _tasksKept = tasks == null ? null : TasksKept.failed;
          _rejection = apiErrorText(error);
        });
      }
    }
  }

  /// Moves the pilot of [assignmentId]: reads the scores (which groups have
  /// them, which are locked), asks where to, and sends the move.
  Future<void> _movePilot(Id assignmentId) =>
      _holding(() => _chooseAndMove(assignmentId));

  Future<void> _chooseAndMove(Id assignmentId) async {
    final data = _data;
    final client = apiClientOf(context);
    if (data == null || client == null || _busy) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    // A menu can be open when the contest gets locked.
    if (_moveBlock(data, l10n) != null) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      SnackBar(
        content: Row(
          spacing: 12,
          children: [
            const SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            Text(l10n.matrixMoveChecking),
          ],
        ),
        duration: const Duration(seconds: 30),
      ),
    );
    final ContestScores scores;
    try {
      scores = await client.scores(data.contest.id);
      messenger.hideCurrentSnackBar();
    } on Object catch (error) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.matrixMoveScoresFailed(apiErrorText(error))),
        ),
      );
      return;
    }
    if (!mounted) {
      return;
    }
    final options = data.options;
    final assignment = data.matrix.assignments
        .where((a) => a.id == assignmentId)
        .firstOrNull;
    final plan = MovePlan.of(
      matrix: data.matrix,
      scores: scores,
      assignmentId: assignmentId,
      teamOf: {
        for (final membership in data.memberships)
          membership.contestParticipationId: membership.teamId,
      },
      teamsEnabled: data.showTeams,
      teamProtection: options?.teamProtection ?? false,
      pilotRetired: data.participations.any(
        (p) => p.id == assignment?.contestParticipationId && p.isRetired,
      ),
    );
    final pilot = plan == null
        ? null
        : data.pilots[plan.source.contestParticipationId];
    if (plan == null || pilot == null) {
      // The page is out of date: the pilot is not in the matrix any more.
      await _reload();
      return;
    }
    final outcome = await showMovePilotDialog(
      context,
      plan: plan,
      pilot: pilot,
      pilots: data.pilots,
      send: (request) =>
          client.moveAssignment(data.contest.id, assignmentId, request),
    );
    if (!mounted) {
      return;
    }
    switch (outcome) {
      case PilotMoved(:final matrix):
        setState(() => _data = _data!.withMatrix(matrix));
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.matrixPilotMoved(pilot.name))),
        );
      case MoveNeedsReload():
        await _reload();
      case null:
        break;
    }
  }

  /// Starts asking the server how far the draw [drawId] has come.
  void _watch(ApiClient client, Id contestId, Id drawId) {
    _poll?.cancel();
    _progress = null;
    _cancelRequested = false;
    _tickNow = () => _tick(client, contestId, drawId);
    _poll = Timer.periodic(_pollEvery, (_) => _tickNow!());
  }

  void _unwatch() {
    _poll?.cancel();
    _poll = null;
    _tickNow = null;
    _progress = null;
    _cancelRequested = false;
    _cancelFailed = false;
    _cancelFailures = 0;
  }

  /// One poll. After Cancel it asks again to cancel instead, until the server
  /// knows the draw: the draw request may not have reached the draw engine
  /// when Cancel was pressed.
  Future<void> _tick(ApiClient client, Id contestId, Id drawId) async {
    if (_polling) {
      return;
    }
    _polling = true;
    try {
      final status = _cancelRequested
          ? await client.cancelDraw(contestId, drawId)
          : await client.drawStatus(contestId, drawId);
      _cancelFailures = 0;
      if (mounted && _busy && status != null) {
        setState(() => _progress = status);
      }
    } on Object {
      // A missed progress report is not a failure: the next poll asks again,
      // and the draw request has the outcome. A cancel that keeps failing is
      // shown, so the director can try again.
      if (_cancelRequested && ++_cancelFailures >= _cancelAttempts && mounted) {
        setState(() {
          _cancelRequested = false;
          _cancelFailed = true;
        });
      }
    } finally {
      _polling = false;
    }
  }

  void _cancel() {
    if (!_busy || _cancelRequested) {
      return;
    }
    setState(() {
      _cancelRequested = true;
      _cancelFailed = false;
      _cancelFailures = 0;
    });
    _tickNow?.call();
  }

  Id _idFor(String key) {
    if (_requestKey != key || _requestId == null) {
      _requestKey = key;
      _requestId = Id.create();
    }
    return _requestId!;
  }

  @override
  Widget build(BuildContext context) => ReloadOnSync.contest(
    contestId: widget.contestId,
    onSynced: _onSynced,
    child: _content(context),
  );

  Widget _withSavedNotice(MatrixPageData data, Widget form) {
    if (!_wizardDrawFailed ||
        _busy ||
        _tasksProblem != null ||
        !data.matrix.isEmpty) {
      return form;
    }
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        MatrixBanner(
          key: const ValueKey('banner-contest-saved'),
          kind: MatrixBannerKind.warning,
          icon: Icons.check_circle_outline,
          title: data.usesTasks
              ? l10n.matrixTasksContestSaved
              : l10n.matrixContestSavedTitle,
          body: l10n.matrixContestSavedBody,
        ),
        form,
      ],
    );
  }

  Widget _content(BuildContext context) => FutureBuilder<MatrixPageData>(
    future: _loading,
    builder: (context, snapshot) {
      final error = snapshot.error;
      if (error != null && _data == null) {
        return _Unavailable(error: error, onRetry: _retry);
      }
      final data = _data;
      if (data == null) {
        return const _Loading();
      }
      final form = _form;
      if (!data.matrix.isEmpty && (_intent == null || form == null)) {
        return MatrixDrawnView(
          data: data,
          onOpenConfiguration: _openConfiguration,
          plan: MatrixRoundsPlan.of(data.matrix),
          actionBlock: _actionBlock(data, AppLocalizations.of(context)),
          onAddRounds: () =>
              setState(() => _openForm(MatrixIntent.addRounds, data)),
          onRedraw: () => setState(() => _openForm(MatrixIntent.redraw, data)),
          onMovePilot: _movePilot,
          moveBlock: _moveBlock(data, AppLocalizations.of(context)),
          onTask: _openTask,
          notice: _noticeBanner(AppLocalizations.of(context)),
        );
      }
      if (form == null) {
        return const _Loading();
      }
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 48),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 880),
            child: _withSavedNotice(
              data,
              DrawFormPanel(
                data: data,
                controller: form,
                busy: _busy,
                progress: _progress,
                cancelling: _cancelRequested,
                cancelFailed: _cancelFailed,
                onCancel: _cancel,
                blocker: _blocker(data),
                rejection: _rejection,
                networkFailure: _networkFailure,
                conflict: _conflict,
                onDraw: _draw,
                onOpenConfiguration: _openConfiguration,
                onFix: _fix,
                onReload: _reload,
                intent: _intent,
                plan: _intent == null ? null : MatrixRoundsPlan.of(data.matrix),
                onBack: _intent == null ? null : _closeForm,
                editorKey: _editorKey,
                onSaveTasks: _saveTasks,
                savingTasks: _savingTasks,
                // The notice above the form already says the tasks are saved.
                tasksKept: _wizardDrawFailed ? null : _tasksKept,
                tasksProblem: _tasksProblem,
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// What came of changing the task of a drawn round.
typedef _TaskNotice = ({bool failed, String title, String text});

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.matrixLoadingLabel,
      child: Column(
        children: [
          const LinearProgressIndicator(),
          Expanded(child: Center(child: Text(l10n.matrixLoading))),
        ],
      ),
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (error is! ApiNetworkError) {
      return loadFailedView(
        error,
        title: l10n.matrixLoadFailed,
        onRetry: onRetry,
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: scheme.surfaceContainerHigh,
                child: Icon(
                  Icons.cloud_off,
                  size: 32,
                  color: scheme.onSurfaceVariant,
                ),
              ),
              Text(
                l10n.matrixUnavailableTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(l10n.matrixUnavailableBody, textAlign: TextAlign.center),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(l10n.matrixTryAgain),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

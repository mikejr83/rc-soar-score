import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../data/score_changes.dart';
import '../../data/self_score_repository.dart';
import '../../data/self_score_scope.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/re_flight_labels.dart';
import '../../models/entry_context.dart';
import '../../models/round_task.dart';
import '../../models/score_submission.dart';
import '../../router.dart';
import '../../services/entered_by_label.dart';
import '../../session/guest_session_scope.dart';
import '../../session/score_draft_store.dart';
import '../review/review_section.dart';
import '../status_chip.dart';
import 'score_entry_area.dart';
import 'task_changed_banner.dart';
import 'typing_bars.dart';
import 'unsupported_flight.dart';
import 'zero_confirmation.dart';

/// The score entry form for one flight. Submit is final: the form then becomes
/// read-only and the button goes away.
///
/// This is the frame: the notices, the summary card, Submit, sending and
/// trying again. The fields between them are a [ScoreEntryArea], chosen from
/// what the server asks for, so the frame never asks which discipline it is.
class ScoreEntryForm extends StatefulWidget {
  const ScoreEntryForm({
    required this.contestId,
    required this.pilotId,
    required this.data,
    super.key,
  });

  final String contestId;
  final String pilotId;
  final EntryContext data;

  @override
  State<ScoreEntryForm> createState() => _ScoreEntryFormState();
}

/// Where the flight's score is in its way to the server.
enum _Phase {
  /// The pilot is typing.
  editing,

  /// Sent, no answer yet.
  sending,

  /// The server could not be reached. The score is kept and sent again.
  queued,

  /// The server has the score; the form is read-only.
  accepted,
}

class _ScoreEntryFormState extends State<ScoreEntryForm>
    with WidgetsBindingObserver
    implements ScoreEntryHost {
  /// What the form scores. Its task can differ from the one the page loaded:
  /// the server can name a newer one, and a score waiting to be sent keeps the
  /// one it was entered for.
  late EntryContext _data = widget.data;
  late ScoreEntryArea _area = ScoreEntryArea.of(_data, this);

  /// What was typed for the task before this one, shown until the score for
  /// the new task is in.
  ReplacedAttempts? _replaced;

  /// Why Submit did not send what is typed.
  String? _refusal;

  /// What the pilot is asked to confirm before a zero is sent.
  String? _zeroQuestion;

  /// Set for a moment after [_zeroQuestion] is asked, so that a double tap on
  /// Submit does not answer it.
  Timer? _zeroGuard;

  /// Checks the round's task when the pilot comes back to the page.
  late final AppLifecycleListener _lifecycle;

  /// Counts the checks of the round's task and the changes to it, so that an
  /// answer older than either is ignored.
  int _taskVersion = 0;

  /// The form shows the task a waiting score was entered for, in place of the
  /// one the page loaded.
  bool _showsWaitingTask = false;

  _Phase _phase = _Phase.editing;
  PendingSubmission? _pending;

  /// The server's own calculation, once it accepted the score.
  String? _flightScore;
  bool _alreadyThere = false;
  ScoreDetails? _details;

  /// Why the server refused the last send, in words for the pilot.
  String? _rejection;
  Set<String> _rejectedFields = const {};
  Timer? _retryTimer;
  bool _restored = false;

  /// Keys the places the page scrolls to after a refusal or an accept.
  final _scroll = ScrollController();
  final _bannerKey = GlobalKey();
  final _queuedKey = GlobalKey();
  final _groupResultsKey = GlobalKey();
  final _summaryKey = GlobalKey();
  final _zeroKey = GlobalKey();

  /// A score was just accepted and the page went to the group results button.
  /// The review card above it loads after that and pushes it down, so the page
  /// follows once more, unless the pilot has scrolled.
  bool _followsResults = false;

  bool get _submitted => _phase == _Phase.accepted;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _lifecycle = AppLifecycleListener(onResume: _checkTask);
  }

  /// The keyboard opened or closed, which changes how much of the page shows.
  @override
  void didChangeMetrics() => _area.reveal();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_restored) return;
    _restored = true;
    if (widget.data.alreadySubmitted) {
      // The server has a score, so any draft left from an earlier send that
      // it did answer is stale.
      context.scoreDrafts.clear(
        widget.contestId,
        widget.pilotId,
        widget.data.round,
        flight: widget.data.flight,
      );
      _phase = _Phase.accepted;
      if (widget.data.submittedScore case final stored?) _showStored(stored);
      return;
    }
    final draft = context.scoreDrafts.read(
      widget.contestId,
      widget.pilotId,
      widget.data.round,
      flight: widget.data.flight,
    );
    if (draft == null) return;
    _pending = draft.pending;
    if (_pending == null) {
      final current = draft.forTask(_data.task?.code);
      _show(current);
      if (!identical(current, draft)) _saveDraft();
      return;
    }
    // The last send never got an answer: send it again with the same id, and
    // for the task it was entered for. Only the server can say whether that
    // score arrived.
    if (RoundTask.ofCode(draft.taskCode) case final task?
        when task.code != _data.task?.code) {
      _useTask(task);
      _showsWaitingTask = true;
    }
    _show(draft);
    _phase = _Phase.sending;
    WidgetsBinding.instance.addPostFrameCallback((_) => _send());
  }

  void _show(ScoreDraft draft) {
    _area.restore(draft);
    _replaced = draft.replaced;
  }

  /// Gives the form the fields of [task], or of a round without one.
  void _useTask(RoundTask? task) {
    _taskVersion++;
    _showsWaitingTask = false;
    final old = _area;
    _data = _data.withTask(task);
    _area = ScoreEntryArea.of(_data, this);
    // The old fields are on screen until the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  /// The round has another task than the one on the form. What was typed stays
  /// readable and is not carried over.
  void _changeTask(RoundTask? task, {required bool wasSent}) {
    final next = _area
        .draft()
        .withReplaced(_replaced)
        .forTask(task?.code, wasSent: wasSent, wasShown: true);
    _useTask(task);
    _show(next);
    _refusal = null;
    _zeroQuestion = null;
  }

  /// The round flies a task, chosen or not.
  bool get _hasTasks => _data.task != null || _data.taskNotSet;

  /// The round as the server has it now, or null when it cannot be read.
  Future<EntryContext?> _readRound() async {
    try {
      final latest = await context.repository.entryContext(
        widget.contestId,
        widget.pilotId,
        _data.round,
        flight: _data.flight,
      );
      return latest.task != null || latest.taskNotSet ? latest : null;
    } on Object {
      return null;
    }
  }

  /// Asks the server for the round's task again, which the director can change
  /// until the round has a score. Only for rounds that fly a task.
  Future<void> _checkTask() async {
    if (!isEditable || !_hasTasks) return;
    final version = ++_taskVersion;
    final latest = await _readRound();
    // Without an answer the form goes on with what it has; Submit has the last
    // word.
    if (latest == null || version != _taskVersion) return;
    if (!mounted || !isEditable || latest.alreadySubmitted) return;
    if (latest.task?.code == _data.task?.code) return;
    setState(() => _changeTask(latest.task, wasSent: false));
    _saveDraft();
    _scrollTo(bottom: false, key: _bannerKey);
  }

  @override
  void didUpdateWidget(ScoreEntryForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.data, widget.data)) return;
    // The task may be newer than the one the page loaded.
    if (_data.task == null && !_data.taskNotSet) {
      _area.data = _data = widget.data;
    }
  }

  /// Fills the read-only form with the score the server holds.
  void _showStored(SubmittedScore stored) {
    _area.showStored(stored.components);
    _flightScore = stored.flightScore;
    _details = stored.details;
  }

  /// [setState] that also keeps the draft on this phone.
  void _update(VoidCallback change) {
    setState(change);
    _saveDraft();
  }

  void _saveDraft() {
    if (_submitted) return;
    context.scoreDrafts.write(
      widget.contestId,
      widget.pilotId,
      widget.data.round,
      flight: widget.data.flight,
      _area.draft(pending: _pending).withReplaced(_replaced),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _lifecycle.dispose();
    _zeroGuard?.cancel();
    _retryTimer?.cancel();
    _scroll.dispose();
    _area.dispose();
    super.dispose();
  }

  // What the entry area asks of the frame.

  @override
  bool get isEditable => _phase == _Phase.editing;

  @override
  bool get isSubmitted => _submitted;

  @override
  bool isRefused(String field) => _rejectedFields.contains(field);

  @override
  void edit(VoidCallback change) => _update(() {
    change();
    _refusal = null;
    _zeroQuestion = null;
  });

  @override
  void refresh() {
    if (mounted) setState(() {});
  }

  @override
  void showSummary() {
    FocusManager.instance.primaryFocus?.unfocus();
    _scrollTo(bottom: true, key: _summaryKey, alignment: 0);
  }

  @override
  void clearRefusal(String field, {bool withMessage = false}) {
    if (!isRefused(field)) return;
    _rejectedFields = {..._rejectedFields}..remove(field);
    if (withMessage) _rejection = null;
  }

  bool get _canSubmit => isEditable && _area.canSubmit;

  String _newMutationId() =>
      newEntryMutationId(widget.pilotId, widget.data.round);

  void _submit() {
    if (!_canSubmit) return;
    final l10n = AppLocalizations.of(context);
    if (_area.refuseSubmit(l10n) case final refusal?) {
      setState(() {
        _refusal = refusal;
        _zeroQuestion = null;
      });
      return;
    }
    if (_zeroQuestion == null) {
      if (_area.zeroQuestion(l10n) case final question?) {
        FocusManager.instance.primaryFocus?.unfocus();
        setState(() {
          _refusal = null;
          _zeroQuestion = question;
        });
        _zeroGuard?.cancel();
        _zeroGuard = Timer(const Duration(milliseconds: 500), () {});
        _scrollTo(bottom: true, key: _zeroKey);
        return;
      }
    } else if (_zeroGuard?.isActive ?? false) {
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    // One id per attempt; a retry reuses it so the server never stores the
    // score twice.
    _pending = PendingSubmission(
      mutationId: _newMutationId(),
      matrixRevision: _data.matrixRevision,
      taskCode: _area.taskCode,
      components: _area.taskCode == null ? null : _area.components,
    );
    _rejection = null;
    _refusal = null;
    _zeroQuestion = null;
    _rejectedFields = const {};
    _update(() => _phase = _Phase.sending);
    _send();
  }

  Future<void> _send() async {
    final pending = _pending;
    if (pending == null) return;
    _retryTimer?.cancel();
    final repository = context.repository;
    final drafts = context.scoreDrafts;
    final sessions = context.guestSessions;
    final components = pending.components ?? _area.components;
    try {
      final result = await repository.submitScore(
        ScoreSubmission(
          contestId: widget.contestId,
          pilotId: widget.pilotId,
          round: widget.data.round,
          matrixRevision: pending.matrixRevision,
          clientMutationId: pending.mutationId,
          components: components,
          flight: widget.data.flight,
          taskCode: pending.taskCode,
        ),
      );
      if (!mounted) return;
      switch (result) {
        case ScoreAccepted(:final flightScore, :final details):
          _accept(flightScore, details, alreadyThere: false);
        case ScoreAlreadySubmitted(:final flightScore, :final details):
          // The answer does not say which task the stored score is for, and
          // this phone may not have seen the task change.
          final latest = _hasTasks ? await _readRound() : null;
          if (!mounted) return;
          _accept(flightScore, details, alreadyThere: true, latest: latest);
        case ScoreRejected(code: 'task_not_set'):
          _taskRefused(null);
        case ScoreRejected(code: 'task_changed', :final currentTask?):
          _taskRefused(currentTask);
        case ScoreRejected(:final code):
          // The server ended the session: drop it so nothing routes from it.
          if (code == 'session_invalid') {
            sessions.clear();
            // The draft stays stored; opening the link again restores it.
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) context.go(homePath);
            });
          }
          // Nothing was stored. The next try is a new attempt with a new id.
          setState(() {
            _pending = null;
            _phase = _Phase.editing;
            _rejection = _rejectionText(result);
            _rejectedFields = result.fields.toSet();
          });
          _saveDraft();
          // A dead session goes home, so there is nothing to scroll to.
          if (code != 'session_invalid') {
            _scrollTo(bottom: false, key: _bannerKey);
          }
      }
      if (_submitted) {
        drafts.clear(
          widget.contestId,
          widget.pilotId,
          widget.data.round,
          flight: widget.data.flight,
        );
      }
    } on SelfScoreOfflineException {
      if (!mounted) return;
      setState(() => _phase = _Phase.queued);
      _scrollTo(bottom: false, key: _queuedKey);
      _retryTimer = Timer(const Duration(seconds: 10), () {
        if (mounted && _phase == _Phase.queued) {
          setState(() => _phase = _Phase.sending);
          _send();
        }
      });
    } on SelfScoreLoadException catch (error) {
      if (!mounted) return;
      setState(() {
        _pending = null;
        _phase = _Phase.editing;
        _rejection = error.message;
      });
      _saveDraft();
      _scrollTo(bottom: false, key: _bannerKey);
    }
  }

  /// The server did not take the score because the round has [task] now.
  void _taskRefused(RoundTask? task) {
    setState(() {
      _pending = null;
      _phase = _Phase.editing;
      _rejection = null;
      _rejectedFields = const {};
      _changeTask(task, wasSent: true);
    });
    _saveDraft();
    _scrollTo(bottom: false, key: _bannerKey);
  }

  void _accept(
    String? flightScore,
    ScoreDetails? details, {
    required bool alreadyThere,
    EntryContext? latest,
  }) {
    setState(() {
      _phase = _Phase.accepted;
      _pending = null;
      _flightScore = flightScore;
      _details = details;
      if (alreadyThere) {
        // Someone else's score is for the task the round has. When that could
        // not be read, the page's task is newer than a waiting score's, and
        // older than any other the form shows.
        final task = latest != null
            ? latest.task
            : _showsWaitingTask
            ? widget.data.task
            : _data.task;
        if (task?.code != _data.task?.code) _useTask(task);
        if (latest?.submittedScore case final stored?) _showStored(stored);
      }
      _alreadyThere = alreadyThere;
      _rejection = null;
      _replaced = null;
    });
    scoreChanges.value++;
    _followsResults = true;
    _scrollTo(bottom: true, key: _groupResultsKey);
  }

  void _reviewLoaded() {
    if (!_followsResults) return;
    _followsResults = false;
    _scrollTo(bottom: true, key: _groupResultsKey);
  }

  /// Moves the page once the new layout is built. A refusal adds a banner
  /// above the fields and an accept swaps Submit for the group results
  /// button; either leaves the old scroll offset pointing at nothing. The
  /// list builds lazily, so the target widget may not exist yet: scroll by
  /// offset first, then settle on the widget.
  void _scrollTo({
    required bool bottom,
    required GlobalKey key,
    double? alignment,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || !_scroll.hasClients) return;
      final animate = !MediaQuery.disableAnimationsOf(context);
      final offset = bottom ? _scroll.position.maxScrollExtent : 0.0;
      if (animate) {
        await _scroll.animateTo(
          offset,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      } else {
        _scroll.jumpTo(offset);
      }
      if (!mounted) return;
      final target = key.currentContext;
      if (target == null || !target.mounted) return;
      await Scrollable.ensureVisible(
        target,
        alignment: alignment ?? (bottom ? 1 : 0),
        duration: animate ? const Duration(milliseconds: 100) : Duration.zero,
      );
    });
  }

  /// What the server made of the score, in its own numbers.
  String _acceptedLine(AppLocalizations l10n) {
    final score = _flightScore;
    if (_alreadyThere) {
      return score == null
          ? l10n.scoreAlreadyThere
          : l10n.scoreAlreadyThereWith(score);
    }
    if (score == null) return l10n.scoreAcceptedNoValue;
    // Only an official score is called official; until then it is the
    // server's calculation and can still change.
    return _details?.official ?? false
        ? l10n.scoreAcceptedLine(score)
        : l10n.scoreCalculatedLine(score);
  }

  /// The numbers the server kept with the score, one per line.
  List<String> _detailLines(AppLocalizations l10n) {
    final details = _details;
    if (details == null) return const [];
    return [
      if (!_area.showsStoredScores) ...[
        if (details.rawScore case final value?) l10n.scoreRawLine(value),
        if (details.roundScore case final value?) l10n.scoreRoundLine(value),
      ],
      if (details.cumulativePenalty case final value?)
        l10n.scorePenaltyLine(value),
      if (details.enteredBy case final name?)
        enteredByLabel(l10n, name, details.enteredAt, isYou: false),
    ];
  }

  String _rejectionText(ScoreRejected rejected) {
    final l10n = AppLocalizations.of(context);
    return switch (rejected.code) {
      'validation_failed' =>
        _area.refusalText(rejected.fields.toSet(), l10n) ??
            l10n.scoreRejectedValidation,
      'scoring_closed' => l10n.scoreRejectedClosed,
      'score_locked' => l10n.scoreRejectedLocked,
      'out_of_order' => l10n.scoreRejectedOutOfOrder,
      'stale_matrix' => l10n.scoreRejectedStaleDraw,
      'task_changed' => l10n.taskChangedReopen,
      'session_invalid' => l10n.scoreRejectedSession,
      _ => l10n.scoreRejectedOther,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    // The director can choose a task this build does not know.
    if (!_data.formSupported && !_data.taskNotSet) {
      return const UnsupportedFlight();
    }
    final aid = _area.typingAid(context);
    return Column(
      children: [
        if (aid != null) TypingStrip(aid),
        Expanded(
          key: const ValueKey('entry-form'),
          child: _buildForm(context, theme, scheme, l10n),
        ),
        if (aid != null) TypingBar(aid),
      ],
    );
  }

  Widget _buildForm(
    BuildContext context,
    ThemeData theme,
    ColorScheme scheme,
    AppLocalizations l10n,
  ) {
    final details = _details;
    // An area that shows the server's raw and round score leaves only what it
    // does not show: who was first, and that the score is official.
    final showsAccepted =
        !_area.showsStoredScores ||
        _alreadyThere ||
        (details?.official ?? false) ||
        details?.roundScore == null;
    return NotificationListener<UserScrollNotification>(
      onNotification: (_) {
        _followsResults = false;
        return false;
      },
      child: ListView(
        controller: _scroll,
        // Submit goes to the first attempt that is wrong, so those fields have to
        // exist while Submit is on screen.
        scrollCacheExtent: _data.task == null
            ? null
            : const ScrollCacheExtent.pixels(3000),
        padding: const EdgeInsets.all(16),
        children: [
          TextButton.icon(
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 44),
              alignment: Alignment.centerLeft,
              foregroundColor: scheme.primary,
            ),
            onPressed: () =>
                context.go(pilotPath(widget.contestId, widget.pilotId)),
            icon: const Icon(Icons.format_list_bulleted, size: 20),
            label: Text('All rounds for ${widget.data.pilotName}'),
          ),
          Text(
            'Rounds you have scored show View. Submitted scores are '
            'read-only. Review requests are made from View.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          if (widget.data.reFlight != null) ...[
            Row(
              children: [
                StatusChip(
                  label: l10n.reFlightChip,
                  icon: Icons.replay,
                  style: StatusChipStyle.filled,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.reFlightGroup(widget.data.reFlight!),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              l10n.reFlightEntryNotice,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (_submitted) ...[
            const Align(
              alignment: Alignment.centerLeft,
              child: StatusChip(
                label: 'Submitted',
                icon: Icons.check_circle_outline,
                style: StatusChipStyle.tonal,
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (_rejection case final message?) ...[
            Semantics(
              key: _bannerKey,
              liveRegion: true,
              child: Card(
                color: scheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.error_outline, color: scheme.onErrorContainer),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          message,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: scheme.onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (_phase == _Phase.queued) ...[
            Semantics(
              key: _queuedKey,
              liveRegion: true,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.scoreQueuedTitle,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.scoreQueuedBody,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: () {
                          _update(() => _phase = _Phase.sending);
                          _send();
                        },
                        child: Text(l10n.scoreRetryNow),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (_replaced case final replaced? when !_submitted) ...[
            TaskChangedBanner(
              key: _rejection == null ? _bannerKey : null,
              replaced: replaced,
              round: _data.round,
              current: _data.task,
              timeDecimals: _data.timeDecimalPlaces,
              pilotName: context.guestSessions.read()?.role == 'helper'
                  ? _data.pilotName
                  : null,
            ),
            const SizedBox(height: 16),
          ],
          ..._area.buildFields(context),
          if (_area.takesScore)
            ..._buildSubmit(
              context,
              theme,
              scheme,
              l10n,
              showsAccepted: showsAccepted,
            ),
        ],
      ),
    );
  }

  /// The summary and what follows from it.
  List<Widget> _buildSubmit(
    BuildContext context,
    ThemeData theme,
    ColorScheme scheme,
    AppLocalizations l10n, {
    required bool showsAccepted,
  }) => [
    const SizedBox(height: 18),
    Card(
      key: _summaryKey,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _submitted ? 'Submitted score' : 'Check before you submit',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            if (widget.data.alreadySubmitted &&
                widget.data.submittedScore == null)
              Text(
                l10n.scoreExistingReadOnly,
                style: theme.textTheme.titleMedium,
              )
            else ...[
              ..._area.buildSummary(context, stored: _details),
              if (_submitted) ...[
                const SizedBox(height: 8),
                if (showsAccepted)
                  Text(
                    _acceptedLine(l10n),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                for (final line in _detailLines(l10n))
                  Text(line, style: theme.textTheme.bodyMedium),
              ],
            ],
            const SizedBox(height: 8),
            Text(
              _data.task != null
                  ? (_submitted ? l10n.scoreReadOnly : l10n.scoreSubmitFinal)
                  : _submitted
                  ? 'This flight is read-only.'
                  : 'Submit is final. After you submit, this flight '
                        'is read-only.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    ),
    if (_submitted)
      ReviewSection(
        contestId: widget.contestId,
        pilotId: widget.pilotId,
        round: widget.data.round,
        flight: widget.data.flight,
        onLoaded: _reviewLoaded,
      ),
    if (!_submitted) ...[
      const SizedBox(height: 16),
      if (_refusal case final refusal?) ...[
        Semantics(
          liveRegion: true,
          container: true,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.error_outline, size: 20, color: scheme.error),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  refusal,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: scheme.error,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
      ],
      if (_zeroQuestion case final question?) ...[
        ZeroConfirmation(
          question: question,
          onBack: () {
            setState(() => _zeroQuestion = null);
            _area.focusFirst();
          },
        ),
        const SizedBox(height: 10),
      ],
      FilledButton(
        key: _zeroKey,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          textStyle: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        onPressed: _canSubmit ? _submit : null,
        child: Text(
          _phase != _Phase.editing
              ? l10n.scoreSending
              : _zeroQuestion != null
              ? l10n.scoreZeroSubmit
              : 'Submit score',
        ),
      ),
    ] else ...[
      const SizedBox(height: 16),
      FilledButton(
        key: _groupResultsKey,
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          textStyle: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        onPressed: () => context.go(
          groupResultsPath(
            widget.contestId,
            widget.pilotId,
            '${widget.data.round}',
            // The results are those of the group of the flight being
            // viewed, the original's too: without it the counting
            // flight's group is shown, which a re-flight can make another.
            flight: widget.data.flight,
          ),
        ),
        child: Text(l10n.seeGroupResults),
      ),
    ],
  ];
}

final _random = Random();

/// A fresh id for one submit attempt.
///
/// The random bound is written as a literal: `1 << 32` is 0 in a browser
/// build, where shifts are 32-bit, and `nextInt(0)` throws there.
@visibleForTesting
String newEntryMutationId(String pilotId, int round, {Random? random}) =>
    'entry-$pilotId-$round-${DateTime.now().microsecondsSinceEpoch}-'
    '${(random ?? _random).nextInt(0x100000000)}';

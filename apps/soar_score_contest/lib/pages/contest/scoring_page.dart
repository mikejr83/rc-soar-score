import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../api_client_provider.dart';
import '../../app_sync_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../router.dart';
import '../../services/scoring/director_review_controller.dart';
import '../../services/scoring/pilot_history.dart';
import '../../services/scoring/row_save.dart';
import '../../services/scoring/score_check.dart';
import '../../services/scoring/score_lock_target.dart';
import '../../services/scoring/score_entry_area.dart';
import '../../services/scoring/scoring_controller.dart';
import '../../services/scoring/scoring_place.dart';
import '../../services/preferences/director_time.dart';
import '../../services/scoring/scoring_row.dart';
import '../../services/scoring/submission_review_controller.dart';
import '../../services/scoring/task_change.dart';
import '../../services/sync/app_sync.dart';
import '../../services/workspace/next_step/next_step_text.dart';
import '../../widgets/contest_scope.dart';
import '../../widgets/page_states/page_states.dart';
import '../../services/scoring/retire_impact.dart';
import '../../widgets/scoring/group_name.dart';
import '../../widgets/scoring/penalty_removal_dialog.dart';
import '../../widgets/scoring/retire_pilot_dialog.dart';
import '../../widgets/scoring/review_decision_dialog.dart';
import '../../widgets/scoring/score_check_panel.dart';
import '../../widgets/scoring/score_lock_dialog.dart';
import '../../widgets/scoring/scoring_refresh_failed_banner.dart';
import '../../widgets/scoring/re_flight_detail_dialog.dart';
import '../../widgets/scoring/score_history_dialog.dart';
import '../../services/scoring/re_flight_row.dart';
import '../../widgets/scoring/entry/attempts_entry_fields.dart';
import '../../widgets/scoring/entry/score_entry_fields.dart';
import '../../widgets/scoring/entry/task_change_banner.dart';
import '../../widgets/scoring/entry/task_entry_header.dart';
import '../../widgets/scoring/score_grid_columns.dart';
import '../../widgets/scoring/score_row_tile.dart';
import '../../widgets/scoring/scoring_context_strip.dart';
import '../../widgets/scoring/scoring_toolbar.dart';
import '../../widgets/scoring/submission_conflicts_panel.dart';
import '../../widgets/scoring/confirm_zeros_dialog.dart';
import '../../widgets/scoring/re_flight_row_view.dart';
import '../../widgets/scoring/refly_cancel_dialog.dart';
import '../../widgets/scoring/refly_existing_dialog.dart';
import '../../widgets/scoring/refly_group_dialog.dart';
import '../../widgets/scoring/refly_move_dialog.dart';
import '../../widgets/scoring/unsaved_edits_dialog.dart';
import '../../widgets/unsaved_changes_guard.dart';
import '../../widgets/sync/reload_on_sync.dart';

/// Official score entry for one group of one round
/// (`plan/ui/contest-administration/official-scoring.md`, ADR 0002).
///
/// The route carries the round and group (`?round=3&group=2`), so refresh
/// and back navigation restore them. Each row saves on its own; a failed save
/// keeps what was typed.
class ContestScoringPage extends StatefulWidget {
  const ContestScoringPage({
    super.key,
    required this.contestId,
    this.round,
    this.group,
    this.guard,
  });

  final String contestId;

  /// The round the page was opened at (`?round=3`), if any.
  final int? round;

  /// The group number within the round (1 is group A), if any.
  final int? group;

  /// Lets the route's `onExit` ask before leaving with unsaved rows.
  final UnsavedChangesGuard? guard;

  @override
  State<ContestScoringPage> createState() => _ContestScoringPageState();
}

class _ContestScoringPageState extends State<ContestScoringPage> {
  ScoringController? _controller;
  SubmissionReviewController? _submissions;
  DirectorReviewController? _reviews;
  String? _focusRow;
  String? _focusField;
  final Map<String, Id> _discardIds = {};
  final Set<Id> _shownDiscardRefusals = {};
  AppSync? _sync;
  StreamSubscription<Object?>? _syncSubscription;
  bool _checkingDiscardRefusals = false;
  // The lifecycle state the shell was last asked to catch up with, so a slow
  // or failed reload is not repeated on every change of the page.
  LifecycleState? _reloadedFor;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final sync = appSyncOf(context);
    if (!identical(sync, _sync)) {
      unawaited(_syncSubscription?.cancel());
      _sync = sync;
      if (sync.available) {
        _syncSubscription = sync.states.listen((_) => _checkDiscardRefusals());
        unawaited(_checkDiscardRefusals());
      }
    }
    if (_controller != null) return;
    final client = apiClientOf(context);
    if (client == null) return;
    final Id id;
    try {
      id = Id.parse(widget.contestId);
    } on ArgumentError {
      return;
    }
    _controller = ScoringController(
      client: client,
      contestId: id,
      round: widget.round,
      group: widget.group,
    )..addListener(_changed);
    // Who entered what, and the entries the director's score won over (#1129).
    // Its own controller: it never holds up or fails the scoring rows.
    _submissions = SubmissionReviewController(client: client, contestId: id)
      ..addListener(_changed);
    unawaited(_submissions!.load());
    // The open score review requests the director decides (#1173). Its own
    // controller too: a failed read leaves the rows as they are.
    // Decisions are made on the hosted service, which the embedded native
    // server refuses (409 backend_only), so reads and decisions go through
    // the publication client: the remote client on native, the one client
    // on web.
    _reviews = DirectorReviewController(
      client: publicationClientOf(context) ?? client,
      contestId: id,
    )..addListener(_changed);
    unawaited(_reviews!.load());
    widget.guard?.attach(
      _confirmLeave,
      hasChanges: () => _moving || (_controller?.hasUnsaved ?? false),
    );
    _controller!.load();
  }

  @override
  void didUpdateWidget(ContestScoringPage old) {
    super.didUpdateWidget(old);
    final c = _controller;
    final round = widget.round;
    if (c == null || c.data == null || round == null) return;
    final group = widget.group ?? 1;
    if (round == c.round && group == c.group) return;
    _followRoute(round, group);
  }

  /// The route changed under the page (back button, a link). Unsaved rows
  /// are asked about before the group is replaced.
  Future<void> _followRoute(int round, int group) async {
    final c = _controller!;
    if (c.hasUnsaved) {
      final ok = await _resolveUnsaved();
      if (!ok) {
        if (mounted) {
          context.go(
            contestScoringPath(
              widget.contestId,
              round: c.round,
              group: c.group,
            ),
          );
        }
        return;
      }
    }
    await c.open(round, group);
  }

  /// The round, task and group the header's breadcrumb names for this page.
  ScoringPlace? _place;

  /// Tells the header where the page is, once the frame is built.
  void _showPlace(ScoringPlace? place) {
    if (place == _place) return;
    _place = place;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ScoringPlace.current.value = _place;
    });
  }

  @override
  void dispose() {
    if (_place case final place?) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Another scoring page may have taken over meanwhile.
        if (identical(ScoringPlace.current.value, place)) {
          ScoringPlace.current.value = null;
        }
      });
    }
    unawaited(_syncSubscription?.cancel());
    widget.guard?.detach(_confirmLeave);
    _controller?.dispose();
    _submissions?.dispose();
    _reviews?.dispose();
    super.dispose();
  }

  Future<void> _checkDiscardRefusals() async {
    final sync = _sync;
    final Id contestId;
    try {
      contestId = Id.parse(widget.contestId);
    } on ArgumentError {
      return;
    }
    if (_checkingDiscardRefusals || sync == null) return;
    _checkingDiscardRefusals = true;
    try {
      final refused = await sync.refusedChanges(ContestScopeKey(contestId));
      final newlyRefused = refused
          .where(
            (change) =>
                change.entityType == discardReceiptEntityType &&
                _discardIds.containsValue(change.entityId) &&
                _shownDiscardRefusals.add(change.entityId),
          )
          .toList();
      if (newlyRefused.isEmpty || !mounted) return;
      final refusedIds = newlyRefused.map((change) => change.entityId).toSet();
      _discardIds.removeWhere((_, id) => refusedIds.contains(id));
      await _controller?.refreshAfterSync();
      if (mounted) {
        final words = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(newlyRefused.first.reason),
            action: SnackBarAction(
              label: words.syncTitle,
              onPressed: () => context.go(contestSyncPath(widget.contestId)),
            ),
          ),
        );
      }
    } finally {
      _checkingDiscardRefusals = false;
    }
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    _syncShellContest();
  }

  /// The first saved score moves a Ready contest to Running on the server. The
  /// shell loaded the contest once, so without a reload the workspace, rail and
  /// status panel keep showing Ready after the director goes back.
  void _syncShellContest() {
    final scope = ContestScope.maybeOf(context);
    final shown = scope?.contest;
    final saved = _controller?.data?.contest;
    if (scope == null || shown == null || saved == null) return;
    if (shown.lifecycleState == saved.lifecycleState) return;
    if (_reloadedFor == saved.lifecycleState) return;
    _reloadedFor = saved.lifecycleState;
    scope.reload().ignore();
  }

  /// Asks what to do with unsaved rows. True when the caller may go on.
  Future<bool> _resolveUnsaved() async {
    final c = _controller!;
    if (!c.hasUnsaved) return true;
    final choice = await askUnsavedEdits(
      context,
      rows: c.unsavedCount,
      closingApp: UnsavedChangesGuard.closingApp,
    );
    switch (choice) {
      case UnsavedChoice.stay:
        return false;
      case UnsavedChoice.discard:
        c.discardEdits();
        return true;
      case UnsavedChoice.save:
        await _saveAllWithRemovals(editedOnly: true);
        return !c.hasUnsaved;
    }
  }

  /// Whether a re-flight move waits for its answer.
  bool _moving = false;

  /// Whether a cancellation waits for its answer.
  bool _cancelling = false;

  Future<bool> _confirmLeave() async {
    if (_controller == null || !mounted) return true;
    // The director has to learn whether the re-flight was cancelled.
    if (_cancelling) {
      _say(AppLocalizations.of(context).reFlyCancelPending);
      return false;
    }
    // The director has to learn whether the pilot was moved.
    if (_moving) {
      _say(AppLocalizations.of(context).reFlyStillMoving);
      return false;
    }
    return _resolveUnsaved();
  }

  Future<void> _go(int round, int group) async {
    final c = _controller!;
    if (round == c.round && group == c.group) return;
    if (!await _resolveUnsaved()) return;
    if (!mounted) return;
    context.go(
      contestScoringPath(widget.contestId, round: round, group: group),
    );
    // The route builds the page again with the new query; open now too so
    // the group changes even where the query is unchanged on rebuild.
    await c.open(round, group);
  }

  Future<void> _reFlyGroup() async {
    final c = _controller!;
    final round = c.round;
    final group = c.group;
    final answer = await askReFlyGroup(context);
    if (answer == null || !mounted) return;
    // The route's onExit asks about unsaved rows before the page changes.
    context.go(switch (answer) {
      ReFlyGroupAnswer.wholeGroup => contestReFlightPath(
        widget.contestId,
        round,
        group,
      ),
      ReFlyGroupAnswer.drawnGroup => contestReFlightDrawPath(
        widget.contestId,
        round,
        group,
      ),
    });
  }

  /// Awards the pilot of [row] a re-flight: in another group of the round,
  /// which then opens, or in a drawn group, on its own page.
  Future<void> _selectReFlight(ScoringRow row) async {
    final c = _controller!;
    // The page changes group afterwards, so typed rows are settled first.
    if (!await _resolveUnsaved() || !mounted) return;
    final data = c.data!;
    final round = data.roundByOrdinal(c.round)!;
    final route = await askReFlyExistingGroup(
      context,
      client: c.client,
      contestId: data.contest.id,
      assignmentId: row.id,
    );
    if (route == null || !mounted) return;
    if (route == ReFlightRoute.drawnGroup) {
      context.go(
        contestReFlightDrawPath(
          widget.contestId,
          c.round,
          c.group,
          pilot: row.assignment.contestParticipationId.value,
        ),
      );
      return;
    }
    final result = await showReFlightMoveDialog(
      context,
      client: c.client,
      data: data,
      round: round,
      row: row,
      onPending: (pending) => _moving = pending,
    );
    if (result == null || !mounted) return;
    await c.refresh();
    final moved = result.reFlight;
    if (moved == null || !mounted) return;
    await _go(round.ordinal, moved.flownGroup);
    if (!mounted) return;
    _say(
      AppLocalizations.of(context)
          .reFlyMoveDone(row.pilot.name, NextStepText.group(moved.flownGroup)),
    );
  }

  /// Cancels [reFlight] after asking. A cancelled re-flight group disappears,
  /// so the page moves to the group it was flown from.
  Future<void> _cancelReFlight(ReFlight reFlight) async {
    final c = _controller!;
    // The rows of the re-flight go, so typed rows are settled first.
    if (!await _resolveUnsaved() || !mounted) return;
    final data = c.data!;
    final round = data.roundByOrdinal(c.round)!;
    final words = AppLocalizations.of(context);
    final moved = reFlight.type == ReFlightType.moveToGroup;
    final name = words.reFlightDetailLine(
      NextStepText.group(reFlight.sourceGroup),
      reFlight.sequence,
    );
    final pilot = data.matrix.assignments
        .where((a) => a.reFlightId == reFlight.id)
        .map((a) => data.base.pilots[a.contestParticipationId]?.name)
        .firstOrNull;
    final cancelled = await showReFlightCancelDialog(
      context,
      client: c.client,
      reFlight: reFlight,
      body: moved
          ? words.reFlyCancelMoveBody(
              pilot ?? '',
              NextStepText.group(reFlight.flownGroup),
            )
          : words.reFlyCancelGroupBody(name),
      onPending: (pending) => _cancelling = pending,
    );
    if (cancelled == null || !mounted) return;
    final leave = cancelled && !moved && c.group == reFlight.flownGroup;
    await c.refresh();
    if (!cancelled || !mounted) return;
    if (leave) {
      context.go(
        contestScoringPath(
          widget.contestId,
          round: round.ordinal,
          group: reFlight.sourceGroup,
        ),
      );
      await c.open(round.ordinal, reFlight.sourceGroup);
      if (!mounted) return;
    }
    _say(words.reFlyCancelDone(name));
  }

  Future<void> _save(ScoringRow row) async {
    final c = _controller!;
    // Removing an applied cumulative penalty is an official correction and
    // needs its own recorded reason before the row is saved. A reason
    // already recorded for this row (its save failed or went stale) is
    // kept instead.
    if (c.isPenaltyRemoval(row)) {
      final reason =
          c.removalReason(row.id) ??
          await askPenaltyRemovalReason(context, pilots: [row.pilot.name]);
      if (!mounted || reason == null) return;
      await c.save(row, reason: reason);
      return;
    }
    final ok = await c.save(row);
    // The results load before this: a row opened meanwhile stays open.
    if (!ok || !mounted || c.activeId != row.id) return;
    if (c.data!.entryOf(row.assignment).opensNextUnentered) {
      final next = _nextUnentered(row);
      if (next != null) c.activate(next.id);
      return;
    }
    _openNextRow(row);
  }

  void _openNextRow(ScoringRow row) {
    final c = _controller!;
    final rows = c.rows;
    final at = rows.indexWhere((r) => r.id == row.id);
    if (at >= 0 && at < rows.length - 1) {
      c.activate(rows[at + 1].id);
    }
  }

  /// The next pilot after [row] who has no score yet, starting over at the
  /// top of the group.
  ScoringRow? _nextUnentered(ScoringRow row) {
    final rows = _controller!.rows;
    final at = rows.indexWhere((r) => r.id == row.id);
    return [...rows.skip(at + 1), ...rows.take(at < 0 ? 0 : at)]
        .where((r) => !r.isEntered && !r.retired && !r.isClaimedOriginal)
        .firstOrNull;
  }

  /// Enter on a row with nothing to save.
  void _moveOn(ScoringRow row) {
    final next = _nextUnentered(row);
    next == null ? _openNextRow(row) : _controller!.activate(next.id);
  }

  /// Saves every dirty row in one bulk request, first recording a reason for
  /// each applied cumulative penalty the save removes. Returns how many rows
  /// saved.
  ///
  /// Removals whose save already failed, was refused or went stale keep their
  /// banner and are not asked about; a missing reason is asked once for every
  /// other removal that lacks one.
  Future<int> _saveAllWithRemovals({bool editedOnly = false}) async {
    final c = _controller!;
    final need = [
      for (final r in c.removalRows(editedOnly: editedOnly))
        if (c.removalReason(r.id) == null &&
            !const {
              RowSaveKind.failed,
              RowSaveKind.stale,
              RowSaveKind.refused,
            }.contains(c.saveOf(r.id).kind))
          r,
    ];
    if (need.isNotEmpty) {
      final reason = await askPenaltyRemovalReason(
        context,
        pilots: [for (final r in need) r.pilot.name],
      );
      if (!mounted || reason == null) return 0;
      for (final r in need) {
        c.recordRemovalReason(r.id, reason);
      }
    }
    // Save row asks for a zero to be confirmed, so saving many rows does too.
    final zeros = c.unconfirmedZeroRows(editedOnly: editedOnly);
    if (zeros.isNotEmpty && !await askConfirmZeros(context, zeros)) return 0;
    if (!mounted) return 0;
    return c.saveAll(editedOnly: editedOnly);
  }

  Future<void> _saveAll() async {
    // Saving the group saves what the director typed; a pilot's submission
    // left as it came is not adopted here. Making a waiting entry official is
    // the separate "Mark official" / "Mark all valid rows" action.
    final saved = await _saveAllWithRemovals(editedOnly: true);
    if (!mounted || saved == 0) return;
    final words = AppLocalizations.of(context);
    _say(words.scoreSavedRows(saved));
  }

  /// The row's Mark official or Confirm button, or, for [retry], the banner's
  /// Retry of the request that failed.
  Future<void> _markOfficial(ScoringRow row, {bool retry = false}) async {
    final c = _controller!;
    final confirming = retry
        ? c.saveOf(row.id).target?.confirm ?? false
        : row.isAutomaticUnconfirmed;
    final ok = retry ? await c.retryPromotion(row) : await c.promote(row);
    final now = c.rows.where((r) => r.id == row.id).firstOrNull;
    if (ok && mounted && (now?.isAdoptionPending ?? false)) {
      final words = AppLocalizations.of(context);
      _say(
        confirming
            ? words.scoreConfirmQueued(row.pilot.name)
            : words.scoreMarkOfficialQueued(row.pilot.name),
      );
    }
    // The banner with the reason sits in the row's band, so open it.
    if (!ok && mounted && c.saveOf(row.id).kind != RowSaveKind.idle) {
      c.activate(row.id);
    }
  }

  /// Marks every valid row of the group official in one request, without
  /// asking (each row is checked on its own by the server), and says what
  /// happened, row by row where it did not go through.
  Future<void> _markAll() async {
    final c = _controller!;
    if (c.markAllRows.isEmpty) return;
    final words = AppLocalizations.of(context);
    final summary = await c.markAllOfficial();
    if (!mounted) return;
    final parts = [
      summary.nothingAccepted
          ? words.scoreMarkAllNothing
          : words.scoreMarkAllDone(summary.official),
      if (summary.queued > 0) words.scoreMarkAllQueued(summary.queued),
      if (summary.changed > 0) words.scoreMarkAllChanged(summary.changed),
      if (summary.refused > 0) words.scoreMarkAllRefused(summary.refused),
      if (summary.retry > 0) words.scoreMarkAllRetry(summary.retry),
      ..._skipLines(words, summary.skipped),
    ];
    _say(parts.join(' '));
  }

  static List<String> _skipLines(
    AppLocalizations words,
    Map<MarkOfficialSkip, int> skipped,
  ) {
    final lines = <String>[];
    for (final MapEntry(:key, :value) in skipped.entries) {
      switch (key) {
        case MarkOfficialSkip.edited:
          lines.add(words.scoreMarkAllSkipEdited(value));
        case MarkOfficialSkip.inReview:
          lines.add(words.scoreMarkAllSkipReview(value));
        case MarkOfficialSkip.closed:
          lines.add(words.scoreMarkAllSkipClosed(value));
        case MarkOfficialSkip.retired:
          lines.add(words.scoreMarkAllSkipRetired(value));
        case MarkOfficialSkip.waitingToSync:
          lines.add(words.scoreMarkAllSkipWaiting(value));
        case MarkOfficialSkip.busy:
        case MarkOfficialSkip.noSubmission:
          break;
      }
    }
    return lines;
  }

  Future<void> _showHistory(ScoringRow row) {
    final c = _controller!;
    final words = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      builder: (context) => ScoreHistoryDialog(
        title: words.scoreHistoryTitle(row.pilot.name),
        load: () async => [
          PilotHistory(
            pilot: row.pilot.name,
            entries: (await c.historyOf(row)).entries,
          ),
        ].where((h) => h.entries.isNotEmpty).toList(),
        landings: c.data!.landings,
        zoneId: c.data!.contest.timezone,
        latePenaltyPoints: c.data!.settings.latePenaltyPoints,
        attempts: c.data!.usesTasks,
      ),
    );
  }

  /// Opens the dialog in which the director decides the review request of
  /// [row]. The list is read again first when it does not hold the request
  /// yet (it may have been made since the page loaded).
  Future<void> _openReview(ScoringRow row) async {
    // One at a time: a second tap while the list is read, or while the dialog
    // is up, would push a second dialog for a request the first decides.
    if (_reviewOpen) return;
    _reviewOpen = true;
    try {
      await _openReviewOnce(row);
    } finally {
      _reviewOpen = false;
    }
  }

  bool _reviewOpen = false;

  Future<void> _openReviewOnce(ScoringRow row) async {
    final c = _controller;
    final reviews = _reviews;
    if (c == null || reviews == null || c.data == null) return;
    var review = reviews.reviewFor(row.id);
    if (review == null) {
      await reviews.load();
      review = reviews.reviewFor(row.id);
    }
    if (!mounted) return;
    final words = AppLocalizations.of(context);
    if (review == null) {
      // Decided or closed meanwhile: the rows catch up with the service.
      unawaited(_syncThenRefresh(c));
      _snack(
        reviews.loadFailure == null
            ? words.reviewNoLongerOpen
            : words.reviewLoadFailed,
      );
      return;
    }
    final data = c.data!;
    final round = data.roundByOrdinal(review.round);
    final outcome = await showReviewDecisionDialog(
      context,
      controller: reviews,
      review: review,
      pilotName: row.pilot.name,
      groupName: round == null
          ? NextStepText.group(review.group)
          : scoringGroupName(words, data, round, review.group),
      landings: data.landings,
      scoreLocked: row.slot?.placeholder.isLocked ?? false,
      groupLocked: row.locked,
      retired: row.retired,
      latePenaltyPoints: data.settings.latePenaltyPoints,
      attempts: data.usesTasks,
    );
    if (outcome == null || !mounted) return;
    // The official score and the standings moved; the list too.
    unawaited(reviews.load());
    // Not a plain refresh: a row whose edits were typed over the score
    // that was just replaced is marked stale for the director to resolve,
    // instead of Save writing the old values back.
    await _syncThenRefresh(c);
    if (!mounted) return;
    final done = AppLocalizations.of(context);
    final said = switch ((outcome.result, outcome.decision)) {
      (ReviewDecisionStatus.notOpen, _) => done.reviewAlreadyDecided,
      (_, ReviewDecisionOutcome.approve) => done.reviewApproved,
      (_, ReviewDecisionOutcome.reject) => done.reviewRejected,
      (_, ReviewDecisionOutcome.supersede) => done.reviewClosedSnack,
    };
    _snack(
      outcome.publicUpdatePending
          ? '$said ${done.reviewPublicUpdatePending}'
          : said,
    );
  }

  /// Pulls the decision into the local store before the rows reload: on native
  /// the decision is made on the hosted service while the rows read the
  /// embedded server, so a plain reload would still show the old score. A
  /// failed sync shows in the sync status; the reload then shows what the
  /// local store has.
  Future<void> _syncThenRefresh(ScoringController c) async {
    final sync = _sync;
    if (sync != null && sync.available) {
      await sync.syncNow(ContestScopeKey(c.contestId));
    }
    if (!mounted) return;
    await c.refreshAfterSync();
  }

  void _snack(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _showReFlightDetails(ScoringRow row) {
    final c = _controller!;
    final round = c.roundResults;
    if (round == null) return Future.value();
    return showDialog<void>(
      context: context,
      builder: (context) => ReFlightDetailDialog(
        pilot: row.pilot.name,
        detail: ReFlightDetail.of(round, row.assignment.contestParticipationId),
        decimals: c.data!.base.options?.decimalPlaces ?? 1,
      ),
    );
  }

  Future<void> _discardScore(ScoringRow row) async {
    final c = _controller!;
    final words = AppLocalizations.of(context);
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(words.scoreDiscardTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(words.scoreDiscardMessage(row.pilot.name, c.round, c.group)),
            if (row.isOfficial) ...[
              const SizedBox(height: 12),
              Text(words.scoreDiscardOfficial),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            key: const ValueKey('confirm-discard-score'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(words.scoreDiscardMenu),
          ),
        ],
      ),
    );
    if (accepted != true || !mounted) return;
    final key = '${row.id.value}/${row.baseRevision}';
    final operationId = _discardIds.putIfAbsent(key, Id.create);
    try {
      final queued = await c.client.discardScore(
        c.contestId,
        row.id,
        MoveAssignmentRequest(
          id: operationId,
          group: row.assignment.group,
          lane: row.assignment.lane,
          reason: discardScoreReason,
          expectedScoreRevision: row.baseRevision,
        ),
      );
      await c.refresh();
      if (mounted) {
        _say(
          queued
              ? words.scoreDiscardQueued(row.pilot.name)
              : words.scoreDiscardDone(row.pilot.name),
        );
      }
    } on ApiHttpError catch (error) {
      if (error.error?.code == 'score_write_in_progress') {
        await _recoverDiscard(row);
        return;
      }
      await c.refreshAfterSync();
      if (mounted) _say(words.scoreDiscardFailed);
    } on Object {
      await c.refreshAfterSync();
      if (mounted) _say(words.scoreDiscardFailed);
    }
  }

  Future<void> _recoverDiscard(ScoringRow row) async {
    final c = _controller!;
    final words = AppLocalizations.of(context);
    try {
      final pending = await c.client.pendingScoreWrites(c.contestId, row.id);
      if (!mounted) return;
      if (pending.scoreRevision != row.baseRevision ||
          pending.pendingIds.isEmpty) {
        await c.refreshAfterSync();
        if (mounted) _say(words.scoreDiscardFailed);
        return;
      }
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(words.discardRecoveryTitle),
          content: Text(words.discardRecoveryMessage),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(words.syncDecideLater),
            ),
            FilledButton(
              key: const ValueKey('confirm-cancel-pending-score'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(words.discardRecoveryConfirm),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      final operationId = Id.create();
      final key = '${row.id.value}/${row.baseRevision}';
      _discardIds[key] = operationId;
      final queued = await c.client.discardScore(
        c.contestId,
        row.id,
        MoveAssignmentRequest(
          id: operationId,
          group: row.assignment.group,
          lane: row.assignment.lane,
          reason: discardScoreReason,
          expectedScoreRevision: pending.scoreRevision,
          cancelPendingScoreWriteIds: pending.pendingIds,
        ),
      );
      await c.refresh();
      if (mounted) {
        _say(
          queued
              ? words.scoreDiscardQueued(row.pilot.name)
              : words.scoreDiscardDone(row.pilot.name),
        );
      }
    } on Object {
      await c.refreshAfterSync();
      if (mounted) _say(words.scoreDiscardFailed);
    }
  }

  /// Asks, then locks or unlocks [target]; the confirmation names what it
  /// covers and the controller reads the page again after it.
  Future<void> _changeLock(ScoreLockTarget target) async {
    final c = _controller!;
    final round = c.currentRound;
    final outcome = await showScoreLockDialog(
      context,
      controller: c,
      target: target,
      groupName: target.group == null || round == null
          ? null
          : scoringGroupName(
              AppLocalizations.of(context),
              c.data!,
              round,
              target.group!,
            ),
    );
    if (outcome == null || !mounted) return;
    final words = AppLocalizations.of(context);
    _say(switch ((outcome.scope, outcome.lock)) {
      (LockScope.score, true) => words.scoreLockDoneScore,
      (LockScope.score, false) => words.scoreUnlockDoneScore,
      (LockScope.group, true) => words.scoreLockDoneGroup,
      (LockScope.group, false) => words.scoreUnlockDoneGroup,
      (LockScope.round, true) => words.scoreLockDoneRound,
      (LockScope.round, false) => words.scoreUnlockDoneRound,
    });
  }

  Future<void> _showGroupHistory() {
    final c = _controller!;
    final words = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      builder: (context) => ScoreHistoryDialog(
        title: words.scoreHistoryGroupTitle,
        byPilot: true,
        load: c.groupHistory,
        landings: c.data!.landings,
        zoneId: c.data!.contest.timezone,
        latePenaltyPoints: c.data!.settings.latePenaltyPoints,
        attempts: c.data!.usesTasks,
      ),
    );
  }

  Future<void> _retire(ScoringRow row) async {
    final c = _controller!;
    final impact = RetireImpact.retire(c.data!, row, c.round);
    final done = await confirmRetirement(
      context,
      impact: impact,
      apply: (round) => c.retire(row, round: round),
    );
    if (done != null && mounted) {
      _say(
        AppLocalizations.of(context)
            .scoreRetiredFromRound(row.pilot.name, done),
      );
    }
  }

  Future<void> _reinstate(ScoringRow row) async {
    final c = _controller!;
    final impact = RetireImpact.reinstate(c.data!, row);
    final done = await confirmRetirement(
      context,
      impact: impact,
      apply: (_) => c.reinstate(row),
    );
    if (done != null && mounted) {
      _say(AppLocalizations.of(context).scoreReinstated(row.pilot.name));
    }
  }

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  void _jump(ScoreFinding finding) {
    final id = _controller!.rows
        .where((r) => r.id.value == finding.rowKey)
        .map((r) => r.id)
        .firstOrNull;
    if (id == null) return;
    _focusOn(id, finding.field);
  }

  /// Opens the row [id] and puts the cursor in [field], also when the row is
  /// open already.
  void _focusOn(Id id, String field) {
    _controller!.activate(id);
    setState(() {
      _focusRow = id.value;
      _focusField = field;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        setState(() {
          _focusRow = null;
          _focusField = null;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) => ReloadOnSync.contest(
    contestId: widget.contestId,
    onSynced: () {
      unawaited(_controller?.refreshAfterSync());
      unawaited(_submissions?.load());
      unawaited(_reviews?.load());
    },
    child: _scaffold(context),
  );

  Widget _scaffold(BuildContext context) {
    final c = _controller;
    final words = AppLocalizations.of(context);
    return Scaffold(
      body: c == null
          ? PageStateView.unavailable(title: words.scoreNoApiClient)
          : _body(c, words),
    );
  }

  Widget _body(ScoringController c, AppLocalizations words) {
    if (c.data == null) {
      if (c.loadError != null) {
        return loadFailedView(
          c.loadError!,
          title: words.scoreLoadFailed,
          onRetry: c.load,
        );
      }
      return PageStateView.loading(
        key: const ValueKey('scoring-loading'),
        label: words.scoreLoading,
      );
    }
    final data = c.data!;
    if (data.matrix.isEmpty) {
      return PageStateView.empty(
        title: words.scoreNoMatrixTitle,
        body: words.scoreNoMatrixBody,
        primary: PageStateAction(
          key: const ValueKey('scoring-open-matrix'),
          label: words.scoreOpenMatrix,
          onPressed: () => context.go(contestMatrixPath(widget.contestId)),
        ),
      );
    }
    final rows = c.rows;
    final check = c.check;
    final round = c.currentRound;
    _showPlace(
      round == null || !data.usesTasks
          ? null
          : ScoringPlace(
              round: round.ordinal,
              task: data.taskOfRound(data.taskRoundOf(round, c.group)),
              groupName: scoringGroupName(words, data, round, c.group),
            ),
    );
    return LayoutBuilder(
      builder: (context, constraints) => Column(
        children: [
          // Larger text can make these taller than a short screen: they
          // scroll within 40% of it so the scores keep the rest.
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: constraints.maxHeight * .4),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  ScoringToolbar(
                    controller: c,
                    onOpen: _go,
                    onSaveAll: _saveAll,
                    onMarkAll: _markAll,
                    onGroupHistory: _showGroupHistory,
                    onReFlyGroup: _reFlyGroup,
                    onCancelReFlight: _cancelReFlight,
                    onLock: _changeLock,
                  ),
                  ScoringContextStrip(controller: c),
                  if (_submissions case final submissions?)
                    SubmissionConflictsPanel(
                      controller: submissions,
                      landings: c.data!.landings,
                      latePenaltyPoints: c.data!.settings.latePenaltyPoints,
                      attempts: c.data!.usesTasks,
                      groupName: (round, group) {
                        final target = c.data!.roundByOrdinal(round);
                        return target == null
                            ? NextStepText.group(group)
                            : scoringGroupName(words, c.data!, target, group);
                      },
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ?_taskHeader(c, constraints.biggest),
                  if (c.recalculationWarning != null)
                    MaterialBanner(
                      key: const ValueKey('scoring-recalculation-warning'),
                      content: Text(c.recalculationWarning!),
                      leading: const Icon(Icons.warning_amber),
                      actions: [
                        TextButton(
                          onPressed: c.refresh,
                          child: Text(words.scoreRefresh),
                        ),
                      ],
                    ),
                  if (c.publicUpdateWarning != null)
                    MaterialBanner(
                      key: const ValueKey('scoring-public-update-warning'),
                      content: Text(words.reviewPublicUpdatePending),
                      leading: const Icon(Icons.warning_amber),
                      actions: [
                        TextButton(
                          onPressed: c.dismissPublicUpdateWarning,
                          child: Text(words.commonClose),
                        ),
                      ],
                    ),
                  if (c.loadError != null)
                    ScoringRefreshFailedBanner(
                      error: c.loadError!,
                      onRetry: c.syncRefreshFailed
                          ? () => unawaited(c.refreshAfterSync())
                          : c.refresh,
                    ),
                  if (check != null)
                    ScoreCheckPanel(
                      result: check,
                      onJump: _jump,
                      onClose: c.clearCheck,
                    ),
                  Expanded(
                    child: rows.isEmpty
                        ? PageStateView.empty(
                            key: const ValueKey('scoring-empty-group'),
                            title: words.scoreNoPilotsTitle,
                            body: words.scoreNoPilotsBody,
                          )
                        : LayoutBuilder(
                            builder: (context, box) {
                              final mode = ScoreGridMode.of(
                                box.maxWidth,
                                ownLine: data
                                    .entryOfGroup(c.currentRound!, c.group)
                                    .hasOwnLine,
                              );
                              return _table(
                                c,
                                rows,
                                mode,
                                MediumColumns.of(box.maxWidth),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The task of the round in view and, after it changed under the page, what
  /// happened. It stays over the table while the scores scroll, and scrolls
  /// itself where large text would leave them no room. Null for a discipline
  /// without tasks.
  Widget? _taskHeader(ScoringController c, Size room) {
    final height = room.height;
    final data = c.data!;
    final round = c.currentRound;
    if (round == null) return null;
    final ordinal = data.taskRoundOf(round, c.group);
    final header = TaskEntryHeader.of(
      data.entryOfGroup(round, c.group),
      round: ordinal,
      fixed: data.isTaskFixed(ordinal),
      onChangeTask: data.canChangeTask(ordinal)
          ? () => context.go(contestMatrixPath(widget.contestId))
          : null,
      dense: height < 760 || room.width < ScoreGridMode.mediumMin,
    );
    if (header == null) return null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: height * .35),
        child: SingleChildScrollView(
          key: const ValueKey('task-header-scroll'),
          child: Column(
            children: [
              if (c.taskChange case final change?)
                TaskChangeBanner(
                  change: change,
                  onEnter: (cleared) => _focusOn(cleared.id, attemptField(1)),
                  onClose: c.dismissTaskChange,
                ),
              header,
            ],
          ),
        ),
      ),
    );
  }

  /// One rounded table: the heading (wide and medium) and a row per pilot.
  Widget _table(
    ScoringController c,
    List<ScoringRow> rows,
    ScoreGridMode mode,
    MediumColumns medium,
  ) {
    final scheme = Theme.of(context).colorScheme;
    final entry = c.data!.entryOfGroup(c.currentRound!, c.group);
    final headings = mode == ScoreGridMode.wide
        ? AttemptsHeadingLine.of(AppLocalizations.of(context), entry)
        : const <(String, String)>[];
    return Container(
      key: const ValueKey('score-table'),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          if (mode != ScoreGridMode.compact)
            ScoreGridHeader(
              mode: mode,
              medium: medium,
              entries: scoreEntryHeadings(entry, mode, medium),
              ownLine: headings.isEmpty
                  ? null
                  : AttemptsHeadingLine(headings: headings),
              flightPenalty: entry.hasFlightPenalty,
              options: c.data!.gridOptions,
            ),
          Expanded(
            child: ListView(
              // Saving opens the next pilot not entered, who can be far away:
              // only a row that is built can take the cursor.
              scrollCacheExtent: entry.opensNextUnentered
                  ? const ScrollCacheExtent.viewport(50)
                  : null,
              children: [for (final row in rows) _tile(c, row, mode, medium)],
            ),
          ),
        ],
      ),
    );
  }

  /// "Entered by Sam · 10/8/2026 14:31 CEST" for a waiting submission whose
  /// entry the service knows, else null.
  String? _enteredBy(ScoringRow row) {
    if (!row.hasPendingSubmission) return null;
    final waiting = _submissions?.waitingFor(row.id);
    if (waiting == null) return null;
    final words = AppLocalizations.of(context);
    final at = DirectorTime.of(context)(waiting.enteredAt);
    final name = waiting.actorName;
    return name == null
        ? words.scoreEnteredAt(at)
        : words.scoreEnteredBy(name, at);
  }

  Widget _tile(
    ScoringController c,
    ScoringRow row,
    ScoreGridMode mode,
    MediumColumns medium,
  ) {
    final data = c.data!;
    final entry = data.entryOf(row.assignment);
    final draft = c.formOf(row);
    final save = c.saveOf(row.id);
    return ScoreRowTile(
      key: ValueKey('tile-${row.id.value}'),
      row: row,
      entry: entry,
      taskRound: data.creditedRoundOf(row.assignment) ?? c.round,
      labelEntry: entry != data.entryOfGroup(c.currentRound!, c.group),
      reenterFor: switch (c.taskChange) {
        TaskChange(now: AttemptsEntryArea(:final task), :final cleared)
            when cleared.any((p) => p.id == row.id) =>
          task.letter,
        _ => null,
      },
      draft: draft,
      save: save,
      active: c.activeId == row.id,
      block: c.block,
      mode: mode,
      medium: medium,
      grid: data.gridOptions,
      focusOrder: c.showFocusOrder,
      preview: draft.isDirty ? entry.previewOf(draft) : null,
      findings: c.check?.of(row.id.value).toList() ?? const [],
      theirs: save.kind == RowSaveKind.stale ? c.theirsOf(row.id) : null,
      retireBlocked: c.retireBlocked,
      lockBlocked: switch (c.scoreLockBlocked(row)) {
        null => null,
        LockBlock.administrationLocked => AppLocalizations.of(
          context,
        ).scoreLockNoteAdmin,
        _ => AppLocalizations.of(context).scoreLockNoteUnsavedRow,
      },
      reFlyBlocked: data.reFlyRowBlock(
        data.roundByOrdinal(c.round)!,
        c.group,
        row,
      ),
      movedFrom: switch (data.movedFrom(row.assignment)) {
        null => null,
        final source => scoringGroupName(
          AppLocalizations.of(context),
          data,
          data.roundByOrdinal(c.round)!,
          source.group,
        ),
      },
      reFlight: ReFlightRowView.of(
        words: AppLocalizations.of(context),
        data: data,
        round: data.roundByOrdinal(c.round)!,
        row: row,
        results: c.roundResults,
        onGo: (group) => _go(c.round, group),
        onCancel: _cancelReFlight,
      ),
      markSkip: row.isAutomaticUnconfirmed
          ? c.confirmAutomaticSkip(row)
          : c.markOfficialSkip(row),
      focusField: _focusRow == row.id.value ? _focusField : null,
      enteredBy: _enteredBy(row),
      hasConflict: _submissions?.hasConflict(row.id) ?? false,
      actions: ScoreRowActions(
        onActivate: () => c.activate(row.id),
        onSave: () => _save(row),
        onMarkOfficial: () => _markOfficial(row),
        onRetryPromotion: () => _markOfficial(row, retry: true),
        onRevert: () => c.revert(row),
        onKeepMine: () => c.keepMine(row),
        onTakeTheirs: () => c.takeTheirs(row),
        onRefresh: c.refresh,
        onHistory: () => _showHistory(row),
        onDiscard: () => _discardScore(row),
        onRetire: () => _retire(row),
        onLock: c.scoreLockTarget(row) == null
            ? null
            : () => _changeLock(c.scoreLockTarget(row)!),
        onReinstate: () => _reinstate(row),
        onSelectReFlight: () => _selectReFlight(row),
        onReFlightDetails: row.reFlight == null
            ? null
            : () => _showReFlightDetails(row),
        onOpenReview: row.hasOpenReview ? () => _openReview(row) : null,
        onNext: () => _moveOn(row),
      ),
    );
  }
}

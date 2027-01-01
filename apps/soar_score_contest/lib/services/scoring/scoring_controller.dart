import 'dart:async' show unawaited;
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'attempts_draft.dart';
import 'pilot_history.dart';
import 'row_save.dart';
import 'score_check.dart';
import 'score_lock_target.dart';
import 'score_entry_draft.dart';
import 'score_row_draft.dart';
import 'score_entry_area.dart';
import 'scoring_page_data.dart';
import 'scoring_row.dart';
import 'task_change.dart';

/// State and actions of the scoring page: the loaded contest, the group in
/// view, a draft per pilot, and the save of each row.
///
/// Save is per row: one timekeeper slip is one pilot, so one save is one
/// official revision and a conflict or failure stays with its row. Saving
/// many rows at once is one bulk request that still answers per row.
class ScoringController extends ChangeNotifier {
  ScoringController({
    required this.client,
    required this.contestId,
    int? round,
    int? group,
    @visibleForTesting this.batchLimit,
  }) : _wantedRound = round,
       _wantedGroup = group;

  final ApiClient client;
  final Id contestId;
  final int? _wantedRound;
  final int? _wantedGroup;

  /// Makes Save all and Mark all send smaller batches than a request allows.
  final int? batchLimit;

  ScoringPageData? data;
  Object? loadError;
  bool loading = false;

  int round = 1;
  int group = 1;

  /// Calculated flights of the group in view, by participation id.
  Map<Id, FlightResult> results = const {};

  /// The calculated flights and re-flights of the round in view; `null`
  /// before they are read or when they cannot be.
  RoundResults? roundResults;

  final Map<Id, ScoreEntryDraft> _drafts = {};

  /// The fields each form was made for, to notice that a round's task changed
  /// under it.
  final Map<Id, ScoreEntryArea> _formAreas = {};
  final Map<Id, RowSave> _saves = {};
  final Map<Id, Map<String, Object?>> _theirs = {};
  final Map<Id, String> _mutationIds = {};

  /// The correction reason recorded for a row whose pending save removes an
  /// applied cumulative penalty. It outlives a failed or stale save so a
  /// retry or a "Keep mine" re-uses it instead of a new or generic one.
  final Map<Id, String> _removalReasons = {};

  /// Set when the task of the round in view changed on another device, until
  /// the director closes the notice.
  TaskChange? taskChange;

  void dismissTaskChange() {
    if (taskChange == null) return;
    taskChange = null;
    notifyListeners();
  }

  Id? activeId;

  /// Whether the keyboard path numbers are drawn over the controls.
  bool showFocusOrder = false;

  void toggleFocusOrder() {
    showFocusOrder = !showFocusOrder;
    notifyListeners();
  }

  ScoreCheckResult? check;

  /// The notice from the last save that the results are not up to date.
  String? recalculationWarning;

  /// Set when the last write was stored but the update of the public results
  /// after it failed and stays pending on the service (#1187, #1194). The
  /// next write that does not carry the warning clears it.
  String? publicUpdateWarning;

  int _writeTickets = 0;
  final Set<int> _openWrites = {};
  final Set<int> _overlappedWrites = {};

  /// Registers a write that is about to be sent. Answers can arrive in another
  /// order than the service published in, and the notice describes the whole
  /// contest, so a write that overlapped another one can raise the notice but
  /// never clear it ([_applyPublicWarning]).
  int _beginWrite() {
    final ticket = ++_writeTickets;
    if (_openWrites.isNotEmpty) {
      _overlappedWrites
        ..addAll(_openWrites)
        ..add(ticket);
    }
    _openWrites.add(ticket);
    return ticket;
  }

  /// Awaits the answer of the write [ticket] and ends its time in flight.
  Future<T> _tracked<T>(int ticket, Future<T> answer) async {
    try {
      return await answer;
    } on Object {
      _overlappedWrites.remove(ticket);
      rethrow;
    } finally {
      _openWrites.remove(ticket);
    }
  }

  /// Sets the notice from the answer of the write [ticket]: a warning always
  /// shows; no warning clears it only when no other write was in flight with
  /// this one, since a write answered later may have published last and failed.
  void _applyPublicWarning(int ticket, String? warning) {
    final overlapped = _overlappedWrites.remove(ticket);
    if (warning != null || !overlapped) publicUpdateWarning = warning;
  }

  /// Hides the public update notice.
  void dismissPublicUpdateWarning() {
    if (publicUpdateWarning == null) return;
    publicUpdateWarning = null;
    notifyListeners();
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  // Loading.

  Future<void> load() async {
    loading = true;
    loadError = null;
    syncRefreshFailed = false;
    notifyListeners();
    try {
      final loaded = await ScoringPageData.load(client, contestId);
      data = loaded;
      loaded.slotIds.forEach(_slotApplied);
      final open = loaded.firstOpen;
      final wantedRound = _wantedRound;
      if (wantedRound != null && loaded.roundByOrdinal(wantedRound) != null) {
        round = wantedRound;
        group = _wantedGroup ?? 1;
      } else {
        round = open.$1;
        group = open.$2;
      }
      _clampGroup();
      await _loadResults();
    } on Object catch (error) {
      loadError = error;
    } finally {
      loading = false;
      notifyListeners();
    }
    // A sync that came in meanwhile may be newer than what the load read.
    if (_refreshAfterLoad) {
      _refreshAfterLoad = false;
      if (loadError == null) await refreshAfterSync();
    }
  }

  bool _refreshAfterLoad = false;

  /// Counts stored entries, so a read can tell a save answered meanwhile.
  int _savedEpoch = 0;

  /// Reads the contest's scores again after a sync, without disturbing the
  /// page: the round and group stay, and nothing the director typed is lost.
  ///
  /// A row with unsaved edits keeps them; when its official score moved on
  /// meanwhile, the row is marked stale with the newer values, which is the
  /// same choice (keep mine or take theirs) a conflicting save leads to. A row
  /// being saved is left alone until its save answers. Every other row shows
  /// what was pulled, including a pilot's new submission. A failed read leaves
  /// the rows as they were and shows the refresh-failed notice with a Retry.
  Future<void> refreshAfterSync() async {
    // One read at a time: a sync that arrives meanwhile asks for one more
    // read after this one, so an older answer never lands over a newer one.
    if (_refreshing) {
      _refreshAgain = true;
      return;
    }
    _refreshing = true;
    try {
      do {
        _refreshAgain = false;
        await _refreshOnce();
      } while (_refreshAgain && !_disposed);
    } finally {
      _refreshing = false;
    }
  }

  /// Whether [loadError] comes from a read after a sync that failed. Its
  /// Retry must be [refreshAfterSync] again, not [refresh]: only that keeps
  /// what was typed and marks a row another device saved meanwhile as stale,
  /// where [refresh] would rebase the typed values onto the newer score.
  bool syncRefreshFailed = false;

  bool _refreshing = false;
  bool _refreshAgain = false;

  Future<void> _refreshOnce() async {
    if (loading) {
      _refreshAfterLoad = true;
      return;
    }
    if (data == null) return;
    ScoringPageData? loaded;
    var versions = <Id, int>{};
    try {
      // A save that answers while the read is out makes the read older than
      // the page, so the read is made again rather than put over the save.
      for (var tries = 0; tries < 3 && loaded == null; tries++) {
        final epoch = _savedEpoch;
        versions = _versionsNow();
        final read = await ScoringPageData.load(client, contestId);
        if (epoch == _savedEpoch) loaded = read;
      }
    } on Object catch (error) {
      // The page keeps its rows, but says they may be behind: a sync reported
      // news and the later checks will not repeat it.
      if (!_disposed && data != null) {
        loadError = error;
        syncRefreshFailed = true;
        notifyListeners();
      }
      return;
    }
    if (loaded == null) return;
    if (_disposed || data == null) return;
    loadError = null;
    syncRefreshFailed = false;
    final before = {for (final row in rows) row.id: row};
    // A slot another reader applied while this read was out is newer.
    final kept = <Id>{};
    var next = _keepNewer(loaded, versions, kept);
    // A save in flight answers with its own copy of the slot. A lock set
    // meanwhile is taken at once: rows still waiting to be sent honour it.
    final read = {
      for (final slot in next.scores.slots)
        slot.placeholder.assignmentId: slot.placeholder,
    };
    for (final row in before.values) {
      final slot = row.slot;
      if (saveOf(row.id).isBusy && slot != null) {
        next = next.withSlot(_withLockOf(slot, read[row.id]));
      }
    }
    final entryBefore = _entryInView;
    data = next;
    _clampGroup();
    _dropOtherTaskForms(entryBefore);
    // Every slot of the read is applied except those of rows with a save in
    // flight, which keep their own copy.
    for (final id in next.slotIds) {
      if (kept.contains(id)) continue;
      if (!(before[id] != null && saveOf(id).isBusy)) _slotApplied(id);
    }
    _dropObsoletePromotionFailures();
    for (final row in rows) {
      if (saveOf(row.id).isBusy) continue;
      final draft = _drafts[row.id];
      if (draft == null) continue;
      // Raw text counts, so an invalid entry is not wiped by a refresh.
      final typed = draft.editedSinceLoad;
      if (!typed) {
        draft.resetTo(row.savedComponents, shown: _shown(row));
      } else if (before[row.id]?.baseRevision != row.baseRevision &&
          _isSameScore(row)) {
        _settle(row);
      } else if (before[row.id]?.baseRevision != row.baseRevision) {
        _theirs[row.id] = row.savedComponents;
        _saves[row.id] = const RowSave(
          RowSaveKind.stale,
          message: 'This row changed since you opened it.',
        );
        // Revert goes to the newer values, so it compares to them.
        draft.retarget(_shown(row));
      } else if (saveOf(row.id).kind == RowSaveKind.stale) {
        // Already marked stale: the baseline stays where the banner put it.
        draft.retarget(_shown(row));
      } else {
        // Same official score: a pilot may have replaced the waiting
        // submission. What was typed stays; Revert and the prefill follow
        // the row as it is now.
        draft.rebase(row.savedComponents, shown: _shown(row));
      }
    }
    _syncReads++;
    await _loadResults();
    notifyListeners();
  }

  /// [slot] with the score lock of [read], the same slot as just read.
  static ScoreSlot _withLockOf(ScoreSlot slot, ScorePlaceholder? read) {
    final held = slot.placeholder;
    if (read == null || read.lockedAt == held.lockedAt) return slot;
    return ScoreSlot(
      placeholder: ScorePlaceholder(
        id: held.id,
        contestId: held.contestId,
        contestParticipationId: held.contestParticipationId,
        assignmentId: held.assignmentId,
        state: held.state,
        scoreRevision: held.scoreRevision,
        currentAttemptId: held.currentAttemptId,
        lockedBy: read.lockedBy,
        lockedAt: read.lockedAt,
        reviewClosedScoreRevision: held.reviewClosedScoreRevision,
        revision: held.revision,
      ),
      officialScore: slot.officialScore,
      pendingAttempt: slot.pendingAttempt,
      pendingPromotion: slot.pendingPromotion,
      officialAttemptAuthority: slot.officialAttemptAuthority,
    );
  }

  /// How many sync refreshes have been applied; a mark that was out while one
  /// was applied reads its slot again after its receipt, because the refresh
  /// kept the busy row as it was and the service may have decided meanwhile.
  int _syncReads = 0;

  void _clampGroup() {
    final current = data?.roundByOrdinal(round);
    if (current != null && !data!.groupNumbers(current).contains(group)) {
      group = 1;
    }
  }

  Future<void> _loadResults() async {
    try {
      final loaded = await client.roundResults(contestId, round);
      roundResults = loaded;
      results = {
        for (final flight in loaded.flights)
          if (flight.group == group) flight.participationId: flight.result,
      };
    } on Object {
      // Results are an extra: the page works without them.
      results = const {};
      roundResults = null;
    }
  }

  // Views.

  Round? get currentRound => data?.roundByOrdinal(round);

  List<ScoringRow> get rows {
    final loaded = data;
    final current = currentRound;
    if (loaded == null || current == null) return const [];
    return loaded.rowsOf(
      current,
      group,
      results: results,
      roundResults: roundResults,
    );
  }

  EntryBlock? get block {
    final loaded = data;
    final current = currentRound;
    if (loaded == null || current == null) return null;
    return loaded.block(current, group);
  }

  /// The form of [row], for the fields its round is scored with.
  ScoreEntryDraft formOf(ScoringRow row) {
    final existing = _drafts[row.id];
    if (existing != null) return existing;
    // The page header counts unsaved rows, so it listens to every draft.
    final area = data!.entryOf(row.assignment);
    _formAreas[row.id] = area;
    final draft = area.newDraft(saved: row.savedComponents, shown: _shown(row))
      ..addListener(notifyListeners);
    return _drafts[row.id] = draft;
  }

  /// [formOf] for a flight of a duration discipline.
  @visibleForTesting
  ScoreRowDraft draftOf(ScoringRow row) => formOf(row) as ScoreRowDraft;

  /// What [row]'s form starts with: the saved score, else the pilot's
  /// waiting submission. Revert and discard return to this, the state the
  /// director started from.
  Map<String, Object?> _shown(ScoringRow row) => row.formComponents;

  RowSave saveOf(Id id) => _saves[id] ?? RowSave.idle;

  /// What the other operator or the participant saved, for a stale row.
  Map<String, Object?>? theirsOf(Id id) => _theirs[id];

  /// Whether a save of [row] has something to write: its values differ
  /// from what is saved, or the director edited a pilot prefill (even back to
  /// the saved values, which settles the waiting submission).
  bool isDirty(ScoringRow row) {
    final draft = _drafts[row.id];
    if (draft == null) return false;
    return draft.isDirty || (row.hasPendingSubmission && draft.editedSinceLoad);
  }

  /// Rows being saved right now, one or many.
  int get savingCount => rows.where((r) => saveOf(r.id).isBusy).length;
  bool get isSaving => savingCount > 0;

  int get dirtyCount => rows.where(isDirty).length;

  /// Rows the director typed over. A form still holding exactly what a pilot
  /// submitted is not counted: that submission is already saved (waiting to
  /// become official), so leaving the group loses nothing.
  int get unsavedCount => rows.where(hasUnsavedInput).length;
  bool get hasUnsaved => unsavedCount > 0;

  /// Whether the director typed anything into [row] that is not saved. Unlike
  /// [hasEdits] this also sees invalid text and text that parses back to the
  /// saved values, which the director still typed. A pilot prefill left as it
  /// came is not input.
  bool hasUnsavedInput(ScoringRow row) {
    final draft = _drafts[row.id];
    if (draft == null) return false;
    return draft.editedSinceLoad ||
        (draft.isDirty && !draft.isUntouchedPrefill);
  }

  /// The rows a save would write: the ones that differ from what is saved,
  /// a pilot prefill the director edited (even back to the official values,
  /// which resolves the waiting submission), and, with [editedOnly], only
  /// rows with director input. Rows that cannot be saved now (invalid, stale
  /// or already saving) are left out. Preflight checks and the save itself
  /// use this one list.
  List<ScoringRow> saveCandidates({bool editedOnly = false}) => [
    for (final row in rows)
      if (isDirty(row) &&
          (!editedOnly || hasUnsavedInput(row)) &&
          !const {
            RowSaveKind.stale,
            RowSaveKind.saving,
          }.contains(saveOf(row.id).kind) &&
          formOf(row).problems.isEmpty &&
          // saveAll leaves these for the director to retry on the row.
          !(_removal(row, _drafts[row.id]) &&
              const {
                RowSaveKind.failed,
                RowSaveKind.refused,
              }.contains(saveOf(row.id).kind)))
        row,
  ];

  // Navigation.

  /// Moves to [toRound] and [toGroup]. The caller has dealt with unsaved
  /// edits first.
  Future<void> open(int toRound, int toGroup) async {
    _drafts.clear();
    _saves.clear();
    _theirs.clear();
    _removalReasons.clear();
    taskChange = null;
    check = null;
    activeId = null;
    round = toRound;
    group = toGroup;
    _clampGroup();
    _seedUnreadSaves();
    notifyListeners();
    await _loadResults();
    notifyListeners();
  }

  void activate(Id id) {
    if (activeId == id) return;
    activeId = id;
    notifyListeners();
  }

  /// Drops what the director typed. Pilot submissions stay: the forms fill
  /// from them again.
  void discardEdits() {
    _drafts.clear();
    _saves.clear();
    _seedUnreadSaves();
    _theirs.clear();
    _removalReasons.clear();
    notifyListeners();
  }

  void discardAll() {
    _drafts.clear();
    _saves.clear();
    _seedUnreadSaves();
    _theirs.clear();
    _removalReasons.clear();
    notifyListeners();
  }

  /// Puts one row back to what is saved.
  void revert(ScoringRow row) {
    // The row as it is now, not as the caller last saw it.
    row = _rowOf(row.id) ?? row;
    _drafts[row.id]?.resetTo(row.savedComponents, shown: _shown(row));
    _saves.remove(row.id);
    _theirs.remove(row.id);
    _clearRemovalReason(row.id);
    notifyListeners();
  }

  // Saving.

  /// Whether saving this row removes an applied cumulative penalty
  /// (N → 0), an official correction that needs a recorded reason.
  bool isPenaltyRemoval(ScoringRow row) => _removal(row, _drafts[row.id]);

  /// The dirty rows whose save removes an applied cumulative penalty, in row
  /// order. Each needs a recorded reason the bulk paths must capture.
  List<ScoringRow> removalRows({bool editedOnly = false}) => [
    for (final row in saveCandidates(editedOnly: editedOnly))
      if (_removal(row, _drafts[row.id])) row,
  ];

  static bool _removal(ScoringRow row, ScoreEntryDraft? draft) {
    if (draft == null || !draft.isDirty) return false;
    final saved = row.savedComponents['cumulative_penalty'];
    if (saved is! num || saved <= 0) return false;
    return draft.cumulativePenalty == 0;
  }

  /// The reason recorded with [row]'s save. A recorded removal reason
  /// belongs to the removal being saved; once the row is no longer a removal
  /// it no longer applies.
  String _reasonFor(ScoringRow row, String? reason) {
    if (isPenaltyRemoval(row)) {
      if (reason != null) _removalReasons[row.id] = reason;
    } else {
      _removalReasons.remove(row.id);
    }
    return reason ??
        _removalReasons[row.id] ??
        (row.isOfficial
            ? 'Corrected on the scoring page'
            : 'Entered on the scoring page');
  }

  /// Takes a stored entry into the page: the slot, the contest and the row's
  /// draft and save state.
  ///
  /// [authority] is who entered the stored values: the director for an entry
  /// of their own (the default), the pilot's or helper's for an adoption of a
  /// submission (see [_sourceOf]).
  void _applySaved(
    ScoringRow row,
    ScoreEntryResult result, {
    Authority authority = Authority.director,
  }) {
    _savedEpoch++;
    _mutationIds.remove(row.id);
    final slot = ScoreSlot(
      placeholder: result.placeholder,
      officialScore: result.officialScore,
      officialAttemptAuthority: authority,
    );
    data = data!.withSlot(slot).withContest(result.contest);
    _slotApplied(row.id);
    _drafts[row.id]?.resetTo(result.officialScore.components);
    _saves.remove(row.id);
    _theirs.remove(row.id);
    // The row no longer removes a penalty, so its reason is done with.
    _clearRemovalReason(row.id);
    // The contest finalizes a re-flight itself when its last flight becomes
    // official, which the save's answer does not tell: read it again.
    if (data!.reFlights.any((r) => r.status == ReFlightStatus.readyToFly)) {
      unawaited(refreshAfterSync());
    }
  }

  /// The authority of the values [row] holds before an adoption: the waiting
  /// submission's, else the official score's own.
  Authority _sourceOf(ScoringRow row) =>
      row.slot?.pendingAttempt?.authority ??
      row.slot?.officialAttemptAuthority ??
      Authority.participant;

  /// Shows [queued] on [row]: the pilot's entry and the score stay as they
  /// were, and the slot holds the adoption waiting for the service.
  void _applyQueued(ScoringRow row, PendingPromotion queued) {
    // A sync read that began before the intent was queued is older than the
    // page now; the epoch makes it be read again instead of put over this.
    _savedEpoch++;
    final slot = row.slot!;
    data = data!.withSlot(
      ScoreSlot(
        placeholder: slot.placeholder,
        officialScore: slot.officialScore,
        pendingAttempt: slot.pendingAttempt,
        pendingPromotion: queued,
        officialAttemptAuthority: slot.officialAttemptAuthority,
      ),
    );
    _slotApplied(row.id);
  }

  /// Saves one row as its own official revision. Returns whether it saved.
  ///
  /// When the save removed an applied cumulative penalty, any earlier
  /// recorded removal reason is remembered on the row, so a retry or a
  /// "Keep mine" after a failure or conflict re-records it instead of
  /// asking again or falling back to a generic reason.
  Future<bool> save(ScoringRow row, {String? reason}) async {
    final draft = formOf(row);
    if (saveOf(row.id).isBusy || draft.problems.isNotEmpty) return false;
    // The server takes a director's change through score, group and round
    // locks, so the app has to hold it back.
    if (_refuseLocked(row)) return false;
    if (draft.needsZeroConfirmation && !draft.zeroConfirmed) return false;
    _saves[row.id] = RowSave.saving;
    notifyListeners();
    final effectiveReason = _reasonFor(row, reason);
    final mutationId = _mutationIds.putIfAbsent(
      row.id,
      () => Id.create().value,
    );
    try {
      final ticket = _beginWrite();
      final result = await _tracked(
        ticket,
        client.enterScore(
          contestId,
          row.id,
          EnterScoreRequest(
            clientMutationId: mutationId,
            baseScoreRevision: row.baseRevision,
            components: draft.components,
            reason: effectiveReason,
            taskCode: _formAreas[row.id]?.taskCode,
          ),
        ),
      );
      _mutationIds.remove(row.id);
      _applySaved(row, result);
      recalculationWarning = result.recalculationWarning;
      _applyPublicWarning(ticket, result.publicUpdateWarning);
      notifyListeners();
      await _loadResults();
      notifyListeners();
      return true;
    } on ApiHttpError catch (error) {
      final code = error.error?.code;
      if (error.statusCode == 409 &&
          (code == 'stale_revision' || code == 'already_stored')) {
        // An existing attempt with this mutation id is not this save: the
        // next save must not replay it over what was typed.
        if (code == 'already_stored') _mutationIds.remove(row.id);
        if ((await _markStale([row])).contains(row.id)) {
          notifyListeners();
          return true;
        }
      } else if (error.statusCode == 409 || error.statusCode == 400) {
        _mutationIds.remove(row.id);
        _saves[row.id] = RowSave(
          RowSaveKind.refused,
          message: error.error?.message ?? 'The entry was refused.',
        );
        // The read finds the new task, and clears what was typed for the old
        // one. When it can't be read, the refusal stays on the row.
        if (_isTaskRefusal(code)) await _readNewTask([row]);
      } else {
        _saves[row.id] = RowSave(
          RowSaveKind.failed,
          message:
              error.error?.message ??
              'The server failed (${error.statusCode}).',
        );
      }
    } on ApiNetworkError {
      _saves[row.id] = const RowSave(
        RowSaveKind.failed,
        message: 'The server could not be reached. Your values are kept.',
        networkProblem: true,
      );
    } on Object catch (error) {
      _saves[row.id] = RowSave(RowSaveKind.failed, message: '$error');
    }
    notifyListeners();
    return false;
  }

  /// Whether the score of [row] is locked as last read. A caller can hold a
  /// row from before a refresh, and locking leaves the score revision as it
  /// was, so nothing else would refuse its change.
  bool _isLockedNow(ScoringRow row) => (_rowOf(row.id) ?? row).isLocked;

  /// Marks [row] refused and returns true when entry is closed for it: a
  /// lock that arrived after the director typed.
  bool _refuseLocked(ScoringRow row) {
    if (block == null && !_isLockedNow(row)) return false;
    _saves[row.id] = RowSave(
      RowSaveKind.refused,
      message: block?.message ?? 'This score is locked.',
    );
    notifyListeners();
    return true;
  }

  /// Dirty rows that [saveAll] would save as a zero the director has not
  /// confirmed yet (a motor restart, out of bounds or no altitude).
  List<ScoringRow> unconfirmedZeroRows({bool editedOnly = false}) => [
    for (final row in saveCandidates(editedOnly: editedOnly))
      if (formOf(row).needsZeroConfirmation && !formOf(row).zeroConfirmed) row,
  ];

  /// Saves every dirty row, each as its own revision, in ONE bulk request
  /// (one row goes through the single-row route). A row the server refuses
  /// keeps its message and the others still save; the results are loaded
  /// once at the end.
  ///
  /// Rows that went stale, or whose last save failed or was refused and
  /// removes an applied cumulative penalty, are left for the director to
  /// resolve on the row. A removal row is included only when its reason was
  /// recorded first ([recordRemovalReason]), so it is never saved under a
  /// generic reason.
  ///
  /// With [editedOnly], a form that still holds a pilot submission as it
  /// came is left alone (saving it would make it official).
  Future<int> saveAll({bool editedOnly = false}) async {
    final batch = <ScoringRow>[];
    if (editedOnly) {
      // Formatting-only input has nothing to write: settle it, unless the
      // row went stale (the director resolves that on the row).
      for (final row in rows) {
        final draft = _drafts[row.id];
        if (draft != null &&
            !isDirty(row) &&
            draft.problems.isEmpty &&
            draft.editedSinceLoad &&
            saveOf(row.id).kind != RowSaveKind.stale) {
          draft.resetTo(row.savedComponents, shown: _shown(row));
        }
      }
    }
    for (final row in saveCandidates(editedOnly: editedOnly)) {
      if (isPenaltyRemoval(row) && removalReason(row.id) == null) continue;
      if (_refuseLocked(row)) continue;
      final draft = formOf(row);
      if (draft.needsZeroConfirmation) draft.confirmZero();
      batch.add(row);
    }
    if (batch.isEmpty) return 0;
    if (batch.length == 1) return await save(batch.single) ? 1 : 0;
    var saved = 0;
    final size = batchLimit ?? EnterScoresRequest.maxEntries;
    for (var from = 0; from < batch.length; from += size) {
      // A lock can be read while an earlier batch is out.
      final chunk = [
        for (final row in batch.sublist(from, min(from + size, batch.length)))
          if (!_refuseLocked(row)) row,
      ];
      if (chunk.isNotEmpty) saved += await _saveBatch(chunk);
    }
    if (saved > 0) {
      await _loadResults();
      notifyListeners();
    }
    return saved;
  }

  /// Records the reason for removing [row]'s applied cumulative penalty, to
  /// be sent with its save.
  void recordRemovalReason(Id id, String reason) {
    _removalReasons[id] = reason;
  }

  Future<int> _saveBatch(List<ScoringRow> batch) async {
    final entries = <EnterScoresEntry>[];
    for (final row in batch) {
      _saves[row.id] = RowSave.saving;
      final reason = _reasonFor(row, null);
      entries.add(
        EnterScoresEntry(
          assignmentId: row.id,
          clientMutationId: _mutationIds.putIfAbsent(
            row.id,
            () => Id.create().value,
          ),
          baseScoreRevision: row.baseRevision,
          components: formOf(row).components,
          reason: reason,
          taskCode: _formAreas[row.id]?.taskCode,
        ),
      );
    }
    notifyListeners();
    var saved = 0;
    try {
      final ticket = _beginWrite();
      final answer = await _tracked(
        ticket,
        client.enterScores(contestId, EnterScoresRequest(entries: entries)),
      );
      if (answer.results.length != batch.length) {
        throw StateError(
          'The server answered ${answer.results.length} '
          'results for ${batch.length} entries.',
        );
      }
      final stale = <ScoringRow>[];
      var taskRefused = false;
      for (final (i, row) in batch.indexed) {
        final outcome = answer.results[i];
        final result = outcome.result;
        if (result != null) {
          _applySaved(row, result);
          saved++;
        } else if (outcome.statusCode == 409 &&
            (outcome.code == 'stale_revision' ||
                outcome.code == 'already_stored')) {
          if (outcome.code == 'already_stored') _mutationIds.remove(row.id);
          stale.add(row);
        } else if (outcome.statusCode == 409 || outcome.statusCode == 400) {
          _mutationIds.remove(row.id);
          if (_isTaskRefusal(outcome.code)) taskRefused = true;
          _saves[row.id] = RowSave(
            RowSaveKind.refused,
            message: outcome.message ?? 'The entry was refused.',
          );
        } else {
          _saves[row.id] = RowSave(
            RowSaveKind.failed,
            message: outcome.message ?? 'The entry failed.',
          );
        }
      }
      if (saved > 0) {
        recalculationWarning = answer.recalculationWarning;
        _applyPublicWarning(ticket, answer.publicUpdateWarning);
      }
      if (stale.isNotEmpty) saved += (await _markStale(stale)).length;
      if (taskRefused) await _readNewTask(batch);
    } on ApiHttpError catch (error) {
      if (error.statusCode == 404 || error.statusCode == 405) {
        // A server older than this app has no bulk route: save row by row.
        for (final row in batch) {
          _saves.remove(row.id);
        }
        for (final row in batch) {
          if (await save(row)) saved++;
        }
        notifyListeners();
        return saved;
      }
      _failAll(
        batch,
        RowSave(
          RowSaveKind.failed,
          message:
              error.error?.message ??
              'The server failed (${error.statusCode}).',
        ),
      );
    } on ApiNetworkError {
      _failAll(
        batch,
        const RowSave(
          RowSaveKind.failed,
          message: 'The server could not be reached. Your values are kept.',
          networkProblem: true,
        ),
      );
    } on Object catch (error) {
      _failAll(batch, RowSave(RowSaveKind.failed, message: '$error'));
    }
    notifyListeners();
    return saved;
  }

  void _failAll(List<ScoringRow> batch, RowSave failure) {
    for (final row in batch) {
      _saves[row.id] = failure;
    }
  }

  /// Whether a save was refused because its attempts are not for the round's
  /// task.
  static bool _isTaskRefusal(String? code) =>
      code == 'task_changed' || code == 'round_has_no_task';

  /// Reads the task that [refused] rows were refused for. A row with nothing
  /// left to save, cleared now or by a sync that came first, has no refusal to
  /// show either.
  Future<void> _readNewTask(List<ScoringRow> refused) async {
    await refreshAfterSync();
    for (final row in refused) {
      if (_saves[row.id]?.kind != RowSaveKind.refused) continue;
      if (!(_drafts[row.id]?.editedSinceLoad ?? false)) _saves.remove(row.id);
    }
    notifyListeners();
  }

  ScoreEntryArea? get _entryInView {
    final current = currentRound;
    return current == null ? null : data?.entryOfGroup(current, group);
  }

  /// Drops the forms whose round has another task than they were made for:
  /// a time typed for one task is never read as a time of another. What was
  /// typed is listed in [taskChange]; an unsaved penalty is for the round,
  /// whatever its task, and stays.
  void _dropOtherTaskForms(ScoreEntryArea? before) {
    final cleared = <ClearedAttempts>[];
    for (final row in rows) {
      final draft = _drafts[row.id];
      final area = _formAreas[row.id];
      if (draft == null || area == null) continue;
      if (data!.entryOf(row.assignment).taskCode == area.taskCode) continue;
      final penalty = draft.cumulativePenaltyText;
      // Compared with what the form started with: [row] may already hold a
      // penalty that was saved elsewhere.
      final penaltyTyped = draft.cumulativePenaltyEdited;
      if (draft is AttemptsDraft && draft.editedSinceLoad && draft.filled > 0) {
        cleared.add((
          id: row.id,
          pilot: row.pilot.name,
          times: [
            for (final text in draft.texts)
              if (text.trim().isNotEmpty) text.trim(),
          ],
        ));
      }
      _drafts.remove(row.id);
      _formAreas.remove(row.id);
      _saves.remove(row.id);
      _theirs.remove(row.id);
      _mutationIds.remove(row.id);
      if (penaltyTyped) formOf(row).setCumulativePenalty(penalty);
    }
    final now = _entryInView;
    if (before == null || now == null || before.taskCode == now.taskCode) {
      if (cleared.isEmpty) return;
    }
    check = null;
    final again = {for (final p in cleared) p.id};
    taskChange = TaskChange(
      round: data!.taskRoundOf(currentRound!, group),
      now: now,
      was: before,
      cleared: [
        // The task changed once more before these were entered again.
        for (final earlier in taskChange?.cleared ?? const <ClearedAttempts>[])
          if (!again.contains(earlier.id) &&
              !(_rowOf(earlier.id)?.isEntered ?? true))
            earlier,
        ...cleared,
      ],
    );
  }

  /// Whether what was typed on [row] is the score saved meanwhile.
  bool _isSameScore(ScoringRow row) {
    final draft = _drafts[row.id];
    return draft != null &&
        row.isOfficial &&
        draft.problems.isEmpty &&
        data!
            .entryOf(row.assignment)
            .isSameScore(draft.components, row.savedComponents);
  }

  /// Shows the saved version of [row], which is what was typed.
  void _settle(ScoringRow row) {
    _drafts[row.id]?.resetTo(row.savedComponents, shown: _shown(row));
    _saves.remove(row.id);
    _theirs.remove(row.id);
    _mutationIds.remove(row.id);
    _clearRemovalReason(row.id);
  }

  /// Marks the rows [stale] and reads what was saved instead. Returns the
  /// rows where that is the same score as the one typed, which are settled.
  Future<Set<Id>> _markStale(List<ScoringRow> stale) async {
    final settled = <Id>{};
    try {
      final ids = {for (final row in stale) row.id};
      final versions = {for (final id in ids) id: _slotVersion(id)};
      final fresh = await client.scores(contestId);
      for (final slot in fresh.slots) {
        final id = slot.placeholder.assignmentId;
        if (ids.contains(id) && _slotVersion(id) == versions[id]) {
          data = data!.withSlot(slot);
          _slotApplied(id);
          _theirs[slot.placeholder.assignmentId] =
              slot.officialScore?.components ?? const {};
        }
      }
    } on Object {
      // The conflict is still shown; the other values may be missing.
    }
    for (final row in stale) {
      final fresh = _rowOf(row.id);
      if (fresh != null && _theirs.containsKey(row.id) && _isSameScore(fresh)) {
        _settle(fresh);
        settled.add(row.id);
        continue;
      }
      _saves[row.id] = const RowSave(
        RowSaveKind.stale,
        message: 'This row changed since you opened it.',
      );
    }
    return settled;
  }

  /// Keeps the typed values over the newer revision, then saves again.
  ///
  /// A removal re-records its stored reason instead of the generic
  /// conflict message: the director already said why the penalty is gone.
  Future<bool> keepMine(ScoringRow row) async {
    final fresh = rows.firstWhere((r) => r.id == row.id, orElse: () => row);
    _saves.remove(row.id);
    _theirs.remove(row.id);
    final reason =
        _removalReasons[fresh.id] ??
        'Kept the entered values over a newer revision';
    return save(fresh, reason: reason);
  }

  /// Drops the typed values and shows the newer revision.
  void takeTheirs(ScoringRow row) {
    final fresh = rows.firstWhere((r) => r.id == row.id, orElse: () => row);
    _drafts[row.id]?.resetTo(
      fresh.savedComponents,
      shown: fresh.formComponents,
    );
    _saves.remove(row.id);
    _theirs.remove(row.id);
    _clearRemovalReason(row.id);
    notifyListeners();
  }

  /// Loads the contest again, keeping what was typed.
  Future<void> refresh() async {
    try {
      final versions = _versionsNow();
      final read = await ScoringPageData.load(client, contestId);
      final kept = <Id>{};
      final loaded = _keepNewer(read, versions, kept);
      final entryBefore = _entryInView;
      data = loaded;
      _dropOtherTaskForms(entryBefore);
      loaded.slotIds.where((id) => !kept.contains(id)).forEach(_slotApplied);
      loadError = null;
      syncRefreshFailed = false;
      for (final row in rows) {
        final draft = _drafts[row.id];
        if (draft == null) continue;
        // An untouched form follows the reload (a pilot may have submitted
        // since); what the director typed stays.
        if (hasUnsavedInput(row)) {
          draft.rebase(row.savedComponents, shown: _shown(row));
        } else {
          draft.resetTo(row.savedComponents, shown: _shown(row));
        }
      }
      _saves.clear();
      // A slot the reload skipped as older is still behind.
      _seedUnreadSaves();
      // A reload that shows the penalty already removed settles the row.
      for (final row in rows) {
        if (!_removal(row, _drafts[row.id])) _clearRemovalReason(row.id);
      }
      await _loadResults();
    } on Object catch (error) {
      loadError = error;
    }
    notifyListeners();
  }

  // Marking official.

  /// Whether the director typed over the form of [row], as opposed to the
  /// form still holding what the pilot submitted.
  bool hasEdits(ScoringRow row) {
    return hasUnsavedInput(row);
  }

  /// Why [row] cannot be marked official now, or null when it can.
  ///
  /// A row with a review open can be marked on its own (the director decides
  /// that row), but "Mark all valid rows" holds it back: [forGroup] says
  /// which of the two is asked.
  MarkOfficialSkip? markOfficialSkip(ScoringRow row, {bool forGroup = false}) {
    if (!row.hasPendingSubmission || row.slot?.pendingAttempt == null) {
      return MarkOfficialSkip.noSubmission;
    }
    if (row.retired) return MarkOfficialSkip.retired;
    if (row.isAdoptionPending) return MarkOfficialSkip.waitingToSync;
    if (block != null || _isLockedNow(row)) return MarkOfficialSkip.closed;
    if (_promotionBlocked(row)) {
      return MarkOfficialSkip.busy;
    }
    if (hasEdits(row)) return MarkOfficialSkip.edited;
    if (forGroup &&
        row.slot?.placeholder.state == ScorePlaceholderState.inReview) {
      return MarkOfficialSkip.inReview;
    }
    return null;
  }

  /// The rows "Mark all valid rows official" would send.
  List<ScoringRow> get markAllRows => [
    for (final row in rows)
      if (markOfficialSkip(row, forGroup: true) == null) row,
  ];

  /// How many rows of the group hold a waiting submission, valid or not.
  int get waitingCount => rows.where((r) => r.hasPendingSubmission).length;

  /// Rows with a waiting submission that "Mark all" leaves out, by reason.
  Map<MarkOfficialSkip, int> get markAllSkipped {
    final skipped = <MarkOfficialSkip, int>{};
    for (final row in rows) {
      if (!row.hasPendingSubmission) continue;
      final why = markOfficialSkip(row, forGroup: true);
      if (why != null && why != MarkOfficialSkip.noSubmission) {
        skipped.update(why, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    return skipped;
  }

  /// Accepts the pilot's waiting submission of [row] as its official score.
  /// Returns whether the row is official now (a repeat of an accepted
  /// adoption counts).
  ///
  /// The request names the submission and score revision the director saw, so
  /// a pilot who changed their entry, or a score saved meanwhile, is refused
  /// and the row shows the newer values. A busy server (503) is "try again",
  /// not a failed save.
  Future<bool> markOfficial(ScoringRow row) async {
    if (markOfficialSkip(row) != null) return false;
    return _sendPromotion(row, row.slot!.pendingAttempt!.id.value);
  }

  /// The request a Mark official of [row]'s waiting submission would send.
  PromotionTarget _waitingTarget(ScoringRow row) => PromotionTarget(
    attemptId: row.slot!.pendingAttempt!.id.value,
    revision: row.baseRevision,
  );

  /// Whether [row], as it is now, still is what [target] asked about: the
  /// same waiting submission, or the same automatic score, at the same score
  /// revision.
  bool _matchesTarget(ScoringRow row, PromotionTarget target) {
    if (row.baseRevision != target.revision) return false;
    // A lock or a retirement ends the action: the guards refuse it.
    if (row.retired || row.isLocked || block != null) return false;
    if (target.confirm) {
      return row.isAutomaticUnconfirmed &&
          row.slot!.officialScore!.scoreAttemptId.value == target.attemptId;
    }
    return row.hasPendingSubmission &&
        row.slot?.pendingAttempt?.id.value == target.attemptId;
  }

  /// The row's own button: Confirm for an automatic score, else Mark official
  /// for the waiting submission it shows now, whatever failed before.
  Future<bool> promote(ScoringRow row) =>
      row.isAutomaticUnconfirmed ? confirmAutomatic(row) : markOfficial(row);

  /// The banner's Retry: asks again for exactly what the failure asked for. A
  /// failure whose submission, score or revision has changed since (or that a
  /// lock or retirement ended) is dropped without sending anything, and a row
  /// with no failure to retry sends nothing.
  Future<bool> retryPromotion(ScoringRow row) async {
    final save = saveOf(row.id);
    final target = save.target;
    if (target == null || _promotionBlocked(row)) return false;
    if (!_matchesTarget(row, target)) {
      _saves.remove(row.id);
      notifyListeners();
      return false;
    }
    return target.confirm ? confirmAutomatic(row) : markOfficial(row);
  }

  /// Whether a promotion of [row] must wait: one is in flight, or its slot
  /// is behind the service until a read of it has been applied.
  bool _promotionBlocked(ScoringRow row) =>
      saveOf(row.id).isBusy ||
      saveOf(row.id).needsRefresh ||
      _unreadSlots.contains(row.id);

  /// Drops the failures of Mark official and Confirm that a sync made
  /// obsolete. A row refused as changed keeps its message: it already shows
  /// the newer values the director was told to check.
  void _dropObsoletePromotionFailures() {
    for (final row in rows) {
      final save = saveOf(row.id);
      final target = save.target;
      if (!save.promotion || save.isBusy || save.changed) continue;
      // A failure that was waiting for a read is settled once a fresh slot of
      // the row has been applied: the director can ask afresh.
      if (save.needsRefresh) {
        if (!_unreadSlots.contains(row.id)) _saves.remove(row.id);
        continue;
      }
      if (target != null && !_matchesTarget(row, target)) {
        _saves.remove(row.id);
      }
    }
  }

  /// Why the director cannot confirm the automatic score of [row] now, or
  /// null when they can. A row that is not an unconfirmed automatic score
  /// answers [MarkOfficialSkip.noSubmission].
  MarkOfficialSkip? confirmAutomaticSkip(ScoringRow row) {
    if (!row.isAutomaticUnconfirmed) return MarkOfficialSkip.noSubmission;
    // The service refuses it for a retired pilot (`pilot_retired`); the
    // historical score stays visible.
    if (row.retired) return MarkOfficialSkip.retired;
    if (row.isAdoptionPending) return MarkOfficialSkip.waitingToSync;
    if (block != null || _isLockedNow(row)) return MarkOfficialSkip.closed;
    if (_promotionBlocked(row)) {
      return MarkOfficialSkip.busy;
    }
    if (hasEdits(row)) return MarkOfficialSkip.edited;
    return null;
  }

  /// Confirms the score the contest accepted automatically for [row]: the
  /// director's decision is recorded and review closes for it, with no second
  /// official version. Asked like Mark official, naming the official score
  /// and its revision, so a change meanwhile is refused and shown. Returns
  /// whether the row is confirmed (a repeat counts).
  Future<bool> confirmAutomatic(ScoringRow row) async {
    if (confirmAutomaticSkip(row) != null) return false;
    return _sendPromotion(
      row,
      row.slot!.officialScore!.scoreAttemptId.value,
      confirm: true,
    );
  }

  /// The "mark official" request of [row] for [attemptId]: a waiting
  /// submission, or, for [confirm], the automatic official score itself.
  Future<bool> _sendPromotion(
    ScoringRow row,
    String attemptId, {
    bool confirm = false,
  }) async {
    final target = PromotionTarget(
      attemptId: attemptId,
      revision: row.baseRevision,
      confirm: confirm,
    );
    _saves[row.id] = RowSave(
      RowSaveKind.saving,
      promotion: true,
      confirm: confirm,
    );
    notifyListeners();
    final readsBefore = _syncReads;
    try {
      final ticket = _beginWrite();
      final promoted = await _tracked(
        ticket,
        client.promoteScore(
          contestId,
          row.id,
          PromoteScoreRequest(
            sourceAttemptId: attemptId,
            expectedScoreRevision: row.baseRevision,
          ),
        ),
      );
      final adopted = promoted.adopted;
      if (adopted == null) {
        // Queued for the service to decide: only the waiting adoption shows.
        // The receipt carries it, so a failed score read cannot hide it.
        _saves.remove(row.id);
        _applyQueued(row, promoted.queued!);
        notifyListeners();
        if (_syncReads != readsBefore) await _reconcile([row]);
        return true;
      }
      _applySaved(row, adopted.entry, authority: _sourceOf(row));
      recalculationWarning = adopted.entry.recalculationWarning;
      _applyPublicWarning(ticket, adopted.entry.publicUpdateWarning);
      notifyListeners();
      await _loadResults();
      notifyListeners();
      return true;
    } on ApiHttpError catch (error) {
      final refusal = _promotionRefusal(
        error.statusCode,
        error.error?.code,
        error.error?.message,
        confirm: confirm,
      );
      _saves[row.id] = refusal.withTarget(target);
      if (refusal.changed) {
        _settleChanged([row], await _refreshSlots([row]));
      } else {
        await _rereadIfSyncOverlapped(row, readsBefore);
      }
    } on ApiNetworkError {
      _saves[row.id] = RowSave(
        RowSaveKind.failed,
        networkProblem: true,
        promotion: true,
        confirm: confirm,
        target: target,
      );
      await _rereadIfSyncOverlapped(row, readsBefore);
    } on Object catch (error) {
      _saves[row.id] = RowSave(
        RowSaveKind.failed,
        message: '$error',
        promotion: true,
        confirm: confirm,
        target: target,
      );
      await _rereadIfSyncOverlapped(row, readsBefore);
    }
    notifyListeners();
    return false;
  }

  /// After a promotion failed: a sync applied while the request was out kept
  /// this busy row as it was, so another device may have decided it already.
  /// Reads the slot again then and retires the failure if it is obsolete.
  Future<void> _rereadIfSyncOverlapped(ScoringRow row, int readsBefore) async {
    if (_syncReads == readsBefore || _disposed) return;
    if (await _refreshSlots([row])) {
      _dropObsoletePromotionFailures();
    } else {
      // A newer slot applied meanwhile has already settled the row.
      _needsRefresh([row]);
      _dropObsoletePromotionFailures();
    }
  }

  /// Marks the failures of [rows] as unsettled: the slot could not be read
  /// again after a sync overlapped, so Retry is replaced by Refresh until the
  /// page has read the newer values.
  void _needsRefresh(Iterable<ScoringRow> rows) {
    for (final row in rows) {
      // Only a row still behind needs it: a fresh slot applied while the
      // read was out settled the rows it covered.
      if (!_unreadSlots.contains(row.id)) continue;
      final save = saveOf(row.id);
      if (!save.promotion || save.isBusy) continue;
      _saves[row.id] = RowSave(
        RowSaveKind.failed,
        promotion: true,
        confirm: save.confirm,
        target: save.target,
        needsRefresh: true,
      );
    }
  }

  static RowSave _promotionRefusal(
    int? status,
    String? code,
    String? message, {
    bool confirm = false,
  }) {
    if (status == 409 && code == 'stale_revision') {
      return RowSave(
        RowSaveKind.refused,
        promotion: true,
        changed: true,
        confirm: confirm,
      );
    }
    if (status == 503) {
      // A lock the server could not take in time: nothing was stored.
      return RowSave(
        RowSaveKind.failed,
        networkProblem: true,
        promotion: true,
        confirm: confirm,
      );
    }
    if (status == 409 || status == 400) {
      return RowSave(
        RowSaveKind.refused,
        message: message,
        promotion: true,
        confirm: confirm,
      );
    }
    return RowSave(
      RowSaveKind.failed,
      message: message ?? 'The server failed ($status).',
      promotion: true,
      confirm: confirm,
    );
  }

  /// Marks every valid row of the group official in one request (several of
  /// 100 at most), each row on its own outcome: a row that changed, is locked
  /// or hit a busy server keeps its message and the others still go through.
  Future<MarkAllSummary> markAllOfficial() async {
    final batch = markAllRows;
    final skipped = markAllSkipped;
    if (batch.isEmpty) return MarkAllSummary(skipped: skipped);
    final current = currentRound;
    if (current == null) return MarkAllSummary(skipped: skipped);
    for (final row in batch) {
      _saves[row.id] = const RowSave(RowSaveKind.saving, promotion: true);
    }
    notifyListeners();
    final readsBefore = _syncReads;
    var adopted = 0;
    var replayed = 0;
    var changed = 0;
    var refused = 0;
    var retry = 0;
    final moved = <ScoringRow>[];
    final waiting = <ScoringRow>[];
    final closed = <ScoringRow>[];
    // Rows counted as retry (true) or refused (false) until a sync that ran
    // during the request shows another device decided them.
    final failedRows = <ScoringRow, bool>{};
    final size = batchLimit ?? PromoteGroupRequest.maxItems;
    for (var from = 0; from < batch.length; from += size) {
      // A lock can be read while an earlier batch is out.
      final chunk = <ScoringRow>[];
      for (final row in batch.sublist(from, min(from + size, batch.length))) {
        if (block == null && !_isLockedNow(row)) {
          chunk.add(row);
        } else {
          _saves.remove(row.id);
          closed.add(row);
          skipped.update(
            MarkOfficialSkip.closed,
            (n) => n + 1,
            ifAbsent: () => 1,
          );
        }
      }
      if (chunk.isEmpty) continue;
      try {
        final ticket = _beginWrite();
        final answer = await _tracked(
          ticket,
          client.promoteGroup(
            contestId,
            current.id,
            group,
            PromoteGroupRequest(
              items: [
                for (final row in chunk)
                  PromoteGroupItem(
                    assignmentId: row.id.value,
                    sourceAttemptId: row.slot!.pendingAttempt!.id.value,
                    expectedScoreRevision: row.baseRevision,
                  ),
              ],
            ),
          ),
        );
        final byId = {for (final o in answer.outcomes) o.assignmentId: o};
        for (final row in chunk) {
          final outcome = byId[row.id];
          final promotion = outcome?.promotion;
          if (promotion != null) {
            _applySaved(row, promotion.entry, authority: _sourceOf(row));
            promotion.replayed ? replayed++ : adopted++;
          } else if (outcome?.isQueued ?? false) {
            // Waiting for the service: show the adoption from its receipt.
            _saves.remove(row.id);
            _applyQueued(row, outcome!.queued!);
            waiting.add(row);
          } else if (outcome == null) {
            _saves[row.id] = RowSave(
              RowSaveKind.failed,
              networkProblem: true,
              promotion: true,
              target: _waitingTarget(row),
            );
            failedRows[row] = true;
            retry++;
          } else {
            final refusal = _promotionRefusal(
              outcome.statusCode,
              outcome.code,
              outcome.message,
            );
            _saves[row.id] = refusal.withTarget(_waitingTarget(row));
            if (refusal.changed) {
              moved.add(row);
              changed++;
            } else if (refusal.kind == RowSaveKind.failed) {
              failedRows[row] = true;
              retry++;
            } else {
              failedRows[row] = false;
              refused++;
            }
          }
        }
        if (answer.recalculationWarning != null) {
          recalculationWarning = answer.recalculationWarning;
        }
        // The service publishes only when the request adopted or replayed a
        // row, so only such a chunk's answer says whether the public results
        // are behind: a later publish recovers the rounds an earlier one left
        // pending, while a chunk that refused every row says nothing and keeps
        // the notice already shown.
        if (answer.outcomes.any((o) => o.promotion != null)) {
          _applyPublicWarning(ticket, answer.publicUpdateWarning);
        }
      } on Object catch (error) {
        final unreachable =
            error is ApiNetworkError ||
            (error is ApiHttpError && error.statusCode == 503);
        // Any other whole-request failure keeps the server's words and
        // offers Refresh; it is still counted as rows to try again.
        final said = error is ApiHttpError
            ? error.error?.message ?? 'The server failed (${error.statusCode}).'
            : '$error';
        for (final row in chunk) {
          _saves[row.id] = RowSave(
            RowSaveKind.failed,
            message: unreachable ? null : said,
            networkProblem: unreachable,
            promotion: true,
            target: _waitingTarget(row),
          );
          failedRows[row] = true;
        }
        retry += chunk.length;
      }
    }
    if (_syncReads != readsBefore) {
      // A sync kept these rows as they were while the request was out: until
      // each is read again none of them may be promoted on what it shows, so
      // all are marked before the first read is awaited.
      _markUnread([
        for (final row in [...moved, ...waiting, ...closed, ...failedRows.keys])
          row.id,
      ]);
    }
    if (moved.isNotEmpty) {
      changed -= _settleChanged(moved, await _refreshSlots(moved));
    }
    if (closed.isNotEmpty && _syncReads != readsBefore) {
      await _refreshSlots(closed);
    }
    if (waiting.isNotEmpty && _syncReads != readsBefore) {
      await _reconcile(waiting);
    }
    if (failedRows.isNotEmpty && _syncReads != readsBefore && !_disposed) {
      // A sync applied during the request kept these busy rows as they were:
      // read them in one go and drop the failures another device settled.
      final rows = failedRows.keys.toList();
      if (await _refreshSlots(rows)) {
        _dropObsoletePromotionFailures();
        for (final MapEntry(key: row, value: wasRetry) in failedRows.entries) {
          if (saveOf(row.id).kind != RowSaveKind.idle) continue;
          wasRetry ? retry-- : refused--;
        }
      } else {
        _needsRefresh(rows);
      }
    }
    if (adopted + replayed > 0) {
      notifyListeners();
      await _loadResults();
    }
    notifyListeners();
    return MarkAllSummary(
      adopted: adopted,
      queued: waiting.length,
      replayed: replayed,
      changed: changed,
      refused: refused,
      retry: retry,
      skipped: skipped,
    );
  }

  /// After rows were refused as changed and their slots were read again
  /// ([read] says whether that worked): a row whose newer values could not
  /// be read offers Refresh, and a row that no longer waits, because another
  /// operator already made it official (or already decided an automatic
  /// score), has nothing left to ask. Returns how
  /// many rows were settled that way.
  /// Whether [row], read again, still asks the director for the decision it
  /// asked for: a waiting submission, or an automatic score to confirm.
  bool _stillWaiting(ScoringRow row) {
    final now = _rowOf(row.id);
    return row.isAutomaticUnconfirmed
        ? now?.isAutomaticUnconfirmed ?? false
        : now?.hasPendingSubmission ?? false;
  }

  int _settleChanged(List<ScoringRow> changed, bool read) {
    var settled = 0;
    for (final row in changed) {
      if (!read && _unreadSlots.contains(row.id)) {
        // The failed read keeps what the request was for, so a later sync can
        // still retire the failure.
        final target = _saves[row.id]?.target;
        _saves[row.id] = RowSave(
          RowSaveKind.failed,
          promotion: true,
          confirm: target?.confirm ?? row.isAutomaticUnconfirmed,
          target: target,
          needsRefresh: true,
        );
      } else if (!_stillWaiting(row)) {
        _saves.remove(row.id);
        settled++;
      }
    }
    return settled;
  }

  /// After a sync was applied while a mark was out: reads the queued [rows]
  /// again, since the service may have decided them meanwhile. A failed read
  /// keeps the receipts shown and offers the sync-refresh Retry, which reads
  /// the whole page again.
  Future<void> _reconcile(List<ScoringRow> queued) async {
    if (await _refreshSlots(queued)) {
      notifyListeners();
      return;
    }
    if (_disposed) return;
    // Rows a newer slot already covered have nothing left to read.
    if (queued.every((row) => !_unreadSlots.contains(row.id))) {
      notifyListeners();
      return;
    }
    loadError = _slotReadError ?? StateError('The scores could not be read.');
    syncRefreshFailed = true;
    notifyListeners();
  }

  Object? _slotReadError;

  /// Assignments whose slot may be behind the service: a promotion of them
  /// failed after a sync overlapped, or their catch-up read is out or
  /// failed. Kept apart from banners and drafts, so moving to another group
  /// does not forget it, and cleared for an assignment only when a fresh
  /// slot of it has been applied. While it holds, nothing is promoted from
  /// that row; a passive sync still applies fresh slots.
  final Set<Id> _unreadSlots = {};

  /// How many times a slot of each assignment was applied, by whichever
  /// writer. A read that was out while its slot was applied by another
  /// writer is older than the page and is dropped for that assignment.
  final Map<Id, int> _slotVersions = {};

  int _slotVersion(Id id) => _slotVersions[id] ?? 0;

  /// The versions of every slot the page holds, taken before a full read.
  Map<Id, int> _versionsNow() => {
    for (final id in data!.slotIds) id: _slotVersion(id),
  };

  /// [read] with the slots another writer applied while it was out put back
  /// over it, so an older full read cannot undo a newer slot. [kept] gets
  /// those assignments.
  ScoringPageData _keepNewer(
    ScoringPageData read,
    Map<Id, int> versions,
    Set<Id> kept,
  ) {
    var next = read;
    for (final MapEntry(key: id, value: version) in versions.entries) {
      if (_slotVersion(id) == version) continue;
      final slot = data!.slotOf(id);
      if (slot == null) continue;
      next = next.withSlot(slot);
      kept.add(id);
    }
    return next;
  }

  /// Marks the slots of [ids] as behind the service and makes every read
  /// started so far older than them: such a read is older than the refusal
  /// or failure that made the catch-up necessary, so it may not clear the
  /// marker. The one place that does both.
  void _markUnread(Iterable<Id> ids) {
    for (final id in ids) {
      _unreadSlots.add(id);
      _slotVersions[id] = _slotVersion(id) + 1;
    }
  }

  /// Records that a fresh slot of [id] was applied: it is no longer behind.
  void _slotApplied(Id id) {
    _slotVersions[id] = _slotVersion(id) + 1;
    _unreadSlots.remove(id);
  }

  /// Puts back the Refresh requirement of every unread slot that has no
  /// save state, after navigation cleared them.
  void _seedUnreadSaves() {
    for (final row in rows) {
      if (!_unreadSlots.contains(row.id) || _saves.containsKey(row.id)) {
        continue;
      }
      _saves[row.id] = RowSave(
        RowSaveKind.failed,
        promotion: true,
        confirm: row.isAutomaticUnconfirmed,
        needsRefresh: true,
      );
    }
  }

  /// Reads the slots of [stale] again and shows their newer values, keeping
  /// whatever the director typed in a row.
  ///
  /// Returns false when the read failed and the rows are as they were.
  Future<bool> _refreshSlots(List<ScoringRow> stale) async {
    _markUnread(stale.map((row) => row.id));
    try {
      final ids = {for (final row in stale) row.id};
      final versions = {for (final id in ids) id: _slotVersion(id)};
      final fresh = await client.scores(contestId);
      final applied = <Id>{};
      final revisions = {for (final row in stale) row.id: row.baseRevision};
      for (final slot in fresh.slots) {
        final id = slot.placeholder.assignmentId;
        if (!ids.contains(id)) continue;
        // Any writer that applied a slot of this assignment while the read
        // was out (a sync, a manual refresh, a save) is newer than it: keep
        // that and do not put this older answer over it.
        if (_slotVersion(id) != versions[id]) continue;
        data = data!.withSlot(slot);
        _slotApplied(id);
        applied.add(id);
      }
      for (final row in rows) {
        if (!applied.contains(row.id)) continue;
        if (hasEdits(row)) {
          // Typed text stays. Under the same official score a pilot may have
          // replaced the waiting submission, which Revert follows.
          if (revisions[row.id] == row.baseRevision) {
            _drafts[row.id]?.rebase(row.savedComponents, shown: _shown(row));
          } else {
            // The official score moved on: Revert goes to the newer values.
            _drafts[row.id]?.retarget(_shown(row));
          }
          continue;
        }
        _drafts[row.id]?.resetTo(row.savedComponents, shown: _shown(row));
      }
      return true;
    } on Object catch (error) {
      _slotReadError = error;
      return false;
    }
  }

  ScoringRow? _rowOf(Id id) => rows.where((r) => r.id == id).firstOrNull;

  // History.

  // Removal reasons.

  /// The recorded penalty-removal reason of a row still awaiting its save,
  /// or null. Kept through a failed, refused or stale save so a retry or a
  /// "Keep mine" re-records it.
  String? removalReason(Id id) => _removalReasons[id];

  void _clearRemovalReason(Id id) {
    _removalReasons.remove(id);
  }

  /// The history of one row, oldest first.
  Future<ScoreHistory> historyOf(ScoringRow row) =>
      client.scoreHistory(contestId, row.id);

  /// The history of every row of the group in view, as one list per pilot
  /// that has anything in it, in row order.
  Future<List<PilotHistory>> groupHistory() async {
    final shown = rows;
    final loaded = await Future.wait([for (final row in shown) historyOf(row)]);
    return [
      for (var i = 0; i < shown.length; i++)
        if (loaded[i].entries.isNotEmpty)
          PilotHistory(pilot: shown[i].pilot.name, entries: loaded[i].entries),
    ];
  }

  // Retirement.

  /// Why the pilots cannot be retired or reinstated now, or null. A completed
  /// or administration-locked contest takes no changes of who flies.
  String? get retireBlocked => switch (block) {
    EntryBlock.contestCompleted => 'Contest completed: retirement is closed',
    EntryBlock.administrationLocked =>
      'Administration locked: unlock to change retirement',
    _ => null,
  };

  // Locks (ticket 151).

  /// Why locks cannot be changed now, or null. The service refuses every lock
  /// change while the contest's administration lock is on.
  LockBlock? get lockBlocked => data?.contest.adminLock == AdminLock.locked
      ? LockBlock.administrationLocked
      : null;

  /// Why the group in view cannot be locked or unlocked, or null. Unsaved
  /// input would be refused as locked once the group is, so it is saved or
  /// discarded first.
  LockBlock? get groupLockBlocked =>
      lockBlocked ?? (unsavedCount > 0 ? LockBlock.unsavedRows : null);

  /// Why the round in view cannot be locked or unlocked, or null: typed input
  /// that is not saved in any group of the round.
  LockBlock? get roundLockBlocked {
    final blocked = lockBlocked;
    if (blocked != null) return blocked;
    final loaded = data;
    final current = currentRound;
    if (loaded == null || current == null) return null;
    for (final number in loaded.groupNumbers(current)) {
      if (loaded.rowsOf(current, number).any(hasUnsavedInput)) {
        return LockBlock.unsavedRows;
      }
    }
    return null;
  }

  /// Why [row]'s score cannot be locked or unlocked, or null.
  LockBlock? scoreLockBlocked(ScoringRow row) =>
      lockBlocked ?? (hasUnsavedInput(row) ? LockBlock.unsavedRow : null);

  /// The group in view as a lock target, or null before the data is read.
  ScoreLockTarget? get groupLockTarget {
    final round = currentRound;
    final stored = round == null ? null : data!.groupOf(round, group);
    if (round == null || stored == null) return null;
    return ScoreLockTarget(
      scope: LockScope.group,
      isLocked: stored.isLocked,
      round: round.ordinal,
      roundId: round.id,
      group: group,
    );
  }

  /// The round in view as a lock target, or null before the data is read.
  ScoreLockTarget? get roundLockTarget {
    final round = currentRound;
    if (round == null) return null;
    return ScoreLockTarget(
      scope: LockScope.round,
      isLocked: round.status == RoundStatus.locked,
      round: round.ordinal,
      roundId: round.id,
    );
  }

  /// [row]'s own score as a lock target, or null for a flight with no score
  /// slot.
  ScoreLockTarget? scoreLockTarget(ScoringRow row) {
    final round = currentRound;
    final slot = row.slot;
    if (round == null || slot == null) return null;
    return ScoreLockTarget(
      scope: LockScope.score,
      isLocked: slot.placeholder.isLocked,
      round: round.ordinal,
      roundId: round.id,
      group: row.assignment.group,
      assignmentId: row.assignment.id,
      pilot: row.pilot.name,
    );
  }

  /// Asks what [target] would change, storing nothing: the counts the
  /// confirmation names and the revision to send back.
  Future<LockOutcome> previewLock(ScoreLockTarget target) =>
      client.changeLock(contestId, target.request(dryRun: true));

  /// Locks or unlocks [target] and reads the scores again, so the rows,
  /// strip and menus show it. [expectedRevision] is the revision a
  /// [previewLock] read, [expectedCoverage] the coverage it showed. A refusal is thrown as it came; the page is read
  /// again either way, because a refusal such as a stale revision means
  /// something else changed the target.
  Future<LockOutcome> changeLock(
    ScoreLockTarget target, {
    String? reason,
    int? expectedRevision,
    String? expectedCoverage,
  }) async {
    try {
      return await client.changeLock(
        contestId,
        target.request(
          reason: reason,
          expectedRevision: expectedRevision,
          expectedCoverage: expectedCoverage,
        ),
      );
    } finally {
      await refreshAfterSync();
    }
  }

  ContestParticipation? _participation(Id id) {
    for (final p
        in data?.base.participations ?? const <ContestParticipation>[]) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Retires the pilot of [row] from [round] on, by default the round in
  /// view. Throws the API error when the server refuses; the page shows it.
  Future<void> retire(ScoringRow row, {int? round}) =>
      _setRetirement(row, retiredAtRound: round ?? this.round);

  /// Takes back the retirement of the pilot of [row].
  Future<void> reinstate(ScoringRow row) =>
      _setRetirement(row, retiredAtRound: null);

  Future<void> _setRetirement(ScoringRow row, {int? retiredAtRound}) async {
    final participation = _participation(row.pilot.participationId);
    if (participation == null) {
      throw StateError('The pilot is not in this contest.');
    }
    final updated = await client.updateParticipation(
      contestId,
      participation.id,
      UpdateParticipationRequest(
        baseRevision: participation.revision,
        classification: participation.classification,
        retiredAtRound: retiredAtRound,
      ),
    );
    // A retirement from a later round leaves this flight open: what the
    // director typed stays. One that closes it (this round or an earlier one)
    // and reinstating drop the draft, as the refresh would show another row.
    final stillOpen = retiredAtRound != null && retiredAtRound > round;
    if (!stillOpen) {
      _drafts[row.id]?.resetTo(row.savedComponents, shown: _shown(row));
      _saves.remove(row.id);
    }
    await refresh();
    // refresh() does not touch the notice, so it shows after the reload.
    recalculationWarning = updated.recalculationWarning;
    notifyListeners();
  }

  // Score check.

  void runCheck() {
    final current = currentRound;
    if (current == null) return;
    final area = data!.entryOfGroup(current, group);
    final inputs = <CheckInput>[];
    for (final row in rows.where((r) => r.isCounted)) {
      final draft = _drafts[row.id];
      final components = draft?.components ?? row.formComponents;
      // A waiting submission with no values (its attempt not loaded) is not
      // an entry.
      inputs.add(
        CheckInput(
          rowKey: row.id.value,
          pilot: row.pilot.name,
          components: components,
          entered:
              (row.isEntered &&
                  (components.isNotEmpty ||
                      (area.emptyIsScore && row.isOfficial))) ||
              (draft != null && !draft.isBlank),
        ),
      );
    }
    check = area.check(inputs);
    notifyListeners();
  }

  void clearCheck() {
    check = null;
    notifyListeners();
  }
}

/// Why a row is not marked official.
enum MarkOfficialSkip {
  /// No pilot submission waits on the row.
  noSubmission,

  /// The pilot retired from the round.
  retired,

  /// The adoption is queued on this device until the service decides it.
  waitingToSync,

  /// Entry is closed or the score is locked.
  closed,

  /// A save or promotion of the row is in flight.
  busy,

  /// The director typed over the pilot's values; save or revert first.
  edited,

  /// A review of the submission is open ("Mark all" holds it back).
  inReview,
}

/// What one "Mark all valid rows official" did.
class MarkAllSummary {
  const MarkAllSummary({
    this.adopted = 0,
    this.queued = 0,
    this.replayed = 0,
    this.changed = 0,
    this.refused = 0,
    this.retry = 0,
    this.skipped = const {},
  });

  /// Rows made official now.
  final int adopted;

  /// Rows whose adoption waits for the service to decide it.
  final int queued;

  /// Rows that already were official from this very submission.
  final int replayed;

  /// Rows whose submission or score changed since the page loaded.
  final int changed;

  /// Rows the server refused (locked, invalid).
  final int refused;

  /// Rows to try again: the server was busy or unreachable.
  final int retry;

  /// Rows left out before asking, by reason.
  final Map<MarkOfficialSkip, int> skipped;

  /// Rows that are official after the request.
  int get official => adopted + replayed;

  /// Whether no row is official after the request.
  bool get nothingAccepted => official == 0 && queued == 0;
}

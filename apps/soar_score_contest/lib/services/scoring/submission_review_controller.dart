import 'package:flutter/foundation.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../api_failure.dart';

/// What the director sees of pilot submissions beyond the score rows (#1129):
/// who entered each waiting submission and when, and the participant entries
/// the director's official score won over, which wait to be acknowledged.
///
/// Conflict records exist on the hosted service only. An installation's own
/// service answers
/// 409 `backend_only` for conflicts, which makes [available] false; the page
/// then shows no conflict card, and the scoring rows work as before.
class SubmissionReviewController extends ChangeNotifier {
  SubmissionReviewController({required this.client, required this.contestId});

  final ApiClient client;
  final Id contestId;

  /// False once the service said it keeps none of this.
  bool available = true;
  bool loading = false;

  /// The failure of the last conflicts read, or null. Scoring is never
  /// blocked by it, and a failed waiting read does not set it.
  ApiFailure? conflictLoadFailure;

  /// The failure of the last waiting-submissions read, or null. Only the
  /// score rows' entered-by text depends on that read.
  ApiFailure? waitingLoadFailure;

  /// The failure of the last acknowledge, or null.
  ApiFailure? acknowledgeFailure;

  Map<Id, WaitingSubmissionDto> _waiting = const {};
  List<SubmissionConflictDto> _pending = const [];
  final Set<Id> _acknowledging = {};

  /// Conflicts acknowledged here. A read that started before the
  /// acknowledgement may still answer them as pending, so they are left out
  /// of every read's result.
  final Set<Id> _acknowledged = {};
  bool _disposed = false;
  bool _reading = false;
  bool _readAgain = false;

  /// The waiting submission of a slot (an assignment), by assignment id.
  WaitingSubmissionDto? waitingFor(Id assignmentId) => _waiting[assignmentId];

  /// The conflicts that still wait for the director, oldest first.
  List<SubmissionConflictDto> get pending => _pending;

  /// Whether a pending conflict belongs to the slot of [assignmentId].
  bool hasConflict(Id assignmentId) =>
      _pending.any((c) => c.assignmentId == assignmentId);

  bool isAcknowledging(Id conflictId) => _acknowledging.contains(conflictId);

  /// Reads both lists. One read at a time; a request that comes in meanwhile
  /// asks for one more read after it, so an older answer never lands last.
  Future<void> load() async {
    if (_reading) {
      _readAgain = true;
      return;
    }
    _reading = true;
    try {
      do {
        _readAgain = false;
        await _readOnce();
      } while (_readAgain && !_disposed);
    } finally {
      _reading = false;
    }
  }

  Future<void> _readOnce() async {
    loading = true;
    notifyListeners();
    // Two reads that stand alone: an installation can tell who entered a
    // waiting score from its own data, yet keeps no conflict records. Each
    // lands as soon as it is answered, so a slow one never holds the other.
    await Future.wait([_readWaiting(), _readConflicts()]);
    loading = false;
    notifyListeners();
  }

  Future<void> _readWaiting() async {
    try {
      final waiting = await client.waitingSubmissions(contestId);
      _waiting = {for (final s in waiting.submissions) s.assignmentId: s};
      waitingLoadFailure = null;
    } on ApiException catch (error) {
      if (_isNotKept(error)) {
        _waiting = const {};
        waitingLoadFailure = null;
      } else {
        waitingLoadFailure = ApiFailure.of(error);
      }
    }
    notifyListeners();
  }

  Future<void> _readConflicts() async {
    try {
      final conflicts = await client.submissionConflicts(
        contestId,
        pendingOnly: true,
      );
      _pending = [
        for (final c in conflicts.conflicts)
          if (!_acknowledged.contains(c.id)) c,
      ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
      available = true;
      conflictLoadFailure = null;
    } on ApiException catch (error) {
      if (_isNotKept(error)) {
        available = false;
        _pending = const [];
        conflictLoadFailure = null;
      } else {
        conflictLoadFailure = ApiFailure.of(error);
      }
    }
    notifyListeners();
  }

  /// The service keeps no such records: 409 `backend_only` from an
  /// installation, 404 from a hosted service that does not know the contest.
  static bool _isNotKept(ApiException error) =>
      error is ApiHttpError &&
      (error.statusCode == 404 ||
          (error.statusCode == 409 && error.error?.code == 'backend_only'));

  /// Marks [conflict] reviewed. The record stays on the service; it only
  /// leaves the pending list. Returns whether it worked.
  Future<bool> acknowledge(SubmissionConflictDto conflict) async {
    if (!_acknowledging.add(conflict.id)) return false;
    acknowledgeFailure = null;
    notifyListeners();
    try {
      await client.acknowledgeSubmissionConflict(contestId, conflict.id);
      _acknowledged.add(conflict.id);
      _pending = [
        for (final c in _pending)
          if (c.id != conflict.id) c,
      ];
      return true;
    } on ApiException catch (error) {
      acknowledgeFailure = ApiFailure.of(error);
      return false;
    } finally {
      _acknowledging.remove(conflict.id);
      notifyListeners();
    }
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

import 'package:flutter/foundation.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../api_failure.dart';

/// How a decision ended, for the page to say.
enum ReviewDecisionStatus {
  /// The decision was made (or an earlier identical one was answered).
  decided,

  /// The review is no longer open: decided another way, or gone.
  notOpen,

  /// The score moved after the request, so only closing it is accepted now.
  stale,

  /// The service that decides reviews is not there (an installation).
  hostedOnly,

  /// Any other refusal or failure; [DirectorReviewController.decisionFailure]
  /// says which.
  failed,
}

/// The open review requests of a contest, and the director's decisions on them
/// (#1173).
///
/// The list comes from `GET /contests/{id}/reviews`; a decision is
/// `POST .../reviews/{reviewId}/decision`, which the hosted service answers
/// and an installation refuses with 409 `backend_only`. Reading never blocks
/// scoring: a failed read leaves the old list and sets [loadFailure].
class DirectorReviewController extends ChangeNotifier {
  DirectorReviewController({required this.client, required this.contestId});

  final ApiClient client;
  final Id contestId;

  bool loading = false;

  /// The failure of the last read, or null.
  ApiFailure? loadFailure;

  /// The failure of the last decision that [ReviewDecisionStatus.failed], or
  /// null.
  ApiFailure? decisionFailure;

  /// The notice of the last decision whose public update failed and stays
  /// pending on the service (#1187), or null.
  String? publicUpdateWarning;

  Map<Id, DirectorReviewDto> _byAssignment = const {};
  final Set<Id> _deciding = {};

  /// Reviews decided here. A read that started before the decision may still
  /// list them as open, so every read leaves them out.
  final Set<Id> _decided = {};
  bool _disposed = false;
  Future<void>? _loop;
  bool _readAgain = false;

  /// The open review of the slot of [assignmentId], or null.
  DirectorReviewDto? reviewFor(Id assignmentId) => _byAssignment[assignmentId];

  /// The open reviews, by round, group and pilot number.
  List<DirectorReviewDto> get open =>
      _byAssignment.values.toList()..sort((a, b) {
        final byRound = a.round.compareTo(b.round);
        if (byRound != 0) return byRound;
        final byGroup = a.group.compareTo(b.group);
        if (byGroup != 0) return byGroup;
        return (a.pilotNumber ?? 0).compareTo(b.pilotNumber ?? 0);
      });

  bool isDeciding(Id reviewId) => _deciding.contains(reviewId);

  /// Reads the open reviews. One read at a time; a request that comes in
  /// meanwhile asks for one more read after it, so an older answer never lands
  /// last. The returned future completes when the read in flight and the one
  /// it was asked to repeat are done, so a caller that checks the list after
  /// it sees an answer, not the empty list of a read still out.
  Future<void> load() {
    final running = _loop;
    if (running != null) {
      _readAgain = true;
      return running;
    }
    return _loop = _readUntilCurrent();
  }

  Future<void> _readUntilCurrent() async {
    try {
      do {
        _readAgain = false;
        await _readOnce();
      } while (_readAgain && !_disposed);
    } finally {
      _loop = null;
    }
  }

  Future<void> _readOnce() async {
    loading = true;
    notifyListeners();
    try {
      final reviews = await client.directorReviews(contestId);
      _byAssignment = {
        for (final r in reviews.reviews)
          if (!_decided.contains(r.id)) r.assignmentId: r,
      };
      loadFailure = null;
    } on ApiException catch (error) {
      loadFailure = ApiFailure.of(error);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// Sends [decision] for [review] with the director's optional [message].
  /// The caller reloads the scores after [ReviewDecisionStatus.decided], since
  /// the official score and the standings moved.
  Future<ReviewDecisionStatus> decide(
    DirectorReviewDto review,
    ReviewDecisionOutcome decision, {
    String? message,
  }) async {
    if (!_deciding.add(review.id)) return ReviewDecisionStatus.failed;
    decisionFailure = null;
    publicUpdateWarning = null;
    notifyListeners();
    try {
      final trimmed = message?.trim();
      final answer = await client.decideReview(
        contestId,
        review.id,
        DecideReviewRequest(
          decision: decision,
          message: trimmed == null || trimmed.isEmpty ? null : trimmed,
        ),
      );
      publicUpdateWarning = answer.publicUpdateWarning;
      _decided.add(review.id);
      _byAssignment = {
        for (final e in _byAssignment.entries)
          if (e.value.id != review.id) e.key: e.value,
      };
      return ReviewDecisionStatus.decided;
    } on ApiHttpError catch (error) {
      final code = error.error?.code;
      if (error.statusCode == 409 && code == 'backend_only') {
        return ReviewDecisionStatus.hostedOnly;
      }
      if (error.statusCode == 404 ||
          (error.statusCode == 409 &&
              code == DirectorReviewCodes.reviewDecided)) {
        return ReviewDecisionStatus.notOpen;
      }
      if (error.statusCode == 409 && code == DirectorReviewCodes.reviewStale) {
        return ReviewDecisionStatus.stale;
      }
      decisionFailure = ApiFailure.of(error);
      return ReviewDecisionStatus.failed;
    } on ApiException catch (error) {
      decisionFailure = ApiFailure.of(error);
      return ReviewDecisionStatus.failed;
    } finally {
      _deciding.remove(review.id);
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

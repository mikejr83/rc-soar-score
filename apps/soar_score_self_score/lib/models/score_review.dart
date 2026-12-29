import 'round_task.dart';

/// Where a review request stands, as the pilot is told.
enum ReviewStatus {
  /// Waiting for the director (submitted, or being looked at).
  open,

  /// The director took the proposed values.
  approved,

  /// The director kept the score; [ScoreReviewRequest.decisionMessage] may
  /// say why.
  rejected,

  /// Closed without a decision: the director settled the score another way.
  superseded,
}

/// One review request on a flight: the values proposed and how it ended.
class ScoreReviewRequest {
  const ScoreReviewRequest({
    required this.id,
    required this.status,
    required this.components,
    required this.requestedBy,
    this.message,
    this.decisionMessage,
  });

  final String id;
  final ReviewStatus status;

  /// The whole proposed component set, as the server stores it.
  final Map<String, Object?> components;

  /// The pilot's explanation, when they gave one.
  final String? message;

  /// `pilot` or `helper`.
  final String requestedBy;

  /// The director's explanation of a rejection. Only a rejection has one.
  final String? decisionMessage;

  bool get isOpen => status == ReviewStatus.open;
}

/// Why a review cannot be requested now, for the codes the page words.
enum ReviewUnavailable {
  /// The director does not take review requests in this contest.
  disabled,

  /// The contest is locked. A locked score, group or round does not stop a
  /// request.
  locked,

  /// The director already decided the score, so it can no longer be reviewed.
  closed,

  /// The flight has no score to review yet.
  noScore,

  /// Scoring is closed for the pilot, or any other reason.
  other,
}

/// The review state of one flight: whether a review can be requested, the
/// score it starts from and the latest request on the flight.
class ScoreReview {
  const ScoreReview({
    required this.scoreRevision,
    required this.components,
    required this.available,
    this.unavailable,
    this.locked = false,
    this.request,
    this.task,
  });

  /// Sent back with a request, so the server can tell the score changed.
  final int scoreRevision;

  /// The score that stands now.
  final Map<String, Object?> components;
  final bool available;
  final ReviewUnavailable? unavailable;

  /// The score, its group or its round is locked. A review can still be
  /// requested: the director sees it and unlocks the score to approve it.
  final bool locked;

  /// The latest request on the flight, whatever its state.
  final ScoreReviewRequest? request;

  /// The round's task; null when it has none.
  final RoundTask? task;
}

/// A review request the pilot sends.
class ReviewSubmission {
  const ReviewSubmission({
    required this.contestId,
    required this.pilotId,
    required this.round,
    required this.clientMutationId,
    required this.baseScoreRevision,
    required this.components,
    this.message,
    this.flight = 1,
  });

  final String contestId;
  final String pilotId;
  final int round;

  /// Names this attempt. Sending it again never creates a second request, so
  /// a retry after a timeout is safe.
  final String clientMutationId;
  final int baseScoreRevision;
  final Map<String, Object?> components;
  final String? message;
  final int flight;
}

/// What the server answered to a [ReviewSubmission].
sealed class ReviewResult {
  const ReviewResult();
}

/// The request is stored (or was already, for a repeat).
class ReviewAccepted extends ReviewResult {
  const ReviewAccepted(this.request);

  final ScoreReviewRequest request;
}

/// The server refused the request; nothing was stored. [code] is one of
/// `ParticipantReviewCodes` or a shared participant code.
class ReviewRefused extends ReviewResult {
  const ReviewRefused({required this.code, this.fields = const {}});

  final String code;

  /// The request fields the server named in a `validation_failed` answer, such
  /// as `message`.
  final Set<String> fields;
}

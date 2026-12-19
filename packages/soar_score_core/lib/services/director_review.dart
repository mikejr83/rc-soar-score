import 'package:equatable/equatable.dart';

import '../models/id.dart';

import '../models/scores/official_score.dart';
import '../models/scores/review_request.dart';
import '../models/scores/score_placeholder.dart';

/// What a director decides about an open score review request.
enum ReviewDecisionOutcome {
  /// Take the proposal: the proposed components become the official score.
  approve,

  /// Keep the score as it stands. A score that is still waiting for the
  /// director becomes official as it is; an official one is confirmed and
  /// closed to further review.
  reject,

  /// Close the request without judging it, because the score moved on. The
  /// only outcome a request made on an older score revision accepts.
  supersede,
}

/// The decision message a review closed by the director's own choice to
/// supersede it carries (not shown to participants).
const reviewSupersededByDirectorCode = 'superseded_by_director';

/// The reason of the official score an approved review made.
const directorApprovedReviewReason = 'director_approved_review';

/// The reason of the official score a rejected review made of a submission
/// that was still waiting for the director.
const directorRejectedReviewReason = 'director_rejected_review';

/// One open review as the director sees it: the request, where it sits and
/// the score it would replace.
class DirectorReview extends Equatable {
  const DirectorReview({
    required this.review,
    required this.assignmentId,
    required this.round,
    required this.group,
    required this.scoreRevision,
    required this.current,
    this.pilotNumber,
    this.flight = 1,
    this.locked = false,
  });

  final ReviewRequest review;
  final Id assignmentId;

  /// The round the flight is scheduled in, and its group and flight sequence.
  final int round;
  final int group;
  final int flight;
  final int? pilotNumber;

  /// The revision of the score that stands now. The request is stale when it
  /// differs from [ReviewRequest.baseScoreRevision].
  final int scoreRevision;

  /// The components of the score that stands now.
  final Map<String, Object?> current;

  /// True when the score, its group or its round is locked. The request
  /// stays open; approving it needs every lock cleared first.
  final bool locked;

  bool get isStale => review.baseScoreRevision != scoreRevision;

  @override
  List<Object?> get props => [
    review,
    assignmentId,
    round,
    group,
    flight,
    pilotNumber,
    scoreRevision,
    current,
    locked,
  ];
}

/// The result of deciding a review: the decided request, the slot as it is
/// now and the official score the decision made (null when it changed none).
///
/// [replayed] is true when the review had been decided the same way before;
/// nothing was stored then.
class ReviewDecisionResult extends Equatable {
  const ReviewDecisionResult({
    required this.review,
    required this.placeholder,
    required this.scoreRevision,
    this.officialScore,
    this.replayed = false,
  });

  final ReviewRequest review;
  final ScorePlaceholder placeholder;

  /// The revision of the score that stood after the decision. For a repeat it
  /// is the one the decision left, whatever has been entered since.
  final int scoreRevision;

  /// The official score the decision stored: a new version for an approval,
  /// or for a rejection of a submission that was not official yet.
  final OfficialScore? officialScore;
  final bool replayed;

  /// Whether the standings and the public results may have changed.
  bool get changedScore => officialScore != null;

  @override
  List<Object?> get props => [
    review,
    placeholder,
    scoreRevision,
    officialScore,
    replayed,
  ];
}

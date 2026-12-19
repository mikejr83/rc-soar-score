import 'package:equatable/equatable.dart';

import '../enums/review_requester_kind.dart';
import '../models/scores/review_request.dart';

/// A review request stored by [ReviewService.request], or the one an earlier
/// request with the same client mutation id stored.
class ReviewRequestResult extends Equatable {
  const ReviewRequestResult(this.review, {this.replayed = false});

  final ReviewRequest review;

  /// True when this answers a repeat of an earlier request: nothing was
  /// stored again.
  final bool replayed;

  @override
  List<Object?> get props => [review, replayed];
}

/// What the pilot of a session may do about the review of one flight's score,
/// and the review that stands on it: the answer to
/// `GET /self-scoring/rounds/{round}/review`.
class ParticipantReviewState extends Equatable {
  const ParticipantReviewState({
    required this.round,
    required this.scoreRevision,
    required this.components,
    this.unavailableCode,
    this.locked = false,
    this.review,
  });

  /// The ordinal of the round the flight is credited to.
  final int round;

  /// The revision of the score that stands on the flight now; the base of a
  /// request. 0 when the flight has no score.
  final int scoreRevision;

  /// The components of the score that stands on the flight now, the values a
  /// request starts from; empty when the flight has no score.
  final Map<String, Object?> components;

  /// The code of the reason a review cannot be requested now, else null.
  final String? unavailableCode;

  /// True when the score, its group or its round is locked. A review can
  /// still be requested; the director unlocks the score to approve it.
  final bool locked;

  /// The latest review request of the flight, whatever its state, or null.
  final ReviewRequest? review;

  /// True when a review can be requested now.
  bool get available => unavailableCode == null;

  @override
  List<Object?> get props => [
    round,
    scoreRevision,
    components,
    unavailableCode,
    locked,
    review,
  ];
}

/// The wire name of who made a review request: the pilot or their helper. An
/// account signed in as the pilot is the pilot.
String reviewRequesterLabel(ReviewRequesterKind kind) =>
    kind == ReviewRequesterKind.guestHelper ? 'helper' : 'pilot';

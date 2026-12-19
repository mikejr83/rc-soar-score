import 'package:json_annotation/json_annotation.dart';
import 'package:soar_score_core/soar_score_core.dart';

part 'director_review_dto.g.dart';

/// Error codes of the director's review routes, beside the shared ones.
abstract final class DirectorReviewCodes {
  /// The review was decided before, another way.
  static const reviewDecided = 'review_decided';

  /// The score changed after the request: only `supersede` is accepted.
  static const reviewStale = 'review_stale';
}

/// One open review request, as the director sees it.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
@IdConverter()
@UtcTimestampConverter()
class DirectorReviewDto {
  const DirectorReviewDto({
    required this.id,
    required this.assignmentId,
    required this.round,
    required this.group,
    required this.flight,
    required this.requestedBy,
    required this.requestedAt,
    required this.proposedComponents,
    required this.currentComponents,
    required this.scoreRevision,
    required this.baseScoreRevision,
    required this.stale,
    this.locked = false,
    this.pilotNumber,
    this.message,
  });

  factory DirectorReviewDto.from(DirectorReview review) => DirectorReviewDto(
    id: review.review.id,
    assignmentId: review.assignmentId,
    round: review.round,
    group: review.group,
    flight: review.flight,
    pilotNumber: review.pilotNumber,
    requestedBy: reviewRequesterLabel(review.review.requesterKind),
    requestedAt: review.review.requestedAt,
    message: review.review.participantMessage,
    proposedComponents: review.review.proposedComponents,
    currentComponents: review.current,
    scoreRevision: review.scoreRevision,
    baseScoreRevision: review.review.baseScoreRevision,
    stale: review.isStale,
    locked: review.locked,
  );

  factory DirectorReviewDto.fromJson(Map<String, dynamic> json) =>
      _$DirectorReviewDtoFromJson(json);

  final Id id;
  final Id assignmentId;
  final int round;
  final int group;
  final int flight;
  final int? pilotNumber;

  /// `pilot` or `helper`.
  final String requestedBy;
  final DateTime requestedAt;

  /// The participant's explanation, if any.
  final String? message;

  /// The whole component set the participant proposes.
  final Map<String, Object?> proposedComponents;

  /// The score that stands now.
  final Map<String, Object?> currentComponents;

  /// The revision of the score that stands now, and the one the request was
  /// made on. [stale] is true when they differ: the request can only be
  /// superseded.
  final int scoreRevision;
  final int baseScoreRevision;
  final bool stale;

  /// True when the score, its group or its round is locked: the request is
  /// open, but approving it needs the locks cleared first.
  final bool locked;

  Map<String, dynamic> toJson() => _$DirectorReviewDtoToJson(this);
}

/// The answer to `GET /api/v1/contests/{id}/reviews`: the open review
/// requests, by round, group and pilot.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
@IdConverter()
class DirectorReviewsDto {
  const DirectorReviewsDto({required this.contestId, required this.reviews});

  factory DirectorReviewsDto.fromJson(Map<String, dynamic> json) =>
      _$DirectorReviewsDtoFromJson(json);

  final Id contestId;
  final List<DirectorReviewDto> reviews;

  Map<String, dynamic> toJson() => _$DirectorReviewsDtoToJson(this);
}

/// Body of `POST /api/v1/contests/{id}/reviews/{reviewId}/decision`.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class DecideReviewRequest {
  const DecideReviewRequest({required this.decision, this.message});

  factory DecideReviewRequest.fromJson(Map<String, dynamic> json) =>
      _$DecideReviewRequestFromJson(json);

  final ReviewDecisionOutcome decision;

  /// The explanation for the requester, at most 500 characters. A rejected
  /// request shows it to the pilot and helper.
  final String? message;

  Map<String, dynamic> toJson() => _$DecideReviewRequestToJson(this);
}

/// The answer to a decision (201; 200 for a repeat of one already made).
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
@IdConverter()
@UtcTimestampConverter()
class DecideReviewResponse {
  const DecideReviewResponse({
    required this.id,
    required this.state,
    required this.scoreRevision,
    required this.replayed,
    this.decidedAt,
    this.decisionMessage,
    this.officialScoreId,
    this.publicUpdateWarning,
  });

  factory DecideReviewResponse.from(
    ReviewDecisionResult result, {
    String? publicUpdateWarning,
  }) => DecideReviewResponse(
    id: result.review.id,
    state: result.review.state,
    decidedAt: result.review.decisionTime,
    decisionMessage: result.review.state == ReviewRequestState.rejected
        ? result.review.decisionMessage
        : null,
    scoreRevision: result.scoreRevision,
    officialScoreId: result.officialScore?.id,
    replayed: result.replayed,
    publicUpdateWarning: publicUpdateWarning,
  );

  factory DecideReviewResponse.fromJson(Map<String, dynamic> json) =>
      _$DecideReviewResponseFromJson(json);

  final Id id;
  final ReviewRequestState state;
  final DateTime? decidedAt;

  /// The explanation of a rejection, as the requester reads it.
  final String? decisionMessage;

  /// The revision of the score that stands after the decision.
  final int scoreRevision;

  /// The official score the decision made, when it made one.
  final Id? officialScoreId;
  final bool replayed;

  /// The notice that the public update after the decision failed and stays
  /// pending (#1187), or null.
  final String? publicUpdateWarning;

  Map<String, dynamic> toJson() => _$DecideReviewResponseToJson(this);
}

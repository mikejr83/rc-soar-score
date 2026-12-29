import 'package:json_annotation/json_annotation.dart';

import 'participant_task_dto.dart';

part 'participant_review_dto.g.dart';

/// Error codes of the review routes, beside the shared ones of
/// `ParticipantErrorCodes`. Wire values of `ApiErrorDto.code` and
/// `ParticipantErrorDto.code`.
abstract final class ParticipantReviewCodes {
  /// The director does not take review requests in this contest.
  static const reviewRequestsDisabled = 'review_requests_disabled';

  /// A review of this score is already waiting for the director.
  static const reviewAlreadyOpen = 'review_already_open';

  /// A director decided the score (marked it official, corrected it or decided
  /// a review), so it can no longer be reviewed.
  static const reviewClosed = 'review_closed';

  /// The flight has no score to review yet.
  static const reviewNotAvailable = 'review_not_available';

  /// The score, the group, the round or the contest is locked. Only
  /// [contestLocked] refuses a review request now; a locked score, group or
  /// round takes the request and the director unlocks it to approve.
  static const scoreLocked = 'score_locked';
  static const groupLocked = 'group_locked';
  static const roundLocked = 'round_locked';
  static const contestLocked = 'contest_locked';

  /// The score changed since the client read it (400-level data is stale):
  /// reload and propose again.
  static const scoreChanged = 'score_changed';

  /// The proposal changes no value of the score.
  static const noChange = 'no_change';
}

/// Where a review request stands, as the participant is told. Wire values are
/// the snake_case names.
@JsonEnum(fieldRename: FieldRename.snake)
enum ParticipantReviewStatus {
  /// Waiting for the director.
  submitted,

  /// The director is looking at it; still waiting.
  underReview,
  approved,
  rejected,

  /// Closed without a decision, because the director settled the score
  /// another way.
  superseded,
}

/// Body of `POST /api/v1/self-scoring/rounds/{round}/review` (and the same
/// route under `/pilots/{id}` for a helper).
///
/// The server derives the pilot, the slot and the requester from the session.
/// [components] is the whole proposed component set (the form prefilled with
/// the score, with the changed values). Repeating the request with the same
/// [clientMutationId] returns the first answer.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class RequestParticipantReviewRequest {
  const RequestParticipantReviewRequest({
    required this.clientMutationId,
    required this.baseScoreRevision,
    required this.components,
    this.message,
    this.flight,
  });

  factory RequestParticipantReviewRequest.fromJson(Map<String, dynamic> json) =>
      _$RequestParticipantReviewRequestFromJson(json);

  final String clientMutationId;

  /// The revision of the score the participant saw
  /// (`ParticipantReviewDto.scoreRevision`).
  final int baseScoreRevision;

  /// The proposed components, for example
  /// `{"time_flown": 545, "launch_height": 45, "landing": "good_50"}`.
  final Map<String, Object?> components;

  /// An optional explanation for the director, at most 500 characters.
  final String? message;

  /// The flight of the round, as for a score submission (1 is the original).
  final int? flight;

  Map<String, dynamic> toJson() =>
      _$RequestParticipantReviewRequestToJson(this);
}

/// One review request as the participant who made it, or the other person on
/// the pilot's side, sees it.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class ParticipantReviewRequestDto {
  const ParticipantReviewRequestDto({
    required this.id,
    required this.status,
    required this.components,
    required this.baseScoreRevision,
    required this.requestedBy,
    required this.requestedAt,
    this.message,
    this.decidedAt,
    this.decisionMessage,
  });

  factory ParticipantReviewRequestDto.fromJson(Map<String, dynamic> json) =>
      _$ParticipantReviewRequestDtoFromJson(json);

  final String id;
  final ParticipantReviewStatus status;

  /// The proposed components.
  final Map<String, Object?> components;
  final String? message;
  final int baseScoreRevision;

  /// `pilot` or `helper`.
  final String requestedBy;
  final DateTime requestedAt;
  final DateTime? decidedAt;

  /// The director's explanation, only for a rejected request.
  final String? decisionMessage;

  Map<String, dynamic> toJson() => _$ParticipantReviewRequestDtoToJson(this);
}

/// The answer to an accepted request (201, or 200 for a repeat).
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class RequestParticipantReviewResponse {
  const RequestParticipantReviewResponse({required this.review});

  factory RequestParticipantReviewResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$RequestParticipantReviewResponseFromJson(json);

  final ParticipantReviewRequestDto review;

  Map<String, dynamic> toJson() =>
      _$RequestParticipantReviewResponseToJson(this);
}

/// The review of one flight: the answer to
/// `GET /api/v1/self-scoring/rounds/{round}/review`.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class ParticipantReviewDto {
  const ParticipantReviewDto({
    required this.round,
    required this.scoreRevision,
    required this.components,
    required this.available,
    this.unavailableCode,
    this.locked = false,
    this.review,
    this.task,
  });

  factory ParticipantReviewDto.fromJson(Map<String, dynamic> json) =>
      _$ParticipantReviewDtoFromJson(json);

  final int round;

  /// The revision of the score that stands now; send it as
  /// `base_score_revision`. 0 when the flight has no score.
  final int scoreRevision;

  /// The score that stands now: what the review form starts from.
  final Map<String, Object?> components;

  /// True when a review can be requested now.
  final bool available;

  /// With [available] false, the reason, a [ParticipantReviewCodes] value or a
  /// shared code such as `scoring_closed`.
  final String? unavailableCode;

  /// True when the score, its group or its round is locked. A review can
  /// still be requested (the director sees it and unlocks the score to
  /// approve it), so [available] stays true.
  final bool locked;

  /// The latest review request on the flight, whatever its state, or null.
  final ParticipantReviewRequestDto? review;

  /// The round's task; absent when it has none. A review proposes the same
  /// attempt components as a submission.
  @JsonKey(includeIfNull: false)
  final ParticipantTaskDto? task;

  Map<String, dynamic> toJson() => _$ParticipantReviewDtoToJson(this);
}

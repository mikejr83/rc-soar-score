import 'package:json_annotation/json_annotation.dart';

part 'enter_score_request.g.dart';

/// Body of
/// `POST /api/v1/contests/{id}/assignments/{assignmentId}/scores`: the
/// components of a flight, entered by the director as the official score.
///
/// The caller generates [clientMutationId], so repeating the request returns
/// the entry it made the first time. [baseScoreRevision] is the score
/// revision the caller read from the slot's placeholder (0 when nothing has
/// been entered); a different stored revision is answered with 409. The
/// [components] are the discipline's entry fields, for example
/// `{"time_flown": 540, "launch_height": 180, "landing": "10"}` for F5J.
/// [reason] is required to correct a score that already has one.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class EnterScoreRequest {
  const EnterScoreRequest({
    required this.clientMutationId,
    required this.baseScoreRevision,
    required this.components,
    this.reason,
    this.correctLocked = false,
    this.taskCode,
  });

  factory EnterScoreRequest.fromJson(Map<String, dynamic> json) =>
      _$EnterScoreRequestFromJson(json);

  final String clientMutationId;
  final int baseScoreRevision;
  final Map<String, Object?> components;
  final String? reason;

  /// An authorised correction (ticket 151): enters through a locked score,
  /// group or round, or in a completed contest, and leaves the locks in
  /// place. A reason is then required; the contest's administration lock
  /// still refuses.
  final bool correctLocked;

  /// The code of the task the score was entered for, in a discipline with
  /// tasks. When the round has another task by now the request is refused with
  /// 409 `task_changed` and the current task, and nothing is stored. Left out,
  /// the score counts for the task the round has now.
  @JsonKey(includeIfNull: false)
  final String? taskCode;

  Map<String, dynamic> toJson() => _$EnterScoreRequestToJson(this);
}

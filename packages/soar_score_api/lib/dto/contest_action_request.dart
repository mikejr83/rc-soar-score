import 'package:json_annotation/json_annotation.dart';
import 'package:soar_score_core/soar_score_core.dart';

part 'contest_action_request.g.dart';

/// Body of `POST /api/v1/contests/{id}/actions`.
@JsonSerializable(checked: true, fieldRename: FieldRename.snake)
class ContestActionRequest {
  const ContestActionRequest({
    required this.action,
    required this.baseRevision,
  });

  factory ContestActionRequest.fromJson(Map<String, dynamic> json) =>
      _$ContestActionRequestFromJson(json);

  final ContestAction action;

  /// The contest revision the caller read; a different stored revision is
  /// answered with 409.
  final int baseRevision;

  Map<String, dynamic> toJson() => _$ContestActionRequestToJson(this);
}

/// The answer to a contest action: the updated [contest] and, when the
/// public results update that the action triggered failed and will be
/// retried, the server's [publicUpdateWarning].
class ContestActionResult {
  const ContestActionResult({required this.contest, this.publicUpdateWarning});

  final Contest contest;

  /// Non-null when public results may lag behind the action.
  final String? publicUpdateWarning;

  /// Whether the public update failed and is pending a retry.
  bool get publicUpdatePending => publicUpdateWarning != null;
}

import 'package:json_annotation/json_annotation.dart';

part 'lock_request.g.dart';

/// Body of `POST /api/v1/contests/{id}/locks`: lock or unlock one score,
/// group or round (ticket 151).
///
/// [action] is `lock` or `unlock`; [scope] is `score`, `group` or `round`.
/// A score names its slot with [assignmentId]; a group names [roundId] and
/// [group]; a round names [roundId]. [reason] is optional and goes to the
/// audit event. [expectedRevision] is the target's `revision` as the caller
/// last read it; a different stored revision is answered with 409. With
/// [dryRun] the answer says what the request would change and nothing is
/// stored, so a screen can name the scope before it asks.
///
/// The contest's own administration lock is not a scope here: it is the
/// `lock` and `unlock` contest action.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: false,
)
class LockRequest {
  const LockRequest({
    required this.action,
    required this.scope,
    this.roundId,
    this.group,
    this.assignmentId,
    this.reason,
    this.expectedRevision,
    this.dryRun = false,
  });

  factory LockRequest.fromJson(Map<String, dynamic> json) =>
      _$LockRequestFromJson(json);

  final String action;
  final String scope;
  final String? roundId;
  final int? group;
  final String? assignmentId;
  final String? reason;
  final int? expectedRevision;
  final bool dryRun;

  Map<String, dynamic> toJson() => _$LockRequestToJson(this);
}

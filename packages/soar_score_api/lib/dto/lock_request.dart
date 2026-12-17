import 'package:json_annotation/json_annotation.dart';

part 'lock_request.g.dart';

/// Body of `POST /api/v1/contests/{id}/locks`: lock or unlock one score,
/// group or round (ticket 151).
///
/// [action] is `lock` or `unlock`; [scope] is `score`, `group` or `round`.
/// A score names its slot with [assignmentId]; a group names [roundId] and
/// [group]; a round names [roundId]. [reason] is optional and goes to the
/// audit event. [expectedRevision] is the target's `revision` as the caller
/// last read it; a different stored revision is answered with 409, and so is
/// a different [expectedCoverage]. With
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
    this.expectedCoverage,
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

  /// The `coverage` of the dry run the caller confirmed, for a group or a
  /// round: the groups and score slots it covers. A different coverage when
  /// the request is applied (a re-flight or a move changed what the lock
  /// reaches) is 409 `lock_coverage_changed` and stores nothing.
  final String? expectedCoverage;
  final bool dryRun;

  Map<String, dynamic> toJson() => _$LockRequestToJson(this);
}

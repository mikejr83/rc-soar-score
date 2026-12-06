import 'package:json_annotation/json_annotation.dart';
import 'package:soar_score_core/soar_score_core.dart';

part 're_fly_group_request.g.dart';

/// Body of `POST /api/v1/contests/{id}/re-flights/group`: re-flies the whole
/// of [group] of the round [roundId].
///
/// The caller generates [id] (a UUIDv7, the new re-flight's id), so repeating
/// the request changes nothing more. [awardedParticipationIds] are the pilots
/// who claimed the re-flight; the rest of the group flies it too.
/// [deviationAcknowledged] records that the director acknowledged the
/// discipline's preferred method was not used.
@JsonSerializable(checked: true, fieldRename: FieldRename.snake)
@IdConverter()
class ReFlyGroupRequest {
  const ReFlyGroupRequest({
    required this.id,
    required this.roundId,
    required this.group,
    required this.awardedParticipationIds,
    required this.reason,
    this.deviationAcknowledged = false,
  });

  factory ReFlyGroupRequest.fromJson(Map<String, dynamic> json) =>
      _$ReFlyGroupRequestFromJson(json);

  final Id id;
  final Id roundId;
  final int group;
  final List<Id> awardedParticipationIds;
  final String reason;
  final bool deviationAcknowledged;

  Map<String, dynamic> toJson() => _$ReFlyGroupRequestToJson(this);
}

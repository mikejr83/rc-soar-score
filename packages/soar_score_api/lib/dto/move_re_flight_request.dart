import 'package:json_annotation/json_annotation.dart';
import 'package:soar_score_core/soar_score_core.dart';

part 'move_re_flight_request.g.dart';

/// Body of `POST /api/v1/contests/{id}/re-flights/move`: awards the pilot of
/// [sourceAssignmentId] a re-flight in [targetGroup] of the same round.
///
/// The caller generates [id] (a UUIDv7, the new re-flight's id), so repeating
/// the request changes nothing more. [lane] is required in a contest with
/// lanes. [allowNotIdeal] records that the director chose a full group or one
/// with a teammate.
@JsonSerializable(checked: true, fieldRename: FieldRename.snake)
@IdConverter()
class MoveReFlightRequest {
  const MoveReFlightRequest({
    required this.id,
    required this.sourceAssignmentId,
    required this.targetGroup,
    required this.reason,
    this.lane,
    this.allowNotIdeal = false,
  });

  factory MoveReFlightRequest.fromJson(Map<String, dynamic> json) =>
      _$MoveReFlightRequestFromJson(json);

  final Id id;
  final Id sourceAssignmentId;
  final int targetGroup;
  final String reason;
  final int? lane;
  final bool allowNotIdeal;

  Map<String, dynamic> toJson() => _$MoveReFlightRequestToJson(this);
}

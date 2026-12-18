import 'package:json_annotation/json_annotation.dart';
import 'package:soar_score_core/soar_score_core.dart';

part 'create_random_draw_request.g.dart';

/// One action of the history of a [CreateRandomDrawRequest].
@JsonSerializable(checked: true, fieldRename: FieldRename.snake)
@IdConverter()
class RandomDrawActionDto {
  const RandomDrawActionDto({
    required this.action,
    required this.participationId,
    this.choice,
  });

  factory RandomDrawActionDto.of(ReFlightDrawAction action) =>
      RandomDrawActionDto(
        action: action.kind,
        participationId: action.participationId,
        choice: action.choice,
      );

  factory RandomDrawActionDto.fromJson(Map<String, dynamic> json) =>
      _$RandomDrawActionDtoFromJson(json);

  final ReFlightDrawActionKind action;
  final Id participationId;

  /// Set for [ReFlightDrawActionKind.chose] only.
  final ReFlightDrawChoice? choice;

  ReFlightDrawAction toAction() => switch (action) {
    ReFlightDrawActionKind.added => ReFlightDrawAction.added(participationId),
    ReFlightDrawActionKind.drawn => ReFlightDrawAction.drawn(participationId),
    ReFlightDrawActionKind.chose => ReFlightDrawAction.chose(
      participationId,
      choice,
    ),
    ReFlightDrawActionKind.removed => ReFlightDrawAction.removed(
      participationId,
    ),
  };

  Map<String, dynamic> toJson() => _$RandomDrawActionDtoToJson(this);
}

/// Body of `POST /api/v1/contests/{id}/re-flights/draw`: creates a drawn
/// re-flight group of the round [roundId], ready to fly.
///
/// The caller generates [id] (a UUIDv7, the new re-flight's id), so repeating
/// the request changes nothing more. [history] is what was done to the list,
/// from empty, and [seed] the seed of its "Add Random" calls.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  explicitToJson: true,
)
@IdConverter()
class CreateRandomDrawRequest {
  const CreateRandomDrawRequest({
    required this.id,
    required this.roundId,
    required this.history,
    required this.seed,
    required this.requestedGroupSize,
    required this.reason,
    this.sizeExceptionConfirmed = false,
    this.deviationAcknowledged = false,
  });

  factory CreateRandomDrawRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateRandomDrawRequestFromJson(json);

  final Id id;
  final Id roundId;
  final List<RandomDrawActionDto> history;
  final int seed;
  final int requestedGroupSize;
  final String reason;

  /// True when the requested group size could not be met and the director
  /// confirmed the exception.
  final bool sizeExceptionConfirmed;

  /// True when the director chose a method other than the discipline's
  /// preferred one while it was achievable, and acknowledged the deviation.
  final bool deviationAcknowledged;

  Map<String, dynamic> toJson() => _$CreateRandomDrawRequestToJson(this);
}

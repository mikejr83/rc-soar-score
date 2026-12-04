import 'package:json_annotation/json_annotation.dart';
import 'package:soar_score_core/soar_score_core.dart';

part 'create_random_draw_request.g.dart';

/// One pilot listed in a [CreateRandomDrawRequest].
@JsonSerializable(checked: true, fieldRename: FieldRename.snake)
@IdConverter()
class RandomDrawEntryDto {
  const RandomDrawEntryDto({
    required this.participationId,
    required this.choice,
    this.drawPosition,
  });

  factory RandomDrawEntryDto.fromJson(Map<String, dynamic> json) =>
      _$RandomDrawEntryDtoFromJson(json);

  final Id participationId;
  final ReFlightDrawChoice choice;
  final int? drawPosition;

  Map<String, dynamic> toJson() => _$RandomDrawEntryDtoToJson(this);
}

/// One "Add Random" call of a [CreateRandomDrawRequest].
@JsonSerializable(checked: true, fieldRename: FieldRename.snake)
@IdConverter()
class RandomDrawCallDto {
  const RandomDrawCallDto({
    required this.position,
    required this.participationId,
    required this.listed,
    required this.counted,
  });

  factory RandomDrawCallDto.fromJson(Map<String, dynamic> json) =>
      _$RandomDrawCallDtoFromJson(json);

  final int position;
  final Id participationId;
  final List<Id> listed;
  final List<Id> counted;

  Map<String, dynamic> toJson() => _$RandomDrawCallDtoToJson(this);
}

/// Body of `POST /api/v1/contests/{id}/re-flights/draw`: creates a drawn
/// re-flight group of the round [roundId], ready to fly.
///
/// The caller generates [id] (a UUIDv7, the new re-flight's id), so repeating
/// the request changes nothing more. [entries] are the pilots listed and
/// [draws] every "Add Random" call made with [seed].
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
    required this.entries,
    required this.seed,
    required this.requestedGroupSize,
    required this.reason,
    this.draws = const [],
    this.sizeExceptionConfirmed = false,
    this.deviationAcknowledged = false,
  });

  factory CreateRandomDrawRequest.fromJson(Map<String, dynamic> json) =>
      _$CreateRandomDrawRequestFromJson(json);

  final Id id;
  final Id roundId;
  final List<RandomDrawEntryDto> entries;
  final List<RandomDrawCallDto> draws;
  final int seed;
  final int requestedGroupSize;
  final String reason;
  final bool sizeExceptionConfirmed;
  final bool deviationAcknowledged;

  Map<String, dynamic> toJson() => _$CreateRandomDrawRequestToJson(this);
}

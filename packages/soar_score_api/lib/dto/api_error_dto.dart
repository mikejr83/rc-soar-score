import 'package:json_annotation/json_annotation.dart';

part 'api_error_dto.g.dart';

/// The `error` object of every failure body:
/// `{"error": {"code", "message", "requestId"}}`, and `current_task_code` for a
/// `task_changed` refusal.
@JsonSerializable()
class ApiErrorDto {
  const ApiErrorDto({
    required this.code,
    required this.message,
    this.requestId,
    this.currentTaskCode,
  });

  factory ApiErrorDto.fromJson(Map<String, dynamic> json) =>
      _$ApiErrorDtoFromJson(json);

  /// A short stable name, for example `stale_revision` or `not_found`.
  final String code;
  final String message;
  final String? requestId;

  /// The task the round has now, when a score was refused with `task_changed`.
  @JsonKey(name: 'current_task_code', includeIfNull: false)
  final String? currentTaskCode;

  Map<String, dynamic> toJson() => _$ApiErrorDtoToJson(this);
}

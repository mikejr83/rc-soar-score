import 'package:json_annotation/json_annotation.dart';
import 'package:soar_score_core/soar_score_core.dart';

part 'participant_task_dto.g.dart';

/// The task a round is flown for, with what a pilot needs to enter it
/// (F3K). Sent only for a round that has one, so the answers of disciplines
/// without tasks do not change.
///
/// The score of such a round holds up to [attemptCount] attempt times, under
/// the components `attempt_1_time`, `attempt_2_time` and so on. A time of 0
/// is an attempt that scored zero; a key that is absent was not flown. No
/// components at all is a zero for the round, which the app asks the pilot to
/// confirm before sending.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class ParticipantTaskDto {
  const ParticipantTaskDto({
    required this.code,
    required this.name,
    this.workingTimeSeconds,
    required this.attemptCount,
    this.attemptMaxSeconds,
    required this.selection,
  });

  factory ParticipantTaskDto.of(F3kTask task) => ParticipantTaskDto(
    code: task.code,
    name: task.definition.name,
    workingTimeSeconds: task.definition.workingTimeSeconds,
    attemptCount: task.attemptCount,
    attemptMaxSeconds: task.attemptMaxSeconds,
    selection: task.selection,
  );

  factory ParticipantTaskDto.fromJson(Map<String, dynamic> json) =>
      _$ParticipantTaskDtoFromJson(json);

  /// The task code, such as `H` or `A10`.
  final String code;

  /// The English name, such as `H: One, two, three, four`.
  final String name;

  /// Null when the task has no single working time (Task C).
  final int? workingTimeSeconds;

  /// The most attempts a score may hold.
  final int attemptCount;

  /// The most each attempt can score, by position; a longer time is accepted
  /// and capped. Null for poker, where each entry is a credited time.
  final List<int>? attemptMaxSeconds;

  /// Which attempts to enter. Null for a rule this client does not know.
  @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
  final F3kSelection? selection;

  Map<String, dynamic> toJson() => _$ParticipantTaskDtoToJson(this);
}

/// One attempt of a stored score, as entered and as counted.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class ParticipantAttemptDto {
  const ParticipantAttemptDto({
    required this.number,
    required this.enteredSeconds,
    required this.countedSeconds,
  });

  factory ParticipantAttemptDto.fromJson(Map<String, dynamic> json) =>
      _$ParticipantAttemptDtoFromJson(json);

  /// The attempt's number, from 1: the `n` of `attempt_n_time`.
  final int number;

  /// The time as entered; 0 is an attempt that scored zero.
  final num enteredSeconds;

  /// The time that counts: at most the maximum the task gives the attempt.
  final num countedSeconds;

  Map<String, dynamic> toJson() => _$ParticipantAttemptDtoToJson(this);
}

import 'package:json_annotation/json_annotation.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'participant_overview_dto.dart';
import 'participant_submit_dto.dart';
import 'participant_task_dto.dart';

part 'participant_entry_dto.g.dart';

/// One field of the score entry form, from the discipline's scoring schema.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class ScoreFieldDto {
  const ScoreFieldDto({
    required this.key,
    required this.label,
    required this.type,
    required this.required,
    this.unit,
    this.precision,
    this.min,
    this.max,
    this.options = const [],
    this.dependsOn = const {},
  });

  factory ScoreFieldDto.fromJson(Map<String, dynamic> json) =>
      _$ScoreFieldDtoFromJson(json);

  /// The component key sent back in a submission, for example `time_flown`.
  final String key;

  final String label;

  /// `seconds`, `integer`, `landing` or `boolean`.
  final String type;
  final bool required;
  final String? unit;
  final int? precision;
  final num? min;
  final num? max;

  /// Values for enum-like fields, such as landing choices.
  final List<ScoreFieldOptionDto> options;

  /// Conditions supplied by the discipline schema, interpreted by the app
  /// only for presentation. Submission validation remains server-side.
  final Map<String, Object?> dependsOn;

  Map<String, dynamic> toJson() => _$ScoreFieldDtoToJson(this);
}

/// One selectable value of a score field, such as a landing choice.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class ScoreFieldOptionDto {
  const ScoreFieldOptionDto({required this.value, required this.label});

  factory ScoreFieldOptionDto.fromJson(Map<String, dynamic> json) =>
      _$ScoreFieldOptionDtoFromJson(json);

  final String value;
  final String label;

  Map<String, dynamic> toJson() => _$ScoreFieldOptionDtoToJson(this);
}

/// One result from the contest's landing table.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class LandingOptionDto {
  const LandingOptionDto({
    required this.id,
    required this.label,
    required this.points,
    this.description,
  });

  factory LandingOptionDto.fromJson(Map<String, dynamic> json) =>
      _$LandingOptionDtoFromJson(json);

  final String id;
  final String label;
  final int points;
  final String? description;

  Map<String, dynamic> toJson() => _$LandingOptionDtoToJson(this);
}

/// The answer to
/// `GET /api/v1/self-scoring/rounds/{round}/entry`: what the entry form
/// needs for one flight.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
@IdConverter()
class ParticipantEntryContextDto {
  const ParticipantEntryContextDto({
    required this.assignmentId,
    required this.round,
    required this.roundCount,
    this.lastOpenRound,
    required this.group,
    this.lane,
    this.taskType,
    this.task,
    this.taskNotSet,
    this.decimalPlaces,
    required this.matrixRevision,
    required this.scoreRevision,
    required this.rulesVersion,
    required this.state,
    required this.fields,
    required this.landingTable,
    this.allowsMotorRestart = true,
    this.targetTime,
    this.workingTime,
    this.submittedScore,
    this.flight = 1,
    this.reFlight,
    this.pilotName,
    this.pilotNumber,
  });

  factory ParticipantEntryContextDto.fromJson(Map<String, dynamic> json) =>
      _$ParticipantEntryContextDtoFromJson(json);

  final Id assignmentId;
  final int round;
  final int roundCount;

  /// The latest round the pilot can open: the next one to score, as on the
  /// overview, or the last round when every flight has a score. Null from a
  /// server that does not say; the app then allows every round.
  final int? lastOpenRound;
  final String group;
  final int? lane;

  /// The code of [task], or null. Kept for builds that predate [task]: they
  /// refuse to score a flight that names a task.
  final String? taskType;

  /// The round's task; absent when it has none. A score is sent with its
  /// code (`task_code`).
  @JsonKey(includeIfNull: false)
  final ParticipantTaskDto? task;

  /// True when the discipline flies a task each round and this round has
  /// none yet: [fields] is empty and no score can be sent. Absent otherwise.
  @JsonKey(includeIfNull: false)
  final bool? taskNotSet;

  /// With a [task]: the decimals the contest gives a round score, so a stored
  /// one reads `974.0` and not `974`. The decimals of a time are the
  /// `precision` of its field. Absent otherwise.
  @JsonKey(includeIfNull: false)
  final int? decimalPlaces;
  final int matrixRevision;
  final int scoreRevision;

  /// The discipline-rules version the fields and ranges belong to.
  final String rulesVersion;
  final ParticipantScoreState state;

  /// For a round with a [task] these are its attempts, `attempt_1_time` and
  /// so on, of type `seconds`: `precision` is the decimals the contest times
  /// to and `max` the longest time accepted (not the most that counts).
  ///
  /// The fields the pilot may enter. The server rejects any other key and
  /// never offers the cumulative penalty.
  final List<ScoreFieldDto> fields;
  final List<LandingOptionDto> landingTable;
  final bool allowsMotorRestart;

  /// The time to aim for in seconds, past which each second loses points
  /// (F3L, F5L: the maximum flight time). Null when the discipline has none,
  /// or its form does not name it.
  final double? targetTime;

  /// The working time in seconds, which a flown time must stay below. Null
  /// when the discipline's form does not name it.
  final double? workingTime;

  /// The score the flight already has, so the form can show what was
  /// entered. Null while the flight has no score.
  final ParticipantScoreDto? submittedScore;

  /// The flight's order within the round: 1 for the original, higher for a
  /// re-flight. The score is submitted with it.
  final int flight;

  /// Set when the flight is a re-flight, so the entry screen can say so.
  final ParticipantReFlightDto? reFlight;

  /// The pilot the entry is for. For a helper's session this is the pilot the
  /// helper acts for, not the helper. Null from a server that does not say.
  final String? pilotName;
  final int? pilotNumber;

  Map<String, dynamic> toJson() => _$ParticipantEntryContextDtoToJson(this);
}

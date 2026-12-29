import 'package:json_annotation/json_annotation.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'participant_invitation_dto.dart';
import 'participant_task_dto.dart';

part 'participant_overview_dto.g.dart';

/// Where a round stands for one pilot. Wire values are the snake_case names
/// of the states in `participant-score-entry.md`.
@JsonEnum(fieldRename: FieldRename.snake)
enum ParticipantScoreState {
  notEntered,
  draft,
  submitted,
  reviewRequested,
  underReview,
  official,
  locked,
  zero,
  retired,
}

/// Whether the pilot of the session may submit scores now, and why not.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class ParticipantAccessDto {
  const ParticipantAccessDto({required this.code, this.message});

  factory ParticipantAccessDto.fromJson(Map<String, dynamic> json) =>
      _$ParticipantAccessDtoFromJson(json);

  /// `open`, `scoring_closed`, `contest_completed`, `locked`, or `retired`.
  final String code;
  final String? message;

  Map<String, dynamic> toJson() => _$ParticipantAccessDtoToJson(this);
}

/// The kind of re-flight a pilot was granted (`reflights.md`).
@JsonEnum(fieldRename: FieldRename.snake)
enum ParticipantReFlightType {
  /// The claimant flies in a later group of the same round.
  moveToGroup,

  /// A group made of the claimants and pilots drawn at random.
  randomDraw,

  /// The whole group flies again.
  reflyEntireGroup,
}

/// What the pilot is in a re-flight.
@JsonEnum(fieldRename: FieldRename.snake)
enum ParticipantReFlightRole {
  /// Awarded the re-flight: the re-flight score replaces the flight it
  /// re-flies.
  claimant,

  /// Flies the re-flight group without having claimed it: the better of the
  /// two normalized scores counts.
  selected,
}

/// The footer indicator of a round score that involved a re-flight, as on the
/// public site: `†` for [claimed], `‡` for [improved].
@JsonEnum(fieldRename: FieldRename.snake)
enum ParticipantRoundIndicator {
  /// The score is the pilot's re-flight result as its claimant (`†`).
  claimed,

  /// A non-claimant whose round score improved because the re-flight counted
  /// (`‡`).
  improved,
}

/// One re-flight the pilot was granted or selected for, within a round.
///
/// A re-flight that is still being arranged (a draw) has no group, flight or
/// score yet: [group], [flightSequence] and [assignmentId] are null and
/// [state] is null.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
@IdConverter()
class ParticipantReFlightDto {
  const ParticipantReFlightDto({
    required this.type,
    required this.role,
    required this.sourceGroup,
    required this.number,
    this.group,
    this.flightSequence,
    this.lane,
    this.assignmentId,
    this.state,
    this.isNextToScore = false,
    this.enteredBy,
    this.enteredAt,
    this.scoreRevision = 0,
  });

  factory ParticipantReFlightDto.fromJson(Map<String, dynamic> json) =>
      _$ParticipantReFlightDtoFromJson(json);

  final ParticipantReFlightType type;
  final ParticipantReFlightRole role;

  /// The letter of the group that was re-flown (the group the awarding flight
  /// flew in).
  final String sourceGroup;

  /// The re-flight's number among the re-flights of its source group, from 1:
  /// the "Re-Flight n" of the group's heading.
  final int number;

  /// The letter of the group the pilot flies the re-flight in; null while a
  /// draw is still being arranged.
  final String? group;

  /// The flight's order within the round (the original is 1); the entry and
  /// group-results routes take it as `flight`.
  final int? flightSequence;
  final int? lane;
  final Id? assignmentId;
  final ParticipantScoreState? state;

  /// True when this is the first flight the pilot still has to score.
  final bool isNextToScore;
  final String? enteredBy;
  final DateTime? enteredAt;
  final int scoreRevision;

  Map<String, dynamic> toJson() => _$ParticipantReFlightDtoToJson(this);
}

/// One round of the pilot's draw and the state of its score.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
@IdConverter()
class ParticipantRoundDto {
  const ParticipantRoundDto({
    required this.round,
    required this.group,
    this.lane,
    this.taskType,
    this.task,
    this.taskNotSet,
    required this.assignmentId,
    required this.state,
    required this.isNextToScore,
    this.enteredBy,
    this.enteredAt,
    this.scoreRevision = 0,
    this.replacedByReFlight = false,
    this.reFlights = const [],
    this.roundScore,
    this.roundScoreIndicator,
    this.roundScorePreliminary = false,
  });

  factory ParticipantRoundDto.fromJson(Map<String, dynamic> json) =>
      _$ParticipantRoundDtoFromJson(json);

  final int round;
  final String group;
  final int? lane;

  /// The code of [task], or null. Kept for builds that predate [task]: they
  /// refuse to score a flight that names a task.
  final String? taskType;

  /// The round's task; absent when it has none.
  @JsonKey(includeIfNull: false)
  final ParticipantTaskDto? task;

  /// True when the discipline flies a task each round and this round has
  /// none yet, so it cannot take scores. Absent otherwise.
  @JsonKey(includeIfNull: false)
  final bool? taskNotSet;

  /// The server derives the assignment from the session; the app sends
  /// this id back only to name the round it is entering.
  final Id assignmentId;
  final ParticipantScoreState state;

  /// True for the first eligible round without a submitted score. The
  /// server refuses an out-of-order submission.
  final bool isNextToScore;

  /// Who entered the score: the pilot's own name or another name.
  final String? enteredBy;
  final DateTime? enteredAt;
  final int scoreRevision;

  /// The pilot claimed a re-flight of this flight, so it does not have to be
  /// scored and does not count toward the round score.
  final bool replacedByReFlight;

  /// The re-flights of this round the pilot was granted or selected for, in
  /// flight order. The fields above describe the original flight.
  final List<ParticipantReFlightDto> reFlights;

  /// The pilot's round score when a re-flight is involved: the flight that
  /// counts, normalized in its own group. Null while it cannot be told (a
  /// flight is missing) and for rounds without a re-flight.
  final num? roundScore;
  final ParticipantRoundIndicator? roundScoreIndicator;

  /// True while the round score rests on a score nobody made official yet, or
  /// a flight of the round has no score.
  final bool roundScorePreliminary;

  Map<String, dynamic> toJson() => _$ParticipantRoundDtoToJson(this);
}

/// The answer to `GET /api/v1/self-scoring/overview`: everything the pilot
/// overview shows, for the session's own pilot only.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class ParticipantOverviewDto {
  const ParticipantOverviewDto({
    required this.contest,
    required this.participant,
    required this.matrixRevision,
    required this.access,
    required this.rounds,
  });

  factory ParticipantOverviewDto.fromJson(Map<String, dynamic> json) =>
      _$ParticipantOverviewDtoFromJson(json);

  final ParticipantContestDto contest;
  final ParticipantLinkDto participant;
  final int matrixRevision;

  final ParticipantAccessDto access;
  final List<ParticipantRoundDto> rounds;

  Map<String, dynamic> toJson() => _$ParticipantOverviewDtoToJson(this);
}

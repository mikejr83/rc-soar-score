import 'package:json_annotation/json_annotation.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'participant_overview_dto.dart';
import 'participant_task_dto.dart';

part 'participant_results_dto.g.dart';

/// One pilot's flight in the group a participant flew in.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class ParticipantGroupRowDto {
  const ParticipantGroupRowDto({
    required this.pilotName,
    this.pilotNumber,
    required this.state,
    required this.isYou,
    required this.isEstimate,
    this.timeFlownSeconds,
    this.launchHeight,
    this.landing,
    this.landingPoints,
    this.noLandingBonus = false,
    this.flightScore,
    this.rawScore,
    this.roundScore,
    this.zeroReason,
    this.reviewPending = false,
    this.counts = true,
    this.indicator,
    this.reFlightGranted = false,
    this.attempts,
  });

  factory ParticipantGroupRowDto.fromJson(Map<String, dynamic> json) =>
      _$ParticipantGroupRowDtoFromJson(json);

  final String pilotName;
  final int? pilotNumber;
  final ParticipantScoreState state;
  final bool isYou;

  /// True when the score is a missing-score estimate, not an entered one.
  final bool isEstimate;
  final int? timeFlownSeconds;
  final num? launchHeight;
  final String? landing;

  /// The points the landing table awards for [landing]; null when there is no
  /// landing or the contest has no landing table.
  final int? landingPoints;

  /// True when the score says the rules give the landing no bonus (F3L, F5L).
  final bool noLandingBonus;

  /// The calculated normalised flight score.
  final num? flightScore;
  final num? rawScore;
  final num? roundScore;
  final String? zeroReason;
  final bool reviewPending;

  /// False when the pilot's round score is another flight of the round, so
  /// this flight is struck through and greyed.
  final bool counts;

  /// The footer indicator of the round score, when a re-flight is involved.
  final ParticipantRoundIndicator? indicator;

  /// The pilot claimed a re-flight of this flight: the row reads "Re-Flight
  /// granted to pilot" in place of the score pieces.
  final bool reFlightGranted;

  /// The flown attempts of a score with a task, in the order entered; empty
  /// for a zero with none. Absent without a score and for other disciplines.
  @JsonKey(includeIfNull: false)
  final List<ParticipantAttemptDto>? attempts;

  Map<String, dynamic> toJson() => _$ParticipantGroupRowDtoToJson(this);
}

/// The answer to
/// `GET /api/v1/self-scoring/rounds/{round}/group-results`.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class ParticipantGroupResultsDto {
  const ParticipantGroupResultsDto({
    required this.round,
    required this.group,
    required this.latestRound,
    required this.preliminary,
    required this.rows,
    this.pendingReviewAffectsPlacement = false,
    this.scoresBecomeOfficial,
    this.flight = 1,
    this.reFlightNumber,
    this.sourceGroup,
    this.task,
  });

  factory ParticipantGroupResultsDto.fromJson(Map<String, dynamic> json) =>
      _$ParticipantGroupResultsDtoFromJson(json);

  final int round;
  final String group;

  /// The round the overall results link points to.
  final int latestRound;

  /// True while the group or ranking is incomplete.
  final bool preliminary;
  final List<ParticipantGroupRowDto> rows;
  final bool pendingReviewAffectsPlacement;

  /// When the contest makes submitted scores official
  /// (`scores_become_official`); the pilot app uses it to explain why a
  /// score is still preliminary. Null from a server that does not say, and for
  /// a rule this client does not know.
  @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
  final OfficializationMode? scoresBecomeOfficial;

  /// The flight of the pilot (1 for the original) whose group this is.
  final int flight;

  /// Set when the group is a group of its own of a draw or whole-group
  /// re-flight: its heading reads "Group {sourceGroup} Re-Flight {number}".
  final int? reFlightNumber;
  final String? sourceGroup;

  /// The round's task; absent when it has none.
  @JsonKey(includeIfNull: false)
  final ParticipantTaskDto? task;

  Map<String, dynamic> toJson() => _$ParticipantGroupResultsDtoToJson(this);
}

/// One line of the overall individual standings.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class ParticipantStandingDto {
  const ParticipantStandingDto({
    required this.place,
    required this.pilotName,
    this.pilotNumber,
    required this.score,
    required this.isYou,
    this.tied = false,
    this.reviewPending = false,
  });

  factory ParticipantStandingDto.fromJson(Map<String, dynamic> json) =>
      _$ParticipantStandingDtoFromJson(json);

  final int place;
  final String pilotName;
  final int? pilotNumber;
  final num score;
  final bool isYou;
  final bool tied;

  /// The pilot has a score under an open review request in the round the
  /// standings are as of, or an earlier one. The standings still use the score
  /// as it was entered.
  final bool reviewPending;

  Map<String, dynamic> toJson() => _$ParticipantStandingDtoToJson(this);
}

/// The answer to `GET /api/v1/self-scoring/results?round={n}`: overall
/// individual standings as of a round. Team standings join later.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class ParticipantOverallResultsDto {
  const ParticipantOverallResultsDto({
    required this.asOfRound,
    required this.latestRound,
    required this.preliminary,
    required this.standings,
    this.heldAtRound,
    this.yourPlace,
    this.yourScore,
    this.teamStandings,
    this.scoresBecomeOfficial,
  });

  factory ParticipantOverallResultsDto.fromJson(Map<String, dynamic> json) =>
      _$ParticipantOverallResultsDtoFromJson(json);

  /// The round the standings are as of.
  final int asOfRound;
  final int latestRound;

  /// The round standings are held at while the director hides overall
  /// results; null when nothing is hidden. Round scores and group positions
  /// stay current.
  final int? heldAtRound;
  final bool preliminary;
  final int? yourPlace;
  final num? yourScore;
  final List<ParticipantStandingDto> standings;

  /// Optional in contests without teams; present when team standings are
  /// enabled for participants.
  final List<ParticipantTeamStandingDto>? teamStandings;

  /// When the contest makes submitted scores official; null from a server
  /// that does not say.
  @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
  final OfficializationMode? scoresBecomeOfficial;

  Map<String, dynamic> toJson() => _$ParticipantOverallResultsDtoToJson(this);
}

/// One line of the overall team standings.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class ParticipantTeamStandingDto {
  const ParticipantTeamStandingDto({
    required this.place,
    required this.teamName,
    required this.score,
    required this.isYourTeam,
    this.tied = false,
  });

  factory ParticipantTeamStandingDto.fromJson(Map<String, dynamic> json) =>
      _$ParticipantTeamStandingDtoFromJson(json);

  final int place;
  final String teamName;
  final num score;
  final bool isYourTeam;
  final bool tied;

  Map<String, dynamic> toJson() => _$ParticipantTeamStandingDtoToJson(this);
}

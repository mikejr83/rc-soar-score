import 'package:json_annotation/json_annotation.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'participant_overview_dto.dart';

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
    this.flightScore,
    this.rawScore,
    this.roundScore,
    this.zeroReason,
    this.reviewPending = false,
    this.counts = true,
    this.indicator,
    this.reFlightGranted = false,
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
    this.roundIndicators = const [],
  });

  factory ParticipantStandingDto.fromJson(Map<String, dynamic> json) =>
      _$ParticipantStandingDtoFromJson(json);

  final int place;
  final String pilotName;
  final int? pilotNumber;
  final num score;
  final bool isYou;
  final bool tied;

  /// The rounds counted in [score] whose round score involved a re-flight,
  /// with the indicator of each.
  final List<ParticipantRoundIndicatorDto> roundIndicators;

  Map<String, dynamic> toJson() => _$ParticipantStandingDtoToJson(this);
}

/// The re-flight indicator of one round score of a pilot.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class ParticipantRoundIndicatorDto {
  const ParticipantRoundIndicatorDto({
    required this.round,
    required this.indicator,
  });

  factory ParticipantRoundIndicatorDto.fromJson(Map<String, dynamic> json) =>
      _$ParticipantRoundIndicatorDtoFromJson(json);

  final int round;
  final ParticipantRoundIndicator indicator;

  Map<String, dynamic> toJson() => _$ParticipantRoundIndicatorDtoToJson(this);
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

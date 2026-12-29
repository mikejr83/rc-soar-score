import 'package:json_annotation/json_annotation.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'participant_results_dto.dart';
import 'participant_task_dto.dart';

part 'participant_team_overview_dto.g.dart';

/// One pilot on the helper's team (`GET /team`).
///
/// No email address, invitation link or director note: the helper sees what
/// the pilot's own overview shows.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
@IdConverter()
class TeamOverviewPilotDto {
  const TeamOverviewPilotDto({
    required this.participationId,
    required this.pilotName,
    required this.indicator,
    required this.isRetired,
    required this.justFlown,
    this.pilotNumber,
    this.nextRound,
    this.nextGroup,
    this.nextLane,
    this.upRound,
    this.upGroup,
    this.upLane,
    this.nextTask,
    this.nextTaskNotSet,
    this.upTask,
    this.upTaskNotSet,
  });

  factory TeamOverviewPilotDto.fromJson(Map<String, dynamic> json) =>
      _$TeamOverviewPilotDtoFromJson(json);

  /// The id the helper's `/pilots/{participationId}/...` routes take.
  final Id participationId;
  final String pilotName;
  final int? pilotNumber;

  /// Up now, Up next, or none. Based on the scores entered so far, so it
  /// trails the real order of flying.
  @JsonKey(unknownEnumValue: TeamPilotIndicator.none)
  final TeamPilotIndicator indicator;
  final bool isRetired;

  /// In the latest scored group with no score of their own yet: prompt the
  /// helper to enter it. Independent of [indicator]; a pilot can be both.
  final bool justFlown;

  /// The round, group letter and lane of the first flight the pilot still has
  /// to score. Null when retired or nothing is left. For Just flown it is
  /// the flight that needs a score.
  final int? nextRound;
  final String? nextGroup;
  final int? nextLane;

  /// The flight that makes the pilot Up now or Up next; null for none.
  final int? upRound;
  final String? upGroup;
  final int? upLane;

  /// The task of [nextRound]; absent when it has none.
  @JsonKey(includeIfNull: false)
  final ParticipantTaskDto? nextTask;

  /// True when [nextRound] still needs a task; absent otherwise.
  @JsonKey(includeIfNull: false)
  final bool? nextTaskNotSet;

  /// The task of [upRound]; absent when it has none.
  @JsonKey(includeIfNull: false)
  final ParticipantTaskDto? upTask;

  /// True when [upRound] still needs a task; absent otherwise.
  @JsonKey(includeIfNull: false)
  final bool? upTaskNotSet;

  Map<String, dynamic> toJson() => _$TeamOverviewPilotDtoToJson(this);
}

/// The helper's team page: their team's pilots and every team's standing.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class ParticipantTeamOverviewDto {
  const ParticipantTeamOverviewDto({
    required this.teamName,
    required this.pilots,
    required this.noFurtherFlightDrawn,
    required this.standings,
    required this.standingsAsOfRound,
    required this.preliminary,
    this.heldAtRound,
  });

  factory ParticipantTeamOverviewDto.fromJson(Map<String, dynamic> json) =>
      _$ParticipantTeamOverviewDtoFromJson(json);

  final String teamName;

  /// Only the helper's own team's pilots.
  final List<TeamOverviewPilotDto> pilots;

  /// No team pilot has a further flight drawn; the client must not guess one.
  final bool noFurtherFlightDrawn;

  /// Every team, best place first; the helper's own is `is_your_team`.
  final List<ParticipantTeamStandingDto> standings;
  final int standingsAsOfRound;

  /// The round the standings are held at while the director hides overall
  /// results; null when nothing is hidden.
  final int? heldAtRound;
  final bool preliminary;

  Map<String, dynamic> toJson() => _$ParticipantTeamOverviewDtoToJson(this);
}

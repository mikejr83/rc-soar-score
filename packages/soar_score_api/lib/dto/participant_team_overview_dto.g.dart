// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'participant_team_overview_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TeamOverviewPilotDto _$TeamOverviewPilotDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'TeamOverviewPilotDto',
  json,
  ($checkedConvert) {
    final val = TeamOverviewPilotDto(
      participationId: $checkedConvert(
        'participation_id',
        (v) => const IdConverter().fromJson(v as String),
      ),
      pilotName: $checkedConvert('pilot_name', (v) => v as String),
      indicator: $checkedConvert(
        'indicator',
        (v) => $enumDecode(
          _$TeamPilotIndicatorEnumMap,
          v,
          unknownValue: TeamPilotIndicator.none,
        ),
      ),
      isRetired: $checkedConvert('is_retired', (v) => v as bool),
      justFlown: $checkedConvert('just_flown', (v) => v as bool),
      pilotNumber: $checkedConvert('pilot_number', (v) => (v as num?)?.toInt()),
      nextRound: $checkedConvert('next_round', (v) => (v as num?)?.toInt()),
      nextGroup: $checkedConvert('next_group', (v) => v as String?),
      nextLane: $checkedConvert('next_lane', (v) => (v as num?)?.toInt()),
      upRound: $checkedConvert('up_round', (v) => (v as num?)?.toInt()),
      upGroup: $checkedConvert('up_group', (v) => v as String?),
      upLane: $checkedConvert('up_lane', (v) => (v as num?)?.toInt()),
    );
    return val;
  },
  fieldKeyMap: const {
    'participationId': 'participation_id',
    'pilotName': 'pilot_name',
    'isRetired': 'is_retired',
    'justFlown': 'just_flown',
    'pilotNumber': 'pilot_number',
    'nextRound': 'next_round',
    'nextGroup': 'next_group',
    'nextLane': 'next_lane',
    'upRound': 'up_round',
    'upGroup': 'up_group',
    'upLane': 'up_lane',
  },
);

Map<String, dynamic> _$TeamOverviewPilotDtoToJson(
  TeamOverviewPilotDto instance,
) => <String, dynamic>{
  'participation_id': const IdConverter().toJson(instance.participationId),
  'pilot_name': instance.pilotName,
  'pilot_number': instance.pilotNumber,
  'indicator': _$TeamPilotIndicatorEnumMap[instance.indicator]!,
  'is_retired': instance.isRetired,
  'just_flown': instance.justFlown,
  'next_round': instance.nextRound,
  'next_group': instance.nextGroup,
  'next_lane': instance.nextLane,
  'up_round': instance.upRound,
  'up_group': instance.upGroup,
  'up_lane': instance.upLane,
};

const _$TeamPilotIndicatorEnumMap = {
  TeamPilotIndicator.upNow: 'upNow',
  TeamPilotIndicator.upNext: 'upNext',
  TeamPilotIndicator.none: 'none',
};

ParticipantTeamOverviewDto _$ParticipantTeamOverviewDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'ParticipantTeamOverviewDto',
  json,
  ($checkedConvert) {
    final val = ParticipantTeamOverviewDto(
      teamName: $checkedConvert('team_name', (v) => v as String),
      pilots: $checkedConvert(
        'pilots',
        (v) => (v as List<dynamic>)
            .map(
              (e) => TeamOverviewPilotDto.fromJson(e as Map<String, dynamic>),
            )
            .toList(),
      ),
      noFurtherFlightDrawn: $checkedConvert(
        'no_further_flight_drawn',
        (v) => v as bool,
      ),
      standings: $checkedConvert(
        'standings',
        (v) => (v as List<dynamic>)
            .map(
              (e) => ParticipantTeamStandingDto.fromJson(
                e as Map<String, dynamic>,
              ),
            )
            .toList(),
      ),
      standingsAsOfRound: $checkedConvert(
        'standings_as_of_round',
        (v) => (v as num).toInt(),
      ),
      preliminary: $checkedConvert('preliminary', (v) => v as bool),
      heldAtRound: $checkedConvert(
        'held_at_round',
        (v) => (v as num?)?.toInt(),
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'teamName': 'team_name',
    'noFurtherFlightDrawn': 'no_further_flight_drawn',
    'standingsAsOfRound': 'standings_as_of_round',
    'heldAtRound': 'held_at_round',
  },
);

Map<String, dynamic> _$ParticipantTeamOverviewDtoToJson(
  ParticipantTeamOverviewDto instance,
) => <String, dynamic>{
  'team_name': instance.teamName,
  'pilots': instance.pilots,
  'no_further_flight_drawn': instance.noFurtherFlightDrawn,
  'standings': instance.standings,
  'standings_as_of_round': instance.standingsAsOfRound,
  'held_at_round': instance.heldAtRound,
  'preliminary': instance.preliminary,
};

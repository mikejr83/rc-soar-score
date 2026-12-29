// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'participant_overview_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ParticipantAccessDto _$ParticipantAccessDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ParticipantAccessDto', json, ($checkedConvert) {
  final val = ParticipantAccessDto(
    code: $checkedConvert('code', (v) => v as String),
    message: $checkedConvert('message', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ParticipantAccessDtoToJson(
  ParticipantAccessDto instance,
) => <String, dynamic>{'code': instance.code, 'message': instance.message};

ParticipantReFlightDto _$ParticipantReFlightDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'ParticipantReFlightDto',
  json,
  ($checkedConvert) {
    final val = ParticipantReFlightDto(
      type: $checkedConvert(
        'type',
        (v) => $enumDecode(_$ParticipantReFlightTypeEnumMap, v),
      ),
      role: $checkedConvert(
        'role',
        (v) => $enumDecode(_$ParticipantReFlightRoleEnumMap, v),
      ),
      sourceGroup: $checkedConvert('source_group', (v) => v as String),
      number: $checkedConvert('number', (v) => (v as num).toInt()),
      group: $checkedConvert('group', (v) => v as String?),
      flightSequence: $checkedConvert(
        'flight_sequence',
        (v) => (v as num?)?.toInt(),
      ),
      lane: $checkedConvert('lane', (v) => (v as num?)?.toInt()),
      assignmentId: $checkedConvert(
        'assignment_id',
        (v) => _$JsonConverterFromJson<String, Id>(
          v,
          const IdConverter().fromJson,
        ),
      ),
      state: $checkedConvert(
        'state',
        (v) => $enumDecodeNullable(_$ParticipantScoreStateEnumMap, v),
      ),
      isNextToScore: $checkedConvert(
        'is_next_to_score',
        (v) => v as bool? ?? false,
      ),
      enteredBy: $checkedConvert('entered_by', (v) => v as String?),
      enteredAt: $checkedConvert(
        'entered_at',
        (v) => v == null ? null : DateTime.parse(v as String),
      ),
      scoreRevision: $checkedConvert(
        'score_revision',
        (v) => (v as num?)?.toInt() ?? 0,
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'sourceGroup': 'source_group',
    'flightSequence': 'flight_sequence',
    'assignmentId': 'assignment_id',
    'isNextToScore': 'is_next_to_score',
    'enteredBy': 'entered_by',
    'enteredAt': 'entered_at',
    'scoreRevision': 'score_revision',
  },
);

Map<String, dynamic> _$ParticipantReFlightDtoToJson(
  ParticipantReFlightDto instance,
) => <String, dynamic>{
  'type': _$ParticipantReFlightTypeEnumMap[instance.type]!,
  'role': _$ParticipantReFlightRoleEnumMap[instance.role]!,
  'source_group': instance.sourceGroup,
  'number': instance.number,
  'group': instance.group,
  'flight_sequence': instance.flightSequence,
  'lane': instance.lane,
  'assignment_id': _$JsonConverterToJson<String, Id>(
    instance.assignmentId,
    const IdConverter().toJson,
  ),
  'state': _$ParticipantScoreStateEnumMap[instance.state],
  'is_next_to_score': instance.isNextToScore,
  'entered_by': instance.enteredBy,
  'entered_at': instance.enteredAt?.toIso8601String(),
  'score_revision': instance.scoreRevision,
};

const _$ParticipantReFlightTypeEnumMap = {
  ParticipantReFlightType.moveToGroup: 'move_to_group',
  ParticipantReFlightType.randomDraw: 'random_draw',
  ParticipantReFlightType.reflyEntireGroup: 'refly_entire_group',
};

const _$ParticipantReFlightRoleEnumMap = {
  ParticipantReFlightRole.claimant: 'claimant',
  ParticipantReFlightRole.selected: 'selected',
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

const _$ParticipantScoreStateEnumMap = {
  ParticipantScoreState.notEntered: 'not_entered',
  ParticipantScoreState.draft: 'draft',
  ParticipantScoreState.submitted: 'submitted',
  ParticipantScoreState.reviewRequested: 'review_requested',
  ParticipantScoreState.underReview: 'under_review',
  ParticipantScoreState.official: 'official',
  ParticipantScoreState.locked: 'locked',
  ParticipantScoreState.zero: 'zero',
  ParticipantScoreState.retired: 'retired',
};

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);

ParticipantRoundDto _$ParticipantRoundDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ParticipantRoundDto',
      json,
      ($checkedConvert) {
        final val = ParticipantRoundDto(
          round: $checkedConvert('round', (v) => (v as num).toInt()),
          group: $checkedConvert('group', (v) => v as String),
          lane: $checkedConvert('lane', (v) => (v as num?)?.toInt()),
          taskType: $checkedConvert('task_type', (v) => v as String?),
          task: $checkedConvert(
            'task',
            (v) => v == null
                ? null
                : ParticipantTaskDto.fromJson(v as Map<String, dynamic>),
          ),
          taskNotSet: $checkedConvert('task_not_set', (v) => v as bool?),
          assignmentId: $checkedConvert(
            'assignment_id',
            (v) => const IdConverter().fromJson(v as String),
          ),
          state: $checkedConvert(
            'state',
            (v) => $enumDecode(_$ParticipantScoreStateEnumMap, v),
          ),
          isNextToScore: $checkedConvert('is_next_to_score', (v) => v as bool),
          enteredBy: $checkedConvert('entered_by', (v) => v as String?),
          enteredAt: $checkedConvert(
            'entered_at',
            (v) => v == null ? null : DateTime.parse(v as String),
          ),
          scoreRevision: $checkedConvert(
            'score_revision',
            (v) => (v as num?)?.toInt() ?? 0,
          ),
          replacedByReFlight: $checkedConvert(
            'replaced_by_re_flight',
            (v) => v as bool? ?? false,
          ),
          reFlights: $checkedConvert(
            're_flights',
            (v) =>
                (v as List<dynamic>?)
                    ?.map(
                      (e) => ParticipantReFlightDto.fromJson(
                        e as Map<String, dynamic>,
                      ),
                    )
                    .toList() ??
                const [],
          ),
          roundScore: $checkedConvert('round_score', (v) => v as num?),
          roundScoreIndicator: $checkedConvert(
            'round_score_indicator',
            (v) => $enumDecodeNullable(_$ParticipantRoundIndicatorEnumMap, v),
          ),
          roundScorePreliminary: $checkedConvert(
            'round_score_preliminary',
            (v) => v as bool? ?? false,
          ),
        );
        return val;
      },
      fieldKeyMap: const {
        'taskType': 'task_type',
        'taskNotSet': 'task_not_set',
        'assignmentId': 'assignment_id',
        'isNextToScore': 'is_next_to_score',
        'enteredBy': 'entered_by',
        'enteredAt': 'entered_at',
        'scoreRevision': 'score_revision',
        'replacedByReFlight': 'replaced_by_re_flight',
        'reFlights': 're_flights',
        'roundScore': 'round_score',
        'roundScoreIndicator': 'round_score_indicator',
        'roundScorePreliminary': 'round_score_preliminary',
      },
    );

Map<String, dynamic> _$ParticipantRoundDtoToJson(
  ParticipantRoundDto instance,
) => <String, dynamic>{
  'round': instance.round,
  'group': instance.group,
  'lane': instance.lane,
  'task_type': instance.taskType,
  'task': ?instance.task,
  'task_not_set': ?instance.taskNotSet,
  'assignment_id': const IdConverter().toJson(instance.assignmentId),
  'state': _$ParticipantScoreStateEnumMap[instance.state]!,
  'is_next_to_score': instance.isNextToScore,
  'entered_by': instance.enteredBy,
  'entered_at': instance.enteredAt?.toIso8601String(),
  'score_revision': instance.scoreRevision,
  'replaced_by_re_flight': instance.replacedByReFlight,
  're_flights': instance.reFlights,
  'round_score': instance.roundScore,
  'round_score_indicator':
      _$ParticipantRoundIndicatorEnumMap[instance.roundScoreIndicator],
  'round_score_preliminary': instance.roundScorePreliminary,
};

const _$ParticipantRoundIndicatorEnumMap = {
  ParticipantRoundIndicator.claimed: 'claimed',
  ParticipantRoundIndicator.improved: 'improved',
};

ParticipantOverviewDto _$ParticipantOverviewDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ParticipantOverviewDto', json, ($checkedConvert) {
  final val = ParticipantOverviewDto(
    contest: $checkedConvert(
      'contest',
      (v) => ParticipantContestDto.fromJson(v as Map<String, dynamic>),
    ),
    participant: $checkedConvert(
      'participant',
      (v) => ParticipantLinkDto.fromJson(v as Map<String, dynamic>),
    ),
    matrixRevision: $checkedConvert(
      'matrix_revision',
      (v) => (v as num).toInt(),
    ),
    access: $checkedConvert(
      'access',
      (v) => ParticipantAccessDto.fromJson(v as Map<String, dynamic>),
    ),
    rounds: $checkedConvert(
      'rounds',
      (v) => (v as List<dynamic>)
          .map((e) => ParticipantRoundDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
}, fieldKeyMap: const {'matrixRevision': 'matrix_revision'});

Map<String, dynamic> _$ParticipantOverviewDtoToJson(
  ParticipantOverviewDto instance,
) => <String, dynamic>{
  'contest': instance.contest,
  'participant': instance.participant,
  'matrix_revision': instance.matrixRevision,
  'access': instance.access,
  'rounds': instance.rounds,
};

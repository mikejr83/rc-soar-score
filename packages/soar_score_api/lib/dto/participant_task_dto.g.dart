// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'participant_task_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ParticipantTaskDto _$ParticipantTaskDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ParticipantTaskDto',
      json,
      ($checkedConvert) {
        final val = ParticipantTaskDto(
          code: $checkedConvert('code', (v) => v as String),
          name: $checkedConvert('name', (v) => v as String),
          workingTimeSeconds: $checkedConvert(
            'working_time_seconds',
            (v) => (v as num?)?.toInt(),
          ),
          attemptCount: $checkedConvert(
            'attempt_count',
            (v) => (v as num).toInt(),
          ),
          attemptMaxSeconds: $checkedConvert(
            'attempt_max_seconds',
            (v) =>
                (v as List<dynamic>?)?.map((e) => (e as num).toInt()).toList(),
          ),
          selection: $checkedConvert(
            'selection',
            (v) => $enumDecodeNullable(
              _$F3kSelectionEnumMap,
              v,
              unknownValue: JsonKey.nullForUndefinedEnumValue,
            ),
          ),
        );
        return val;
      },
      fieldKeyMap: const {
        'workingTimeSeconds': 'working_time_seconds',
        'attemptCount': 'attempt_count',
        'attemptMaxSeconds': 'attempt_max_seconds',
      },
    );

Map<String, dynamic> _$ParticipantTaskDtoToJson(ParticipantTaskDto instance) =>
    <String, dynamic>{
      'code': instance.code,
      'name': instance.name,
      'working_time_seconds': instance.workingTimeSeconds,
      'attempt_count': instance.attemptCount,
      'attempt_max_seconds': instance.attemptMaxSeconds,
      'selection': _$F3kSelectionEnumMap[instance.selection],
    };

const _$F3kSelectionEnumMap = {
  F3kSelection.last: 'last',
  F3kSelection.longest: 'longest',
  F3kSelection.all: 'all',
  F3kSelection.targets: 'targets',
};

ParticipantAttemptDto _$ParticipantAttemptDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'ParticipantAttemptDto',
  json,
  ($checkedConvert) {
    final val = ParticipantAttemptDto(
      number: $checkedConvert('number', (v) => (v as num).toInt()),
      enteredSeconds: $checkedConvert('entered_seconds', (v) => v as num),
      countedSeconds: $checkedConvert('counted_seconds', (v) => v as num),
    );
    return val;
  },
  fieldKeyMap: const {
    'enteredSeconds': 'entered_seconds',
    'countedSeconds': 'counted_seconds',
  },
);

Map<String, dynamic> _$ParticipantAttemptDtoToJson(
  ParticipantAttemptDto instance,
) => <String, dynamic>{
  'number': instance.number,
  'entered_seconds': instance.enteredSeconds,
  'counted_seconds': instance.countedSeconds,
};

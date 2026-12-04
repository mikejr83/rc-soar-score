// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_random_draw_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RandomDrawEntryDto _$RandomDrawEntryDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'RandomDrawEntryDto',
      json,
      ($checkedConvert) {
        final val = RandomDrawEntryDto(
          participationId: $checkedConvert(
            'participation_id',
            (v) => const IdConverter().fromJson(v as String),
          ),
          choice: $checkedConvert(
            'choice',
            (v) => $enumDecode(_$ReFlightDrawChoiceEnumMap, v),
          ),
          drawPosition: $checkedConvert(
            'draw_position',
            (v) => (v as num?)?.toInt(),
          ),
        );
        return val;
      },
      fieldKeyMap: const {
        'participationId': 'participation_id',
        'drawPosition': 'draw_position',
      },
    );

Map<String, dynamic> _$RandomDrawEntryDtoToJson(RandomDrawEntryDto instance) =>
    <String, dynamic>{
      'participation_id': const IdConverter().toJson(instance.participationId),
      'choice': _$ReFlightDrawChoiceEnumMap[instance.choice]!,
      'draw_position': instance.drawPosition,
    };

const _$ReFlightDrawChoiceEnumMap = {
  ReFlightDrawChoice.granted: 'granted',
  ReFlightDrawChoice.accepts: 'accepts',
  ReFlightDrawChoice.declines: 'declines',
};

RandomDrawCallDto _$RandomDrawCallDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RandomDrawCallDto', json, ($checkedConvert) {
      final val = RandomDrawCallDto(
        position: $checkedConvert('position', (v) => (v as num).toInt()),
        participationId: $checkedConvert(
          'participation_id',
          (v) => const IdConverter().fromJson(v as String),
        ),
        listed: $checkedConvert(
          'listed',
          (v) => (v as List<dynamic>)
              .map((e) => const IdConverter().fromJson(e as String))
              .toList(),
        ),
        counted: $checkedConvert(
          'counted',
          (v) => (v as List<dynamic>)
              .map((e) => const IdConverter().fromJson(e as String))
              .toList(),
        ),
      );
      return val;
    }, fieldKeyMap: const {'participationId': 'participation_id'});

Map<String, dynamic> _$RandomDrawCallDtoToJson(RandomDrawCallDto instance) =>
    <String, dynamic>{
      'position': instance.position,
      'participation_id': const IdConverter().toJson(instance.participationId),
      'listed': instance.listed.map(const IdConverter().toJson).toList(),
      'counted': instance.counted.map(const IdConverter().toJson).toList(),
    };

CreateRandomDrawRequest _$CreateRandomDrawRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'CreateRandomDrawRequest',
  json,
  ($checkedConvert) {
    final val = CreateRandomDrawRequest(
      id: $checkedConvert(
        'id',
        (v) => const IdConverter().fromJson(v as String),
      ),
      roundId: $checkedConvert(
        'round_id',
        (v) => const IdConverter().fromJson(v as String),
      ),
      entries: $checkedConvert(
        'entries',
        (v) => (v as List<dynamic>)
            .map((e) => RandomDrawEntryDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
      seed: $checkedConvert('seed', (v) => (v as num).toInt()),
      requestedGroupSize: $checkedConvert(
        'requested_group_size',
        (v) => (v as num).toInt(),
      ),
      reason: $checkedConvert('reason', (v) => v as String),
      draws: $checkedConvert(
        'draws',
        (v) =>
            (v as List<dynamic>?)
                ?.map(
                  (e) => RandomDrawCallDto.fromJson(e as Map<String, dynamic>),
                )
                .toList() ??
            const [],
      ),
      sizeExceptionConfirmed: $checkedConvert(
        'size_exception_confirmed',
        (v) => v as bool? ?? false,
      ),
      deviationAcknowledged: $checkedConvert(
        'deviation_acknowledged',
        (v) => v as bool? ?? false,
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'roundId': 'round_id',
    'requestedGroupSize': 'requested_group_size',
    'sizeExceptionConfirmed': 'size_exception_confirmed',
    'deviationAcknowledged': 'deviation_acknowledged',
  },
);

Map<String, dynamic> _$CreateRandomDrawRequestToJson(
  CreateRandomDrawRequest instance,
) => <String, dynamic>{
  'id': const IdConverter().toJson(instance.id),
  'round_id': const IdConverter().toJson(instance.roundId),
  'entries': instance.entries.map((e) => e.toJson()).toList(),
  'draws': instance.draws.map((e) => e.toJson()).toList(),
  'seed': instance.seed,
  'requested_group_size': instance.requestedGroupSize,
  'reason': instance.reason,
  'size_exception_confirmed': instance.sizeExceptionConfirmed,
  'deviation_acknowledged': instance.deviationAcknowledged,
};

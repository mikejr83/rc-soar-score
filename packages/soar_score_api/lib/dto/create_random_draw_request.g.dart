// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'create_random_draw_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RandomDrawActionDto _$RandomDrawActionDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RandomDrawActionDto', json, ($checkedConvert) {
      final val = RandomDrawActionDto(
        action: $checkedConvert(
          'action',
          (v) => $enumDecode(_$ReFlightDrawActionKindEnumMap, v),
        ),
        participationId: $checkedConvert(
          'participation_id',
          (v) => const IdConverter().fromJson(v as String),
        ),
        choice: $checkedConvert(
          'choice',
          (v) => $enumDecodeNullable(_$ReFlightDrawChoiceEnumMap, v),
        ),
      );
      return val;
    }, fieldKeyMap: const {'participationId': 'participation_id'});

Map<String, dynamic> _$RandomDrawActionDtoToJson(
  RandomDrawActionDto instance,
) => <String, dynamic>{
  'action': _$ReFlightDrawActionKindEnumMap[instance.action]!,
  'participation_id': const IdConverter().toJson(instance.participationId),
  'choice': _$ReFlightDrawChoiceEnumMap[instance.choice],
};

const _$ReFlightDrawActionKindEnumMap = {
  ReFlightDrawActionKind.added: 'added',
  ReFlightDrawActionKind.drawn: 'drawn',
  ReFlightDrawActionKind.chose: 'chose',
  ReFlightDrawActionKind.removed: 'removed',
};

const _$ReFlightDrawChoiceEnumMap = {
  ReFlightDrawChoice.granted: 'granted',
  ReFlightDrawChoice.accepts: 'accepts',
  ReFlightDrawChoice.declines: 'declines',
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
      history: $checkedConvert(
        'history',
        (v) => (v as List<dynamic>)
            .map((e) => RandomDrawActionDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
      seed: $checkedConvert('seed', (v) => (v as num).toInt()),
      requestedGroupSize: $checkedConvert(
        'requested_group_size',
        (v) => (v as num).toInt(),
      ),
      reason: $checkedConvert('reason', (v) => v as String),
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
  'history': instance.history.map((e) => e.toJson()).toList(),
  'seed': instance.seed,
  'requested_group_size': instance.requestedGroupSize,
  'reason': instance.reason,
  'size_exception_confirmed': instance.sizeExceptionConfirmed,
  'deviation_acknowledged': instance.deviationAcknowledged,
};

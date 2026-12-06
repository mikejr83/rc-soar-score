// GENERATED CODE - DO NOT MODIFY BY HAND

part of 're_flight_move_target_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReFlightMoveTargetView _$ReFlightMoveTargetViewFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ReFlightMoveTargetView', json, ($checkedConvert) {
  final val = ReFlightMoveTargetView(
    group: $checkedConvert('group', (v) => (v as num).toInt()),
    fit: $checkedConvert(
      'fit',
      (v) => $enumDecode(_$ReFlightMoveFitEnumMap, v),
    ),
    pilots: $checkedConvert('pilots', (v) => (v as num).toInt()),
    capacity: $checkedConvert('capacity', (v) => (v as num).toInt()),
    code: $checkedConvert('code', (v) => v as String?),
    freeLanes: $checkedConvert(
      'free_lanes',
      (v) => (v as List<dynamic>?)?.map((e) => (e as num).toInt()).toList(),
    ),
  );
  return val;
}, fieldKeyMap: const {'freeLanes': 'free_lanes'});

Map<String, dynamic> _$ReFlightMoveTargetViewToJson(
  ReFlightMoveTargetView instance,
) => <String, dynamic>{
  'group': instance.group,
  'fit': _$ReFlightMoveFitEnumMap[instance.fit]!,
  'code': instance.code,
  'pilots': instance.pilots,
  'capacity': instance.capacity,
  'free_lanes': instance.freeLanes,
};

const _$ReFlightMoveFitEnumMap = {
  ReFlightMoveFit.open: 'open',
  ReFlightMoveFit.notIdeal: 'notIdeal',
  ReFlightMoveFit.blocked: 'blocked',
};

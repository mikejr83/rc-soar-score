// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'move_re_flight_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MoveReFlightRequest _$MoveReFlightRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'MoveReFlightRequest',
      json,
      ($checkedConvert) {
        final val = MoveReFlightRequest(
          id: $checkedConvert(
            'id',
            (v) => const IdConverter().fromJson(v as String),
          ),
          sourceAssignmentId: $checkedConvert(
            'source_assignment_id',
            (v) => const IdConverter().fromJson(v as String),
          ),
          targetGroup: $checkedConvert(
            'target_group',
            (v) => (v as num).toInt(),
          ),
          reason: $checkedConvert('reason', (v) => v as String),
          lane: $checkedConvert('lane', (v) => (v as num?)?.toInt()),
          allowNotIdeal: $checkedConvert(
            'allow_not_ideal',
            (v) => v as bool? ?? false,
          ),
        );
        return val;
      },
      fieldKeyMap: const {
        'sourceAssignmentId': 'source_assignment_id',
        'targetGroup': 'target_group',
        'allowNotIdeal': 'allow_not_ideal',
      },
    );

Map<String, dynamic> _$MoveReFlightRequestToJson(
  MoveReFlightRequest instance,
) => <String, dynamic>{
  'id': const IdConverter().toJson(instance.id),
  'source_assignment_id': const IdConverter().toJson(
    instance.sourceAssignmentId,
  ),
  'target_group': instance.targetGroup,
  'reason': instance.reason,
  'lane': instance.lane,
  'allow_not_ideal': instance.allowNotIdeal,
};

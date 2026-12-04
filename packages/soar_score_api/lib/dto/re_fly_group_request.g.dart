// GENERATED CODE - DO NOT MODIFY BY HAND

part of 're_fly_group_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReFlyGroupRequest _$ReFlyGroupRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ReFlyGroupRequest',
      json,
      ($checkedConvert) {
        final val = ReFlyGroupRequest(
          id: $checkedConvert(
            'id',
            (v) => const IdConverter().fromJson(v as String),
          ),
          roundId: $checkedConvert(
            'round_id',
            (v) => const IdConverter().fromJson(v as String),
          ),
          group: $checkedConvert('group', (v) => (v as num).toInt()),
          awardedParticipationIds: $checkedConvert(
            'awarded_participation_ids',
            (v) => (v as List<dynamic>)
                .map((e) => const IdConverter().fromJson(e as String))
                .toList(),
          ),
          reason: $checkedConvert('reason', (v) => v as String),
          deviationAcknowledged: $checkedConvert(
            'deviation_acknowledged',
            (v) => v as bool? ?? false,
          ),
        );
        return val;
      },
      fieldKeyMap: const {
        'roundId': 'round_id',
        'awardedParticipationIds': 'awarded_participation_ids',
        'deviationAcknowledged': 'deviation_acknowledged',
      },
    );

Map<String, dynamic> _$ReFlyGroupRequestToJson(ReFlyGroupRequest instance) =>
    <String, dynamic>{
      'id': const IdConverter().toJson(instance.id),
      'round_id': const IdConverter().toJson(instance.roundId),
      'group': instance.group,
      'awarded_participation_ids': instance.awardedParticipationIds
          .map(const IdConverter().toJson)
          .toList(),
      'reason': instance.reason,
      'deviation_acknowledged': instance.deviationAcknowledged,
    };

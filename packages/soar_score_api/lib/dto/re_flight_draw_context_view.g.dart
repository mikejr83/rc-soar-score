// GENERATED CODE - DO NOT MODIFY BY HAND

part of 're_flight_draw_context_view.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReFlightDrawPilotView _$ReFlightDrawPilotViewFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'ReFlightDrawPilotView',
  json,
  ($checkedConvert) {
    final val = ReFlightDrawPilotView(
      participationId: $checkedConvert(
        'participation_id',
        (v) => const IdConverter().fromJson(v as String),
      ),
      group: $checkedConvert('group', (v) => (v as num?)?.toInt()),
      teamId: $checkedConvert(
        'team_id',
        (v) => _$JsonConverterFromJson<String, Id>(
          v,
          const IdConverter().fromJson,
        ),
      ),
      exclusion: $checkedConvert(
        'exclusion',
        (v) => $enumDecodeNullable(_$ExcludedReasonEnumMap, v),
      ),
      claimBlock: $checkedConvert('claim_block', (v) => v as String?),
      reFlightId: $checkedConvert(
        're_flight_id',
        (v) => _$JsonConverterFromJson<String, Id>(
          v,
          const IdConverter().fromJson,
        ),
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'participationId': 'participation_id',
    'teamId': 'team_id',
    'claimBlock': 'claim_block',
    'reFlightId': 're_flight_id',
  },
);

Map<String, dynamic> _$ReFlightDrawPilotViewToJson(
  ReFlightDrawPilotView instance,
) => <String, dynamic>{
  'participation_id': const IdConverter().toJson(instance.participationId),
  'group': instance.group,
  'team_id': _$JsonConverterToJson<String, Id>(
    instance.teamId,
    const IdConverter().toJson,
  ),
  'exclusion': _$ExcludedReasonEnumMap[instance.exclusion],
  'claim_block': instance.claimBlock,
  're_flight_id': _$JsonConverterToJson<String, Id>(
    instance.reFlightId,
    const IdConverter().toJson,
  ),
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

const _$ExcludedReasonEnumMap = {
  ExcludedReason.sameTeam: 'SameTeam',
  ExcludedReason.retired: 'Retired',
  ExcludedReason.notEligible: 'NotEligible',
  ExcludedReason.directorExcluded: 'DirectorExcluded',
  ExcludedReason.declined: 'Declined',
};

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);

ReFlightDrawContextView _$ReFlightDrawContextViewFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'ReFlightDrawContextView',
  json,
  ($checkedConvert) {
    final val = ReFlightDrawContextView(
      recommendedSize: $checkedConvert(
        'recommended_size',
        (v) => (v as num).toInt(),
      ),
      maximumSize: $checkedConvert('maximum_size', (v) => (v as num).toInt()),
      pilots: $checkedConvert(
        'pilots',
        (v) => (v as List<dynamic>)
            .map(
              (e) => ReFlightDrawPilotView.fromJson(e as Map<String, dynamic>),
            )
            .toList(),
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'recommendedSize': 'recommended_size',
    'maximumSize': 'maximum_size',
  },
);

Map<String, dynamic> _$ReFlightDrawContextViewToJson(
  ReFlightDrawContextView instance,
) => <String, dynamic>{
  'recommended_size': instance.recommendedSize,
  'maximum_size': instance.maximumSize,
  'pilots': instance.pilots.map((e) => e.toJson()).toList(),
};

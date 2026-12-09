// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'participant_retirement_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RetireParticipantRequest _$RetireParticipantRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('RetireParticipantRequest', json, ($checkedConvert) {
  final val = RetireParticipantRequest(
    clientMutationId: $checkedConvert('client_mutation_id', (v) => v as String),
  );
  return val;
}, fieldKeyMap: const {'clientMutationId': 'client_mutation_id'});

Map<String, dynamic> _$RetireParticipantRequestToJson(
  RetireParticipantRequest instance,
) => <String, dynamic>{'client_mutation_id': instance.clientMutationId};

ParticipantRetirementDto _$ParticipantRetirementDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'ParticipantRetirementDto',
  json,
  ($checkedConvert) {
    final val = ParticipantRetirementDto(
      retirementRound: $checkedConvert(
        'retirement_round',
        (v) => (v as num).toInt(),
      ),
      retired: $checkedConvert('retired', (v) => v as bool),
      changed: $checkedConvert('changed', (v) => v as bool),
      roundCount: $checkedConvert('round_count', (v) => (v as num).toInt()),
      lastEntryRound: $checkedConvert(
        'last_entry_round',
        (v) => (v as num?)?.toInt(),
      ),
      unavailable: $checkedConvert('unavailable', (v) => v as String?),
      recalculationWarning: $checkedConvert(
        'recalculation_warning',
        (v) => v as String?,
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'retirementRound': 'retirement_round',
    'roundCount': 'round_count',
    'lastEntryRound': 'last_entry_round',
    'recalculationWarning': 'recalculation_warning',
  },
);

Map<String, dynamic> _$ParticipantRetirementDtoToJson(
  ParticipantRetirementDto instance,
) => <String, dynamic>{
  'retirement_round': instance.retirementRound,
  'retired': instance.retired,
  'changed': instance.changed,
  'last_entry_round': instance.lastEntryRound,
  'round_count': instance.roundCount,
  'unavailable': instance.unavailable,
  'recalculation_warning': instance.recalculationWarning,
};

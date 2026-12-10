// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'import_pilots_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ImportPilotsRequest _$ImportPilotsRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ImportPilotsRequest', json, ($checkedConvert) {
      final val = ImportPilotsRequest(
        selections: $checkedConvert(
          'selections',
          (v) => (v as List<dynamic>)
              .map(
                (e) => ImportPilotSelection.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
        reviewedRevisions: $checkedConvert(
          'reviewed_revisions',
          (v) => Map<String, int>.from(v as Map),
        ),
      );
      return val;
    }, fieldKeyMap: const {'reviewedRevisions': 'reviewed_revisions'});

Map<String, dynamic> _$ImportPilotsRequestToJson(
  ImportPilotsRequest instance,
) => <String, dynamic>{
  'selections': instance.selections.map((e) => e.toJson()).toList(),
  'reviewed_revisions': instance.reviewedRevisions,
};

ImportPilotSelection _$ImportPilotSelectionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'ImportPilotSelection',
  json,
  ($checkedConvert) {
    final val = ImportPilotSelection(
      choice: $checkedConvert('choice', (v) => v as String),
      pilot: $checkedConvert(
        'pilot',
        (v) => ImportedPilot.fromJson(v as Map<String, dynamic>),
      ),
      newProfileId: $checkedConvert(
        'new_profile_id',
        (v) => _$JsonConverterFromJson<String, Id>(
          v,
          const IdConverter().fromJson,
        ),
      ),
      targetProfileId: $checkedConvert(
        'target_profile_id',
        (v) => _$JsonConverterFromJson<String, Id>(
          v,
          const IdConverter().fromJson,
        ),
      ),
      expectedRevision: $checkedConvert(
        'expected_revision',
        (v) => (v as num?)?.toInt(),
      ),
      keepRegistrationNumbers: $checkedConvert(
        'keep_registration_numbers',
        (v) => v as bool? ?? false,
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'newProfileId': 'new_profile_id',
    'targetProfileId': 'target_profile_id',
    'expectedRevision': 'expected_revision',
    'keepRegistrationNumbers': 'keep_registration_numbers',
  },
);

Map<String, dynamic> _$ImportPilotSelectionToJson(
  ImportPilotSelection instance,
) => <String, dynamic>{
  'choice': instance.choice,
  'new_profile_id': _$JsonConverterToJson<String, Id>(
    instance.newProfileId,
    const IdConverter().toJson,
  ),
  'target_profile_id': _$JsonConverterToJson<String, Id>(
    instance.targetProfileId,
    const IdConverter().toJson,
  ),
  'expected_revision': instance.expectedRevision,
  'keep_registration_numbers': instance.keepRegistrationNumbers,
  'pilot': instance.pilot.toJson(),
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);

ImportedPilot _$ImportedPilotFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'ImportedPilot',
      json,
      ($checkedConvert) {
        final val = ImportedPilot(
          firstName: $checkedConvert('first_name', (v) => v as String),
          lastName: $checkedConvert('last_name', (v) => v as String),
          email: $checkedConvert('email', (v) => v as String?),
          faiNumber: $checkedConvert('fai_number', (v) => v as String?),
          nationalOrgId: $checkedConvert(
            'national_org_id',
            (v) => v as String?,
          ),
          club: $checkedConvert('club', (v) => v as String?),
          city: $checkedConvert('city', (v) => v as String?),
          state: $checkedConvert('state', (v) => v as String?),
          country: $checkedConvert('country', (v) => v as String?),
        );
        return val;
      },
      fieldKeyMap: const {
        'firstName': 'first_name',
        'lastName': 'last_name',
        'faiNumber': 'fai_number',
        'nationalOrgId': 'national_org_id',
      },
    );

Map<String, dynamic> _$ImportedPilotToJson(ImportedPilot instance) =>
    <String, dynamic>{
      'first_name': instance.firstName,
      'last_name': instance.lastName,
      'email': instance.email,
      'fai_number': instance.faiNumber,
      'national_org_id': instance.nationalOrgId,
      'club': instance.club,
      'city': instance.city,
      'state': instance.state,
      'country': instance.country,
    };

ImportPilotsResponse _$ImportPilotsResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ImportPilotsResponse', json, ($checkedConvert) {
  final val = ImportPilotsResponse(
    added: $checkedConvert(
      'added',
      (v) => (v as List<dynamic>)
          .map((e) => ParticipantProfile.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    updated: $checkedConvert(
      'updated',
      (v) => (v as List<dynamic>)
          .map((e) => ParticipantProfile.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    unchanged: $checkedConvert('unchanged', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$ImportPilotsResponseToJson(
  ImportPilotsResponse instance,
) => <String, dynamic>{
  'added': instance.added.map((e) => e.toJson()).toList(),
  'updated': instance.updated.map((e) => e.toJson()).toList(),
  'unchanged': instance.unchanged,
};

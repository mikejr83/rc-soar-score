// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_first_upload_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SyncFirstUploadRequest _$SyncFirstUploadRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'SyncFirstUploadRequest',
  json,
  ($checkedConvert) {
    final val = SyncFirstUploadRequest(
      protocolVersion: $checkedConvert(
        'protocol_version',
        (v) => (v as num).toInt(),
      ),
      schemaVersion: $checkedConvert(
        'schema_version',
        (v) => (v as num).toInt(),
      ),
      installationId: $checkedConvert(
        'installation_id',
        (v) => const IdConverter().fromJson(v as String),
      ),
      contestId: $checkedConvert(
        'contest_id',
        (v) => const IdConverter().fromJson(v as String),
      ),
      mutations: $checkedConvert(
        'mutations',
        (v) => (v as List<dynamic>)
            .map((e) => SyncMutationDto.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'protocolVersion': 'protocol_version',
    'schemaVersion': 'schema_version',
    'installationId': 'installation_id',
    'contestId': 'contest_id',
  },
);

Map<String, dynamic> _$SyncFirstUploadRequestToJson(
  SyncFirstUploadRequest instance,
) => <String, dynamic>{
  'protocol_version': instance.protocolVersion,
  'schema_version': instance.schemaVersion,
  'installation_id': const IdConverter().toJson(instance.installationId),
  'contest_id': const IdConverter().toJson(instance.contestId),
  'mutations': instance.mutations.map((e) => e.toJson()).toList(),
};

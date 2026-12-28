// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_first_upload_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SyncFirstUploadResponse _$SyncFirstUploadResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'SyncFirstUploadResponse',
  json,
  ($checkedConvert) {
    final val = SyncFirstUploadResponse(
      protocolVersion: $checkedConvert(
        'protocol_version',
        (v) => (v as num).toInt(),
      ),
      results: $checkedConvert(
        'results',
        (v) => (v as List<dynamic>)
            .map((e) => SyncMutationResult.fromJson(e as Map<String, dynamic>))
            .toList(),
      ),
      acknowledgedSequence: $checkedConvert(
        'acknowledged_sequence',
        (v) => (v as num).toInt(),
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'protocolVersion': 'protocol_version',
    'acknowledgedSequence': 'acknowledged_sequence',
  },
);

Map<String, dynamic> _$SyncFirstUploadResponseToJson(
  SyncFirstUploadResponse instance,
) => <String, dynamic>{
  'protocol_version': instance.protocolVersion,
  'results': instance.results.map((e) => e.toJson()).toList(),
  'acknowledged_sequence': instance.acknowledgedSequence,
};

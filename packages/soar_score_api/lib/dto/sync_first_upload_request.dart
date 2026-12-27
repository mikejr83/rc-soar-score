import 'package:json_annotation/json_annotation.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'sync_mutation_dto.dart';

part 'sync_first_upload_request.g.dart';

/// Body of `POST /api/v1/sync/first-upload`: a contest the service has never
/// seen, as the changes that made it, stored in one transaction or not at all.
///
/// [mutations] are everything the installation did to the contest, in
/// dependency order. The limits are those of an exchange.
@JsonSerializable(
  checked: true,
  explicitToJson: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
@IdConverter()
class SyncFirstUploadRequest {
  const SyncFirstUploadRequest({
    required this.protocolVersion,
    required this.schemaVersion,
    required this.installationId,
    required this.contestId,
    required this.mutations,
  });

  factory SyncFirstUploadRequest.fromJson(Map<String, dynamic> json) =>
      _$SyncFirstUploadRequestFromJson(json);

  final int protocolVersion;
  final int schemaVersion;
  final Id installationId;
  final Id contestId;
  final List<SyncMutationDto> mutations;

  Map<String, dynamic> toJson() => _$SyncFirstUploadRequestToJson(this);
}

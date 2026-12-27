import 'package:json_annotation/json_annotation.dart';

import 'sync_mutation_result.dart';

part 'sync_first_upload_response.g.dart';

/// Response of `POST /api/v1/sync/first-upload`: the contest is stored.
///
/// [results] holds the accepted mutations with their sequences. The answer to
/// a repeat leaves out mutations the stored upload did not carry: they are
/// still unsent.
@JsonSerializable(
  checked: true,
  explicitToJson: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class SyncFirstUploadResponse {
  const SyncFirstUploadResponse({
    required this.protocolVersion,
    required this.results,
    required this.acknowledgedSequence,
  });

  factory SyncFirstUploadResponse.fromJson(Map<String, dynamic> json) =>
      _$SyncFirstUploadResponseFromJson(json);

  final int protocolVersion;
  final List<SyncMutationResult> results;

  /// The installation holds every change of the contest up to here; its next
  /// pull starts after it.
  final int acknowledgedSequence;

  Map<String, dynamic> toJson() => _$SyncFirstUploadResponseToJson(this);
}

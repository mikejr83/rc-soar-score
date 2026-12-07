import '../../enums/authority.dart';
import '../../models/id.dart';

/// One unsent mutation of an exchange, as the service receives it.
class SyncMutation {
  const SyncMutation({
    required this.id,
    required this.clientMutationId,
    required this.entityType,
    required this.entityId,
    required this.authority,
    required this.clientTime,
    required this.payload,
    this.baseRevision,
    this.dependsOnMutationId,
    this.aggregateId,
  });

  final Id id;
  final String clientMutationId;
  final String entityType;
  final Id entityId;
  final int? baseRevision;
  final Authority authority;
  final DateTime clientTime;
  final Id? dependsOnMutationId;

  /// The operation this mutation belongs to. The mutations of one request
  /// that share it are decided together: all accepted or none, and they
  /// reach other installations as one aggregate.
  final Id? aggregateId;

  /// A `VersionedPayload` as JSON.
  final Map<String, Object?> payload;
}

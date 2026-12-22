import '../../errors/sync_refusal.dart';
import '../../sync/client_version.dart';
import '../../sync/sync_protocol.dart';

/// The protocol and schema ranges the service accepts, and the check that
/// runs before anything else in a sync request.
class SyncVersions {
  const SyncVersions({
    required this.minSchemaVersion,
    required this.maxSchemaVersion,
    this.minClientVersion,
    this.latestClientVersion,
  });

  /// A service that accepts one [schemaVersion] only (tests; production uses
  /// [SyncVersions.supported]).
  const SyncVersions.exactly(
    int schemaVersion, {
    this.minClientVersion,
    this.latestClientVersion,
  }) : minSchemaVersion = schemaVersion,
       maxSchemaVersion = schemaVersion;

  /// A service whose database is at [schemaVersion] accepts every schema from
  /// [SyncProtocol.minSchemaVersion] up to it. This is the production wiring;
  /// a schema below the floor is told to update, one above [schemaVersion] to
  /// wait.
  SyncVersions.supported(
    int schemaVersion, {
    this.minClientVersion,
    this.latestClientVersion,
  }) : minSchemaVersion = schemaVersion < SyncProtocol.minSchemaVersion
           ? schemaVersion
           : SyncProtocol.minSchemaVersion,
       maxSchemaVersion = schemaVersion;

  final int minSchemaVersion;
  final int maxSchemaVersion;

  /// The oldest app release (`major.minor.patch`) that may use the service,
  /// or null for no limit. Lets an operator force an update without a schema
  /// change; set from the server's `MIN_CLIENT_VERSION`.
  final String? minClientVersion;

  /// The newest app release, reported so a compatible client can offer the
  /// update. Informational only; set from `LATEST_CLIENT_VERSION`.
  final String? latestClientVersion;

  int get protocolVersion => SyncProtocol.protocolVersion;
  int get minProtocolVersion => SyncProtocol.minProtocolVersion;

  /// Refuses a client outside the supported range, before any mutation is
  /// looked at.
  ///
  /// A protocol outside the range and a schema below the minimum answer
  /// `426` (update the app); a schema above the maximum answers `409`
  /// (the service is older than the app; update later).
  void require({required int protocolVersion, required int schemaVersion}) {
    if (protocolVersion < minProtocolVersion ||
        protocolVersion > this.protocolVersion) {
      throw SyncRefusal(
        'unsupported_protocol_version',
        426,
        'Protocol version $protocolVersion is not supported; this service '
            'speaks $minProtocolVersion to ${this.protocolVersion}. Update '
            'the app.',
      );
    }
    if (schemaVersion < minSchemaVersion) {
      throw SyncRefusal(
        'schema_too_old',
        426,
        'Schema version $schemaVersion is too old; the minimum is '
            '$minSchemaVersion. Update the app.',
      );
    }
    if (schemaVersion > maxSchemaVersion) {
      throw SyncRefusal(
        'unsupported_protocol_version',
        409,
        'Schema version $schemaVersion is newer than this service supports '
            '($maxSchemaVersion). Try again after the service is updated.',
      );
    }
  }

  /// Refuses a request from an app older than [minClientVersion].
  ///
  /// [clientVersion] is the `X-Client-Version` header. A client that sends
  /// none (the web apps, which are deployed with the service) or one that
  /// cannot be read is never refused.
  void requireClient(String? clientVersion) {
    final minimum = ClientVersion.tryParse(minClientVersion);
    final client = ClientVersion.tryParse(clientVersion);
    if (minimum == null || client == null || !(client < minimum)) return;
    throw SyncRefusal(
      'client_too_old',
      426,
      'App version $client is too old; the minimum is $minimum. Update the '
          'app.',
    );
  }
}

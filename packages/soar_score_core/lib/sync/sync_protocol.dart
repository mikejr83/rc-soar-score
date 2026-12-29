/// Version numbers of the sync protocol, specified in
/// `plan/architecture-requirements/sync-protocol.md`.
abstract final class SyncProtocol {
  /// The protocol version this build speaks.
  static const int protocolVersion = 1;

  /// The oldest protocol version this build still accepts.
  static const int minProtocolVersion = 1;

  /// The oldest database schema version a client may report and still sync.
  ///
  /// The service accepts every schema from here up to its own, so a schema
  /// bump that changes no synced payload (a local-only column, an index) locks
  /// nobody out. Raise this, together with a release note, only when a release
  /// changes what is synced in a way an older client cannot read or write:
  /// new required fields, entity types or enum values it would reject, or a
  /// changed rule it relies on. `sync_payload_contract_test.dart` fails when
  /// the synced payloads change without this being looked at. Schema 8 added
  /// the discipline type `F5L`, which an older client cannot read. Schema 9 is
  /// F3K, which an older client can read but not score, so 9 is the floor.
  /// See docs/releasing.md.
  static const int minSchemaVersion = 9;

  /// The change count of one page of a pulled stream, unless the service
  /// lowers it.
  static const int defaultPageSize = 500;
}

/// The optional operations a service lists in `GET /sync/info`.
abstract final class SyncCapabilities {
  /// Adopts a stored participant submission as the official score, guarded by
  /// its source and score revision (version 1).
  static const String promoteScore = 'promote_score';

  /// Clears an entered score on a synchronized installation: the service
  /// resets the assignment in place, retaining attempts and official versions,
  /// guarded by its score revision (version 1).
  static const String discardScore = 'discard_score';

  /// Stores a contest the service has never seen, with its whole history, in
  /// one transaction: `POST /sync/first-upload` (version 1).
  static const String firstUpload = 'first_upload';
}

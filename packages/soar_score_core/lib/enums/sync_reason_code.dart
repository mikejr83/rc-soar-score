/// Why the service rejected, conflicted or skipped a mutation, or refused a
/// sync request.
///
/// The single list shared by server and client, specified in
/// `plan/architecture-requirements/sync-protocol.md`. [code] is the exact
/// text on the wire and in `MutationRecord.reasonCode`.
enum SyncReasonCode {
  staleBase('stale_base'),
  configRevisionConflict('config_revision_conflict'),
  inactiveInstallation('inactive_installation'),
  unknownMatrixRevision('unknown_matrix_revision'),
  unknownFlightGroup('unknown_flight_group'),
  entityDeleted('entity_deleted'),
  uniqueViolation('unique_violation'),
  locked('locked'),
  unauthorized('unauthorized'),
  directorOverParticipant('director_over_participant'),
  notLinkManager('not_link_manager'),
  scoredAssignment('scored_assignment'),
  dependencyFailed('dependency_failed'),
  unsupportedProtocolVersion('unsupported_protocol_version'),
  schemaTooOld('schema_too_old'),
  clientTooOld('client_too_old'),
  reclaimRequiresSync('reclaim_requires_sync'),
  contestExists('contest_exists'),
  invalidPayload('invalid_payload'),
  payloadTooLarge('payload_too_large'),
  staleSource('stale_source'),
  unsupportedOperation('unsupported_operation'),
  operationMismatch('operation_mismatch'),
  pilotLimitReached('pilot_limit_reached'),
  firstUploadRefused('first_upload_refused'),
  firstUploadNotApplicable('first_upload_not_applicable');

  const SyncReasonCode(this.code);

  /// The text sent on the wire and stored with a mutation.
  final String code;

  /// Whether the director can do something about a refusal with this code
  /// (reactivate the installation, unlock a score, wait for the data the
  /// change depends on, update the app), so it counts as needing attention.
  /// A final refusal can never succeed however often it is looked at; the
  /// sync page keeps it visible but does not count it (#499).
  bool get isActionable => switch (this) {
    staleBase ||
    configRevisionConflict ||
    inactiveInstallation ||
    unknownMatrixRevision ||
    unknownFlightGroup ||
    locked ||
    reclaimRequiresSync ||
    unsupportedProtocolVersion ||
    schemaTooOld ||
    clientTooOld ||
    staleSource ||
    pilotLimitReached ||
    firstUploadRefused => true,
    entityDeleted ||
    uniqueViolation ||
    unauthorized ||
    directorOverParticipant ||
    notLinkManager ||
    scoredAssignment ||
    dependencyFailed ||
    contestExists ||
    invalidPayload ||
    payloadTooLarge ||
    unsupportedOperation ||
    operationMismatch ||
    firstUploadNotApplicable => false,
  };

  /// Whether a refusal with the wire [code] needs the director's attention.
  /// A code this build does not know (from a newer service) does: hiding
  /// something unclassified would be worse than showing it.
  static bool isActionableCode(String? code) =>
      tryParse(code)?.isActionable ?? true;

  /// The reason for [code], or null when it is not in the list (for example a
  /// code from a newer service).
  static SyncReasonCode? tryParse(String? code) {
    for (final reason in values) {
      if (reason.code == code) return reason;
    }
    return null;
  }
}

import '../models/id.dart';
import '../models/sync/audit_event.dart';
import '../models/sync/conflict_record.dart';
import '../models/sync/installation.dart';
import '../models/sync/installation_activation.dart';
import '../models/sync/mutation_record.dart';
import '../models/sync/sync_cursor.dart';
import '../models/sync/tombstone.dart';
import 'contest_archive.dart';
import 'sync_scope_key.dart';

/// Storage the server-side sync acceptor works through.
///
/// Backend only: an installation has no installations, activations or accepted
/// log, so an implementation on an installation's database throws a
/// `BackendOnlyError`. Everything the acceptor decides is domain logic in
/// core; this contract only reads and writes.
abstract interface class SyncAcceptorStore {
  /// Runs [body] atomically: all of its writes commit together or, if [body]
  /// or the commit throws, none do.
  ///
  /// A write that breaks a unique or foreign-key rule surfaces as a
  /// `SyncConstraintError`, whether it fails inside [body] or when the
  /// transaction commits.
  Future<T> transaction<T>(Future<T> Function(SyncAcceptorTransaction tx) body);

  /// Runs [body] on a transaction that keeps its reads and writes in memory
  /// and stores everything [body] wrote at the end, in few statements.
  ///
  /// Only for the first upload of a contest that is not stored: rows and log
  /// records of a contest are taken to exist in memory alone. [rows] names
  /// the rows [body] may ask for, by entity type; they are read up front.
  /// Call it inside [transaction], with the contest's gate and log locked.
  /// Nothing is stored when [body] or a write throws, and a broken unique or
  /// foreign-key rule surfaces as a `SyncConstraintError` only at the end.
  Future<T> bufferedTransaction<T>(
    Map<String, Set<Id>> rows,
    Future<T> Function(SyncAcceptorTransaction tx) body,
  );

  /// Reads the contest [contestId] as an archive: its current state, and its
  /// history as well when [full].
  ///
  /// Runs in one transaction, so the rows are one consistent snapshot. The
  /// tables arrive in a fixed order with each table's rows in id order.
  ///
  /// Throws an [EntityNotFoundError] for a contest that is not stored.
  Future<ContestArchiveBuild> buildContestArchive(
    Id contestId, {
    required bool full,
  });

  /// Stores the rows of [ContestArchiveImport.tables] as the one contest, in
  /// one transaction, keeping every identifier.
  ///
  /// Nothing is written unless every row is: a contest that is already
  /// stored, a row that collides with different content, or a malformed row
  /// refuses the whole import.
  ///
  /// Throws a [SyncRefusal] (`contest_exists`) when the contest is already
  /// stored, a [ForbiddenError] when the rows belong to another account, an
  /// [AlreadyStoredError] when a director row collides with other content,
  /// and an [ArgumentError] when the rows are malformed.
  Future<ContestImportReceipt> importContestArchive(
    ContestArchiveImport archive,
  );
}

/// The reads and writes of one acceptor transaction.
abstract interface class SyncAcceptorTransaction {
  /// Serializes a score reset with other score writers for this contest.
  Future<void> lockContestScores(Id contestId);

  /// Marks the round of the score slot [placeholderId] as behind the public
  /// results (#1187), when its contest has a publication, in this
  /// transaction. An installation's database has no such marker and ignores
  /// it.
  Future<void> markPublicationPending(Id placeholderId, DateTime at);

  /// Marks the contest [contestId] as behind the public site for a change
  /// that is not a score (details, roster, rounds, configuration, matrix),
  /// when it has a publication, in this transaction (#1206). Stored as the
  /// pending entry whose round id is the contest's own id. [identity] says the
  /// change is to what the contest identity shows (details, results
  /// visibility, completion); [identityContest] is the contest row that write
  /// stored, kept so a recovery publishes the accepted values (#1206).
  Future<void> markContestPublicationPending(
    Id contestId,
    DateTime at, {
    bool identity = false,
    Map<String, Object?>? identityContest,
  });

  /// As [markPublicationPending], for the round of the assignment
  /// [assignmentId] (a reset score has no slot of its own to name).
  Future<void> markPublicationPendingForAssignment(
    Id assignmentId,
    DateTime at,
  );

  /// Serializes writers of one director's list of participant profiles (this
  /// acceptor, hosted writes and imports), for the rest of the transaction.
  /// Take it before the scope's log is written.
  Future<void> lockParticipantOwner(Id ownerAccountId);

  Future<Installation?> findInstallation(Id id);

  /// Reads the installation and, on PostgreSQL, holds its row until the
  /// transaction ends, so a revocation (an update of the row) waits for the
  /// holder to commit. SQLite's writer lock already serializes them.
  Future<Installation?> findInstallationForUpdate(Id id);

  /// The account's installations, oldest first, revoked ones included.
  Future<List<Installation>> listInstallations(Id ownerAccountId);

  Future<Installation> saveInstallation(Installation installation);

  /// Every activation of [contestId], oldest first.
  Future<List<InstallationActivation>> listActivations(Id contestId);

  Future<InstallationActivation> saveActivation(
    InstallationActivation activation,
  );

  Future<SyncCursor?> findCursor(Id installationId, SyncScopeKey scope);

  Future<SyncCursor> saveCursor(SyncCursor cursor);

  /// The stored entity as JSON, or null. [entityType] is a syncable type.
  Future<Map<String, Object?>?> findEntity(String entityType, Id id);

  /// The stored entities of [entityType] whose [field] equals [value].
  Future<List<Map<String, Object?>>> findEntitiesWhere(
    String entityType,
    String field,
    Id value,
  );

  /// Inserts or replaces the entity.
  ///
  /// Throws a `SyncPayloadError` when [json] is not a valid [entityType] and a
  /// `SyncConstraintError` when the write breaks a database rule. A failed
  /// write leaves the rest of the transaction usable.
  Future<void> writeEntity(String entityType, Map<String, Object?> json);

  /// Deletes the entity; a landing table takes its entries with it.
  Future<void> removeEntity(String entityType, Id id);

  /// Marks the assignment [sourceId] of [contestId] as moved by [movedId].
  /// An assignment of another contest is never marked.
  Future<void> markSuperseded(Id sourceId, Id movedId, Id contestId);

  /// The decided mutation with [clientMutationId] in [scope], or null.
  Future<MutationRecord?> findMutation(
    SyncScopeKey scope,
    String clientMutationId,
  );

  /// Every decided record (any outcome) of one entity, in the order they
  /// were stored, so an operation can be found by its id whatever the
  /// `client_mutation_id` of the request that carried it.
  Future<List<MutationRecord>> decidedMutationsFor(
    SyncScopeKey scope,
    String entityType,
    Id entityId,
  );

  /// The accepted mutations that changed one entity, oldest sequence first.
  Future<List<MutationRecord>> acceptedMutationsFor(
    SyncScopeKey scope,
    String entityType,
    Id entityId,
  );

  /// The scope's highest assigned sequence; 0 before any change.
  Future<int> highestSequence(SyncScopeKey scope);

  /// Stores a decided mutation. An accepted one carries its sequence.
  Future<void> recordMutation(MutationRecord record);

  /// Accepted mutations of [scope] with a sequence above [afterSequence],
  /// in sequence order, at most [limit].
  Future<List<MutationRecord>> acceptedAfter(
    SyncScopeKey scope,
    int afterSequence, {
    required int limit,
  });

  Future<Tombstone?> findTombstone(String entityType, Id entityId);

  Future<void> saveTombstone(Tombstone tombstone);

  Future<ConflictRecord?> findConflict(Id id);

  /// Like [findConflict], and on PostgreSQL holds the row until the
  /// transaction ends, so a decision based on it cannot be overtaken by
  /// another connection's.
  Future<ConflictRecord?> findConflictForUpdate(Id id);

  Future<void> saveConflict(ConflictRecord conflict);

  /// Conflicts of [scope] the director still has to decide.
  Future<List<ConflictRecord>> conflictsNeedingAction(SyncScopeKey scope);

  /// The silent records of [scope] (`requires_action` false) with
  /// [reasonCode], oldest first. Acknowledged ones are included.
  Future<List<ConflictRecord>> silentConflicts(
    SyncScopeKey scope, {
    required String reasonCode,
  });

  Future<void> appendAudit(AuditEvent event);
}

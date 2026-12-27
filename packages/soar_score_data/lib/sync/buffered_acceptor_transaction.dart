import 'package:drift/drift.dart' show Variable;
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_core/services/services.dart' show SyncEntityCatalog;

import '../exchange/exchange_tables.dart';
import 'entity_store.dart';
import 'entity_stores.dart';
import 'table_mapper.dart';

/// An acceptor transaction that keeps the writes of a new contest in memory
/// and stores them together in [flush].
///
/// The contest is not stored, so its rows, its log and its activations exist
/// only here. Rows of other scopes (a participant, a role, an entity id that
/// another contest took) are read from the database, most of them up front by
/// [preload]. The caller holds the contest's gate and log lock, so the lock
/// calls have nothing left to do.
class BufferedAcceptorTransaction implements core.SyncAcceptorTransaction {
  BufferedAcceptorTransaction(
    this._stores,
    this._direct, {
    required TableMapper mutations,
    required TableMapper tombstones,
  }) : _mutations = mutations,
       _tombstones = tombstones;

  final EntityStores _stores;

  /// The plain transaction, for what is not the contest's own.
  final core.SyncAcceptorTransaction _direct;
  final TableMapper _mutations;
  final TableMapper _tombstones;

  /// Rows by entity type and id, in the order they were first written; null
  /// for a row known not to exist.
  final _rows = <String, Map<String, Map<String, Object?>?>>{};

  /// The rows [flush] stores, by entity type.
  final _written = <String, Set<String>>{};
  final _log = <core.MutationRecord>[];
  final _logByName = <String, core.MutationRecord>{};
  final _logByEntity = <(String, core.Id), List<core.MutationRecord>>{};
  var _sequence = 0;
  final _deleted = <(String, String), core.Tombstone>{};
  final _saved = <core.Tombstone>[];
  final _audits = <core.AuditEvent>[];
  final _activations = <core.Id, core.InstallationActivation>{};

  /// Reads the named rows and any deletion of them, many to a statement.
  Future<void> preload(Map<String, Set<core.Id>> rows) async {
    final ids = <String>{};
    for (final MapEntry(key: type, value: wanted) in rows.entries) {
      final known = _rows[type] ??= {};
      for (final id in wanted) {
        known.putIfAbsent(id.value, () => null);
        ids.add(id.value);
      }
      for (final row in await _stores.of(type).whereIdInJson('id', wanted)) {
        known[row['id']! as String] = row;
      }
    }
    final all = ids.toList();
    for (var start = 0; start < all.length; start += 400) {
      final chunk = all.skip(start).take(400).toList();
      for (final row in await _tombstones.where(
        'entity_id IN (${List.filled(chunk.length, '?').join(', ')})',
        [for (final id in chunk) Variable<String>(id)],
      )) {
        final tombstone = core.Tombstone.fromJson(row);
        _deleted[(tombstone.entityType, tombstone.entityId.value)] = tombstone;
      }
    }
  }

  /// Stores what was written: rows with parents before children, then the
  /// activation, the log, the tombstones and the audit events.
  Future<void> flush() async {
    for (final table in contestExchangeTables) {
      final written = _written[table.entityType];
      if (written == null) continue;
      final rows = _rows[table.entityType]!;
      await _stores.of(table.entityType).insertAllJson([
        for (final id in written) ?rows[id],
      ]);
    }
    for (final activation in _activations.values) {
      await _stores
          .of('InstallationActivation')
          .insertJson(activation.toJson());
    }
    await _mutations.insertAll([for (final m in _log) m.toJson()]);
    await _tombstones.insertAll([for (final t in _saved) t.toJson()]);
    await _stores.of('AuditEvent').insertAllJson([
      for (final event in _audits) event.toJson(),
    ]);
  }

  // Entities -----------------------------------------------------------

  static bool _ofContest(String entityType) =>
      SyncEntityCatalog.of(entityType)?.scope == core.SyncScope.contest;

  @override
  Future<Map<String, Object?>?> findEntity(
    String entityType,
    core.Id id,
  ) async {
    final rows = _rows[entityType] ??= {};
    if (!rows.containsKey(id.value)) {
      rows[id.value] = await _direct.findEntity(entityType, id);
    }
    final row = rows[id.value];
    return row == null ? null : {...row};
  }

  @override
  Future<List<Map<String, Object?>>> findEntitiesWhere(
    String entityType,
    String field,
    core.Id value,
  ) async {
    if (!_ofContest(entityType)) {
      return _direct.findEntitiesWhere(entityType, field, value);
    }
    return [
      for (final row in (_rows[entityType] ?? const {}).values)
        if (row != null && row[field] == value.value) {...row},
    ];
  }

  @override
  Future<void> writeEntity(String entityType, Map<String, Object?> json) async {
    final EntityStore<Object> store = _stores.of(entityType);
    final Map<String, Object?> row;
    try {
      row = store.normalize(store.encode(store.decode(json)));
    } on Object catch (error) {
      throw core.SyncPayloadError('The $entityType is not valid: $error');
    }
    final id = row['id']! as String;
    (_rows[entityType] ??= {})[id] = row;
    (_written[entityType] ??= {}).add(id);
  }

  @override
  Future<void> removeEntity(String entityType, core.Id id) async {
    (_rows[entityType] ??= {})[id.value] = null;
    if (entityType != 'MatrixAssignment') return;
    // The assignment it replaced is live again (see clearSupersededMarkers).
    for (final row in _rows[entityType]!.values) {
      if (row != null && row['superseded_by_assignment_id'] == id.value) {
        row['superseded_by_assignment_id'] = null;
      }
    }
  }

  @override
  Future<void> markSuperseded(
    core.Id sourceId,
    core.Id movedId,
    core.Id contestId,
  ) async {
    final row = _rows['MatrixAssignment']?[sourceId.value];
    if (row == null ||
        row['contest_id'] != contestId.value ||
        row['superseded_by_assignment_id'] != null) {
      throw core.SyncConstraintError(
        core.SyncConstraintKind.unique,
        'the assignment ${sourceId.value} was already moved',
      );
    }
    row['superseded_by_assignment_id'] = movedId.value;
  }

  // The log ------------------------------------------------------------

  @override
  Future<core.MutationRecord?> findMutation(
    core.SyncScopeKey scope,
    String clientMutationId,
  ) async => _logByName[clientMutationId];

  @override
  Future<List<core.MutationRecord>> decidedMutationsFor(
    core.SyncScopeKey scope,
    String entityType,
    core.Id entityId,
  ) async => [...?_logByEntity[(entityType, entityId)]];

  @override
  Future<List<core.MutationRecord>> acceptedMutationsFor(
    core.SyncScopeKey scope,
    String entityType,
    core.Id entityId,
  ) async => [
    for (final m in _logByEntity[(entityType, entityId)] ?? const [])
      if (m.outcome == core.MutationOutcome.accepted) m,
  ];

  @override
  Future<int> highestSequence(core.SyncScopeKey scope) async => _sequence;

  @override
  Future<void> recordMutation(core.MutationRecord record) async {
    _log.add(record);
    _logByName[record.clientMutationId] = record;
    (_logByEntity[(record.entityType, record.entityId)] ??= []).add(record);
    _sequence = record.sequence ?? _sequence;
  }

  @override
  Future<List<core.MutationRecord>> acceptedAfter(
    core.SyncScopeKey scope,
    int afterSequence, {
    required int limit,
  }) async =>
      _log.where((m) => (m.sequence ?? 0) > afterSequence).take(limit).toList();

  // Tombstones and audit -----------------------------------------------

  @override
  Future<core.Tombstone?> findTombstone(
    String entityType,
    core.Id entityId,
  ) async => _deleted[(entityType, entityId.value)];

  @override
  Future<void> saveTombstone(core.Tombstone tombstone) async {
    _saved.add(tombstone);
    _deleted[(tombstone.entityType, tombstone.entityId.value)] = tombstone;
  }

  @override
  Future<void> appendAudit(core.AuditEvent event) async => _audits.add(event);

  // Installations and activations --------------------------------------

  @override
  Future<List<core.InstallationActivation>> listActivations(
    core.Id contestId,
  ) async => [..._activations.values];

  @override
  Future<core.InstallationActivation> saveActivation(
    core.InstallationActivation activation,
  ) async => _activations[activation.id] = activation;

  @override
  Future<core.Installation?> findInstallation(core.Id id) =>
      _direct.findInstallation(id);

  @override
  Future<core.Installation?> findInstallationForUpdate(core.Id id) =>
      _direct.findInstallationForUpdate(id);

  // Conflicts: one refuses the upload, so none is ever stored -----------

  @override
  Future<void> saveConflict(core.ConflictRecord conflict) async {}

  @override
  Future<core.ConflictRecord?> findConflict(core.Id id) async => null;

  @override
  Future<core.ConflictRecord?> findConflictForUpdate(core.Id id) async => null;

  @override
  Future<List<core.ConflictRecord>> conflictsNeedingAction(
    core.SyncScopeKey scope,
  ) async => const [];

  @override
  Future<List<core.ConflictRecord>> silentConflicts(
    core.SyncScopeKey scope, {
    required String reasonCode,
  }) async => const [];

  // Nothing to do: the caller holds the locks, and a contest that is not
  // stored has no publication to mark -----------------------------------

  @override
  Future<void> lockContestScores(core.Id contestId) async {}

  @override
  Future<void> lockParticipantOwner(core.Id ownerAccountId) async {}

  @override
  Future<void> markPublicationPending(
    core.Id placeholderId,
    DateTime at,
  ) async {}

  @override
  Future<void> markContestPublicationPending(
    core.Id contestId,
    DateTime at, {
    bool identity = false,
    Map<String, Object?>? identityContest,
  }) async {}

  @override
  Future<void> markPublicationPendingForAssignment(
    core.Id assignmentId,
    DateTime at,
  ) async {}

  // Not part of an upload ----------------------------------------------

  @override
  Future<List<core.Installation>> listInstallations(core.Id ownerAccountId) =>
      _direct.listInstallations(ownerAccountId);

  @override
  Future<core.Installation> saveInstallation(core.Installation installation) =>
      _direct.saveInstallation(installation);

  @override
  Future<core.SyncCursor?> findCursor(
    core.Id installationId,
    core.SyncScopeKey scope,
  ) => _direct.findCursor(installationId, scope);

  @override
  Future<core.SyncCursor> saveCursor(core.SyncCursor cursor) =>
      _direct.saveCursor(cursor);
}

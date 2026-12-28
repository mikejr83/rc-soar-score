import 'package:drift/drift.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;

import '../database.dart';
import '../schema/tables/conflict_records_table.dart';
import 'drift_replicated_change_applier.dart';
import 'entity_stores.dart';
import 'sql_placeholders.dart';
import 'table_mapper.dart';

/// The client's synchronization state: its outbox, conflicts and position.
class DriftSyncStore implements core.SyncStore {
  DriftSyncStore(this._db)
    : _mutations = TableMapper(
        _db,
        _db.mutationRecords,
        jsonColumns: {'payload'},
      ),
      _conflicts = TableMapper(
        _db,
        _db.conflictRecords,
        jsonColumns: conflictRecordsJsonColumns,
      );

  final SoarScoreDatabase _db;
  final TableMapper _mutations;
  final TableMapper _conflicts;

  @override
  Future<List<core.MutationRecord>> pendingMutations(
    core.SyncScopeKey scope,
  ) async {
    if (scope is core.SystemScopeKey) return const [];
    final (column, id) = _scopeColumn(scope);
    final rows = await _mutations.where("outcome = 'Pending' AND $column = ?", [
      Variable<String>(id),
    ], orderBy: 'client_time, id');
    return [for (final row in rows) core.MutationRecord.fromJson(row)];
  }

  @override
  Future<List<core.MutationRecord>> rejectedMutations(
    core.SyncScopeKey scope,
  ) async {
    if (scope is core.SystemScopeKey) return const [];
    final (column, id) = _scopeColumn(scope);
    final rows = await _mutations.where(
      "outcome = 'Rejected' AND $column = ?",
      [Variable<String>(id)],
      orderBy: 'client_time, id',
    );
    return [for (final row in rows) core.MutationRecord.fromJson(row)];
  }

  // A rejected mutation is moot once a later accepted change to the same
  // entity exists: the refusal can no longer matter.
  /// The SQL condition of [refusals]' superseded probe; public so a test can
  /// read its query plan.
  static const supersededBySql =
      'EXISTS (SELECT 1 FROM mutation_records n '
      'WHERE n.entity_type = mutation_records.entity_type '
      'AND n.entity_id = mutation_records.entity_id '
      "AND n.outcome = 'Accepted' "
      'AND (n.client_time > mutation_records.client_time '
      'OR (n.client_time = mutation_records.client_time '
      'AND n.id > mutation_records.id)))';

  @override
  Future<List<core.RefusedMutation>> refusals(core.SyncScopeKey scope) async {
    if (scope is core.SystemScopeKey) return const [];
    final (column, id) = _scopeColumn(scope);
    final rows = await _mutations.where(
      "outcome = 'Rejected' AND $column = ?",
      [Variable<String>(id)],
      orderBy: 'client_time, id',
    );
    final moot = {
      for (final row in await _mutations.where(
        // A dismissed refusal needs no answer, so it is not probed.
        "outcome = 'Rejected' AND $column = ? AND acknowledged_at IS NULL "
        'AND $supersededBySql',
        [Variable<String>(id)],
      ))
        row['id']! as String,
    };
    return [
      for (final row in rows)
        core.RefusedMutation(
          mutation: core.MutationRecord.fromJson(row),
          acknowledgedAt: row['acknowledged_at'] == null
              ? null
              : DateTime.parse(row['acknowledged_at']! as String).toUtc(),
          moot: moot.contains(row['id']),
        ),
    ];
  }

  @override
  Future<void> acknowledgeRefusals(
    core.SyncScopeKey scope,
    Set<core.Id> mutationIds, {
    required DateTime at,
  }) async {
    if (scope is core.SystemScopeKey || mutationIds.isEmpty) return;
    final (column, id) = _scopeColumn(scope);
    final stamp = at.toUtc().toIso8601String();
    await _db.transaction(() async {
      for (final mutationId in mutationIds) {
        await _db.customUpdate(
          portableSql(
            _db,
            'UPDATE mutation_records SET acknowledged_at = ? '
            "WHERE id = ? AND outcome = 'Rejected' AND $column = ? "
            'AND acknowledged_at IS NULL',
          ),
          variables: [
            Variable<String>(stamp),
            Variable<String>(mutationId.value),
            Variable<String>(id),
          ],
          updates: {_db.mutationRecords},
        );
      }
    });
  }

  @override
  Future<Set<core.Id>> refusedMutationIds(core.SyncScopeKey scope) async {
    if (scope is core.SystemScopeKey) return const {};
    final (column, id) = _scopeColumn(scope);
    final rows = await _mutations.where(
      "((outcome = 'Rejected' AND NOT EXISTS ("
      'SELECT 1 FROM mutation_records n '
      'WHERE n.entity_type = mutation_records.entity_type '
      'AND n.entity_id = mutation_records.entity_id '
      "AND n.outcome = 'Accepted' "
      'AND (n.client_time > mutation_records.client_time '
      'OR (n.client_time = mutation_records.client_time '
      'AND n.id > mutation_records.id)))) '
      "OR (outcome = 'Conflict' AND NOT EXISTS ("
      'SELECT 1 FROM conflict_records c '
      'WHERE c.competing_mutation_id = mutation_records.id '
      "AND c.resolution <> 'Pending'))) AND $column = ?",
      [Variable<String>(id)],
      orderBy: 'client_time, id',
    );
    return {for (final row in rows) core.Id.parse(row['id']! as String)};
  }

  @override
  Future<void> recordOutcome({
    required core.Id mutationId,
    required core.MutationOutcome outcome,
    int? sequence,
    DateTime? serverAcceptanceTime,
    DateTime? serverRejectionTime,
    String? reasonCode,
    String? errorMessage,
  }) => _db.transaction(() async {
    final row = await _mutations.find(mutationId);
    if (row == null) {
      throw ArgumentError.value(
        mutationId,
        'mutationId',
        'is not in the outbox',
      );
    }
    if (outcome == core.MutationOutcome.accepted && sequence == null) {
      throw ArgumentError.notNull('sequence');
    }
    final current = core.MutationRecord.fromJson(row);
    final updated = core.MutationRecord(
      id: current.id,
      contestId: current.contestId,
      ownerAccountId: current.ownerAccountId,
      sequence: sequence,
      entityType: current.entityType,
      entityId: current.entityId,
      baseRevision: current.baseRevision,
      clientMutationId: current.clientMutationId,
      actorId: current.actorId,
      authority: current.authority,
      sourceInstallationId: current.sourceInstallationId,
      sourceDevice: current.sourceDevice,
      clientTime: current.clientTime,
      serverAcceptanceTime: serverAcceptanceTime,
      serverRejectionTime: serverRejectionTime,
      payload: current.payload,
      outcome: outcome,
      reasonCode: reasonCode,
      errorMessage: errorMessage,
      dependsOnMutationId: current.dependsOnMutationId,
      aggregateId: current.aggregateId,
    );
    if (current.outcome != core.MutationOutcome.pending) {
      if (current == updated) return;
      throw StateError(
        'mutation ${mutationId.value} already has outcome '
        '${current.outcome.name}',
      );
    }
    await _mutations.upsert(updated.toJson());
    if (current.entityType == 'MatrixAssignment' &&
        (outcome == core.MutationOutcome.rejected ||
            outcome == core.MutationOutcome.conflict)) {
      // A failed move whose later moves can no longer be accepted must not
      // leave them live: reconcile the chain now, in the same transaction.
      // Cleanup is best effort and runs in its own savepoint: a score that
      // blocks removing a placeholder (a foreign key) undoes the cleanup
      // alone, so the refusal is still recorded and the score is kept.
      try {
        await _db.transaction(
          () => DriftReplicatedChangeApplier(
            _db,
            EntityStores.forDatabase(_db),
          ).unwindFailedMoveChain(current.entityId),
        );
      } on Exception catch (_) {
        // The chain stays as it was; the director sees the refusal.
      }
    }
  });

  @override
  Future<void> reissueIntent(
    core.Id mutationId, {
    required String clientMutationId,
    required core.Id operationId,
  }) => _db.transaction(() async {
    final row = await _mutations.find(mutationId);
    final current = row == null ? null : core.MutationRecord.fromJson(row);
    if (current == null ||
        current.entityType != core.promotionReceiptEntityType ||
        current.outcome != core.MutationOutcome.pending) {
      throw ArgumentError.value(
        mutationId,
        'mutationId',
        'is not a pending promote_score intent',
      );
    }
    await _mutations.upsert({
      ...current.toJson(),
      'client_mutation_id': clientMutationId,
      'entity_id': operationId.value,
    });
  });

  @override
  Future<int> readCursor(core.SyncScopeKey scope) async =>
      (await _position(scope))?.lastSyncedSequence ?? 0;

  @override
  Future<void> writeCursor(
    core.SyncScopeKey scope,
    int lastSyncedSequence, {
    DateTime? syncedAt,
  }) => _db.transaction(() async {
    final current = await _position(scope);
    if (current != null && lastSyncedSequence < current.lastSyncedSequence) {
      throw ArgumentError.value(
        lastSyncedSequence,
        'lastSyncedSequence',
        'is behind the stored position ${current.lastSyncedSequence}',
      );
    }
    final (kind, id) = _scopeKey(scope);
    await _db
        .into(_db.localSyncPositions)
        .insertOnConflictUpdate(
          LocalSyncPositionsCompanion.insert(
            scopeKind: kind,
            scopeId: id,
            lastSyncedSequence: Value(lastSyncedSequence),
            lastSyncedAt: Value(syncedAt?.toUtc().toIso8601String()),
          ),
        );
  });

  @override
  Future<core.Id?> firstUploadOwner(core.Id contestId) async {
    final id = contestId.value;
    final rows = await _db
        .customSelect(
          portableSql(
            _db,
            'SELECT c.owner_account_id AS owner FROM contests c '
            'WHERE c.id = ? '
            'AND EXISTS (SELECT 1 FROM import_provenance p '
            'WHERE p.contest_id = c.id AND p.stamped_entity_type = ?) '
            'AND EXISTS (SELECT 1 FROM mutation_records m '
            "WHERE m.contest_id = c.id AND m.entity_type = 'Contest' "
            'AND m.entity_id = c.id AND m.base_revision IS NULL '
            "AND m.outcome = 'Pending') "
            'AND NOT EXISTS (SELECT 1 FROM mutation_records m '
            "WHERE m.contest_id = c.id AND (m.outcome <> 'Pending' "
            'OR m.entity_type IN (?, ?)))',
          ),
          variables: [
            Variable<String>(id),
            const Variable<String>(core.ImportProvenance.contestEntityType),
            const Variable<String>(core.promotionReceiptEntityType),
            const Variable<String>(core.discardReceiptEntityType),
          ],
        )
        .get();
    if (rows.isEmpty) return null;
    if (await readCursor(core.ContestScopeKey(contestId)) > 0) return null;
    return core.Id.parse(rows.single.read<String>('owner'));
  }

  @override
  Future<List<core.MutationRecord>?> beginFirstUpload(
    core.Id contestId, {
    required bool Function(List<core.MutationRecord> pending) fits,
  }) => _db.transaction(() async {
    if (await firstUploadOwner(contestId) == null) return null;
    final scope = core.ContestScopeKey(contestId);
    final pending = await pendingMutations(scope);
    if (!fits(pending)) return null;
    // The position's row, still at 0, is the mark.
    if (await _position(scope) == null) await writeCursor(scope, 0);
    return pending;
  });

  @override
  Future<void> completeFirstUpload(
    core.Id contestId, {
    required Map<core.Id, int> accepted,
    required int acknowledgedSequence,
    required DateTime at,
  }) => _db.transaction(() async {
    final sql = portableSql(
      _db,
      "UPDATE mutation_records SET outcome = 'Accepted', sequence = ?, "
      'server_acceptance_time = ? '
      "WHERE id = ? AND contest_id = ? AND outcome = 'Pending'",
    );
    final stamp = sortableTimestamp(at.toUtc().toIso8601String());
    for (final MapEntry(key: id, value: sequence) in accepted.entries) {
      final updated = await _db.customUpdate(
        sql,
        variables: [
          Variable<int>(sequence),
          Variable<String>(stamp),
          Variable<String>(id.value),
          Variable<String>(contestId.value),
        ],
        updates: {_db.mutationRecords},
      );
      if (updated != 1) {
        throw StateError('mutation ${id.value} is not pending');
      }
    }
    await writeCursor(
      core.ContestScopeKey(contestId),
      acknowledgedSequence,
      syncedAt: at,
    );
  });

  @override
  Future<void> abandonFirstUpload(core.Id contestId) async {
    final (kind, id) = _scopeKey(core.ContestScopeKey(contestId));
    await (_db.delete(_db.localSyncPositions)..where(
          (p) =>
              p.scopeKind.equals(kind) &
              p.scopeId.equals(id) &
              p.lastSyncedSequence.equals(0),
        ))
        .go();
  }

  @override
  Future<List<core.ConflictRecord>> conflictsNeedingAction(
    core.SyncScopeKey scope,
  ) async {
    if (scope is core.SystemScopeKey) return const [];
    final (column, id) = _scopeColumn(scope);
    final rows = await _conflicts.where(
      "requires_action = ? AND resolution = 'Pending' AND $column = ?",
      [Variable<bool>(true), Variable<String>(id)],
      orderBy: 'created_at, id',
    );
    return [for (final row in rows) core.ConflictRecord.fromJson(row)];
  }

  @override
  Future<core.SyncStatus> status(core.SyncScopeKey scope) async {
    final position = await _position(scope);
    final open = [
      for (final refusal in await refusals(scope))
        if (refusal.open) refusal,
    ];
    return core.SyncStatus(
      pendingMutations: (await pendingMutations(scope)).length,
      rejectedMutations: open.where((r) => r.actionable).length,
      refusedFinalMutations: open.where((r) => !r.actionable).length,
      conflictsNeedingAction: (await conflictsNeedingAction(scope)).length,
      lastSyncedSequence: position?.lastSyncedSequence ?? 0,
      lastSyncedAt: position?.lastSyncedAt == null
          ? null
          : DateTime.parse(position!.lastSyncedAt!).toUtc(),
    );
  }

  Future<LocalSyncPositionData?> _position(core.SyncScopeKey scope) {
    final (kind, id) = _scopeKey(scope);
    return (_db.select(_db.localSyncPositions)
          ..where((p) => p.scopeKind.equals(kind) & p.scopeId.equals(id)))
        .getSingleOrNull();
  }

  (String, String) _scopeKey(core.SyncScopeKey scope) => switch (scope) {
    core.ContestScopeKey(:final contestId) => ('Contest', contestId.value),
    core.DirectorScopeKey(:final ownerAccountId) => (
      'Director',
      ownerAccountId.value,
    ),
    core.SystemScopeKey() => ('System', 'system'),
  };

  (String, String) _scopeColumn(core.SyncScopeKey scope) => switch (scope) {
    core.ContestScopeKey(:final contestId) => ('contest_id', contestId.value),
    core.DirectorScopeKey(:final ownerAccountId) => (
      'owner_account_id',
      ownerAccountId.value,
    ),
    core.SystemScopeKey() => throw ArgumentError.value(
      scope,
      'scope',
      'system data has no mutations or conflicts',
    ),
  };
}

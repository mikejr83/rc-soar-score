import 'dart:convert';

import 'package:drift/drift.dart' show SqlDialect;
import 'package:soar_score_core/soar_score_core.dart' as core;

import '../database.dart';
import '../exchange/exchange_tables.dart';
import '../repositories/unique_violation.dart';
import 'entity_store.dart';
import 'entity_stores.dart';
import 'scope_sequence.dart';

/// The tables the download leaves out: the history only the export carries,
/// as `plan/architecture-requirements/sync-protocol.md` lists it (raw score
/// revisions, audit history, conflicts, tombstones and the mutation log).
const _historyTables = {
  'score_attempts',
  'mutation_records',
  'conflict_records',
  'audit_events',
  'tombstones',
};

/// The export-only table that names the contest's publication identities.
/// Its rows are references: an import carries them but writes none, because
/// publishing is an explicit operation of its own.
const _publicationReferencesTable = 'publication_references';

/// The publication identity fields the archive carries. The verification
/// email never leaves the service, and the owner's public profile is an
/// account row of its own.
const _publicationReferenceColumns = [
  'id',
  'contest_id',
  'visibility',
  'claim_status',
  'published_at',
  'current_projection_id',
];

/// The tables whose rows point at an earlier row of the same table, and the
/// column that names it. PostgreSQL checks those rules as each row lands,
/// so an import writes them parent-first.
const _parentColumns = {
  'matrix_revisions': 'previous_revision_id',
  're_flights': 'previous_reflight_id',
  'matrix_assignments': 'source_assignment_id',
};

final _directorTables = {for (final spec in directorExchangeTables) spec.table};

final _idPattern = RegExp(
  r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
);

/// Reads and writes a contest as the archive the sync service exchanges:
/// the same rows the `.rcsoar` file format holds, over the server's storage.
///
/// The importer keeps every identifier and never overwrites: it writes in
/// dependency order (the director's rows first, then the contest's, each
/// table's rows parent-first), so PostgreSQL's immediate foreign-key rules
/// hold without the deferred checks a native import can use. Every row is
/// validated before the first write, and all writes are one transaction.
class ContestArchiver {
  ContestArchiver(this._db, this._stores);

  final SoarScoreDatabase _db;
  final EntityStores _stores;

  // --- read ------------------------------------------------------------

  /// The archive of [contestId]: its current state, and its history as well
  /// when [full].
  ///
  /// The scope's lock is taken and its sequence read before the first
  /// row, so the rows and the sequence come from one side of any
  /// concurrent write: the archive never reports a sequence ahead of
  /// its contents.
  ///
  /// Throws a [core.EntityNotFoundError] when the contest is not stored.
  Future<core.ContestArchiveBuild> build(
    core.Id contestId, {
    required bool full,
  }) async {
    // Take the scope's lock and its sequence before the first row: every
    // writer joins the log with the next sequence only after it holds
    // this lock, so the rows and the sequence below come from one side of
    // any concurrent commit. Reading the rows first would let a change
    // that commits in between leave the archive with the old rows and the
    // new sequence, and the next sync would skip that change.
    final sequence = await highestScopeSequence(
      _db,
      column: 'contest_id',
      scopeId: contestId.value,
    );
    final contest = await _stores.of('Contest').findJson(contestId);
    if (contest == null) {
      throw core.EntityNotFoundError(
        entityType: 'Contest',
        entityId: contestId,
      );
    }
    final tables = <String, List<Map<String, Object?>>>{};
    for (final spec in contestExchangeTables) {
      if (!full && _historyTables.contains(spec.table)) continue;
      tables[spec.table] = _sorted(
        spec.table == 'contests'
            ? [contest]
            : await _stores
                  .of(spec.entityType)
                  .whereIdJson(spec.contestColumn, contestId),
      );
    }
    await _addDirectorRows(tables);
    if (full) {
      tables[_publicationReferencesTable] = await _publicationReferences(
        contestId,
      );
    }
    return core.ContestArchiveBuild(
      contestId: contestId,
      serverSequence: sequence,
      tables: tables,
    );
  }

  /// Adds the director's rows the contest points at, and nothing else: a
  /// system row ships with the service, so the contest only points at it.
  ///
  /// Only rows the contest's owner owns ship: a reference to another
  /// account's row is left out, however it came to be stored.
  Future<void> _addDirectorRows(
    Map<String, List<Map<String, Object?>>> tables,
  ) async {
    final owner = tables['contests']!.single['owner_account_id'];
    final landing = <String>{};
    final presets = <String>{};
    final profiles = <String>{};
    final roles = <String>{};
    final models = <String>{};
    void add(Set<String> into, Object? id) {
      if (id is String) into.add(id);
    }

    for (final row in tables['contest_configuration_revisions']!) {
      add(landing, row['landing_table_id']);
      add(presets, row['source_preset_id']);
    }
    for (final row in tables['contest_participations']!) {
      add(profiles, row['participant_profile_id']);
      add(roles, row['role_id']);
    }
    for (final row in tables['contest_model_links']!) {
      add(models, row['model_catalog_id']);
    }

    final presetRows = <Map<String, Object?>>[];
    for (final id in presets) {
      final row = await _stores
          .of('ContestConfigurationPreset')
          .findJson(core.Id.parse(id));
      if (row == null) continue;
      if (row['owner_account_id'] != owner) continue;
      presetRows.add(row);
      add(landing, row['landing_table_id']);
    }

    final landingRows = <Map<String, Object?>>[];
    final landingResults = <Map<String, Object?>>[];
    for (final id in landing) {
      final row = await _stores.of('LandingTable').findJson(core.Id.parse(id));
      if (row == null) continue;
      if (row['owner_account_id'] != owner) continue;
      landingRows.add(row);
      landingResults.addAll(
        await _stores
            .of('LandingResult')
            .whereIdJson('landing_table_id', core.Id.parse(id)),
      );
    }

    tables['landing_tables'] = _sorted(landingRows);
    tables['landing_results'] = _sorted(landingResults);
    tables['contest_configuration_presets'] = _sorted(presetRows);
    tables['participant_profiles'] = _sorted(
      await _owned('ParticipantProfile', profiles, owner),
    );
    tables['roles'] = _sorted(await _owned('Role', roles, owner));
    tables['model_catalogs'] = _sorted(
      await _owned('ModelCatalog', models, owner),
    );
  }

  /// The rows [type] with the ids in [ids] that the account [owner] owns.
  Future<List<Map<String, Object?>>> _owned(
    String type,
    Set<String> ids,
    Object? owner,
  ) async {
    final rows = <Map<String, Object?>>[];
    for (final id in ids) {
      final row = await _stores.of(type).findJson(core.Id.parse(id));
      if (row == null) continue;
      if (row['owner_account_id'] != owner) continue;
      rows.add(row);
    }
    return rows;
  }

  /// The contest's publication identities as references, without the
  /// verification email.
  Future<List<Map<String, Object?>>> _publicationReferences(
    core.Id contestId,
  ) async {
    final rows = await _stores
        .of('PublicationIdentity')
        .whereIdJson('contest_id', contestId);
    return [
      for (final row in rows)
        {
          for (final column in _publicationReferenceColumns)
            column: row[column],
        },
    ]..sort((a, b) => '${a['id']}'.compareTo('${b['id']}'));
  }

  // --- write -------------------------------------------------------------

  /// Stores [archive] as the one contest, keeping every identifier. Throws
  /// the refusals the store contract names; nothing is written when any of
  /// them fires, because the whole import is one transaction.
  Future<core.ContestImportReceipt> import(
    core.ContestArchiveImport archive,
  ) async {
    // The archive belongs to the account that imports it; the service checks
    // it before the store, and the store checks it again here, so a caller
    // of the store alone cannot store another account's rows. A malformed
    // contests table is left to the validation below.
    final contests = archive.tables['contests'];
    if (contests is List && contests.length == 1) {
      final contest = contests.single;
      if (contest is Map &&
          contest['owner_account_id'] != archive.ownerAccountId.value) {
        throw core.ForbiddenError(
          'not_director',
          'The archive belongs to another account.',
        );
      }
    }
    final tables = _validate(archive);
    if (await _stores.of('Contest').findJson(archive.contestId) != null) {
      throw core.SyncRefusal(
        core.SyncReasonCode.contestExists.code,
        409,
        'A contest with the identifier ${archive.contestId.value} is already '
        'stored; the import changes nothing.',
      );
    }
    var stored = 0;
    for (final spec in directorExchangeTables) {
      stored += await _writeDirectorRows(spec, tables);
    }
    for (final spec in contestExchangeTables) {
      stored += await _writeContestRows(spec, tables);
    }
    await _writeRestorationAudit(archive);
    await _checkForeignKeys();
    return core.ContestImportReceipt(
      contestId: archive.contestId,
      serverSequence: await highestScopeSequence(
        _db,
        column: 'contest_id',
        scopeId: archive.contestId.value,
      ),
      rowCount: stored,
    );
  }

  /// The director rows of [spec], reused when already stored with the same
  /// content. Returns how many were written.
  Future<int> _writeDirectorRows(
    ExchangeTable spec,
    Map<String, List<Map<String, Object?>>> tables,
  ) async {
    final store = _stores.of(spec.entityType);
    var stored = 0;
    for (final row in _sorted(tables[spec.table]!)) {
      final id = core.Id.parse(row['id']! as String);
      final local = await store.findJson(id);
      if (local != null) {
        // Already stored with the same content, as the preview of a file
        // import checked: reuse it. Different content would replace what is
        // stored here, so it is refused.
        if (!_same(local, row)) {
          throw core.AlreadyStoredError(
            entityType: spec.entityType,
            entityId: id,
          );
        }
        continue;
      }
      await _insert(store, spec.entityType, row);
      stored++;
    }
    return stored;
  }

  /// The contest rows of [spec], parent-first where a row points at an
  /// earlier row of the same table. Returns how many were written.
  Future<int> _writeContestRows(
    ExchangeTable spec,
    Map<String, List<Map<String, Object?>>> tables,
  ) async {
    final store = _stores.of(spec.entityType);
    var rows = _sorted(tables[spec.table]!);
    final parentColumn = _parentColumns[spec.table];
    if (parentColumn != null) rows = _parentFirst(rows, parentColumn);
    var stored = 0;
    for (final row in rows) {
      await _insert(store, spec.entityType, row);
      stored++;
    }
    return stored;
  }

  Future<void> _insert(
    EntityStore<Object> store,
    String entityType,
    Map<String, Object?> row,
  ) async {
    try {
      await store.insertJson(row);
    } on Object catch (error) {
      throw _writeFailure(entityType, row['id'], error);
    }
  }

  /// A failed row write as the refusal it is: a key that is taken refuses
  /// the import as stored, and any other broken rule means the archive is
  /// malformed.
  Object _writeFailure(String entityType, Object? rowId, Object error) {
    if (error is core.AlreadyStoredError) return error;
    if (constraintViolationKind(error) == ConstraintViolationKind.unique) {
      return core.AlreadyStoredError(
        entityType: entityType,
        entityId: core.Id.parse('$rowId'),
      );
    }
    return ArgumentError('$entityType row $rowId is not valid: $error');
  }

  /// The audit event that says the contest arrived by import, as the native
  /// import writes its own.
  Future<void> _writeRestorationAudit(core.ContestArchiveImport archive) async {
    final now = archive.restoredAt.toUtc().toIso8601String();
    await _stores.of('AuditEvent').insertJson({
      'id': core.Id.create().value,
      'entity_type': 'Contest',
      'entity_id': archive.contestId.value,
      'contest_id': archive.contestId.value,
      'owner_account_id': null,
      'publication_id': null,
      'action': 'Restoration',
      'actor_id': archive.ownerAccountId.value,
      'authority': 'Director',
      'installation_id': null,
      'device': null,
      'base_revision': null,
      'resulting_revision': null,
      'server_timestamp': now,
      'client_timestamp': now,
      'reason': jsonEncode({'kind': 'import', 'mode': 'server'}),
      'outcome': 'Success',
    });
  }

  /// SQLite keeps no trace of a row that points at nothing when enforcement
  /// is off, and an import must not leave a contest whose rows reference
  /// rows it does not hold. PostgreSQL checks as rows land, and its deferred
  /// pointers at commit, so it needs no pass here.
  Future<void> _checkForeignKeys() async {
    if (_db.executor.dialect != SqlDialect.sqlite) return;
    for (final spec in [...directorExchangeTables, ...contestExchangeTables]) {
      final broken = await _db
          .customSelect('PRAGMA foreign_key_check(${spec.table})')
          .get();
      if (broken.isNotEmpty) {
        throw ArgumentError(
          'The archive has rows that point at rows it does not hold '
          '(${spec.table}).',
        );
      }
    }
  }

  // --- validation ----------------------------------------------------------

  /// Checks [archive] against the tables of this service and returns its
  /// rows well typed. Every check runs before the first write, as the
  /// preview of a file import runs before its write.
  Map<String, List<Map<String, Object?>>> _validate(
    core.ContestArchiveImport archive,
  ) {
    final raw = archive.tables;
    final specs = {
      for (final spec in [...contestExchangeTables, ...directorExchangeTables])
        spec.table: spec,
    };
    for (final table in raw.keys) {
      if (!specs.containsKey(table) && table != _publicationReferencesTable) {
        throw ArgumentError.value(
          table,
          'archive',
          'The archive has a table "$table" the service does not know.',
        );
      }
    }
    for (final spec in specs.values) {
      if (!raw.containsKey(spec.table)) {
        throw ArgumentError.value(
          spec.table,
          'archive',
          'The archive has no "${spec.table}" table; it may be cut short.',
        );
      }
    }

    final tables = <String, List<Map<String, Object?>>>{};
    for (final entry in raw.entries) {
      final rows = <Map<String, Object?>>[];
      final rawRows = entry.value;
      if (rawRows is! List) {
        throw ArgumentError.value(
          entry.key,
          'archive',
          'The rows of "${entry.key}" are not a list.',
        );
      }
      for (final Object? row in rawRows) {
        if (row is! Map<String, Object?>) {
          throw ArgumentError.value(
            entry.key,
            'archive',
            'A row of "${entry.key}" is not an object.',
          );
        }
        rows.add(row);
      }
      tables[entry.key] = rows;
    }

    final contestRows = tables['contests']!;
    if (contestRows.length != 1 ||
        contestRows.single['id'] != archive.contestId.value) {
      throw ArgumentError.value(
        contestRows.length,
        'contests',
        'The archive must hold exactly the contest it names.',
      );
    }
    final ownerValue = archive.ownerAccountId.value;
    for (final entry in tables.entries) {
      if (entry.key == _publicationReferencesTable) continue;
      final spec = specs[entry.key]!;
      final columns = _stores.of(spec.entityType).columns;
      final seen = <String>{};
      for (final row in entry.value) {
        final id = row['id'];
        if (id is! String || !_idPattern.hasMatch(id)) {
          throw ArgumentError.value(
            entry.key,
            'archive',
            'A row of "${entry.key}" has no valid id.',
          );
        }
        if (!seen.add(id)) {
          throw ArgumentError.value(
            id,
            'archive',
            'The archive has two rows of "${entry.key}" with the id $id.',
          );
        }
        if (row.keys.toSet().difference(columns).isNotEmpty ||
            columns.difference(row.keys.toSet()).isNotEmpty) {
          throw ArgumentError.value(
            id,
            'archive',
            'A row of "${entry.key}" does not have the columns of this '
                'service.',
          );
        }
        if (!_inArchive(
          spec,
          entry.key,
          row,
          columns,
          archive.contestId,
          ownerValue,
        )) {
          throw ArgumentError.value(
            id,
            'archive',
            'A row of "${entry.key}" belongs to another contest or owner.',
          );
        }
      }
    }
    _checkDirectorReferences(tables);
    return tables;
  }

  /// Whether [row] of [table] belongs to the contest or owner the archive
  /// names.
  bool _inArchive(
    ExchangeTable spec,
    String table,
    Map<String, Object?> row,
    Set<String> columns,
    core.Id contestId,
    String ownerValue,
  ) {
    if (_directorTables.contains(table)) {
      // A director row belongs to the importing account. A row without an
      // owner column (landing results) follows its landing table, and a
      // system row ships with the service, so it never arrives in an
      // archive.
      if (!columns.contains('owner_account_id')) return true;
      return row['owner_account_id'] == ownerValue;
    }
    if (table == 'contests') return row['id'] == contestId.value;
    return row[spec.contestColumn] == contestId.value;
  }

  /// Refuses director rows the contest does not point at: an archive holds
  /// only what its contest uses, as a file does.
  void _checkDirectorReferences(
    Map<String, List<Map<String, Object?>>> tables,
  ) {
    Set<String> column(String table, String name) => {
      for (final row in tables[table]!)
        if (row[name] case final String id) id,
    };
    final presets = column(
      'contest_configuration_revisions',
      'source_preset_id',
    );
    final landing = column(
      'contest_configuration_revisions',
      'landing_table_id',
    );
    for (final row in tables['contest_configuration_presets']!) {
      final landingId = row['landing_table_id'];
      if (presets.contains(row['id']) && landingId is String) {
        landing.add(landingId);
      }
    }
    final allowed = <String, Set<String>>{
      'participant_profiles': column(
        'contest_participations',
        'participant_profile_id',
      ),
      'roles': column('contest_participations', 'role_id'),
      'model_catalogs': column('contest_model_links', 'model_catalog_id'),
      'contest_configuration_presets': presets,
      'landing_tables': landing,
    };
    for (final MapEntry(:key, :value) in allowed.entries) {
      for (final row in tables[key]!) {
        if (!value.contains(row['id'])) {
          throw ArgumentError.value(
            row['id'],
            'archive',
            'A row of "$key" is not used by the contest.',
          );
        }
      }
    }
    for (final row in tables['landing_results']!) {
      if (!landing.contains(row['landing_table_id'])) {
        throw ArgumentError.value(
          row['id'],
          'archive',
          'A landing result is not part of a table the contest uses.',
        );
      }
    }
  }

  // --- helpers -------------------------------------------------------------

  List<Map<String, Object?>> _sorted(List<Map<String, Object?>> rows) =>
      [...rows]..sort((a, b) => '${a['id']}'.compareTo('${b['id']}'));

  /// [rows] (in id order) with every row after the row it points at, so a
  /// PostgreSQL insert never meets a parent that is not stored yet. A chain
  /// that closes on itself is a broken archive and refused here.
  List<Map<String, Object?>> _parentFirst(
    List<Map<String, Object?>> rows,
    String parentColumn,
  ) {
    final byId = {for (final row in rows) '${row['id']}': row};
    final children = <String, List<Map<String, Object?>>>{};
    final pending = <String, int>{};
    for (final row in rows) {
      final parent = row[parentColumn];
      if (parent is String && byId.containsKey(parent)) {
        (children[parent] ??= <Map<String, Object?>>[]).add(row);
        pending['${row['id']}'] = (pending['${row['id']}'] ?? 0) + 1;
      }
    }
    // The rows arrive in id order and children are appended in that order,
    // so the queue hands out the ready rows in id order.
    final queue = [
      for (final row in rows)
        if (!pending.containsKey('${row['id']}')) row,
    ];
    final ordered = <Map<String, Object?>>[];
    while (queue.isNotEmpty) {
      final row = queue.removeAt(0);
      ordered.add(row);
      for (final child in children['${row['id']}'] ?? const []) {
        final childId = '${child['id']}';
        pending[childId] = pending[childId]! - 1;
        if (pending[childId] == 0) queue.add(child);
      }
    }
    if (ordered.length != rows.length) {
      throw ArgumentError.value(
        parentColumn,
        'archive',
        'The archive has a broken or circular chain of $parentColumn '
            'references.',
      );
    }
    return ordered;
  }

  bool _same(Map<String, Object?> a, Map<String, Object?> b) =>
      _canonical(a) == _canonical(b);

  String _canonical(Object? node) => jsonEncode(_sortKeys(node));

  Object? _sortKeys(Object? node) => switch (node) {
    Map() => {
      for (final key in (node.keys.map((k) => '$k').toList()..sort()))
        key: _sortKeys(node[key]),
    },
    List() => [for (final item in node) _sortKeys(item)],
    double() when node == node.truncateToDouble() && node.abs() < 1e15 =>
      node.toInt(),
    _ => node,
  };
}

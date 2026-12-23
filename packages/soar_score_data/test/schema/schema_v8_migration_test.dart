import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:postgres/postgres.dart' as pg;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';

/// Fails after the old table or check is gone, the worst moment.
class _FailingMigrationDatabase extends SoarScoreDatabase {
  _FailingMigrationDatabase(super.executor, {required super.profile});

  @override
  Future<void> customStatement(String statement, [List<dynamic>? args]) {
    if (statement.contains('RENAME TO "discipline_profiles"') ||
        statement.contains('ADD CONSTRAINT "discipline_profiles_type_check"')) {
      throw StateError('Simulated failure in the version 8 step');
    }
    return super.customStatement(statement, args);
  }
}

/// A database of an earlier version, made from its frozen snapshot.
class _OldDatabase extends SoarScoreDatabase {
  _OldDatabase(super.executor, {required super.profile, required this.version});

  final int version;

  @override
  int get schemaVersion => version;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      final dialect = executor.dialect == SqlDialect.sqlite
          ? 'sqlite'
          : 'postgres';
      final statements = await File('schema_snapshots/v${version}_$dialect.sql')
          .readAsLines();
      final tables = {for (final table in profileTables) table.actualTableName};
      for (final sql in statements) {
        final table =
            RegExp(r'^CREATE TABLE IF NOT EXISTS "([^"]+)"')
                .firstMatch(sql)
                ?.group(1) ??
            RegExp(
              r'\bON\s+"?([a-z_]+)"?',
              caseSensitive: false,
            ).firstMatch(sql)?.group(1);
        if (table == null) {
          throw StateError('Unrecognized snapshot statement: $sql');
        }
        if (tables.contains(table)) await m.database.customStatement(sql);
      }
    },
  );
}

/// One database that is opened several times, as different versions.
class _TestDatabase {
  _TestDatabase._(this._backend, this._directory, this._name, this._admin);

  static Future<_TestDatabase> create(Backend backend) async {
    final directory = await Directory.systemTemp.createTemp('soar-v8-');
    if (backend == Backend.sqlite) {
      return _TestDatabase._(backend, directory, null, null);
    }
    final name =
        'soar_v8_${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(1 << 24)}';
    final admin = await pg.Connection.open(
      postgresConfig!.named('postgres').toEndpoint(),
      settings: postgresConfig!.toSettings(),
    );
    await admin.execute('CREATE DATABASE "$name"');
    return _TestDatabase._(backend, directory, name, admin);
  }

  final Backend _backend;
  final Directory _directory;
  final String? _name;
  final pg.Connection? _admin;

  /// Opens the database that [open] makes, runs [body] and closes it.
  Future<void> use(
    SoarScoreDatabase Function(QueryExecutor executor) open,
    Future<void> Function(SoarScoreDatabase db) body,
  ) async {
    final db = open(
      _backend == Backend.sqlite
          ? NativeDatabase(File('${_directory.path}/database.sqlite'))
          : postgresConfig!.named(_name!).toPgDatabase(),
    );
    try {
      await body(db);
    } finally {
      await db.close();
    }
  }

  Future<void> delete() async {
    if (_admin case final admin?) {
      await admin.execute('DROP DATABASE IF EXISTS "$_name" WITH (FORCE)');
      await admin.close();
    }
    await _directory.delete(recursive: true);
  }
}

const _at = '2026-01-01T00:00:00Z';

String _insertProfile(String id, String type, {int version = 1}) =>
    'INSERT INTO discipline_profiles (id, type, version, name, description, '
    'category, default_landing_table_id, default_options, status, '
    'superseded_by, created_by, created_at, updated_by, updated_at) VALUES '
    "('$id', '$type', $version, 'Name $id', 'About $id', 'duration', "
    "'landing-1', '{\"decimal_places\":1}', 'published', NULL, 'system', "
    "'$_at', 'editor', '$_at')";

String _insertProjection(String id, String type, {required int revision}) =>
    'INSERT INTO publication_projections (id, publication_id, '
    'projection_revision, contest_revision, config_revision, '
    'matrix_revision, discipline_type, discipline_rules_version, '
    'calculation_version, contest_identity, participants, teams, '
    'matrix_info, scores, standings, calculation_metadata, published_at, '
    'published_by, client_mutation_id) VALUES '
    "('$id', 'publication-1', $revision, 2, 3, 4, '$type', 1, 'f3j-1', "
    "'{\"name\":\"Contest\"}', '[1]', '[2]', '[3]', '[4]', '[5]', "
    "'{\"a\":1}', '$_at', NULL, 'mutation-$id')";

/// Rows that point at the rebuilt tables or live in them. Every foreign key
/// is met, because the version 1 to 2 step checks them.
final _rows = [
  'INSERT INTO landing_tables (id, name, input_unit, created_at) VALUES '
      "('landing-1', 'Table', 'meters', '$_at')",
  _insertProfile('profile-f3l', 'F3L'),
  _insertProfile('profile-f3j', 'F3J'),
  "UPDATE discipline_profiles SET superseded_by = 'profile-f3l' "
      "WHERE id = 'profile-f3j'",
  'INSERT INTO discipline_config_fields (id, discipline_profile_id, '
      'field_key, field_type, name, required, display_order, created_at) '
      "VALUES ('field-1', 'profile-f3l', 'working_time', 'int', "
      "'Working Time', true, 1, '$_at')",
  'INSERT INTO contests (id, name, start_date_time, end_date_time, timezone, '
      'lifecycle_state, scoring_access, admin_lock, created_at, updated_at) '
      "VALUES ('contest-1', 'Contest', '$_at', '$_at', 'UTC', 'Running', "
      "'Open', 'Unlocked', '$_at', '$_at')",
  'INSERT INTO contest_configuration_revisions (id, contest_id, '
      'revision_number, discipline_profile_id, config, created_by, '
      "created_at) VALUES ('revision-1', 'contest-1', 1, 'profile-f3l', "
      "'{}', 'director', '$_at')",
];

final _serverRows = [
  'INSERT INTO publication_identities (id, contest_id, claim_status, '
      "visibility) VALUES ('publication-1', 'contest-1', 'Unclaimed', "
      "'Public')",
  _insertProjection('projection-1', 'F3L', revision: 1),
  _insertProjection('projection-2', 'ThermalDuration', revision: 2),
];

/// Every row of the tables the step touches or that point at them.
Future<Map<String, List<Map<String, Object?>>>> _read(
  SoarScoreDatabase db,
) async => {
  for (final table in [
    'discipline_profiles',
    'discipline_config_fields',
    'contest_configuration_revisions',
    if (db.profile == DatabaseProfile.server) 'publication_projections',
  ])
    table: [
      for (final row
          in await db.customSelect('SELECT * FROM $table ORDER BY id').get())
        row.data,
    ],
};

Future<void> _expectRefused(SoarScoreDatabase db, String sql) =>
    expectLater(db.customStatement(sql), throwsA(anything), reason: sql);

/// The definition of [table] in the version 8 snapshot, without the
/// `IF NOT EXISTS` that SQLite does not store.
Future<String> _snapshotSql(String table) async {
  final lines = await File('schema_snapshots/v8_sqlite.sql').readAsLines();
  final prefix = 'CREATE TABLE IF NOT EXISTS "$table" ';
  final line = lines.singleWhere((l) => l.startsWith(prefix));
  return 'CREATE TABLE "$table" '
      '${line.substring(prefix.length).replaceFirst(RegExp(r';$'), '')}';
}

Future<void> _expectShape(SoarScoreDatabase db, Backend backend) async {
  final tables = {
    'discipline_profiles': 'discipline_profiles_type_check',
    if (db.profile == DatabaseProfile.server)
      'publication_projections':
          'publication_projections_discipline_type_check',
  };
  for (final MapEntry(key: table, value: check) in tables.entries) {
    if (backend == Backend.sqlite) {
      final row = await db
          .customSelect(
            "SELECT sql AS s FROM sqlite_master WHERE type = 'table' AND name = '$table'",
          )
          .getSingle();
      expect(row.read<String>('s'), await _snapshotSql(table));
    } else {
      final rows = await db
          .customSelect(
            'SELECT CAST(conname AS text) AS n FROM pg_constraint '
            "WHERE conrelid = CAST('$table' AS regclass) AND contype = 'c' "
            "AND pg_get_constraintdef(oid) LIKE '%ThermalDuration%'",
          )
          .get();
      expect([for (final row in rows) row.read<String>('n')], [check]);
    }
  }
  if (backend == Backend.sqlite) {
    final left = await db
        .customSelect(
          r"SELECT name FROM sqlite_master WHERE name LIKE '%\_v8' ESCAPE '\'",
        )
        .get();
    expect(left, isEmpty);
    expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    final keys = await db.customSelect('PRAGMA foreign_keys').getSingle();
    expect(keys.read<bool>('foreign_keys'), isTrue);
  }
}

void main() {
  forEachBackend((backend) {
    late _TestDatabase database;
    setUp(() async => database = await _TestDatabase.create(backend));
    tearDown(() => database.delete());

    for (final profile in DatabaseProfile.values) {
      final server = profile == DatabaseProfile.server;

      for (final version in [1, 2, 3, 4, 5, 6, 7]) {
        test('${profile.name} upgrades v$version, keeps every row and then '
            'accepts F5L', () async {
          late final Map<String, List<Map<String, Object?>>> before;
          await database.use(
            (executor) =>
                _OldDatabase(executor, profile: profile, version: version),
            (db) async {
              for (final sql in [..._rows, if (server) ..._serverRows]) {
                await db.customStatement(sql);
              }
              before = await _read(db);
              expect(before['discipline_profiles'], hasLength(2));
              await _expectRefused(db, _insertProfile('new', 'F5L'));
              if (server) {
                await _expectRefused(
                  db,
                  _insertProjection('new', 'F5L', revision: 3),
                );
              }
            },
          );

          // Opened twice: the second time there is nothing left to do.
          for (var i = 0; i < 2; i++) {
            await database.use(
              (executor) => SoarScoreDatabase(executor, profile: profile),
              (db) async {
                expect(await _read(db), before);
                await _expectShape(db, backend);
              },
            );
          }

          await database.use(
            (executor) => SoarScoreDatabase(executor, profile: profile),
            (db) async {
              await db.customStatement(_insertProfile('profile-f5l', 'F5L'));
              await _expectRefused(db, _insertProfile('bad', 'F3B'));
              // The unique key and the foreign keys survived the rebuild.
              await _expectRefused(db, _insertProfile('twice', 'F5L'));
              await _expectRefused(
                db,
                "UPDATE discipline_config_fields SET discipline_profile_id = 'missing' WHERE id = 'field-1'",
              );
              await _expectRefused(
                db,
                "DELETE FROM discipline_profiles WHERE id = 'profile-f3l'",
              );
              if (server) {
                await db.customStatement(
                  _insertProjection('projection-3', 'F5L', revision: 3),
                );
                await _expectRefused(
                  db,
                  _insertProjection('bad', 'F3B', revision: 4),
                );
                await _expectRefused(
                  db,
                  _insertProjection('twice', 'F5L', revision: 3),
                );
              }
            },
          );
        });
      }

      test('${profile.name} rolls back a v8 upgrade that fails', () async {
        late final Map<String, List<Map<String, Object?>>> before;
        SoarScoreDatabase old(QueryExecutor executor) =>
            _OldDatabase(executor, profile: profile, version: 7);
        await database.use(old, (db) async {
          for (final sql in [..._rows, if (server) ..._serverRows]) {
            await db.customStatement(sql);
          }
          before = await _read(db);
        });
        await database.use(
          (executor) => _FailingMigrationDatabase(executor, profile: profile),
          (db) =>
              expectLater(db.customSelect('SELECT 1').get(), throwsStateError),
        );
        // Still version 7: it opens as such, unchanged.
        await database.use(old, (db) async {
          expect(await _read(db), before);
          await _expectRefused(db, _insertProfile('new', 'F5L'));
        });
        await database.use(
          (executor) => SoarScoreDatabase(executor, profile: profile),
          (db) async {
            expect(await _read(db), before);
            await _expectShape(db, backend);
          },
        );
      });
    }
  });
}

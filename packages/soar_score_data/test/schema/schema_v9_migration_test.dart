import 'dart:io';

import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/migration_database.dart';

const _at = '2026-01-01T00:00:00Z';

/// Two contests, one of them F3K, with their profiles and configurations.
final _rows = [
  'INSERT INTO landing_tables (id, name, input_unit, created_at) VALUES '
      "('landing-1', 'Table', 'meters', '$_at')",
  for (final type in ['F3K', 'F5J']) ...[
    'INSERT INTO discipline_profiles (id, type, version, name, description, '
        'category, default_landing_table_id, default_options, status, '
        'superseded_by, created_by, created_at, updated_by, updated_at) VALUES '
        "('profile-$type', '$type', 1, '$type', 'About $type', 'duration', "
        "'landing-1', '{}', 'published', NULL, 'system', '$_at', NULL, NULL)",
    'INSERT INTO contests (id, name, start_date_time, end_date_time, '
        'timezone, lifecycle_state, scoring_access, admin_lock, created_at, '
        "updated_at) VALUES ('contest-$type', '$type contest', '$_at', "
        "'$_at', 'UTC', 'Running', 'Open', 'Unlocked', '$_at', '$_at')",
    'INSERT INTO contest_configuration_revisions (id, contest_id, '
        'revision_number, discipline_profile_id, config, created_by, '
        "created_at) VALUES ('revision-$type', 'contest-$type', 1, "
        "'profile-$type', '{}', 'director', '$_at')",
  ],
];

Future<List<Map<String, Object?>>> _query(
  SoarScoreDatabase db,
  String sql,
) async => [for (final row in await db.customSelect(sql).get()) row.data];

Future<Map<String, List<Map<String, Object?>>>> _read(
  SoarScoreDatabase db,
) async => {
  for (final table in [
    'discipline_profiles',
    'contests',
    'contest_configuration_revisions',
  ])
    table: await _query(db, 'SELECT * FROM $table ORDER BY id'),
};

/// The tables, columns, constraints and indexes the database holds.
Future<List<Map<String, Object?>>> _shape(
  SoarScoreDatabase db,
  Backend backend,
) async => backend == Backend.sqlite
    ? _query(db, 'SELECT type, name, sql FROM sqlite_master ORDER BY name')
    : [
        ...await _query(
          db,
          'SELECT table_name, column_name, data_type, is_nullable, '
          'column_default FROM information_schema.columns '
          'WHERE table_schema = current_schema() '
          'ORDER BY table_name, column_name',
        ),
        ...await _query(
          db,
          'SELECT CAST(conname AS text) AS n, pg_get_constraintdef(oid) AS d '
          'FROM pg_constraint '
          'WHERE connamespace = CAST(current_schema() AS regnamespace) '
          'ORDER BY 1, 2',
        ),
        ...await _query(
          db,
          'SELECT CAST(indexname AS text) AS n, indexdef FROM pg_indexes '
          'WHERE schemaname = current_schema() ORDER BY 1',
        ),
      ];

Future<int> _version(SoarScoreDatabase db, Backend backend) async =>
    (await db
            .customSelect(
              backend == Backend.sqlite
                  ? 'SELECT user_version AS v FROM pragma_user_version'
                  : 'SELECT version AS v FROM __schema',
            )
            .getSingle())
        .read<int>('v');

void main() {
  test('version 9 changes no table', () async {
    for (final dialect in ['sqlite', 'postgres']) {
      expect(
        await File('schema_snapshots/v9_$dialect.sql').readAsString(),
        await File('schema_snapshots/v8_$dialect.sql').readAsString(),
      );
    }
  });

  forEachBackend((backend) {
    late MigrationTestDatabase database;
    setUp(() async => database = await MigrationTestDatabase.create(backend));
    tearDown(() => database.delete());

    for (final profile in DatabaseProfile.values) {
      test('${profile.name} upgrades a v8 database with contests and keeps '
          'every row', () async {
        late final Map<String, List<Map<String, Object?>>> rows;
        late final List<Map<String, Object?>> shape;
        await database.use(
          (executor) => OldDatabase(executor, profile: profile, version: 8),
          (db) async {
            for (final sql in _rows) {
              await db.customStatement(sql);
            }
            rows = await _read(db);
            shape = await _shape(db, backend);
            expect(rows['contests'], hasLength(2));
            expect(await _version(db, backend), 8);
          },
        );

        // Opened twice: the second time there is nothing left to do.
        for (var i = 0; i < 2; i++) {
          await database.use(
            (executor) => SoarScoreDatabase(executor, profile: profile),
            (db) async {
              expect(await _read(db), rows);
              expect(await _shape(db, backend), shape);
              expect(await _version(db, backend), 9);
            },
          );
        }
      });
    }
  });
}

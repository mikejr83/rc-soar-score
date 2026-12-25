# Plan: #1259 F5L discipline type and schema version 8

Ticket: [#1259](https://github.com/mikejr83/rc-soar-score/issues/1259), part of [#1258](https://github.com/mikejr83/rc-soar-score/issues/1258). Design: [ADR 0008](../../../docs/adr/0008-res-scoring-profiles.md).

## Goal

- `F5L` becomes a value of `DisciplineType` and of the two database checks that list the discipline types.
- The database schema goes from version 7 to 8 with an upgrade that keeps every row, on SQLite and PostgreSQL.
- Contest files of versions 1 to 7 still import into version 8.
- The service refuses to synchronize with an app below schema 8. That app is told to update and keeps working offline.

|                 |                                            |
| --------------- | ------------------------------------------ |
| Branch          | `feat/f3l-f5l-1259-f5l-type-and-schema-v8` |
| Branch from     | `feature/f3l-f5l`                          |
| Pull request to | `feature/f3l-f5l`                          |
| Depends on      | nothing                                    |
| Next ticket     | #1260, which needs this one merged         |

### Out of scope

Do not do any of this here, even where it looks unfinished:

- Scoring profiles, system profiles, landing tables, `SystemSeed.sequence` (#1260).
- The New Contest wizard and the configuration page (#1261).
- Score entry, the public site, demo data, release tooling and the other tickets of #1258.
- The two `'F5L'` lines in `packages/soar_score_core/lib/services/glider_score_contest_mapper.dart`. They already exist and stay as they are.

## How to work through this plan

1. Do the steps in order. Each step has everything it needs.
2. All paths are relative to the repository root. Run a command from the repository root unless the step names another directory. Commands are for Bash (Git Bash on Windows), unless a block says PowerShell.
3. A **Create** block is a whole new file. Do not type it: step 1 has a script that writes it from this document.
4. An **Edit** block gives text to find and the text that replaces it. The found text occurs exactly once in the file, unless the step says how often. If it is not there, stop and report.
5. Do not change a test to make it pass, except where a step says so.
6. Never edit a `.g.dart` file, a snapshot or `sync_payload_contract.txt` by hand. A command writes them.

## Before you start

```bash
git status --short
git fetch origin
git ls-remote --heads origin feature/f3l-f5l
git switch -c feat/f3l-f5l-1259-f5l-type-and-schema-v8 feature/f3l-f5l
```

Expected: `git status --short` prints nothing, and `git ls-remote` prints one line. If `git ls-remote` prints nothing, the feature branch is not on GitHub and the pull request cannot be opened. Report that, and continue with the steps.

Now check that the code is still what this plan was written for:

```bash
git grep -n "currentSchemaVersion = " -- packages/soar_score_data/lib/database.dart
git grep -n "minSchemaVersion = 6" -- packages/soar_score_core/lib/sync/sync_protocol.dart
git grep -n "f5l" -- packages/soar_score_core/lib/enums packages/soar_score_data/lib/schema
git ls-files "packages/soar_score_data/schema_snapshots/v*_sqlite.sql"
```

Expected, in order:

1. One line with `currentSchemaVersion = 7;`.
2. One line.
3. Nothing.
4. `v1` to `v7`, and no `v8`.

**Stop and report** if any of these differs.

Get the packages:

```bash
flutter pub get
git status --short
```

`flutter pub get`, `dart run` and `dart test` can change files that do not belong to this ticket: `pubspec.lock`, `apps/soar_score_contest/windows/flutter/generated_*` and `apps/soar_score_self_score/lib/l10n/app_localizations.dart`. Whenever one of these shows up in `git status`, restore it:

```bash
git checkout -- pubspec.lock apps/soar_score_contest/windows/flutter apps/soar_score_self_score/lib/l10n
```

On Windows, one test fails **before** you change anything: `test/sync/sync_payload_contract_test.dart` in `packages/soar_score_core`. Its message lists every file with `\r` at the end of the old value, because Git checked the file out with Windows line endings. This is known. Step 6 rewrites the file and the test then passes.

## Step 1: write the new files

Create the file `.dart_tool/extract_plan.dart` with this content. The folder is ignored by Git, so the script is never committed.

```dart
import 'dart:io';

/// Writes every "#### Create" block of a plan to its file.
void main(List<String> args) {
  final lines = File(args.single).readAsLinesSync();
  for (var i = 0; i < lines.length; i++) {
    final path = RegExp(r'^#### Create `(.+)`$').firstMatch(lines[i])?[1];
    if (path == null) continue;
    var start = i + 1;
    while (!lines[start].startsWith('`' * 3)) {
      start++;
    }
    final fence = RegExp('^`+').stringMatch(lines[start])!;
    final end = lines.indexOf(fence, start + 1);
    File(path)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync('${lines.sublist(start + 1, end).join('\n')}\n');
    stdout.writeln('wrote $path');
  }
}
```

Run it:

```bash
dart run .dart_tool/extract_plan.dart plan/implementation/f3l-f5l/1259-f5l-type-and-schema-v8.md
```

Expected: exactly these two lines.

```text
wrote packages/soar_score_data/lib/schema/schema_v8_upgrade.dart
wrote packages/soar_score_data/test/schema/schema_v8_migration_test.dart
```

The two files are printed in steps 3 and 4. You do not need to read them to do the steps.

## Step 2: add the value

#### Edit `packages/soar_score_core/lib/enums/discipline_type.dart`

`f5l` goes last. The database list has the same order, and a test compares the two.

Find:

```dart
  @JsonValue('F3K')
  f3k,
```

Replace with:

```dart
  @JsonValue('F3K')
  f3k,
  @JsonValue('F5L')
  f5l,
```

#### Edit `packages/soar_score_data/lib/schema/enum_values.dart`

Find:

```dart
  'F3L',
  'F3K',
];
```

Replace with:

```dart
  'F3L',
  'F3K',
  'F5L',
];
```

Generate the serialization code. Run each command in the directory shown. They can run at the same time.

```bash
(cd packages/soar_score_core && dart run build_runner build --delete-conflicting-outputs)
(cd packages/soar_score_data && dart run build_runner build --delete-conflicting-outputs)
git diff --stat -- "*.g.dart"
```

Expected: both builds end with `Built with build_runner`, and `git diff --stat` shows one added line in each of these two files:

- `packages/soar_score_core/lib/models/discipline/discipline_profile.g.dart`
- `packages/soar_score_core/lib/models/publication/publication_projection.g.dart`

`database.g.dart` does not change, because it refers to the list by name. Git may show other `.g.dart` files in `git status` because of line endings; they have no differences, and `git add` drops them.

Now the places that list every discipline.

#### Edit `apps/soar_score_contest/lib/services/scoring/score_entry_settings.dart`

This is the only exhaustive `switch` on `DisciplineType` in the repository. Without this edit the contest app does not compile. #1260 replaces the line again.

Find:

```dart
  /// decimal place, the other disciplines whole seconds. F3L and F3K ship no
  /// scoring profile yet and resolve to 0.
```

Replace with:

```dart
  /// decimal place, the other disciplines whole seconds. F3L, F5L and F3K ship
  /// no scoring profile yet and resolve to 0.
```

Find:

```dart
      DisciplineType.f3l || DisciplineType.f3k => const <String, Object?>{},
```

Replace with:

```dart
      DisciplineType.f3l ||
      DisciplineType.f5l ||
      DisciplineType.f3k => const <String, Object?>{},
```

#### Edit `packages/soar_score_api_handlers/lib/handlers/participant_views.dart`

The constant `_disciplineText` at the end of the file. The compiler does not find this one: a missing entry shows as an empty text.

Find:

```dart
  DisciplineType.f3k: 'F3K',
};
```

Replace with:

```dart
  DisciplineType.f3k: 'F3K',
  DisciplineType.f5l: 'F5L',
};
```

#### Edit `packages/soar_score_core/test/models/discipline/discipline_profile_test.dart`

Find:

```dart
        DisciplineType.f3k: 'F3K',
```

Replace with:

```dart
        DisciplineType.f3k: 'F3K',
        DisciplineType.f5l: 'F5L',
```

Check:

```bash
(cd packages/soar_score_core && dart test test/models/discipline)
(cd packages/soar_score_data && dart test test/schema/enum_values_test.dart)
```

Expected: `All tests passed!` twice.

## Step 3: the upgrade

SQLite cannot change a check in place, so the upgrade builds each table again: create a new table, copy the rows, drop the old table, rename the new one. PostgreSQL drops the old check and adds a new one. The SQL is written out in full, because a shipped upgrade must never change when the table definitions change later.

Step 1 already wrote this file.

#### Create `packages/soar_score_data/lib/schema/schema_v8_upgrade.dart`

```dart
import 'package:drift/drift.dart';

/// Schema version 7 to 8 (F5L, #1259): the discipline type checks of
/// `discipline_profiles` and `publication_projections` also accept `F5L`.
///
/// Frozen: a shipped version's step is never edited; later changes go in the
/// next step. The SQL is therefore written out here and does not use the
/// current table definitions or `disciplineTypeValues`.
///
/// Every row is kept. Everything runs in one transaction, and a table that
/// already accepts `F5L` or does not exist (the native profile has no
/// `publication_projections`) is skipped, so the step is safe to repeat.
Future<void> upgradeVersion7To8(GeneratedDatabase db) =>
    db.executor.dialect == SqlDialect.sqlite
    ? _upgradeSqlite(db)
    : _upgradePostgres(db);

const _typesV8 = "'ALES', 'ThermalDuration', 'F3J', 'F5J', 'F3L', 'F3K', 'F5L'";

/// SQLite cannot change a CHECK in place, so each table is built again under
/// a temporary name, filled, and renamed.
Future<void> _upgradeSqlite(GeneratedDatabase db) async {
  // Other tables point at discipline_profiles. Foreign keys cannot be
  // switched off inside a transaction, so do it before one (they are already
  // off while Drift upgrades, but do not rely on that) and restore them
  // afterwards.
  final keysWereOn = (await db.customSelect('PRAGMA foreign_keys').getSingle())
      .read<bool>('foreign_keys');
  if (keysWereOn) await db.customStatement('PRAGMA foreign_keys = OFF');
  try {
    await db.transaction(() async {
      final brokenBefore = await _brokenForeignKeys(db);
      for (final MapEntry(key: table, value: columns)
          in _sqliteColumnsV8.entries) {
        await _rebuildSqliteTable(db, table, columns);
      }
      final brokenAfter = await _brokenForeignKeys(db);
      if (brokenAfter > brokenBefore) {
        throw StateError(
          'The upgrade broke ${brokenAfter - brokenBefore} foreign keys.',
        );
      }
    });
  } finally {
    if (keysWereOn) await db.customStatement('PRAGMA foreign_keys = ON');
  }
}

Future<int> _brokenForeignKeys(GeneratedDatabase db) async =>
    (await db.customSelect('PRAGMA foreign_key_check').get()).length;

Future<void> _rebuildSqliteTable(
  GeneratedDatabase db,
  String table,
  List<String> definition,
) async {
  final existing = await db
      .customSelect(
        "SELECT sql AS s FROM sqlite_master WHERE type = 'table' AND name = '$table'",
      )
      .getSingleOrNull();
  if (existing == null || existing.read<String>('s').contains("'F5L'")) return;
  final columns = [
    for (final part in definition)
      if (part.startsWith('"')) part.substring(0, part.indexOf('"', 1) + 1),
  ].join(', ');
  await db.customStatement(
    'CREATE TABLE "${table}_v8" (${definition.join(', ')})',
  );
  await db.customStatement(
    'INSERT INTO "${table}_v8" ($columns) SELECT $columns FROM "$table"',
  );
  await db.customStatement('DROP TABLE "$table"');
  await db.customStatement('ALTER TABLE "${table}_v8" RENAME TO "$table"');
}

/// Each table's columns and table constraints in version 8. A column starts
/// with its quoted name; a table constraint does not.
const _sqliteColumnsV8 = {
  'discipline_profiles': [
    '"id" TEXT NOT NULL',
    '"type" TEXT NOT NULL CHECK("type" IN ($_typesV8))',
    '"version" INTEGER NOT NULL',
    '"name" TEXT NOT NULL',
    '"description" TEXT NULL',
    '"category" TEXT NOT NULL CHECK("category" IN (\'duration\', \'multiple\', \'other\'))',
    '"default_landing_table_id" TEXT NULL REFERENCES landing_tables (id)',
    '"default_options" TEXT NULL',
    '"status" TEXT NOT NULL CHECK("status" IN (\'drafted\', \'published\', \'superseded\'))',
    '"superseded_by" TEXT NULL REFERENCES discipline_profiles (id)',
    '"created_by" TEXT NOT NULL',
    '"created_at" TEXT NOT NULL',
    '"updated_by" TEXT NULL',
    '"updated_at" TEXT NULL',
    'PRIMARY KEY ("id")',
    'UNIQUE ("type", "version")',
  ],
  'publication_projections': [
    '"id" TEXT NOT NULL',
    '"publication_id" TEXT NOT NULL REFERENCES publication_identities (id)',
    '"projection_revision" INTEGER NOT NULL',
    '"contest_revision" INTEGER NOT NULL',
    '"config_revision" INTEGER NOT NULL',
    '"matrix_revision" INTEGER NOT NULL',
    '"discipline_type" TEXT NOT NULL CHECK("discipline_type" IN ($_typesV8))',
    '"discipline_rules_version" INTEGER NOT NULL',
    '"calculation_version" TEXT NOT NULL',
    '"contest_identity" TEXT NOT NULL',
    '"participants" TEXT NULL',
    '"teams" TEXT NULL',
    '"matrix_info" TEXT NULL',
    '"scores" TEXT NULL',
    '"standings" TEXT NULL',
    '"calculation_metadata" TEXT NULL',
    '"published_at" TEXT NOT NULL',
    '"published_by" TEXT NULL REFERENCES accounts (id)',
    '"client_mutation_id" TEXT NOT NULL',
    'PRIMARY KEY ("id")',
    'UNIQUE ("publication_id", "projection_revision")',
    'UNIQUE ("publication_id", "client_mutation_id")',
  ],
};

/// PostgreSQL drops the old check and adds the new one. The old one is found
/// by what it says, not by its generated name.
Future<void> _upgradePostgres(GeneratedDatabase db) => db.transaction(() async {
  const columns = {
    'discipline_profiles': 'type',
    'publication_projections': 'discipline_type',
  };
  for (final MapEntry(key: table, value: column) in columns.entries) {
    final checks = await db
        .customSelect(
          'SELECT CAST(con.conname AS text) AS n, '
          'pg_get_constraintdef(con.oid) AS d '
          'FROM pg_constraint con '
          'JOIN pg_class rel ON rel.oid = con.conrelid '
          'JOIN pg_namespace nsp ON nsp.oid = rel.relnamespace '
          'WHERE nsp.nspname = current_schema() '
          "AND rel.relname = '$table' AND con.contype = 'c' "
          "AND pg_get_constraintdef(con.oid) LIKE '%ThermalDuration%'",
        )
        .get();
    // No check means the table is not in this profile.
    if (checks.isEmpty) continue;
    if (checks.any((c) => c.read<String>('d').contains("'F5L'"))) continue;
    for (final check in checks) {
      await db.customStatement(
        'ALTER TABLE "$table" DROP CONSTRAINT "${check.read<String>('n')}"',
      );
    }
    await db.customStatement(
      'ALTER TABLE "$table" ADD CONSTRAINT "${table}_${column}_check" '
      'CHECK ("$column" IN ($_typesV8))',
    );
  }
});
```

#### Edit `packages/soar_score_data/lib/database.dart`

Find:

```dart
import 'schema/enum_values.dart';
```

Replace with:

```dart
import 'schema/enum_values.dart';
import 'schema/schema_v8_upgrade.dart';
```

Find:

```dart
  static const int currentSchemaVersion = 7;
```

Replace with:

```dart
  static const int currentSchemaVersion = 8;
```

Find:

```dart
      if (from < 1 || to != 7 || from >= to) {
```

Replace with:

```dart
      if (from < 1 || to != 8 || from >= to) {
```

Find:

```dart
      await _upgradeVersion6To7();
    },
```

Replace with:

```dart
      if (from <= 6) await _upgradeVersion6To7();
      await upgradeVersion7To8(this);
    },
```

Do not change `_upgradeVersion1To2` to `_upgradeVersion6To7`. Version 7 shipped in v0.2.1, so those steps are frozen.

Write the snapshots of version 8. Run this in `packages/soar_score_data`, once, after the edits above:

```bash
(cd packages/soar_score_data && dart run tool/export_schema_snapshot.dart)
git diff --no-index --stat packages/soar_score_data/schema_snapshots/v7_sqlite.sql packages/soar_score_data/schema_snapshots/v8_sqlite.sql
git diff --no-index --stat packages/soar_score_data/schema_snapshots/v7_postgres.sql packages/soar_score_data/schema_snapshots/v8_postgres.sql
```

Expected: `Wrote schema_snapshots/v8_sqlite.sql` and `Wrote schema_snapshots/v8_postgres.sql`. Compared with version 7, each file differs in exactly two lines, `discipline_profiles` and `publication_projections`, and only by `, 'F5L'`. `git diff --no-index` ends with exit code 1 when files differ; that is not an error. On Windows every line can count as changed because of line endings; then add `--ignore-space-at-eol` to the command.

If the tool says a `v8` file already exists, you ran it before. Delete the two `v8` files and run it again. Never delete a `v1` to `v7` file.

## Step 4: test the upgrade

Step 1 already wrote this file.

#### Create `packages/soar_score_data/test/schema/schema_v8_migration_test.dart`

```dart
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
```

What it proves, for the native and the server profile and for each start version 1 to 7:

| Test                                                                       | Checks                                                                                                                                                                                                                                       |
| -------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `<profile> upgrades v<n>, keeps every row and then accepts F5L` (14 tests) | `F5L` is refused before. Every column of every row is the same after. The upgrade can run twice. The table definition is the one in the snapshot. `F5L` is accepted after and `F3B` is not. The unique keys and the foreign keys still work. |
| `<profile> rolls back a v8 upgrade that fails` (2 tests)                   | A failure after the old table or check is gone leaves version 7 with every row. The next start upgrades normally.                                                                                                                            |

Check on SQLite:

```bash
(cd packages/soar_score_data && dart test test/schema)
```

Expected: `All tests passed!`. The PostgreSQL groups are reported as skipped. A skip is not a pass.

Check on PostgreSQL. This needs Docker. Use the script for your shell:

```bash
./scripts/test-postgres.sh -- test/schema
```

```powershell
./scripts/test-postgres.ps1 -- test/schema
```

Expected: `postgres tests PASSED`, and in the output of `test/schema` no line `no PostgreSQL instance configured`. The `.sh` script also runs the server's `test/api_slice` tests; they must pass too.

- If the script says `docker was not found` or `The Docker daemon is not running`, do not install or start anything. Continue, and write "PostgreSQL not run locally" in the pull request. The CI job `Test (data)` runs these tests on PostgreSQL, and the pull request must not be merged before that job is green.
- If a PostgreSQL test **fails**, stop and report the full output. Do not change the SQL yourself. See [Difficulty](#difficulty-and-model).

## Step 5: contest files

#### Edit `packages/soar_score_data/lib/exchange/contest_importer.dart`

In `_versionRefusals`. Without this edit the app refuses every file written by an earlier version.

Find:

```dart
        !((_db.schemaVersion == 7 &&
            header.schemaVersion <= 6 &&
```

Replace with:

```dart
        !((_db.schemaVersion == 8 &&
            header.schemaVersion <= 7 &&
```

#### Edit `packages/soar_score_data/test/exchange/contest_exchange_test.dart`

Find:

```dart
      (json['header'] as Map)['schema_version'] = 8;
```

Replace with:

```dart
      (json['header'] as Map)['schema_version'] = 9;
```

Find:

```dart
        allOf(contains('8'), contains('${target.db.schemaVersion}')),
```

Replace with:

```dart
        allOf(contains('9'), contains('${target.db.schemaVersion}')),
```

Find:

```dart
    test('a version 6 contest export imports into version 7', () async {
```

Replace with:

```dart
    test('a version 7 contest export imports into version 8', () async {
      final file = await source.exportNamed(_autumn);
      final json = file.toJson();
      (json['header'] as Map)['schema_version'] = 7;
      final previous = ExchangeFile.decode(utf8.encode(jsonEncode(json)));
      final result = await importInspection(previous);
      expect(result.contestId.value, file.header.contestId);
    });

    test('a version 6 contest export imports into version 8', () async {
```

Find:

```dart
a version 5 contest export imports into version 7
```

Replace with:

```dart
a version 5 contest export imports into version 8
```

Check:

```bash
(cd packages/soar_score_data && dart test test/exchange/contest_exchange_test.dart)
```

Expected: `All tests passed!`.

## Step 6: the synchronization floor

#### Edit `packages/soar_score_core/lib/sync/sync_protocol.dart`

Find:

```dart
  /// the synced payloads change without this being looked at. Schema 6 added
  /// review requests; 7 changed no synced payload, so 6 is the floor. See
  /// docs/releasing.md.
  static const int minSchemaVersion = 6;
```

Replace with:

```dart
  /// the synced payloads change without this being looked at. Schema 8 added
  /// the discipline type `F5L`, which an older client cannot read, so 8 is the
  /// floor. See docs/releasing.md.
  static const int minSchemaVersion = 8;
```

#### Edit `packages/soar_score_api_handlers/test/handlers/sync_version_negotiation_test.dart`

Make the edits in this order.

Find:

```dart
`SyncProtocol.minSchemaVersion` (6) up
```

Replace with:

```dart
`SyncProtocol.minSchemaVersion` (8) up
```

Find:

```dart
schemaRevision: 7
```

Replace with:

```dart
schemaRevision: 8
```

Find:

```dart
int schema = 7}
```

Replace with:

```dart
int schema = 8}
```

Find:

```dart
expect(json['min_schema_version'], 6);
```

Replace with:

```dart
expect(json['min_schema_version'], 8);
```

Find:

```dart
expect(json['max_schema_version'], 7);
```

Replace with:

```dart
expect(json['max_schema_version'], 8);
```

Find:

```dart
      body: exchange(schema: 8),
```

Replace with:

```dart
      body: exchange(schema: 9),
```

Find:

```dart
      body: exchange(schema: 5),
```

Replace with:

```dart
      body: exchange(schema: 7),
```

#### Edit `apps/soar_score_server/test/sync_slice/old_schema_update_test.dart`

The first test now proves the acceptance criterion: an app on schema 7 is told to update, sends nothing, and keeps its local data and its waiting change.

Find:

```dart
/// (6) up to the database's (7), so "old" here means below that floor (5), and
/// a client on schema 6 (v0.2.0) syncs instead of being told to update (issue
/// #90).
```

Replace with:

```dart
/// (8) up to the database's (8), so "old" here means below that floor: schema 7
/// (v0.2.1), which cannot read the discipline type `F5L` (#1259). A client on
/// the oldest accepted schema syncs instead of being told to update (issue
/// #90).
```

Find:

```dart
          schemaVersion: 5,
```

Replace with:

```dart
          schemaVersion: 7,
```

Find (2 times: replace every one):

```dart
exchangeWith(5,
```

Replace with:

```dart
exchangeWith(7,
```

Find:

```dart
    test('an installation on the previous schema within the range still '
        'syncs', () async {
      final previous = await
```

Replace with:

```dart
    test('an installation on the oldest accepted schema still syncs', () async {
      final oldest = await
```

Find:

```dart
        label: 'v0.2.0 app build',
```

Replace with:

```dart
        label: 'Oldest accepted app build',
```

Find:

```dart
      addTearDown(previous.close);
```

Replace with:

```dart
      addTearDown(oldest.close);
```

Find:

```dart
RolesService(previous.repository)
```

Replace with:

```dart
RolesService(oldest.repository)
```

Find:

```dart
      expect(await previous.sync(scope), isNull);
      expect(await previous.pendingCount(scope), 0);
```

Replace with:

```dart
      expect(await oldest.sync(scope), isNull);
      expect(await oldest.pendingCount(scope), 0);
```

`packages/soar_score_core/test/services/sync/sync_versions_test.dart`, `apps/soar_score_server/test/handler_test.dart` and the contest-app tests read the constants, so they need no change.

Refresh the fingerprint of the synchronized data. This is allowed here because the floor was raised for exactly this change. Bash:

```bash
(cd packages/soar_score_core && UPDATE_SYNC_CONTRACT=1 dart test test/sync/sync_payload_contract_test.dart)
```

PowerShell, in `packages/soar_score_core`:

```powershell
$env:UPDATE_SYNC_CONTRACT = '1'; dart test test/sync/sync_payload_contract_test.dart; Remove-Item Env:UPDATE_SYNC_CONTRACT
```

Then:

```bash
git diff -- packages/soar_score_core/test/sync/sync_payload_contract.txt
```

Expected: exactly three changed lines: `minSchemaVersion 6` to `minSchemaVersion 8`, `lib/enums/discipline_type.dart` and `lib/sync/sync_protocol.dart`. **Stop and report** if any other line changed.

Check, with the variable **not** set. The three can run at the same time:

```bash
(cd packages/soar_score_core && dart test test/sync test/services/sync)
(cd packages/soar_score_api_handlers && dart test test/handlers/sync_version_negotiation_test.dart)
(cd apps/soar_score_server && dart test test/sync_slice/old_schema_update_test.dart test/handler_test.dart)
```

Expected: `All tests passed!` three times.

## Step 7: documents

#### Edit `plan/data-model/enumerations.md`

In the rows `DisciplineProfile` / `type` and `PublicationProjection` / `discipline_type`. Remove the text; nothing replaces it. Prettier fixes the width of the table afterwards.

Find (2 times: replace every one):

```markdown
. `F5L` is planned for schema version 8
```

Replace with:

```markdown

```

#### Edit `plan/data-model/entities/discipline_profile.md`

Remove the text; nothing replaces it.

Find:

```markdown
. `F5L` is planned for schema version 8
```

Replace with:

```markdown

```

#### Edit `plan/data-model/entities/publication_projection.md`

Remove the text; nothing replaces it.

Find:

```markdown
. `F5L` is planned for schema version 8
```

Replace with:

```markdown

```

#### Edit `plan/data-model/examples/disciplines/f5l.md`

Remove only the last sentence of the note. The "Planned, not shipped" part stays until #1260.

Find:

```markdown
`F5L` needs schema version 8.
```

Replace with:

```markdown

```

#### Edit `docs/releasing.md`

Find:

```markdown
Floor history: schema 6 (v0.2.0) added review requests, so the floor is 6;
schema 7 (v0.2.1) changed nothing that is synced.
```

Replace with:

```markdown
Floor history: schema 6 (v0.2.0) added review requests, so the floor was 6;
schema 7 (v0.2.1) changed nothing that is synced. Schema 8 added the discipline
type `F5L`, which older apps cannot read, so the floor is 8. The first release
with schema 8 is a breaking release: follow the order above.
```

#### Edit `packages/soar_score_data/schema_snapshots/README.md`

The found text is the end of the file. Add a section after it.

Find:

```markdown
Because the Windows app reaches users only after Store certification, submit the Store version before deploying the server (see `docs/releasing.md`).
```

Replace with:

```markdown
Because the Windows app reaches users only after Store certification, submit the Store version before deploying the server (see `docs/releasing.md`).

## Version 8 upgrade and release compatibility

Version 8 adds `F5L` to the discipline types that `discipline_profiles.type` and `publication_projections.discipline_type` accept (#1259). On SQLite both tables are built again with the new check in one transaction, because SQLite cannot change a check in place; on PostgreSQL the old check is dropped and the new one added. Every row is kept and no other column, key or table changes. The native profile has no `publication_projections`, so only `discipline_profiles` changes there. The step skips a table that already accepts `F5L`. Version 8 snapshots are frozen baselines for subsequent changes. Contest imports accept versions 1 through 8.

Version 8 raises `SyncProtocol.minSchemaVersion` to 8, because older apps cannot read an `F5L` profile or contest. An installation on version 7 or earlier is told to update (426) and keeps working offline. Follow the order for a breaking change in `docs/releasing.md`.
```

Format and check:

```bash
npx prettier --write plan/data-model/enumerations.md plan/data-model/entities/discipline_profile.md plan/data-model/entities/publication_projection.md plan/data-model/examples/disciplines/f5l.md docs/releasing.md packages/soar_score_data/schema_snapshots/README.md
npx prettier --check "**/*.md"
git grep -n "planned for schema version 8"
```

Expected: `All matched files use Prettier code style!`, and `git grep` prints nothing outside `plan/implementation/`. ADR 0008 keeps "now 6", because it describes the moment of the decision.

## Step 8: final checks

```bash
dart format packages apps
git diff --name-only
melos analyze --fatal-infos
melos test --scope="soar_score_core" --scope="soar_score_api" --scope="soar_score_api_handlers" --scope="soar_score_sync" -c 2
melos test --scope="soar_score_data" --scope="soar_score_server" -c 2
melos test --scope="soar_score_contest"
```

If `melos` is not on the PATH, use `dart run melos` in its place. Expected: no analysis issues and no failed test. If a test fails, run the same test on `feature/f3l-f5l` in a clean checkout before you decide that it was already failing, and report it.

Then restore the files listed in [Before you start](#before-you-start) and look at what is left:

```bash
git status --short
```

Expected: these files and no others.

```text
apps/soar_score_contest/lib/services/scoring/score_entry_settings.dart
apps/soar_score_server/test/sync_slice/old_schema_update_test.dart
docs/releasing.md
packages/soar_score_api_handlers/lib/handlers/participant_views.dart
packages/soar_score_api_handlers/test/handlers/sync_version_negotiation_test.dart
packages/soar_score_core/lib/enums/discipline_type.dart
packages/soar_score_core/lib/models/discipline/discipline_profile.g.dart
packages/soar_score_core/lib/models/publication/publication_projection.g.dart
packages/soar_score_core/lib/sync/sync_protocol.dart
packages/soar_score_core/test/models/discipline/discipline_profile_test.dart
packages/soar_score_core/test/sync/sync_payload_contract.txt
packages/soar_score_data/lib/database.dart
packages/soar_score_data/lib/exchange/contest_importer.dart
packages/soar_score_data/lib/schema/enum_values.dart
packages/soar_score_data/lib/schema/schema_v8_upgrade.dart
packages/soar_score_data/schema_snapshots/README.md
packages/soar_score_data/schema_snapshots/v8_postgres.sql
packages/soar_score_data/schema_snapshots/v8_sqlite.sql
packages/soar_score_data/test/exchange/contest_exchange_test.dart
packages/soar_score_data/test/schema/schema_v8_migration_test.dart
plan/data-model/entities/discipline_profile.md
plan/data-model/entities/publication_projection.md
plan/data-model/enumerations.md
plan/data-model/examples/disciplines/f5l.md
```

Do not commit anything under `graphify-out/`. `AGENTS.md` says generated graph data is not committed. Restore it if a hook changed it.

## Step 9: commit and pull request

Make two commits. End each message with the attribution lines your own session gives you.

1. `feat(data): add F5L and schema version 8`: everything except the files of the second commit.
2. `docs: record schema version 8 and its sync floor`: `docs/releasing.md`, `schema_snapshots/README.md` and the four files in `plan/data-model/`.

Open the pull request against `feature/f3l-f5l`, not `master`:

- **Title:** `feat(data): add the F5L discipline type and schema version 8`
- **Body:** what changed (type, upgrade, import rule, floor 8, fingerprint); "Implements #1259, part of #1258"; that every release from now on is a breaking synchronization release (#1267); whether PostgreSQL ran locally; the checks you ran. Say "Implements", because "Closes" has no effect on a branch other than `master`.

CI runs on pull requests to `feature/**`. Wait for it and report the result. `Test (data)` and `Test (server)` run on PostgreSQL.

## Stop and report

Stop, change nothing more and report when:

- a check in "Before you start" differs, or a text to find is not in its file;
- a PostgreSQL test fails;
- a snapshot differs from version 7 in anything but `'F5L'`;
- the fingerprint changes in more than the three lines;
- a test fails that this plan does not mention.

## Mistakes to avoid

- Adding `f5l` next to `f3l` instead of last.
- Using Drift's `alterTable` in the upgrade. It takes the current table definition, so the shipped step would change with the next schema version.
- Adding a `PRAGMA foreign_key_check` that fails on any broken key. The tests for versions 2 to 7 insert single rows without their parents. The upgrade compares the count before and after for this reason.
- Editing an earlier migration test, snapshot or upgrade step.
- Keeping the floor at 6 or 7 to make a test pass.
- Refreshing the fingerprint before the last edit in `packages/soar_score_core/lib`.
- Running a full `git checkout -- .` to clean up. It deletes your work.

## Acceptance criteria

| Criterion                                                                       | Where                                                                    |
| ------------------------------------------------------------------------------- | ------------------------------------------------------------------------ |
| A version 7 database with contests upgrades on both databases with nothing lost | Steps 3 and 4: `schema_v8_migration_test.dart`, on SQLite and PostgreSQL |
| Contest files from version 7 and earlier still import                           | Step 5: `contest_exchange_test.dart`, versions 1 to 7                    |
| An app on schema 7 is told to update and still works offline                    | Step 6: `old_schema_update_test.dart`, first and third test              |
| `F5L` in `DisciplineType` with its display text                                 | Step 2                                                                   |
| Floor 8, fingerprint and floor history                                          | Steps 6 and 7                                                            |
| No "planned" note for the type in the data model documents                      | Step 7                                                                   |

## Difficulty and model

**Medium.** The migration is the only part that can damage data, and it is written out in full here.

- **Recommended: Haiku, low reasoning.** Every step is a copy, an exact replacement or a command, and each has a check.
- **Exception: a failing PostgreSQL test.** Do not let Haiku repair it. Hand step 3 to Opus with high reasoning, with the output of the failing test. A weak model tends to loosen the test or the check.
- The reviewer should read `schema_v8_upgrade.dart` line by line, with the PostgreSQL part first.

### What was tried before this plan was written

All edits and new files were applied to a copy of the repository at `1e2f7cd5`.

- **Compiled, analyzed and passed:** every Dart snippet; `test/schema` and `contest_exchange_test.dart` on SQLite; the tests named in steps 2 and 6; analysis of core, data, API handlers, server and the contest app.
- **Compiled but not run:** everything on PostgreSQL. No PostgreSQL server was available. `_upgradePostgres` follows the pattern of the earlier steps, but step 4 is its first real run.
- **Not run:** the complete `melos test` of step 8.

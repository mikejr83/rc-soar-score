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

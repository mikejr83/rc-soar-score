import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:postgres/postgres.dart' as pg;
import 'package:soar_score_data/soar_score_data.dart';

import 'backends.dart';

/// A database of an earlier version, made from its frozen snapshot.
class OldDatabase extends SoarScoreDatabase {
  OldDatabase(super.executor, {required super.profile, required this.version});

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
class MigrationTestDatabase {
  MigrationTestDatabase._(
    this._backend,
    this._directory,
    this._name,
    this._admin,
  );

  static Future<MigrationTestDatabase> create(Backend backend) async {
    final directory = await Directory.systemTemp.createTemp('soar-migration-');
    if (backend == Backend.sqlite) {
      return MigrationTestDatabase._(backend, directory, null, null);
    }
    final name =
        'soar_migration_${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(1 << 24)}';
    final admin = await pg.Connection.open(
      postgresConfig!.named('postgres').toEndpoint(),
      settings: postgresConfig!.toSettings(),
    );
    await admin.execute('CREATE DATABASE "$name"');
    return MigrationTestDatabase._(backend, directory, name, admin);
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

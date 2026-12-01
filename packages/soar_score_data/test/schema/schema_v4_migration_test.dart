import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:postgres/postgres.dart' as pg;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';

/// Recreates the version 3 schema from its snapshot: the live-lane index still covers
/// `Reflight` rows.
class _Version3Database extends SoarScoreDatabase {
  _Version3Database(super.executor, {required super.profile});

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      final dialect = executor.dialect == SqlDialect.sqlite
          ? 'sqlite'
          : 'postgres';
      final statements = await File('schema_snapshots/v3_$dialect.sql')
          .readAsLines();
      final tables = {for (final t in profileTables) t.actualTableName};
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
    beforeOpen: (_) async {
      if (executor.dialect == SqlDialect.sqlite) {
        await customStatement('PRAGMA foreign_keys = ON');
      }
    },
  );
}

Future<String> _laneIndex(GeneratedDatabase db) async {
  final sql = db.executor.dialect == SqlDialect.sqlite
      ? "SELECT sql AS def FROM sqlite_master WHERE type = 'index' AND name = 'matrix_assignments_live_lane'"
      : "SELECT indexdef AS def FROM pg_indexes WHERE schemaname = current_schema() AND indexname = 'matrix_assignments_live_lane'";
  return (await db.customSelect(sql).getSingle()).read<String>('def');
}

void main() => forEachBackend((backend) {
  for (final databaseProfile in DatabaseProfile.values) {
    test(
      '${databaseProfile.name} upgrades version 3 to 4: the lane index leaves out re-flights',
      () async {
        final temp = await Directory.systemTemp.createTemp('soar-v4-test-');
        pg.Connection? admin;
        String? databaseName;
        SoarScoreDatabase? openDatabase;
        QueryExecutor openExecutor() {
          if (backend == Backend.sqlite) {
            return NativeDatabase(File('${temp.path}/v3.sqlite'));
          }
          return postgresConfig!.named(databaseName!).toPgDatabase();
        }

        try {
          if (backend == Backend.postgres) {
            databaseName =
                'soar_v4_${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(1 << 24)}';
            admin = await pg.Connection.open(
              postgresConfig!.named('postgres').toEndpoint(),
              settings: postgresConfig!.toSettings(),
            );
            await admin.execute('CREATE DATABASE "$databaseName"');
          }
          final old = _Version3Database(
            openExecutor(),
            profile: databaseProfile,
          );
          openDatabase = old;
          expect(await _laneIndex(old), isNot(contains('Reflight')));
          await old.close();
          openDatabase = null;

          for (var open = 0; open < 2; open++) {
            // The second open finds version 4 in place and changes nothing.
            final upgraded = SoarScoreDatabase(
              openExecutor(),
              profile: databaseProfile,
            );
            openDatabase = upgraded;
            await upgraded.doWhenOpened((_) {});
            final index = await _laneIndex(upgraded);
            expect(index, contains('Reflight'));
            expect(index, contains('superseded_by_assignment_id'));
            await upgraded.close();
            openDatabase = null;
          }
        } finally {
          await openDatabase?.close();
          if (admin != null) {
            await admin.execute(
              'DROP DATABASE IF EXISTS "$databaseName" WITH (FORCE)',
            );
            await admin.close();
          }
          await temp.delete(recursive: true);
        }
      },
    );
  }
});

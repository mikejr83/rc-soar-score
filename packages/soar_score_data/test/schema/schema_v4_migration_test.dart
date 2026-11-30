import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:postgres/postgres.dart' as pg;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';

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
        if (table == null)
          throw StateError('Unrecognized snapshot statement: $sql');
        if (tables.contains(table)) await m.database.customStatement(sql);
      }
    },
  );
}

void main() => forEachBackend((backend) {
  for (final profile in DatabaseProfile.values) {
    test('${profile.name} upgrades v3 index and preserves data', () async {
      final temp = await Directory.systemTemp.createTemp('soar-v4-test-');
      pg.Connection? admin;
      String? databaseName;
      SoarScoreDatabase? current;
      QueryExecutor openExecutor() => backend == Backend.sqlite
          ? NativeDatabase(File('${temp.path}/v3.sqlite'))
          : postgresConfig!.named(databaseName!).toPgDatabase();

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
        final old = _Version3Database(openExecutor(), profile: profile);
        current = old;
        await old.doWhenOpened((_) {});
        await old.customStatement(
          "INSERT INTO participant_profiles (id, owner_account_id, first_name, last_name, created_at, updated_at) "
          "VALUES ('pilot', 'owner', 'Pat', 'Pilot', '2026-01-01T00:00:00Z', '2026-01-01T00:00:00Z')",
        );
        final before = await old
            .customSelect('SELECT COUNT(*) AS n FROM matrix_assignments')
            .getSingle();
        expect(before.read<int>('n'), 0);
        await old.close();
        current = null;
        for (var i = 0; i < 2; i++) {
          final upgraded = SoarScoreDatabase(openExecutor(), profile: profile);
          current = upgraded;
          await upgraded.doWhenOpened((_) {});
          final sql = backend == Backend.sqlite
              ? "SELECT sql FROM sqlite_master WHERE name = 'matrix_assignments_live_participation'"
              : "SELECT indexdef AS sql FROM pg_indexes WHERE schemaname = current_schema() AND indexname = 'matrix_assignments_live_participation'";
          final index = await upgraded.customSelect(sql).getSingle();
          expect(index.read<String>('sql'), contains('flight_sequence'));
          final pilot = await upgraded
              .customSelect(
                "SELECT first_name FROM participant_profiles WHERE id = 'pilot'",
              )
              .getSingle();
          expect(pilot.read<String>('first_name'), 'Pat');
          expect(
            (await upgraded
                    .customSelect(
                      'SELECT COUNT(*) AS n FROM matrix_assignments',
                    )
                    .getSingle())
                .read<int>('n'),
            0,
          );
          await upgraded.close();
          current = null;
        }
      } finally {
        await current?.close();
        if (admin != null) {
          await admin.execute(
            'DROP DATABASE IF EXISTS "$databaseName" WITH (FORCE)',
          );
          await admin.close();
        }
        await temp.delete(recursive: true);
      }
    });
  }
});

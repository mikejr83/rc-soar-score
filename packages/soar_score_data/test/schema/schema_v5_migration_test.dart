import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:postgres/postgres.dart' as pg;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';

class _FailingMigrationDatabase extends SoarScoreDatabase {
  _FailingMigrationDatabase(super.executor)
    : super(profile: DatabaseProfile.native);

  @override
  Future<void> customStatement(String statement, [List<dynamic>? args]) {
    if (statement.contains('ADD COLUMN acknowledged_by')) {
      throw StateError('Simulated column creation failure');
    }
    return super.customStatement(statement, args);
  }
}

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
        if (table == null)
          throw StateError('Unrecognized snapshot statement: $sql');
        if (tables.contains(table)) await m.database.customStatement(sql);
      }
    },
  );
}

Future<Set<String>> _columns(GeneratedDatabase db) async {
  final sql = db.executor.dialect == SqlDialect.sqlite
      ? "SELECT name AS c FROM pragma_table_info('conflict_records')"
      : "SELECT column_name AS c FROM information_schema.columns WHERE table_schema = current_schema() AND table_name = 'conflict_records'";
  return {
    for (final r in await db.customSelect(sql).get()) r.read<String>('c'),
  };
}

const _insert =
    'INSERT INTO conflict_records (id, contest_id, entity_type, entity_id, '
    "competing_mutation_id, reason_code, requires_action, resolution, created_at) "
    "VALUES ('c1', 'contest', 'OfficialScore', 'score', 'm1', "
    "'director_over_participant', false, 'Automatic', '2026-01-01T00:00:00Z')";

void main() {
  forEachBackend((backend) {
    test('failed v5 column creation rolls back the first column', () async {
      final temp = await Directory.systemTemp.createTemp('soar-v5-rollback-');
      final file = File('${temp.path}/database.sqlite');
      SoarScoreDatabase? current;
      pg.Connection? admin;
      String? databaseName;
      QueryExecutor openExecutor() => backend == Backend.sqlite
          ? NativeDatabase(file)
          : postgresConfig!.named(databaseName!).toPgDatabase();
      try {
        if (backend == Backend.postgres) {
          databaseName =
              'soar_v5_rollback_${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(1 << 24)}';
          admin = await pg.Connection.open(
            postgresConfig!.named('postgres').toEndpoint(),
            settings: postgresConfig!.toSettings(),
          );
          await admin.execute('CREATE DATABASE "$databaseName"');
        }
        final old = _OldDatabase(
          openExecutor(),
          profile: DatabaseProfile.native,
          version: 4,
        );
        current = old;
        await old.doWhenOpened((_) {});
        await old.close();
        current = null;
        final failing = _FailingMigrationDatabase(openExecutor());
        current = failing;
        await expectLater(
          failing.customSelect('SELECT 1').get(),
          throwsStateError,
        );
        await failing.close();
        current = null;
        final original = _OldDatabase(
          openExecutor(),
          profile: DatabaseProfile.native,
          version: 4,
        );
        current = original;
        expect(await _columns(original), isNot(contains('acknowledged_at')));
        await original.close();
        current = null;
        final upgraded = SoarScoreDatabase(
          openExecutor(),
          profile: DatabaseProfile.native,
        );
        current = upgraded;
        await upgraded.doWhenOpened((_) {});
        expect(
          await _columns(upgraded),
          containsAll(['acknowledged_at', 'acknowledged_by']),
        );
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
  });

  forEachBackend((backend) {
    for (final profile in DatabaseProfile.values) {
      for (final version in [1, 2, 3, 4]) {
        test('${profile.name} upgrades v$version and keeps a silent record', () async {
          final temp = await Directory.systemTemp.createTemp('soar-v5-test-');
          pg.Connection? admin;
          String? databaseName;
          SoarScoreDatabase? current;
          QueryExecutor openExecutor() => backend == Backend.sqlite
              ? NativeDatabase(File('${temp.path}/old.sqlite'))
              : postgresConfig!.named(databaseName!).toPgDatabase();
          try {
            if (backend == Backend.postgres) {
              databaseName =
                  'soar_v5_${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(1 << 24)}';
              admin = await pg.Connection.open(
                postgresConfig!.named('postgres').toEndpoint(),
                settings: postgresConfig!.toSettings(),
              );
              await admin.execute('CREATE DATABASE "$databaseName"');
            }
            final old = _OldDatabase(
              openExecutor(),
              profile: profile,
              version: version,
            );
            current = old;
            await old.doWhenOpened((_) {});
            final hasTable = (await _columns(old)).isNotEmpty;
            if (hasTable) {
              expect(await _columns(old), isNot(contains('acknowledged_at')));
              // Foreign keys off so the row stands alone.
              await old.customStatement(_insert);
            }
            await old.close();
            current = null;
            for (var i = 0; i < 2; i++) {
              final upgraded = SoarScoreDatabase(
                openExecutor(),
                profile: profile,
              );
              current = upgraded;
              await upgraded.doWhenOpened((_) {});
              if (hasTable) {
                expect(
                  await _columns(upgraded),
                  containsAll(['acknowledged_at', 'acknowledged_by']),
                );
                final row = await upgraded
                    .customSelect(
                      "SELECT reason_code, acknowledged_at, acknowledged_by FROM conflict_records WHERE id = 'c1'",
                    )
                    .getSingle();
                expect(
                  row.read<String>('reason_code'),
                  'director_over_participant',
                );
                expect(
                  row.readNullable<String>('acknowledged_at'),
                  i == 0 ? isNull : '2026-01-02T00:00:00Z',
                );
                expect(
                  row.readNullable<String>('acknowledged_by'),
                  i == 0 ? isNull : 'owner',
                );
                if (i == 0) {
                  await upgraded.customStatement(
                    "UPDATE conflict_records SET acknowledged_at = '2026-01-02T00:00:00Z', acknowledged_by = 'owner' WHERE id = 'c1'",
                  );
                }
              }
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
    }
  });
}

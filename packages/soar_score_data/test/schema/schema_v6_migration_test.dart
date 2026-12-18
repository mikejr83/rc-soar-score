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
    if (statement.contains('ADD COLUMN client_mutation_id')) {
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
      ? "SELECT name AS c FROM pragma_table_info('review_requests')"
      : "SELECT column_name AS c FROM information_schema.columns WHERE table_schema = current_schema() AND table_name = 'review_requests'";
  return {
    for (final r in await db.customSelect(sql).get()) r.read<String>('c'),
  };
}

const _insert =
    'INSERT INTO review_requests (id, contest_id, score_placeholder_id, '
    'proposed_components, requester_id, base_score_revision, requested_at, '
    "state, revision) VALUES ('r1', 'contest', 'slot', '{}', 'pilot', 1, "
    "'2026-01-01T00:00:00Z', 'Submitted', 0)";

/// Inserts [sql] without the foreign keys the row would need; SQLite does not
/// check them in the old database, PostgreSQL is told to skip them.
Future<void> _insertAlone(GeneratedDatabase db, String sql) async {
  if (db.executor.dialect == SqlDialect.sqlite) {
    await db.customStatement(sql);
    return;
  }
  await db.customStatement('SET session_replication_role = replica');
  try {
    await db.customStatement(sql);
  } finally {
    await db.customStatement('SET session_replication_role = DEFAULT');
  }
}

void main() {
  forEachBackend((backend) {
    test('failed v5 column creation rolls back the first column', () async {
      final temp = await Directory.systemTemp.createTemp('soar-v6-rollback-');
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
              'soar_v6_rollback_${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(1 << 24)}';
          admin = await pg.Connection.open(
            postgresConfig!.named('postgres').toEndpoint(),
            settings: postgresConfig!.toSettings(),
          );
          await admin.execute('CREATE DATABASE "$databaseName"');
        }
        final old = _OldDatabase(
          openExecutor(),
          profile: DatabaseProfile.native,
          version: 5,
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
          version: 5,
        );
        current = original;
        expect(await _columns(original), isNot(contains('requester_kind')));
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
          containsAll([
            'requester_kind',
            'invitation_id',
            'client_mutation_id',
          ]),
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
      for (final version in [1, 2, 3, 4, 5]) {
        test('${profile.name} upgrades v$version and keeps a review request', () async {
          final temp = await Directory.systemTemp.createTemp('soar-v6-test-');
          pg.Connection? admin;
          String? databaseName;
          SoarScoreDatabase? current;
          QueryExecutor openExecutor() => backend == Backend.sqlite
              ? NativeDatabase(File('${temp.path}/old.sqlite'))
              : postgresConfig!.named(databaseName!).toPgDatabase();
          try {
            if (backend == Backend.postgres) {
              databaseName =
                  'soar_v6_${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(1 << 24)}';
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
            // The version 1 to 2 step checks foreign keys, which the stand-alone
            // row would break; later versions start from a row.
            final keepsRow = hasTable && version >= 2;
            if (hasTable) {
              expect(await _columns(old), isNot(contains('requester_kind')));
            }
            if (keepsRow) {
              // Foreign keys off so the row stands alone.
              await _insertAlone(old, _insert);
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
                  containsAll([
                    'requester_kind',
                    'invitation_id',
                    'client_mutation_id',
                  ]),
                );
                if (!keepsRow) {
                  await upgraded.close();
                  current = null;
                  continue;
                }
                final row = await upgraded
                    .customSelect(
                      "SELECT requester_kind, invitation_id, client_mutation_id FROM review_requests WHERE id = 'r1'",
                    )
                    .getSingle();
                expect(row.read<String>('requester_kind'), 'Account');
                expect(row.readNullable<String>('invitation_id'), isNull);
                expect(
                  row.readNullable<String>('client_mutation_id'),
                  i == 0 ? isNull : 'retry-1',
                );
                if (i == 0) {
                  await upgraded.customStatement(
                    "UPDATE review_requests SET client_mutation_id = 'retry-1' WHERE id = 'r1'",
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

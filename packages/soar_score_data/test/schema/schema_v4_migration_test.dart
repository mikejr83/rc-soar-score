import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:postgres/postgres.dart' as pg;
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/example_rows.dart';

class _FailingMigrationDatabase extends SoarScoreDatabase {
  _FailingMigrationDatabase(super.executor)
    : super(profile: DatabaseProfile.native);

  @override
  Future<void> customStatement(String statement, [List<dynamic>? args]) {
    if (statement.startsWith(
      'CREATE UNIQUE INDEX matrix_assignments_live_participation',
    )) {
      throw StateError('Simulated index creation failure');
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

/// The live-lane index definition; version 4 leaves `Reflight` rows out.
Future<String> _laneIndex(GeneratedDatabase db) async {
  final sql = db.executor.dialect == SqlDialect.sqlite
      ? "SELECT sql AS def FROM sqlite_master WHERE type = 'index' AND name = 'matrix_assignments_live_lane'"
      : "SELECT indexdef AS def FROM pg_indexes WHERE schemaname = current_schema() AND indexname = 'matrix_assignments_live_lane'";
  return (await db.customSelect(sql).getSingle()).read<String>('def');
}

void main() {
  forEachBackend((backend) {
    test('failed v4 index creation rolls back both v3 indexes', () async {
      final temp = await Directory.systemTemp.createTemp('soar-v4-rollback-');
      final file = File('${temp.path}/database.sqlite');
      SoarScoreDatabase? current;
      pg.Connection? admin;
      String? databaseName;
      QueryExecutor openExecutor() => backend == Backend.sqlite
          ? NativeDatabase(file)
          : postgresConfig!.named(databaseName!).toPgDatabase();
      final indexSql = backend == Backend.sqlite
          ? "SELECT sql FROM sqlite_master WHERE name = 'matrix_assignments_live_participation'"
          : "SELECT indexdef AS sql FROM pg_indexes WHERE schemaname = current_schema() AND indexname = 'matrix_assignments_live_participation'";
      try {
        if (backend == Backend.postgres) {
          databaseName =
              'soar_v4_rollback_${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(1 << 24)}';
          admin = await pg.Connection.open(
            postgresConfig!.named('postgres').toEndpoint(),
            settings: postgresConfig!.toSettings(),
          );
          await admin.execute('CREATE DATABASE "$databaseName"');
        }
        final old = _OldDatabase(
          openExecutor(),
          profile: DatabaseProfile.native,
          version: 3,
        );
        current = old;
        await old.customSelect('SELECT COUNT(*) FROM matrix_assignments').get();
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
          version: 3,
        );
        current = original;
        final index = await original.customSelect(indexSql).getSingle();
        expect(index.read<String>('sql'), isNot(contains('flight_sequence')));
        // The lane index is rebuilt first in the same step; it rolls back too.
        expect(await _laneIndex(original), isNot(contains('Reflight')));
        await original.close();
        current = null;
        final upgraded = SoarScoreDatabase(
          openExecutor(),
          profile: DatabaseProfile.native,
        );
        current = upgraded;
        final updated = await upgraded.customSelect(indexSql).getSingle();
        expect(updated.read<String>('sql'), contains('flight_sequence'));
        expect(await _laneIndex(upgraded), contains('Reflight'));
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
      for (final version in [1, 2, 3]) {
        test('${profile.name} upgrades v$version index and preserves data', () async {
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
            final old = _OldDatabase(
              openExecutor(),
              profile: profile,
              version: version,
            );
            current = old;
            await old.doWhenOpened((_) {});
            await old.customStatement(
              "INSERT INTO participant_profiles (id, owner_account_id, first_name, last_name, created_at, updated_at) "
              "VALUES ('pilot', 'owner', 'Pat', 'Pilot', '2026-01-01T00:00:00Z', '2026-01-01T00:00:00Z')",
            );
            final stores = EntityStores.forDatabase(old);
            for (final (type, file) in [
              ('Contest', 'contest'),
              ('ParticipantProfile', 'participant_profile'),
              ('Role', 'role'),
              ('ContestParticipation', 'contest_participation'),
              ('MatrixRevision', 'matrix_revision'),
              ('Round', 'round'),
              ('MatrixAssignment', 'matrix_assignment'),
            ]) {
              await stores.of(type).upsertJson(exampleRows(file).first);
            }
            final before = await old
                .customSelect('SELECT COUNT(*) AS n FROM matrix_assignments')
                .getSingle();
            expect(before.read<int>('n'), 1);
            expect(await _laneIndex(old), isNot(contains('Reflight')));
            await old.close();
            current = null;
            for (var i = 0; i < 2; i++) {
              final upgraded = SoarScoreDatabase(
                openExecutor(),
                profile: profile,
              );
              current = upgraded;
              await upgraded.doWhenOpened((_) {});
              final sql = backend == Backend.sqlite
                  ? "SELECT sql FROM sqlite_master WHERE name = 'matrix_assignments_live_participation'"
                  : "SELECT indexdef AS sql FROM pg_indexes WHERE schemaname = current_schema() AND indexname = 'matrix_assignments_live_participation'";
              final index = await upgraded.customSelect(sql).getSingle();
              expect(index.read<String>('sql'), contains('flight_sequence'));
              final lane = await _laneIndex(upgraded);
              expect(lane, contains('Reflight'));
              expect(lane, contains('superseded_by_assignment_id'));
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
                i == 0 ? 1 : 3,
              );
              if (i == 0) {
                final source = exampleRows('matrix_assignment').first;
                final assignments = EntityStores.forDatabase(upgraded)
                    .of('MatrixAssignment');
                for (final sequence in [2, 3]) {
                  await assignments.upsertJson({
                    ...source,
                    'id': core.Id.create().value,
                    'group': sequence,
                    'flight_sequence': sequence,
                    'assignment_type': 'Moved',
                    'source_assignment_id': source['id'],
                    'reason': 'Reflight reset',
                  });
                }
                await expectLater(
                  assignments.upsertJson({
                    ...source,
                    'id': core.Id.create().value,
                  }),
                  throwsA(anything),
                );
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

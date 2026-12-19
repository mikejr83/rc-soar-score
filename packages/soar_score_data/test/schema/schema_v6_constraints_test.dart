import 'dart:io';
import 'dart:math';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:postgres/postgres.dart' as pg;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';

/// A database created from the frozen snapshot of [version] instead of the
/// current Drift schema, so the tests can compare it with a fresh one.
class _SnapshotDatabase extends SoarScoreDatabase {
  _SnapshotDatabase(super.executor, {required this.version})
    : super(profile: DatabaseProfile.server);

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

/// How the database under test came to be.
enum _Origin {
  /// Created by the current code.
  fresh,

  /// Created from the frozen v6 snapshot.
  snapshot,

  /// Created from the frozen v5 snapshot, then upgraded by the current code.
  upgraded,
}

/// The shape every origin must share: columns with their nullability and
/// defaults, and index names.
Future<Set<String>> _shape(GeneratedDatabase db) async {
  final sqlite = db.executor.dialect == SqlDialect.sqlite;
  final columns = sqlite
      ? "SELECT m.name || '.' || p.name || ' ' || lower(p.type) || ' notnull=' "
            "|| p.\"notnull\" || ' default=' || coalesce(p.dflt_value, '') AS s "
            "FROM sqlite_master m, pragma_table_info(m.name) p "
            "WHERE m.type = 'table' AND m.name NOT LIKE 'sqlite_%'"
      : "SELECT table_name || '.' || column_name || ' nullable=' || "
            "is_nullable || ' default=' || coalesce(column_default, '') AS s "
            'FROM information_schema.columns '
            'WHERE table_schema = current_schema()';
  final indexes = sqlite
      ? "SELECT 'index ' || name AS s FROM sqlite_master "
            "WHERE type = 'index' AND name NOT LIKE 'sqlite_%'"
      : "SELECT 'index ' || indexname AS s FROM pg_indexes "
            'WHERE schemaname = current_schema()';
  return {
    for (final sql in [columns, indexes])
      for (final row in await db.customSelect(sql).get())
        // Version 7 added this column and index; the version 6 snapshot
        // rightly lacks them.
        if (!{
          'mutation_records.acknowledged_at',
          'index mutation_records_entity_accepted',
        }.any(row.read<String>('s').startsWith))
          row.read<String>('s'),
  };
}

void main() => forEachBackend(_tests);

void _tests(Backend backend) {
  for (final origin in _Origin.values) {
    group(origin.name, () {
      late Directory temp;
      late SoarScoreDatabase db;
      pg.Connection? admin;
      String? databaseName;

      QueryExecutor openExecutor() => backend == Backend.sqlite
          ? NativeDatabase(File('${temp.path}/db.sqlite'))
          : postgresConfig!.named(databaseName!).toPgDatabase();

      setUp(() async {
        temp = await Directory.systemTemp.createTemp('soar-v6-constraints-');
        if (backend == Backend.postgres) {
          databaseName =
              'soar_v6_c_${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(1 << 24)}';
          admin = await pg.Connection.open(
            postgresConfig!.named('postgres').toEndpoint(),
            settings: postgresConfig!.toSettings(),
          );
          await admin!.execute('CREATE DATABASE "$databaseName"');
        }
        switch (origin) {
          case _Origin.fresh:
            db = SoarScoreDatabase(
              openExecutor(),
              profile: DatabaseProfile.server,
            );
          case _Origin.snapshot:
            db = _SnapshotDatabase(openExecutor(), version: 6);
          case _Origin.upgraded:
            final old = _SnapshotDatabase(openExecutor(), version: 5);
            await old.doWhenOpened((_) {});
            await old.close();
            db = SoarScoreDatabase(
              openExecutor(),
              profile: DatabaseProfile.server,
            );
        }
        await db.doWhenOpened((_) {});
        // These tests are about CHECKs and indexes, not parent rows.
        if (backend == Backend.sqlite) {
          await db.customStatement('PRAGMA foreign_keys = OFF');
        } else {
          await db.customStatement('SET session_replication_role = replica');
        }
      });

      tearDown(() async {
        await db.close();
        if (admin != null) {
          await admin!.execute(
            'DROP DATABASE IF EXISTS "$databaseName" WITH (FORCE)',
          );
          await admin!.close();
          admin = null;
        }
        await temp.delete(recursive: true);
      });

      String quote(Object? value) => value == null
          ? 'NULL'
          : value is num
          ? '$value'
          : "'$value'";

      // Each row gets its own score slot, so the one-open-request index never
      // decides the outcome.
      Future<void> insertReview({
        String id = 'r1',
        String contest = 'c1',
        Object? kind = 'Account',
        Object? invitation,
        Object? mutation,
        bool omitKind = false,
      }) => db.customStatement(
        'INSERT INTO review_requests (id, contest_id, score_placeholder_id, '
        'proposed_components, requester_id, '
        '${omitKind ? '' : 'requester_kind, '}invitation_id, '
        'client_mutation_id, base_score_revision, requested_at, state, '
        'revision) VALUES (${quote(id)}, ${quote(contest)}, ${quote('slot-$id')}, \'{}\', '
        "'pilot', ${omitKind ? '' : '${quote(kind)}, '}${quote(invitation)}, "
        "${quote(mutation)}, 1, '2026-01-01T00:00:00Z', 'Submitted', 0)",
      );

      Future<void> insertPending({
        String contest = 'c1',
        String round = 'round',
        int version = 1,
        int? published,
        int? identity,
        int? publishedIdentity,
      }) => db.customStatement(
        'INSERT INTO publication_pending_updates (contest_id, round_id, '
        'version, ${published == null ? '' : 'published_version, '}'
        '${identity == null ? '' : 'identity_version, '}'
        '${publishedIdentity == null ? '' : 'published_identity_version, '}'
        'marked_at) VALUES (${quote(contest)}, ${quote(round)}, $version, '
        '${published == null ? '' : '$published, '}'
        '${identity == null ? '' : '$identity, '}'
        "${publishedIdentity == null ? '' : '$publishedIdentity, '}"
        "'2026-01-01T00:00:00Z')",
      );

      final rejected = throwsA(anything);

      test('has the same columns and indexes as a fresh database', () async {
        // The reference is created by the current code on the same backend.
        pg.Connection? referenceAdmin;
        String? referenceName;
        SoarScoreDatabase? other;
        try {
          if (backend == Backend.sqlite) {
            other = SoarScoreDatabase(
              NativeDatabase.memory(),
              profile: DatabaseProfile.server,
            );
          } else {
            referenceName =
                'soar_v6_ref_${DateTime.now().microsecondsSinceEpoch}_${Random().nextInt(1 << 24)}';
            referenceAdmin = await pg.Connection.open(
              postgresConfig!.named('postgres').toEndpoint(),
              settings: postgresConfig!.toSettings(),
            );
            await referenceAdmin.execute('CREATE DATABASE "$referenceName"');
            other = SoarScoreDatabase(
              postgresConfig!.named(referenceName).toPgDatabase(),
              profile: DatabaseProfile.server,
            );
          }
          await other.doWhenOpened((_) {});
          final expected = await _shape(other);
          final actual = await _shape(db);
          expect(actual.difference(expected), isEmpty, reason: 'extra');
          expect(expected.difference(actual), isEmpty, reason: 'missing');
        } finally {
          await other?.close();
          if (referenceAdmin != null) {
            await referenceAdmin.execute(
              'DROP DATABASE IF EXISTS "$referenceName" WITH (FORCE)',
            );
            await referenceAdmin.close();
          }
        }
      });

      group('review_requests.requester_kind', () {
        test('accepts every documented kind', () async {
          await insertReview(id: 'a', kind: 'Account');
          await insertReview(id: 'b', kind: 'GuestPilot', invitation: 'inv-1');
          await insertReview(id: 'c', kind: 'GuestHelper', invitation: 'inv-2');
        });

        test('rejects a kind that is not documented', () async {
          await expectLater(
            insertReview(kind: 'Admin', invitation: 'inv-1'),
            rejected,
          );
          await expectLater(insertReview(kind: 'account'), rejected);
          await expectLater(insertReview(kind: null), rejected);
        });

        test('defaults to Account', () async {
          await insertReview(omitKind: true);
          final row = await db
              .customSelect('SELECT requester_kind FROM review_requests')
              .getSingle();
          expect(row.read<String>('requester_kind'), 'Account');
        });
      });

      group('review_requests.invitation_id', () {
        test('is set exactly when the requester is a guest', () async {
          await insertReview(id: 'a', kind: 'Account');
          await insertReview(id: 'b', kind: 'GuestPilot', invitation: 'inv-1');
          await insertReview(id: 'c', kind: 'GuestHelper', invitation: 'inv-2');
        });

        test('is refused for an account requester', () async {
          await expectLater(
            insertReview(kind: 'Account', invitation: 'inv-1'),
            rejected,
          );
        });

        test('is required for a guest requester', () async {
          await expectLater(insertReview(kind: 'GuestPilot'), rejected);
          await expectLater(insertReview(kind: 'GuestHelper'), rejected);
        });
      });

      group('review_requests_client_mutation', () {
        test('is unique within a contest', () async {
          await insertReview(id: 'a', mutation: 'm1');
          await expectLater(insertReview(id: 'b', mutation: 'm1'), rejected);
          await insertReview(id: 'c', mutation: 'm2');
        });

        test('is scoped to the contest', () async {
          await insertReview(id: 'a', contest: 'c1', mutation: 'm1');
          await insertReview(id: 'b', contest: 'c2', mutation: 'm1');
        });

        test('does not apply to rows without a mutation id', () async {
          await insertReview(id: 'a');
          await insertReview(id: 'b');
          await insertReview(id: 'c', mutation: 'm1');
        });

        test('is a partial unique index', () async {
          final sql = backend == Backend.sqlite
              ? "SELECT sql AS d FROM sqlite_master WHERE name = 'review_requests_client_mutation'"
              : "SELECT indexdef AS d FROM pg_indexes WHERE indexname = 'review_requests_client_mutation' AND schemaname = current_schema()";
          final definition = (await db.customSelect(sql).getSingle())
              .read<String>('d')
              .toLowerCase();
          expect(definition, contains('unique'));
          expect(definition, contains('client_mutation_id is not null'));
        });
      });

      group('publication_pending_updates', () {
        test('accepts a marker and defaults the published versions', () async {
          await insertPending();
          final row = await db
              .customSelect('SELECT * FROM publication_pending_updates')
              .getSingle();
          expect(row.read<int>('version'), 1);
          expect(row.read<int>('published_version'), 0);
          expect(row.read<int>('identity_version'), 0);
          expect(row.read<int>('published_identity_version'), 0);
          expect(row.readNullable<String>('identity_snapshot'), isNull);
        });

        test('accepts versions that have caught up', () async {
          await insertPending(round: 'a', version: 3, published: 3);
          await insertPending(
            round: 'b',
            version: 3,
            published: 1,
            identity: 3,
            publishedIdentity: 3,
          );
        });

        test('needs a version of at least 1', () async {
          await expectLater(insertPending(version: 0), rejected);
          await expectLater(insertPending(version: -1), rejected);
        });

        test('never publishes ahead of the marked version', () async {
          await expectLater(insertPending(version: 2, published: 3), rejected);
          await expectLater(insertPending(version: 2, published: -1), rejected);
        });

        test('keeps the identity versions in order', () async {
          // identity_version may not pass version.
          await expectLater(insertPending(version: 2, identity: 3), rejected);
          // published_identity_version may not pass identity_version.
          await expectLater(
            insertPending(version: 3, identity: 1, publishedIdentity: 2),
            rejected,
          );
          await expectLater(insertPending(version: 3, identity: -1), rejected);
          await expectLater(
            insertPending(version: 3, identity: 0, publishedIdentity: -1),
            rejected,
          );
          await insertPending(
            round: 'ok',
            version: 3,
            identity: 2,
            publishedIdentity: 2,
          );
        });

        test('has one marker per contest and round', () async {
          await insertPending();
          await expectLater(insertPending(version: 2), rejected);
          await insertPending(round: 'other');
          await insertPending(contest: 'c2');
        });
      });
    });
  }
}

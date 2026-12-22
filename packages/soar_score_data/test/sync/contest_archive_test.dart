import 'dart:async';

import 'package:drift/drift.dart' show Variable;
import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/acceptor_harness.dart';
import '../support/backends.dart';
import '../support/fixtures.dart';
import '../support/overlap_support.dart';

/// The tables an import writes but the archive's director rows do not live
/// in: deleting them leaves the director's rows, as a contest deletion does.
const _directorTables = {
  'landing_tables',
  'landing_results',
  'contest_configuration_presets',
  'participant_profiles',
  'roles',
  'model_catalogs',
};

void main() {
  forEachBackend(_tests);
  forPostgresOnly(_concurrentBuild);
}

void _tests(Backend backend) {
  /// A harness with a drawn contest uploaded to the server.
  Future<(AcceptorHarness, core.Id)> uploadedContest(Backend backend) async {
    final harness = await AcceptorHarness.open(backend);
    addTearDown(harness.close);
    final contestId = await harness.drawContestOnClient();
    await harness.uploadAll(contestId);
    return (harness, contestId);
  }

  /// A second service database, as another instance of the same deployment.
  Future<Installation> targetServer(Backend backend) async {
    final target = await Installation.open(
      backend,
      profile: DatabaseProfile.server,
    );
    addTearDown(target.close);
    await SystemDataSeeder(target.db).seed();
    return target;
  }

  core.ContestArchiveImport archiveOf(
    Map<String, Object?> tables, {
    required core.Id contestId,
    required core.Id owner,
  }) => core.ContestArchiveImport(
    contestId: contestId,
    ownerAccountId: owner,
    tables: tables,
    restoredAt: DateTime.utc(2026, 12, 1),
  );

  test('the download leaves out a director row another account owns', () async {
    final (harness, contestId) = await uploadedContest(backend);
    final store = harness.serverRepository.syncAcceptorStore;
    final own = await store.buildContestArchive(contestId, full: false);
    final participation = own.tables['contest_participations']!.first;
    final profile = own.tables['participant_profiles']!.firstWhere(
      (row) => row['id'] == participation['participant_profile_id'],
    );
    // Stored behind the guard's back, as an old row might be.
    await harness.server.stores.of('ParticipantProfile').upsertJson({
      ...profile,
      'owner_account_id': core.Id.create().value,
    });

    final build = await store.buildContestArchive(contestId, full: false);

    expect(
      build.tables['participant_profiles']!.map((row) => row['id']),
      isNot(contains(profile['id'])),
    );
    expect(
      build.tables['participant_profiles']!.map(
        (row) => row['owner_account_id'],
      ),
      everyElement(harness.account.value),
    );
  });

  test('the download carries the state and not the history', () async {
    final (harness, contestId) = await uploadedContest(backend);
    final store = harness.serverRepository.syncAcceptorStore;

    final build = await store.buildContestArchive(contestId, full: false);

    expect(build.contestId, contestId);
    expect(build.serverSequence, greaterThan(0));
    expect(build.tables['contests'], hasLength(1));
    expect(build.tables['contest_participations'], hasLength(4));
    for (final table in [
      'score_attempts',
      'mutation_records',
      'conflict_records',
      'audit_events',
      'tombstones',
    ]) {
      expect(build.tables.containsKey(table), isFalse, reason: table);
    }
    expect(build.tables.containsKey('publication_references'), isFalse);
    // The rows of a table arrive in id order, so a paged read walks them the
    // same way every time.
    final ids = [
      for (final row in build.tables['contest_participations']!) row['id'],
    ];
    expect(ids, orderedEquals([...ids]..sort()));
  });

  test(
    'the export carries the history and the publication references',
    () async {
      final (harness, contestId) = await uploadedContest(backend);
      final store = harness.serverRepository.syncAcceptorStore;

      final build = await store.buildContestArchive(contestId, full: true);

      for (final table in [
        'score_attempts',
        'mutation_records',
        'conflict_records',
        'audit_events',
        'tombstones',
      ]) {
        expect(build.tables.containsKey(table), isTrue, reason: table);
      }
      expect(build.tables['mutation_records'], isNotEmpty);
      expect(build.tables.containsKey('publication_references'), isTrue);
      for (final row in build.tables['publication_references']!) {
        expect(row.containsKey('verification_email'), isFalse);
      }
    },
  );

  test('the build refuses a contest that is not stored', () async {
    final harness = await AcceptorHarness.open(backend);
    addTearDown(harness.close);
    final store = harness.serverRepository.syncAcceptorStore;

    expect(
      () => store.buildContestArchive(core.Id.create(), full: true),
      throwsA(isA<core.EntityNotFoundError>()),
    );
  });

  test('an import restores the contest with every identifier', () async {
    final (harness, contestId) = await uploadedContest(backend);
    final export = await harness.serverRepository.syncAcceptorStore
        .buildContestArchive(contestId, full: true);
    final target = await targetServer(backend);
    final store = Repository(target.db).syncAcceptorStore;

    // The target already holds the system rows (a seeded landing table, a
    // shipped role); the import adds the archive's rows on top of them.
    final before = <String, int>{
      for (final entry in export.tables.entries)
        if (entry.key != 'publication_references')
          entry.key: await target.count(entry.key),
    };

    final receipt = await store.importContestArchive(
      archiveOf(export.tables, contestId: contestId, owner: harness.account),
    );

    expect(receipt.contestId, contestId);
    expect(receipt.rowCount, greaterThan(0));
    expect(receipt.serverSequence, greaterThan(0));
    for (final entry in export.tables.entries) {
      if (entry.key == 'publication_references') continue;
      // The import stores every row, and adds the one audit event that says
      // the contest arrived by import.
      final expected =
          before[entry.key]! +
          entry.value.length +
          (entry.key == 'audit_events' ? 1 : 0);
      expect(await target.count(entry.key), expected, reason: entry.key);
    }
    // The identifiers are the ones the archive carries.
    for (final table in [
      'contest_participations',
      'matrix_revisions',
      'rounds',
      'matrix_assignments',
      'score_placeholders',
    ]) {
      final stored = [
        for (final row
            in await target.stores
                .of(_entityTypeOf(table))
                .whereIdJson(_contestColumnOf(table), contestId))
          row['id'],
      ];
      expect(
        stored,
        orderedEquals([for (final row in export.tables[table]!) row['id']]),
        reason: table,
      );
    }
    // The import says so in the audit trail.
    final audit = await target.stores
        .of('AuditEvent')
        .whereIdJson('contest_id', contestId);
    expect(audit.single['action'], 'Restoration');
    expect(audit.single['actor_id'], harness.account.value);
  });

  test(
    'an import of a stored contest is refused and changes nothing',
    () async {
      final (harness, contestId) = await uploadedContest(backend);
      final export = await harness.serverRepository.syncAcceptorStore
          .buildContestArchive(contestId, full: true);
      final target = await targetServer(backend);
      final store = Repository(target.db).syncAcceptorStore;
      final archive = archiveOf(
        export.tables,
        contestId: contestId,
        owner: harness.account,
      );
      await store.importContestArchive(archive);
      final contests = await target.count('contests');

      expect(
        () => store.importContestArchive(archive),
        throwsA(
          isA<core.SyncRefusal>().having(
            (e) => e.code,
            'code',
            'contest_exists',
          ),
        ),
      );
      expect(await target.count('contests'), contests);
    },
  );

  test('an import of another account\'s archive is refused', () async {
    final (harness, contestId) = await uploadedContest(backend);
    final export = await harness.serverRepository.syncAcceptorStore
        .buildContestArchive(contestId, full: true);
    final target = await targetServer(backend);
    final store = Repository(target.db).syncAcceptorStore;

    expect(
      () => store.importContestArchive(
        archiveOf(export.tables, contestId: contestId, owner: core.Id.create()),
      ),
      throwsA(isA<core.ForbiddenError>()),
    );
    expect(await target.count('contests'), 0);
  });

  test('an import reuses the director rows already stored with the same '
      'content', () async {
    final (harness, contestId) = await uploadedContest(backend);
    final export = await harness.serverRepository.syncAcceptorStore
        .buildContestArchive(contestId, full: true);
    final target = await targetServer(backend);
    final store = Repository(target.db).syncAcceptorStore;
    final archive = archiveOf(
      export.tables,
      contestId: contestId,
      owner: harness.account,
    );
    final first = await store.importContestArchive(archive);
    final profiles = await target.count('participant_profiles');
    // Take the contest away, keeping the director's rows, as a deletion of
    // the contest leaves them.
    for (final entry in export.tables.entries) {
      if (entry.key == 'publication_references' ||
          _directorTables.contains(entry.key)) {
        continue;
      }
      await target.db.customStatement('DELETE FROM ${entry.key}');
    }

    final receipt = await store.importContestArchive(archive);

    // The director's rows are reused, not written again, and the contest is
    // whole.
    expect(await target.count('participant_profiles'), profiles);
    expect(receipt.rowCount, lessThan(first.rowCount));
    expect(await target.count('contests'), 1);
  });

  test('an import refuses a director row stored with other content', () async {
    final (harness, contestId) = await uploadedContest(backend);
    final export = await harness.serverRepository.syncAcceptorStore
        .buildContestArchive(contestId, full: true);
    final target = await targetServer(backend);
    final store = Repository(target.db).syncAcceptorStore;
    final archive = archiveOf(
      export.tables,
      contestId: contestId,
      owner: harness.account,
    );
    await store.importContestArchive(archive);
    for (final entry in export.tables.entries) {
      if (entry.key == 'publication_references' ||
          _directorTables.contains(entry.key)) {
        continue;
      }
      await target.db.customStatement('DELETE FROM ${entry.key}');
    }
    // The same profile, edited elsewhere since the export.
    final changed = {
      for (final row in export.tables['participant_profiles']!)
        row['id']: {...row, 'first_name': '${row['first_name']} edited'},
    };
    export.tables['participant_profiles'] = changed.values.toList();

    expect(
      () => store.importContestArchive(archive),
      throwsA(isA<core.AlreadyStoredError>()),
    );
    expect(await target.count('contests'), 0);
  });

  test('an import writes self-referencing rows parent-first', () async {
    final (harness, contestId) = await uploadedContest(backend);
    final export = await harness.serverRepository.syncAcceptorStore
        .buildContestArchive(contestId, full: true);
    final revision = export.tables['matrix_revisions']!.single;
    // A second revision pointing at the first, listed before it: PostgreSQL
    // checks the parent as the row lands, so the archive must be written
    // parent-first whatever order the rows arrive in.
    final second = {
      ...revision,
      'id': core.Id.create().value,
      'revision_number': (revision['revision_number']! as int) + 1,
      'previous_revision_id': revision['id'],
    };
    export.tables['matrix_revisions'] = [second, revision];
    final target = await targetServer(backend);
    final store = Repository(target.db).syncAcceptorStore;

    final receipt = await store.importContestArchive(
      archiveOf(export.tables, contestId: contestId, owner: harness.account),
    );

    expect(receipt.rowCount, greaterThan(0));
    expect(await target.count('matrix_revisions'), 2);
  });

  test('an import refuses a circular chain of rows', () async {
    final (harness, contestId) = await uploadedContest(backend);
    final export = await harness.serverRepository.syncAcceptorStore
        .buildContestArchive(contestId, full: true);
    final revision = export.tables['matrix_revisions']!.single;
    final otherId = core.Id.create().value;
    export.tables['matrix_revisions'] = [
      {...revision, 'id': otherId, 'previous_revision_id': revision['id']},
      {...revision, 'previous_revision_id': otherId},
    ];
    final target = await targetServer(backend);
    final store = Repository(target.db).syncAcceptorStore;

    expect(
      () => store.importContestArchive(
        archiveOf(export.tables, contestId: contestId, owner: harness.account),
      ),
      throwsA(isA<ArgumentError>()),
    );
    expect(await target.count('contests'), 0);
  });

  test('an import refuses a malformed archive', () async {
    final (harness, contestId) = await uploadedContest(backend);
    final export = await harness.serverRepository.syncAcceptorStore
        .buildContestArchive(contestId, full: true);
    final target = await targetServer(backend);
    final store = Repository(target.db).syncAcceptorStore;

    Future<void> refuses(Map<String, Object?> tables) async {
      Object? error;
      try {
        await store.importContestArchive(
          archiveOf(tables, contestId: contestId, owner: harness.account),
        );
      } on Object catch (caught) {
        error = caught;
      }
      expect(error, isA<ArgumentError>(), reason: 'the archive was accepted');
    }

    await refuses({...export.tables, 'bogus_table': <Map<String, Object?>>[]});
    final missing = {...export.tables}..remove('rounds');
    await refuses(missing);
    await refuses({
      ...export.tables,
      'contest_participations': [
        ...export.tables['contest_participations']!,
        export.tables['contest_participations']!.first,
      ],
    });
    await refuses({
      ...export.tables,
      'contests': [
        {...export.tables['contests']!.single, 'id': 'not-an-id'},
      ],
    });
    await refuses({
      ...export.tables,
      'contest_participations': [
        {
          ...export.tables['contest_participations']!.first,
          'contest_id': core.Id.create().value,
        },
        ...export.tables['contest_participations']!.skip(1),
      ],
    });
    await refuses({
      ...export.tables,
      'participant_profiles': [
        {
          ...export.tables['participant_profiles']!.first,
          'owner_account_id': core.Id.create().value,
        },
        ...export.tables['participant_profiles']!.skip(1),
      ],
    });
    expect(await target.count('contests'), 0);
  });
}

/// A rename that commits while the first archive build is in flight
/// must never leave the archive holding the old rows with the new
/// sequence. The build takes the scope's lock and reads its sequence
/// before it reads any row, so a writer that holds the lock cannot
/// commit between the rows and the sequence. PostgreSQL only: the
/// ordering matters under READ COMMITTED against the scope's advisory
/// lock; SQLite serializes writers globally and its suite covers the
/// same code path.
void _concurrentBuild(Backend backend) {
  test('the archive never reports a sequence ahead of its rows when a '
      'rename commits mid-build', () async {
    final harness = await AcceptorHarness.open(backend);
    addTearDown(harness.close);
    final contestId = await harness.drawContestOnClient();
    await harness.uploadAll(contestId);
    final store = harness.serverRepository.syncAcceptorStore;
    final contest = (await harness.serverRepository.contestRepository.findById(
      contestId,
    ))!;
    const renamed = 'Renamed while the archive built';

    // A second session on the same database, as another instance of
    // the same deployment, and an observer that reports lock waits.
    final manualDb = SoarScoreDatabase(
      postgresConfig!.named(harness.server.databaseName!).toPgDatabase(),
      profile: DatabaseProfile.server,
    );
    addTearDown(manualDb.close);
    final observerDb = SoarScoreDatabase(
      postgresConfig!.named(harness.server.databaseName!).toPgDatabase(),
      profile: DatabaseProfile.server,
    );
    addTearDown(observerDb.close);

    late final int manualPid;
    final held = Completer<void>();
    final release = Completer<void>();
    // The rename stores: it holds the scope's lock and the next
    // sequence, and stays uncommitted until the test releases it.
    final rename = manualDb.transaction(() async {
      await ContestsService(Repository(manualDb)).updateContest(
        contestId,
        ContestDetails(
          name: renamed,
          startDateTime: contest.startDateTime,
          endDateTime: contest.endDateTime,
          host: contest.host,
          city: contest.city,
          state: contest.state,
          country: contest.country,
        ),
        baseRevision: contest.revision,
        metadata: metadata(requestId: 'concurrent-rename'),
      );
      manualPid =
          (await manualDb
                  .customSelect('SELECT pg_backend_pid() AS pid')
                  .getSingle())
              .read<int>('pid');
      held.complete();
      await release.future;
    });
    // A rename that fails before it signals ready ends the wait
    // below.
    rename.then<void>(
      (_) {},
      onError: (Object error, StackTrace stack) {
        if (!held.isCompleted) held.completeError(error, stack);
      },
    );
    Future<core.ContestArchiveBuild>? build;
    try {
      await readyOrDone(held.future, rename);

      // The first build starts while the rename holds the lock; the
      // test awaits it below, after the rename commits.
      final started = store.buildContestArchive(contestId, full: false);
      build = started..ignore();
      // PostgreSQL itself says when the build waits for the rename's
      // lock, so the two overlap whatever the runner's speed.
      await _waitUntilBlockedBy(observerDb, manualPid);

      release.complete();
      await rename;
      final archive = await started;

      final renameRow = await manualDb
          .customSelect(
            'SELECT sequence AS seq FROM mutation_records '
            r'WHERE contest_id = $1 AND client_mutation_id = $2',
            variables: [
              Variable<String>(contestId.value),
              Variable<String>('concurrent-rename'),
            ],
          )
          .getSingle();
      final renameSequence = renameRow.read<int>('seq');
      // The rename committed before the build could finish, so the
      // sequence the archive reports includes it, and the rows must
      // be the renamed ones: the archive never reports a sequence
      // ahead of its contents.
      expect(archive.serverSequence, greaterThanOrEqualTo(renameSequence));
      final seesRename = archive.serverSequence >= renameSequence;
      expect(
        archive.tables['contests']!.single['name'],
        seesRename ? renamed : contest.name,
        reason:
            'the archive reports sequence '
            '${archive.serverSequence}, which includes the rename '
            'at $renameSequence, but holds the wrong title for it',
      );
    } finally {
      // Whatever failed above, release the lock and let both
      // operations end before the databases close; the original
      // failure is the one reported.
      await settleStarted([release], [rename, build]);
    }
  });
}

String _entityTypeOf(String table) => switch (table) {
  'contest_participations' => 'ContestParticipation',
  'matrix_revisions' => 'MatrixRevision',
  'rounds' => 'Round',
  'matrix_assignments' => 'MatrixAssignment',
  'score_placeholders' => 'ScorePlaceholder',
  _ => throw ArgumentError(table),
};

String _contestColumnOf(String table) =>
    table == 'contests' ? 'id' : 'contest_id';

/// Polls until a session waits for a lock held by [blockerPid].
Future<void> _waitUntilBlockedBy(
  SoarScoreDatabase observer,
  int blockerPid,
) async {
  final deadline = DateTime.now().add(const Duration(seconds: 15));
  while (DateTime.now().isBefore(deadline)) {
    final rows = await observer
        .customSelect(
          'SELECT count(*) AS waiting FROM pg_stat_activity '
          r'WHERE $1 = ANY(pg_blocking_pids(pid))',
          variables: [Variable<int>(blockerPid)],
        )
        .get();
    if (rows.single.read<int>('waiting') > 0) return;
    await Future<void>.delayed(const Duration(milliseconds: 25));
  }
  fail('no session waited for the first build within 15 seconds');
}

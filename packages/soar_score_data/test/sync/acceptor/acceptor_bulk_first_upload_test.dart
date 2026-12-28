import 'dart:convert';

import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../../support/acceptor_harness.dart';
import '../../support/backends.dart';
import '../../support/fixtures.dart' show metadata;
import '../../support/restored_contest.dart';

void main() => forEachBackend(_tests);

/// `POST /sync/first-upload`: a contest the service has never seen is stored
/// with its whole history in one transaction, or not at all.
void _tests(Backend backend) {
  late AcceptorHarness harness;

  setUp(() async {
    harness = await AcceptorHarness.open(backend, recalculates: true);
  });
  tearDown(() => harness.close());

  Future<core.Id> restored({
    String file = 'scores_reference.json',
    int competition = 35,
    bool completed = true,
  }) async {
    final result = await restoreCompetition(
      harness.client.db,
      harness.account,
      file: file,
      competition: competition,
      completed: completed,
    );
    return (result as core.CompetitionRestored).contestId;
  }

  Future<FirstUploadOutput> upload(
    core.Id contestId,
    List<SyncMutation> mutations, {
    AcceptorHarness? to,
    core.Id? as,
    core.Id? installation,
  }) => (to ?? harness).service.firstUpload(
    accountId: as ?? harness.account,
    input: FirstUploadInput(
      protocolVersion: 1,
      schemaVersion: 1,
      installationId: installation ?? harness.installationA,
      contestId: contestId,
      mutations: mutations,
    ),
  );

  Future<List<SyncMutation>> contestOutbox(core.Id contestId) =>
      harness.outbox(core.ContestScopeKey(contestId), storedOrder: true);

  Future<void> sendDirectorData([AcceptorHarness? to]) async {
    final scope = core.DirectorScopeKey(harness.account);
    final out = await (to ?? harness).exchange(
      scope,
      as: harness.account,
      installation: harness.installationA,
      mutations: await harness.outbox(scope, storedOrder: true),
    );
    expect(
      out.results.map((r) => r.outcome),
      everyElement(core.MutationOutcome.accepted),
    );
  }

  /// Everything a server holds of the contest, without what every server
  /// generates for itself (record ids and its own times).
  Future<Map<String, Object?>> snapshot(
    AcceptorHarness of,
    core.Id contestId,
  ) async {
    const generated = {
      'server_acceptance_time',
      'server_timestamp',
      'acknowledged_at',
      'purge_after',
      'computed_at',
      'activated_at',
      'updated_at',
    };
    const idGenerated = {
      'mutation_records',
      'audit_events',
      'tombstones',
      'installation_activations',
      'flight_results',
      'participation_standings',
      'team_standings',
    };
    final tables = <String, Object?>{};
    for (final (table, column) in [
      for (final t in contestExchangeTables)
        if (t.table != 'import_provenance') (t.table, t.contestColumn),
      for (final t in derivedExchangeTables) (t.table, t.contestColumn),
      ('installation_activations', 'contest_id'),
    ]) {
      final rows = await of.server.db
          .customSelect("SELECT * FROM $table WHERE $column = '$contestId'")
          .get();
      tables[table] = [
        for (final row in rows)
          jsonEncode({
            for (final e in row.data.entries)
              if (!generated.contains(e.key) &&
                  !(e.key == 'id' && idGenerated.contains(table)))
                e.key: e.value,
          }),
      ]..sort();
    }
    return tables;
  }

  /// Uploads the client's contest to a second service by exchange and to the
  /// harness's in bulk, and compares all that they hold.
  Future<void> expectSameAsExchange(core.Id contestId) async {
    final other = await AcceptorHarness.open(backend, recalculates: true);
    addTearDown(other.close);
    final now = DateTime.utc(2026);
    await other.serverRepository.accountRepository.save(
      core.Account(
        id: harness.account,
        firstName: 'Dana',
        lastName: 'Pilot',
        kind: core.AccountKind.registered,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await other.installations.register(
      accountId: harness.account,
      id: harness.installationA,
      label: 'Laptop',
      platform: core.Platform.windows,
    );
    await sendDirectorData(other);
    final mutations = await contestOutbox(contestId);
    final byExchange = await other.exchange(
      core.ContestScopeKey(contestId),
      as: harness.account,
      installation: harness.installationA,
      mutations: mutations,
    );
    expect(
      {for (final r in byExchange.results) r.outcome},
      {core.MutationOutcome.accepted},
    );

    await sendDirectorData();
    final out = await upload(contestId, mutations);

    expect(out.results, hasLength(mutations.length));
    final expected = await snapshot(other, contestId);
    final stored = await snapshot(harness, contestId);
    for (final table in expected.keys) {
      expect(stored[table], expected[table], reason: table);
    }
  }

  Future<int> held(core.Id contestId) async {
    var rows = 0;
    for (final table in [
      for (final t in contestExchangeTables)
        if (t.table != 'import_provenance') t,
    ]) {
      rows +=
          (await harness.server.db
                  .customSelect(
                    'SELECT COUNT(*) AS n FROM ${table.table} '
                    "WHERE ${table.contestColumn} = '$contestId'",
                  )
                  .getSingle())
              .read<int>('n');
    }
    return rows +
        (await harness.serverRepository.installationActivationRepository
                .listForContest(contestId))
            .length;
  }

  Matcher refused(String code, {String? naming}) => throwsA(
    isA<core.SyncRefusal>()
        .having((e) => e.code, 'code', code)
        .having((e) => e.message, 'message', contains(naming ?? '')),
  );

  group('stores what an exchange would store:', () {
    test('a completed import', () async {
      await expectSameAsExchange(await restored());
    });

    test('a running import', () async {
      await expectSameAsExchange(await restored(completed: false));
    });

    test('an import with re-flights and retirements', () async {
      await expectSameAsExchange(
        await restored(file: 'draws_reference.json', competition: 21),
      );
    });

    test('a contest redrawn before its first sync', () async {
      final contestId = await harness.drawContestOnClient(groupsPerRound: 2);
      final matrix = await MatrixService(harness.clientRepository)
          .current(contestId);
      await MatrixRedrawService(harness.clientRepository).redraw(
        contestId,
        id: core.Id.create(),
        firstRound: 2,
        rounds: 3,
        groupsPerRound: 1,
        base: matrix.revision!.revisionNumber,
        actorId: harness.account,
        metadata: metadata(clientTime: DateTime.now().toUtc()),
      );
      await expectSameAsExchange(contestId);
    });
  });

  test('sequences run from 1 and the activation is closed', () async {
    final contestId = await restored();
    await sendDirectorData();
    final out = await upload(contestId, await contestOutbox(contestId));

    expect([
      for (final r in out.results) r.sequence,
    ], unorderedEquals([for (var i = 1; i <= out.results.length; i++) i]));
    expect(out.acknowledgedSequence, out.results.length);
    final activation =
        (await harness.serverRepository.installationActivationRepository
                .listForContest(contestId))
            .single;
    expect(activation.kind, core.ActivationKind.initial);
    expect(activation.installationId, harness.installationA);
    expect(activation.uploadOpen, isFalse);
  });

  test('a repeat returns the first answer and stores nothing', () async {
    final contestId = await restored();
    await sendDirectorData();
    final mutations = await contestOutbox(contestId);
    final first = await upload(contestId, mutations);
    final rows = await held(contestId);

    final later = harness.save('Contest', {
      ...mutations.last.payload,
      'id': contestId.value,
    }, base: 1);
    final again = await upload(contestId, [...mutations, later]);

    expect(
      {for (final r in again.results) r.clientMutationId: r.sequence},
      {for (final r in first.results) r.clientMutationId: r.sequence},
    );
    expect(again.acknowledgedSequence, first.acknowledgedSequence);
    expect(await held(contestId), rows);
  });

  test('two uploads at once store the contest once', () async {
    final contestId = await restored();
    await sendDirectorData();
    final mutations = await contestOutbox(contestId);
    // A second service over the same database, so only the database locks
    // keep the two apart.
    final second = SyncAcceptorService(
      Repository(harness.server.db),
      versions: const SyncVersions.exactly(1),
    );
    final input = FirstUploadInput(
      protocolVersion: 1,
      schemaVersion: 1,
      installationId: harness.installationA,
      contestId: contestId,
      mutations: mutations,
    );
    final both = await Future.wait([
      upload(contestId, mutations),
      second.firstUpload(accountId: harness.account, input: input),
    ]);

    expect(both[0].results.map((r) => r.sequence), [
      for (final r in both[1].results) r.sequence,
    ]);
    expect(await harness.serverMutationCount(), greaterThan(mutations.length));
    expect(
      (await harness.serverRepository.installationActivationRepository
              .listForContest(contestId))
          .length,
      1,
    );
  });

  test('another installation pulls the whole contest', () async {
    final contestId = await restored();
    await sendDirectorData();
    final out = await upload(contestId, await contestOutbox(contestId));
    await harness.register(harness.installationB, 'Tablet');
    final receiver = await harness.openReceiver();
    addTearDown(receiver.close);
    for (final scope in [
      core.DirectorScopeKey(harness.account),
      core.ContestScopeKey(contestId),
    ]) {
      String? token;
      do {
        final page = await harness.exchange(
          scope,
          installation: harness.installationB,
          pageToken: token,
        );
        await harness.applyChanges(receiver, scope, page.changes);
        token = page.nextPageToken;
      } while (token != null);
    }

    expect(out.results, isNotEmpty);
    for (final table in contestExchangeTables.take(16)) {
      expect(
        await receiver.count(table.table),
        await harness.client.count(table.table),
        reason: table.table,
      );
    }
  });

  group('refuses and stores nothing:', () {
    test('a change that is not valid, by name', () async {
      final contestId = await restored();
      await sendDirectorData();
      final mutations = await contestOutbox(contestId);
      final at = mutations.lastIndexWhere((m) => m.entityType == 'Round');
      final round = MutationPayload.parse(mutations[at].payload).entity;
      mutations[at] = harness.save('Round', {
        ...round,
        'ordinal': 'third',
      }, base: mutations[at].baseRevision);

      await expectLater(
        upload(contestId, mutations),
        refused('first_upload_refused', naming: 'Round ${round['id']}'),
      );
      expect(await held(contestId), 0);

      // Nothing remembers the refusal: the corrected contest goes in.
      expect(
        (await upload(contestId, await contestOutbox(contestId))).results,
        isNotEmpty,
      );
    });

    test('a participant the service does not have, by name', () async {
      final contestId = await restored();

      await expectLater(
        upload(contestId, await contestOutbox(contestId)),
        refused('first_upload_refused', naming: 'ParticipantProfile'),
      );
      expect(await held(contestId), 0);
    });

    test('two records that collide in the database', () async {
      final contestId = await restored();
      await sendDirectorData();
      final mutations = await contestOutbox(contestId);
      final round = MutationPayload.parse(
        mutations.lastWhere((m) => m.entityType == 'Round').payload,
      ).entity;

      await expectLater(
        upload(contestId, [
          ...mutations,
          harness.save('Round', {...round, 'id': core.Id.create().value}),
        ]),
        refused('first_upload_refused', naming: 'collide'),
      );
      expect(await held(contestId), 0);
    });

    test('a change of a helper', () async {
      final contestId = await restored();
      await sendDirectorData();
      final mutations = await contestOutbox(contestId);
      final contest = MutationPayload.parse(mutations.last.payload).entity;

      await expectLater(
        upload(contestId, [
          ...mutations,
          harness.save(
            mutations.last.entityType,
            contest,
            base: 1,
            authority: core.Authority.helper,
          ),
        ]),
        refused('first_upload_refused', naming: 'unauthorized'),
      );
      expect(await held(contestId), 0);
    });

    test('a contest and participants of another account', () async {
      final contestId = await restored();
      await sendDirectorData();
      final mutations = await contestOutbox(contestId);
      final stranger = core.Id.create();
      final now = DateTime.utc(2026);
      await harness.serverRepository.accountRepository.save(
        core.Account(
          id: stranger,
          firstName: 'Sam',
          lastName: 'Stranger',
          kind: core.AccountKind.registered,
          createdAt: now,
          updatedAt: now,
        ),
      );
      final theirs = core.Id.create();
      await harness.installations.register(
        accountId: stranger,
        id: theirs,
        label: 'Theirs',
        platform: core.Platform.windows,
      );

      // The installation belongs to the director.
      await expectLater(
        upload(contestId, mutations, as: stranger),
        throwsA(isA<core.ForbiddenError>()),
      );
      // The contest names the director as its owner.
      await expectLater(
        upload(contestId, mutations, as: stranger, installation: theirs),
        refused('first_upload_refused', naming: 'unauthorized'),
      );
      // The contest is made theirs, but its participants are the director's.
      final claimed = [
        for (final m in mutations)
          if (m.entityType == 'Contest')
            harness.save('Contest', {
              ...MutationPayload.parse(m.payload).entity,
              'owner_account_id': stranger.value,
            }, base: m.baseRevision)
          else
            m,
      ];
      await expectLater(
        upload(contestId, claimed, as: stranger, installation: theirs),
        refused('first_upload_refused', naming: 'another account'),
      );
      expect(await held(contestId), 0);

      await upload(contestId, mutations);
      await expectLater(
        upload(contestId, mutations, as: stranger, installation: theirs),
        throwsA(isA<core.ForbiddenError>()),
      );
    });
  });

  group('leaves to an exchange:', () {
    test('a contest an exchange began to upload', () async {
      final contestId = await restored();
      await sendDirectorData();
      final mutations = await contestOutbox(contestId);
      await harness.exchange(
        core.ContestScopeKey(contestId),
        mutations: [mutations.first],
        firstUpload: FirstUploadPhase.open,
      );

      await expectLater(
        upload(contestId, mutations),
        refused('first_upload_not_applicable'),
      );
    });

    test('changes without the creation of the contest', () async {
      final contestId = await restored();
      await sendDirectorData();
      final mutations = await contestOutbox(contestId);

      await expectLater(
        upload(contestId, [
          for (final m in mutations)
            if (m.entityType != 'Contest') m,
        ]),
        refused('first_upload_not_applicable'),
      );
    });

    test('a deleted contest', () async {
      final contestId = await restored();
      await sendDirectorData();

      await expectLater(
        upload(contestId, [
          ...await contestOutbox(contestId),
          harness.delete('Contest', contestId),
        ]),
        refused('first_upload_not_applicable'),
      );
      expect(await held(contestId), 0);
    });
  });
}

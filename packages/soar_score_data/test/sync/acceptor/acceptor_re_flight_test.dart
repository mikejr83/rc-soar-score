import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:test/test.dart';

import '../../support/acceptor_harness.dart';
import '../../support/backends.dart';

void main() => forEachBackend(_tests);

/// Re-flights sync as generic mutations, and the server finalizes a re-flight
/// when the scores it receives make every flight official.
void _tests(Backend backend) {
  late AcceptorHarness harness;
  late core.Id contestId;
  late core.ContestScopeKey scope;
  var counter = 0;

  core.MutationMetadata meta() => core.MutationMetadata(
    clientMutationId: 'client-${counter++}',
    authority: core.Authority.director,
    clientTime: DateTime.utc(2026, 10, 14),
    actorId: harness.account,
  );

  Future<core.ReFlight> reflyOnClient() async {
    final matrix = await MatrixService(harness.clientRepository)
        .current(contestId);
    final round = matrix.rounds.firstWhere((r) => r.ordinal == 1);
    final first = matrix.assignments.firstWhere(
      (a) => a.scheduledRoundId == round.id,
    );
    return ReFlightService(harness.clientRepository).reflyGroup(
      contestId,
      id: core.Id.create(),
      roundId: round.id,
      group: first.group,
      awardedParticipationIds: {first.contestParticipationId},
      reason: 'Re-fly whole group',
      actorId: harness.account,
      metadata: meta(),
    );
  }

  Future<List<core.MatrixAssignment>> flightsOf(
    core.Repository repository,
    core.ReFlight reFlight,
  ) async {
    final flights = <core.MatrixAssignment>[];
    for (final p
        in await repository.reFlightParticipantRepository.listForReFlight(
          reFlight.id,
        )) {
      final id = p.assignmentId;
      if (id == null) continue;
      final a = await repository.matrixAssignmentRepository.findById(id);
      if (a != null) flights.add(a);
    }
    return flights;
  }

  Future<void> officialOnClient(core.MatrixAssignment flight) =>
      ScoresService(harness.clientRepository)
          .enterOfficialScore(
            contestId,
            flight.id,
            clientMutationId: 'score-${counter++}',
            baseScoreRevision: 0,
            components: const {
              'time_flown': 540,
              'launch_height': 200,
              'landing': 'points_50',
            },
            actorId: harness.account,
            metadata: meta(),
          )
          .then((_) {});

  /// Sends the whole outbox and records the answers on the client.
  Future<void> syncAll() async {
    final sent = await harness.outbox(scope);
    final out = await harness.exchange(scope, mutations: sent);
    await harness.acknowledge(sent, out.results);
  }

  Future<core.ReFlightStatus> serverStatus(core.ReFlight reFlight) async {
    final json = (await harness.stored('ReFlight', reFlight.id))!;
    return core.ReFlight.fromJson(json).status;
  }

  setUp(() async {
    harness = await AcceptorHarness.open(backend, recalculates: true);
    contestId = await harness.drawContestOnClient();
    scope = core.ContestScopeKey(contestId);
    await harness.uploadAll(contestId);
    // The group re-flown in these tests has flown.
    final matrix = await MatrixService(harness.clientRepository)
        .current(contestId);
    final round = matrix.rounds.firstWhere((r) => r.ordinal == 1);
    await officialOnClient(
      matrix.assignments.firstWhere((a) => a.scheduledRoundId == round.id),
    );
    await syncAll();
  });

  tearDown(() => harness.close());

  test('a re-flight made on the client syncs with its rows', () async {
    final reFlight = await reflyOnClient();
    final sent = await harness.outbox(scope);

    final out = await harness.exchange(scope, mutations: sent);

    expect(out.results.map((r) => r.outcome).toSet(), {
      core.MutationOutcome.accepted,
    });
    expect(await serverStatus(reFlight), core.ReFlightStatus.readyToFly);
    final flights = await flightsOf(harness.serverRepository, reFlight);
    expect(flights, isNotEmpty);
    expect(
      flights.every((a) => a.assignmentType == core.AssignmentType.reflight),
      isTrue,
    );
    final participants = await harness
        .serverRepository
        .reFlightParticipantRepository
        .listForReFlight(reFlight.id);
    expect(participants, isNotEmpty);
    expect(
      await harness.serverRepository.scorePlaceholderRepository
          .findForAssignment(flights.first.id),
      isNotNull,
    );
  });

  test(
    'the server finalizes a re-flight whose last official score arrives',
    () async {
      final reFlight = await reflyOnClient();
      await syncAll();
      expect(await serverStatus(reFlight), core.ReFlightStatus.readyToFly);

      for (final flight in await flightsOf(
        harness.clientRepository,
        reFlight,
      )) {
        await officialOnClient(flight);
      }
      // The client finalized its own copy; send everything but that, so the
      // server has to finalize on its own.
      final sent = [
        for (final m in await harness.outbox(scope))
          if (m.entityType != 'ReFlight') m,
      ];
      final out = await harness.exchange(scope, mutations: sent);

      expect(out.results.map((r) => r.outcome).toSet(), {
        core.MutationOutcome.accepted,
      });
      expect(await serverStatus(reFlight), core.ReFlightStatus.finalized);
      final stored = core.ReFlight.fromJson(
        (await harness.stored('ReFlight', reFlight.id))!,
      );
      expect(stored.finalizedBy, reFlight.createdBy);
    },
  );

  test('a re-flight with a flight still to score stays open', () async {
    final reFlight = await reflyOnClient();
    await syncAll();
    final flights = await flightsOf(harness.clientRepository, reFlight);
    expect(flights.length, greaterThan(1));
    await officialOnClient(flights.first);

    await harness.exchange(
      scope,
      mutations: [
        for (final m in await harness.outbox(scope))
          if (m.entityType != 'ReFlight') m,
      ],
    );

    expect(await serverStatus(reFlight), core.ReFlightStatus.readyToFly);
  });

  test(
    'a re-flight created, flown and finalized offline syncs in one go',
    () async {
      final reFlight = await reflyOnClient();
      for (final flight in await flightsOf(
        harness.clientRepository,
        reFlight,
      )) {
        await officialOnClient(flight);
      }
      expect(
        (await harness.clientRepository.reFlightRepository.findById(
          reFlight.id,
        ))!.status,
        core.ReFlightStatus.finalized,
      );

      final sent = await harness.outbox(scope);
      final out = await harness.exchange(scope, mutations: sent);

      expect(out.results.map((r) => r.outcome).toSet(), {
        core.MutationOutcome.accepted,
      });
      expect(await serverStatus(reFlight), core.ReFlightStatus.finalized);
      final results = await ResultsService(harness.serverRepository)
          .read(contestId);
      expect(results.isStale, isFalse);
    },
  );

  test(
    'an installation that lost the contest cannot land re-flight rows',
    () async {
      await reflyOnClient();
      await harness.register(harness.installationB, 'Tablet');
      await harness.installations.activate(
        accountId: harness.account,
        contestId: contestId,
        installationId: harness.installationB,
        kind: core.ActivationKind.replacement,
      );

      final sent = await harness.outbox(scope);
      final out = await harness.exchange(scope, mutations: sent);

      expect(sent.map((m) => m.entityType), contains('ReFlight'));
      // The first record of the re-flight is refused; the rest of it, one
      // operation, is skipped with it.
      expect(out.results.map((r) => r.reasonCode).toSet(), {
        'inactive_installation',
        'dependency_failed',
      });
      expect(
        out.results.every((r) => r.outcome != core.MutationOutcome.accepted),
        isTrue,
      );
    },
  );

  Future<List<SyncMutation>> chronologicalOutbox() async => [
    for (final m in await harness.client.syncStore.pendingMutations(scope))
      AcceptorHarness.toMutation(m),
  ];

  void expectAllAccepted(Iterable<MutationResult> results) => expect(
    results.map((r) => r.outcome).toSet(),
    {core.MutationOutcome.accepted},
  );

  test(
    'a first upload split before the client finalization has no conflict',
    () async {
      await harness.close();
      harness = await AcceptorHarness.open(backend, recalculates: true);
      contestId = await harness.drawContestOnClient();
      scope = core.ContestScopeKey(contestId);
      final director = core.DirectorScopeKey(harness.account);
      final directorSent = await harness.outbox(director);
      final directorOut = await harness.exchange(
        director,
        mutations: directorSent,
      );
      await harness.acknowledge(directorSent, directorOut.results);

      final matrix = await MatrixService(harness.clientRepository)
          .current(contestId);
      final round = matrix.rounds.firstWhere((r) => r.ordinal == 1);
      await officialOnClient(
        matrix.assignments.firstWhere((a) => a.scheduledRoundId == round.id),
      );
      final reFlight = await reflyOnClient();
      for (final flight in await flightsOf(
        harness.clientRepository,
        reFlight,
      )) {
        await officialOnClient(flight);
      }
      final chronological = await chronologicalOutbox();
      final at = chronological.lastIndexWhere(
        (m) => m.entityType == 'ReFlight',
      );
      expect(at, greaterThan(0));
      // Open, a data batch, and the closing exchange that carries the
      // client's finalization.
      final mid = at ~/ 2;
      final out1 = await harness.exchange(
        scope,
        mutations: chronological.sublist(0, mid),
        firstUpload: FirstUploadPhase.open,
      );
      final out2 = await harness.exchange(
        scope,
        mutations: chronological.sublist(mid, at),
        firstUpload: FirstUploadPhase.open,
      );
      final out3 = await harness.exchange(
        scope,
        mutations: chronological.sublist(at),
        firstUpload: FirstUploadPhase.finish,
      );

      expectAllAccepted([...out1.results, ...out2.results, ...out3.results]);
      expect(await serverStatus(reFlight), core.ReFlightStatus.finalized);
    },
  );

  test(
    'an ordinary upload split before the client finalization has no conflict',
    () async {
      final reFlight = await reflyOnClient();
      await syncAll();
      for (final flight in await flightsOf(
        harness.clientRepository,
        reFlight,
      )) {
        await officialOnClient(flight);
      }
      final chronological = await chronologicalOutbox();
      final at = chronological.lastIndexWhere(
        (m) => m.entityType == 'ReFlight',
      );
      expect(at, greaterThan(0));

      // The server finalizes after the score batch; the client's own
      // finalization, made on the earlier revision, follows.
      final out1 = await harness.exchange(
        scope,
        mutations: chronological.sublist(0, at),
      );
      expect(await serverStatus(reFlight), core.ReFlightStatus.finalized);
      final out2 = await harness.exchange(
        scope,
        mutations: chronological.sublist(at),
      );

      expectAllAccepted([...out1.results, ...out2.results]);
      expect(await serverStatus(reFlight), core.ReFlightStatus.finalized);
    },
  );

  test('the records of one re-flight share an aggregate', () async {
    final reFlight = await reflyOnClient();
    final sent = await harness.outbox(scope);

    final mine = [
      for (final m in sent)
        if (const {
          'ReFlight',
          'RoundGroup',
          'MatrixAssignment',
          'ScorePlaceholder',
          'ReFlightParticipant',
        }.contains(m.entityType))
          m,
    ];
    final aggregates = {for (final m in mine) m.aggregateId};
    expect(mine.length, greaterThan(3));
    expect(aggregates, hasLength(1));
    expect(aggregates.single, isNotNull);
    await harness.exchange(scope, mutations: sent);
    final accepted = await harness.serverRepository.reFlightRepository.findById(
      reFlight.id,
    );
    expect(accepted, isNotNull);
  });

  test('a re-flight with a record the service refuses lands none of it, '
      'and a retry is answered the same', () async {
    final reFlight = await reflyOnClient();
    final sent = await harness.outbox(scope);
    final broken = [
      for (final m in sent)
        if (m.entityType == 'ReFlightParticipant' && m.aggregateId != null)
          SyncMutation(
            id: m.id,
            clientMutationId: m.clientMutationId,
            entityType: m.entityType,
            entityId: m.entityId,
            baseRevision: m.baseRevision,
            authority: m.authority,
            clientTime: m.clientTime,
            aggregateId: m.aggregateId,
            // Not a valid participant.
            payload: const {
              'entity': <String, Object?>{'id': 'broken'},
            },
          )
        else
          m,
    ];

    final out = await harness.exchange(scope, mutations: broken);

    final aggregate = [
      for (var i = 0; i < broken.length; i++)
        if (broken[i].aggregateId != null) out.results[i],
    ];
    expect(
      aggregate.any((r) => r.outcome == core.MutationOutcome.rejected),
      isTrue,
    );
    expect(
      aggregate.every((r) => r.outcome != core.MutationOutcome.accepted),
      isTrue,
    );
    expect(
      await harness.serverRepository.reFlightRepository.findById(reFlight.id),
      isNull,
    );
    final again = await harness.exchange(scope, mutations: broken);
    expect(
      [for (final r in again.results) r.outcome],
      [for (final r in out.results) r.outcome],
    );
    expect(
      await harness.serverRepository.reFlightRepository.findById(reFlight.id),
      isNull,
    );

    // A refused mutation id stays refused, so the whole operation does too.
    final intact = await harness.exchange(scope, mutations: sent);
    expect(
      intact.results.every((r) => r.outcome != core.MutationOutcome.accepted),
      isTrue,
    );
    expect(
      await harness.serverRepository.reFlightRepository.findById(reFlight.id),
      isNull,
    );
  });

  test(
    'a synced re-flight flight cannot take a lane another one holds',
    () async {
      final reFlight = await reflyOnClient();
      await syncAll();
      final flights = await flightsOf(harness.serverRepository, reFlight);
      final held = flights.first;

      // The drawn contest has no lanes: give two copies of a re-flight flight
      // the same lane, as a second server process could.
      var sequence = 20;
      SyncMutation clash(String suffix) {
        final json = held.toJson()
          ..['id'] = core.Id.create().value
          ..['revision'] = 0
          ..['lane'] = 1
          ..['flight_sequence'] = sequence++;
        return SyncMutation(
          id: core.Id.create(),
          clientMutationId: 'lane-$suffix',
          entityType: 'MatrixAssignment',
          entityId: core.Id.parse(json['id']! as String),
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 15),
          payload: MutationPayload.save(json).toJson(),
        );
      }

      final first = await harness.exchange(scope, mutations: [clash('a')]);
      expect(first.results.single.reasonCode, isNull);
      expect(first.results.single.outcome, core.MutationOutcome.accepted);
      final second = await harness.exchange(scope, mutations: [clash('b')]);
      expect(second.results.single.outcome, core.MutationOutcome.rejected);
      expect(second.results.single.reasonCode, 'unique_violation');
    },
  );

  test(
    'an ordinary assignment cannot take a lane a re-flight flight holds',
    () async {
      final reFlight = await reflyOnClient();
      await syncAll();
      final held = (await flightsOf(harness.serverRepository, reFlight)).first;
      final reFlightRow = held.toJson()
        ..['id'] = core.Id.create().value
        ..['revision'] = 0
        ..['lane'] = 1
        ..['flight_sequence'] = 20;
      SyncMutation send(Map<String, Object?> json, String id) => SyncMutation(
        id: core.Id.create(),
        clientMutationId: id,
        entityType: 'MatrixAssignment',
        entityId: core.Id.parse(json['id']! as String),
        authority: core.Authority.director,
        clientTime: DateTime.utc(2026, 10, 15),
        payload: MutationPayload.save(json).toJson(),
      );

      final first = await harness.exchange(
        scope,
        mutations: [send(reFlightRow, 'lane-reflight')],
      );
      expect(first.results.single.outcome, core.MutationOutcome.accepted);

      // A Moved row of the same round, group and lane: the unique index
      // leaves re-flight rows out, so only the gated check sees them.
      final moved = held.toJson()
        ..['id'] = core.Id.create().value
        ..['revision'] = 0
        ..['lane'] = 1
        ..['assignment_type'] = 'Moved'
        ..['re_flight_id'] = null
        ..['reason'] = 'Moved by the director'
        ..['flight_sequence'] = 30;
      final second = await harness.exchange(
        scope,
        mutations: [send(moved, 'lane-moved')],
      );
      expect(second.results.single.outcome, core.MutationOutcome.rejected);
      expect(second.results.single.reasonCode, 'unique_violation');
    },
  );

  for (final position in ['first', 'middle', 'last']) {
    test('a refused re-flight leaves nothing pending to be sent as a smaller '
        'operation ($position record refused)', () async {
      final reFlight = await reflyOnClient();
      final sent = await harness.outbox(scope);
      final members = [
        for (var i = 0; i < sent.length; i++)
          if (sent[i].aggregateId != null) i,
      ];
      expect(members.length, greaterThan(2));
      final target = switch (position) {
        'first' => members.first,
        'middle' => members[members.length ~/ 2],
        _ => members.last,
      };
      final m = sent[target];
      final broken = [
        for (var i = 0; i < sent.length; i++)
          i == target
              ? SyncMutation(
                  id: m.id,
                  clientMutationId: m.clientMutationId,
                  entityType: m.entityType,
                  entityId: m.entityId,
                  baseRevision: m.baseRevision,
                  authority: m.authority,
                  clientTime: m.clientTime,
                  aggregateId: m.aggregateId,
                  payload: const {'bad': true},
                )
              : sent[i],
      ];

      final out = await harness.exchange(scope, mutations: broken);
      await harness.acknowledge(broken, out.results);

      // The client keeps none of the operation to send again.
      final left = await harness.outbox(scope);
      expect(left.where((x) => x.aggregateId != null), isEmpty);
      await harness.exchange(scope, mutations: left);
      expect(
        await harness.serverRepository.reFlightRepository.findById(reFlight.id),
        isNull,
      );
      expect((await flightsOf(harness.serverRepository, reFlight)), isEmpty);
    });
  }
}

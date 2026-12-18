import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:test/test.dart';

import 'package:soar_score_data/repositories/publication_pending_store.dart';
import 'package:soar_score_data/soar_score_data.dart' show Repository;

import '../../support/acceptor_harness.dart';
import '../../support/backends.dart';

void main() => forEachBackend(_tests);

/// A synced change reaches the public projection by the contest's public
/// update mode, so a configuration change such as dropped rounds shows on the
/// public site without a second manual publish.
void _tests(Backend backend) {
  late AcceptorHarness harness;
  late core.Id contestId;
  late core.ContestScopeKey scope;

  Future<void> setUp0({
    required bool publishes,
    core.PublicUpdateMode? mode,
  }) async {
    harness = await AcceptorHarness.open(
      backend,
      recalculates: true,
      publishes: publishes,
    );
    contestId = await harness.drawContestOnClient();
    scope = core.ContestScopeKey(contestId);
    if (mode != null) {
      await _saveConfig(
        harness,
        contestId,
        base: 1,
        options: {'public_update_mode': mode.json},
      );
    }
    await harness.uploadAll(contestId);
    // The director publishes the uploaded contest once, by hand.
    final contest = (await harness.serverRepository.contestRepository.findById(
      contestId,
    ))!;
    await PublicationService(harness.serverRepository).publish(
      contestId,
      actorId: harness.account,
      authority: core.Authority.director,
      clientMutationId: 'first',
      sourceContestRevision: contest.revision,
    );
  }

  Future<int> projectionRevision() async {
    final identity = (await harness
        .serverRepository
        .publicationIdentityRepository
        .findForContest(contestId))!;
    final current = await harness
        .serverRepository
        .publicationProjectionRepository
        .findById(identity.currentProjectionId!);
    return current!.projectionRevision;
  }

  Future<core.PublicationProjection> currentProjection() async {
    final identity = (await harness
        .serverRepository
        .publicationIdentityRepository
        .findForContest(contestId))!;
    return (await harness.serverRepository.publicationProjectionRepository
        .findById(identity.currentProjectionId!))!;
  }

  Future<int> publishedConfigRevision() async {
    final identity = (await harness
        .serverRepository
        .publicationIdentityRepository
        .findForContest(contestId))!;
    final current = await harness
        .serverRepository
        .publicationProjectionRepository
        .findById(identity.currentProjectionId!);
    return current!.configRevision;
  }

  Future<void> syncConfigChange(int base, [core.PublicUpdateMode? mode]) async {
    await _saveConfig(
      harness,
      contestId,
      base: base,
      options: {
        'drop_after_rounds': [1],
        if (mode != null) 'public_update_mode': mode.json,
      },
    );
    final sent = await harness.outbox(scope);
    final out = await harness.exchange(scope, mutations: sent);
    await harness.acknowledge(sent, out.results);
  }

  test(
    'a synced configuration change republishes in RoundCompletion mode',
    () async {
      await setUp0(publishes: true);
      addTearDown(harness.close);
      final before = await projectionRevision();
      final configBefore = await publishedConfigRevision();

      await syncConfigChange(configBefore);

      expect(await projectionRevision(), before + 1);
      expect(await publishedConfigRevision(), configBefore + 1);
    },
  );

  test('a synced configuration change republishes in Automatic mode', () async {
    await setUp0(publishes: true, mode: core.PublicUpdateMode.automatic);
    addTearDown(harness.close);
    final before = await projectionRevision();

    await syncConfigChange(
      await publishedConfigRevision(),
      core.PublicUpdateMode.automatic,
    );

    expect(await projectionRevision(), before + 1);
  });

  test('a reused mutation id after a configuration change does not hide '
      'the change', () async {
    await setUp0(publishes: true);
    addTearDown(harness.close);
    final before = await projectionRevision();
    final configBefore = await publishedConfigRevision();
    await _saveConfig(
      harness,
      contestId,
      base: configBefore,
      options: {
        'drop_after_rounds': [1],
      },
    );
    final sent = await harness.outbox(scope);
    final config = sent.firstWhere(
      (m) => m.entityType == 'ContestConfigurationRevision',
    );
    // A later mutation of a type the public site does not show, under the
    // configuration change's own id: the service accepts it too, and the
    // configuration change must still be classified by its own input.
    final reused = harness.save('ReviewRequest', {
      'id': core.Id.create().value,
    }, clientMutationId: config.clientMutationId);

    final out = await harness.exchange(scope, mutations: [...sent, reused]);

    expect(
      out.results.every((r) => r.outcome == core.MutationOutcome.accepted),
      isTrue,
    );
    expect(await projectionRevision(), before + 1);
    expect(await publishedConfigRevision(), configBefore + 1);
  });

  test('a replay of an earlier configuration beside a fresh one does not '
      'hide the fresh one', () async {
    await setUp0(publishes: true);
    addTearDown(harness.close);
    final base = await publishedConfigRevision();
    await _saveConfig(
      harness,
      contestId,
      base: base,
      options: {
        'drop_after_rounds': [1],
      },
    );
    final first = await harness.outbox(scope);
    final firstOut = await harness.exchange(scope, mutations: first);
    await harness.acknowledge(first, firstOut.results);
    final afterFirst = await projectionRevision();
    expect(await publishedConfigRevision(), base + 1);

    await _saveConfig(
      harness,
      contestId,
      base: base + 1,
      options: {
        'drop_after_rounds': [2],
      },
    );
    final fresh = await harness.outbox(scope);

    // The fresh configuration, then the earlier exchange sent again.
    final out = await harness.exchange(scope, mutations: [...fresh, ...first]);

    expect(out.results.take(fresh.length).every((r) => !r.replayed), isTrue);
    expect(out.results.skip(fresh.length).every((r) => r.replayed), isTrue);
    expect(await projectionRevision(), afterFirst + 1);
    expect(await publishedConfigRevision(), base + 2);
  });

  group('a failed attempt is finished by the retried exchange', () {
    test('after a failed publish', () async {
      final failing = _FailingPublication();
      harness = await AcceptorHarness.open(
        backend,
        recalculates: true,
        publicUpdates: (server) =>
            PublicUpdateService(server, publication: failing.over(server)),
      );
      addTearDown(harness.close);
      contestId = await harness.drawContestOnClient();
      scope = core.ContestScopeKey(contestId);
      await harness.uploadAll(contestId);
      await _publishFirst(harness, contestId);
      final base = await publishedConfigRevision();
      final before = await projectionRevision();
      await _saveConfig(
        harness,
        contestId,
        base: base,
        options: {
          'drop_after_rounds': [1],
        },
      );
      final sent = await harness.outbox(scope);
      failing.failures = 1; // the one attempt

      final first = await harness.exchange(scope, mutations: sent);
      expect(
        first.results.every((r) => r.outcome == core.MutationOutcome.accepted),
        isTrue,
      );
      expect(await projectionRevision(), before);

      // The response was lost: the identical exchange comes again.
      final again = await harness.exchange(scope, mutations: sent);

      expect(again.results.every((r) => r.replayed), isTrue);
      expect(await projectionRevision(), before + 1);
      expect(await publishedConfigRevision(), base + 1);
    });

    test('after a failed recalculation', () async {
      late _FailingRecalculation recalculation;
      harness = await AcceptorHarness.open(
        backend,
        recalculation: (server) =>
            recalculation = _FailingRecalculation(ResultsService(server)),
        publishes: true,
      );
      addTearDown(harness.close);
      contestId = await harness.drawContestOnClient();
      scope = core.ContestScopeKey(contestId);
      await harness.uploadAll(contestId);
      await _publishFirst(harness, contestId);
      final matrix = await MatrixService(harness.clientRepository)
          .current(contestId);
      final round1 = matrix.rounds.firstWhere((r) => r.ordinal == 1).id;
      for (final a in matrix.assignments.where(
        (a) => a.scheduledRoundId == round1,
      )) {
        final mutation = 'score-${_mutations++}';
        await ScoresService(harness.clientRepository).enterOfficialScore(
          contestId,
          a.id,
          clientMutationId: mutation,
          baseScoreRevision: 0,
          components: const {
            'time_flown': 500,
            'launch_height': 200,
            'landing': 'points_50',
          },
          actorId: harness.account,
          metadata: core.MutationMetadata(
            clientMutationId: mutation,
            authority: core.Authority.director,
            clientTime: DateTime.utc(2026, 10, 15),
            actorId: harness.account,
          ),
        );
      }
      final scores = await harness.outbox(scope);
      final scored = await harness.exchange(scope, mutations: scores);
      await harness.acknowledge(scores, scored.results);
      final base = await publishedConfigRevision();
      final before = await projectionRevision();

      await _saveConfig(
        harness,
        contestId,
        base: base,
        options: {
          'drop_after_rounds': [1],
        },
      );
      final sent = await harness.outbox(scope);
      recalculation.failuresLeft = 1;

      await harness.exchange(scope, mutations: sent);
      // The results are stale, so nothing was published.
      expect(await projectionRevision(), before);

      final again = await harness.exchange(scope, mutations: sent);

      expect(again.results.every((r) => r.replayed), isTrue);
      expect(await projectionRevision(), before + 1);
      expect(await publishedConfigRevision(), base + 1);
    });
  });

  test('a synced change does not republish in Manual mode', () async {
    await setUp0(publishes: true, mode: core.PublicUpdateMode.manual);
    addTearDown(harness.close);
    final before = await projectionRevision();

    await syncConfigChange(
      await publishedConfigRevision(),
      core.PublicUpdateMode.manual,
    );

    expect(await projectionRevision(), before);
  });

  group('scores in RoundCompletion mode', () {
    late List<List<core.Id>> rounds;

    setUp(() async {
      await setUp0(publishes: true);
      final matrix = await MatrixService(harness.clientRepository)
          .current(contestId);
      rounds = [
        for (final ordinal in [1, 2])
          [
            for (final a in matrix.assignments)
              if (a.scheduledRoundId ==
                  matrix.rounds.firstWhere((r) => r.ordinal == ordinal).id)
                a.id,
          ],
      ];
    });
    tearDown(() => harness.close());

    /// Enters official scores on the client and syncs them as one exchange.
    Future<void> syncScores(Iterable<core.Id> assignments) async {
      for (final id in assignments) {
        final mutation = 'score-${_mutations++}';
        await ScoresService(harness.clientRepository).enterOfficialScore(
          contestId,
          id,
          clientMutationId: mutation,
          baseScoreRevision: 0,
          components: const {
            'time_flown': 500,
            'launch_height': 200,
            'landing': 'points_50',
          },
          actorId: harness.account,
          metadata: core.MutationMetadata(
            clientMutationId: mutation,
            authority: core.Authority.director,
            clientTime: DateTime.utc(2026, 10, 15),
            actorId: harness.account,
          ),
        );
      }
      final sent = await harness.outbox(scope);
      final out = await harness.exchange(scope, mutations: sent);
      await harness.acknowledge(sent, out.results);
    }

    test(
      'a score batch in an incomplete first round publishes nothing',
      () async {
        final before = await projectionRevision();

        await syncScores(rounds[0].take(2));

        expect(await projectionRevision(), before);
      },
    );

    test('a name edit in the same exchange as a partial-round score '
        'publishes the name', () async {
      final before = await projectionRevision();
      final contest = (await harness.clientRepository.contestRepository
          .findById(contestId))!;
      await ContestsService(harness.clientRepository).updateContest(
        contestId,
        ContestDetails(
          name: 'Renamed Open',
          host: contest.host,
          city: contest.city,
          startDateTime: contest.startDateTime,
          endDateTime: contest.endDateTime,
        ),
        baseRevision: contest.revision,
        metadata: core.MutationMetadata(
          clientMutationId: 'rename-${_mutations++}',
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 15),
          actorId: harness.account,
        ),
      );

      await syncScores(rounds[0].take(1));

      expect(await projectionRevision(), before + 1);
      expect(
        await currentProjection().then((p) => p.contestIdentity['name']),
        'Renamed Open',
      );
    });

    test('an unpublished hosted title edit does not ride on a later partial '
        'round score', () async {
      final before = await projectionRevision();
      // A direct write on the server (the REST route does not republish).
      final hosted = (await harness.serverRepository.contestRepository.findById(
        contestId,
      ))!;
      await ContestsService(harness.serverRepository).updateContest(
        contestId,
        ContestDetails(
          name: 'Hosted Rename',
          host: hosted.host,
          city: hosted.city,
          startDateTime: hosted.startDateTime,
          endDateTime: hosted.endDateTime,
        ),
        baseRevision: hosted.revision,
        metadata: core.MutationMetadata(
          clientMutationId: 'hosted-rename',
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 15),
          actorId: harness.account,
        ),
      );

      await syncScores(rounds[0].take(1));

      expect(await projectionRevision(), before);
    });

    test(
      'a private control after a partial-round score publishes nothing',
      () async {
        final before = await projectionRevision();

        await syncScores(rounds[0].take(1));
        expect(await projectionRevision(), before);

        for (final action in [
          core.ContestAction.openScoring,
          core.ContestAction.lock,
        ]) {
          final contest = (await harness.clientRepository.contestRepository
              .findById(contestId))!;
          await ContestsService(harness.clientRepository).applyAction(
            contestId,
            action,
            baseRevision: contest.revision,
            metadata: core.MutationMetadata(
              clientMutationId: 'control-${_mutations++}',
              authority: core.Authority.director,
              clientTime: DateTime.utc(2026, 10, 15),
              actorId: harness.account,
            ),
          );
          final sent = await harness.outbox(scope);
          final out = await harness.exchange(scope, mutations: sent);
          await harness.acknowledge(sent, out.results);
          expect(
            out.results.every(
              (r) => r.outcome == core.MutationOutcome.accepted,
            ),
            isTrue,
          );
          expect(await projectionRevision(), before);
        }
      },
    );

    test('the batch that completes the round publishes', () async {
      await syncScores(rounds[0].take(2));
      final before = await projectionRevision();

      await syncScores(rounds[0].skip(2));

      expect(await projectionRevision(), before + 1);
    });

    test('a batch in an incomplete second round publishes nothing even when '
        'the first round is complete', () async {
      await syncScores(rounds[0]);
      final before = await projectionRevision();

      await syncScores(rounds[1].take(1));
      expect(await projectionRevision(), before);

      await syncScores(rounds[1].skip(1));
      expect(await projectionRevision(), before + 1);
    });
  });

  group('synced scores record a pending public update (#1193)', () {
    late _FailingPublication failing;
    late List<List<core.Id>> rounds;

    Future<void> open(core.PublicUpdateMode mode) async {
      failing = _FailingPublication();
      harness = await AcceptorHarness.open(
        backend,
        recalculates: true,
        publicUpdates: (server) =>
            PublicUpdateService(server, publication: failing.over(server)),
      );
      addTearDown(harness.close);
      contestId = await harness.drawContestOnClient();
      scope = core.ContestScopeKey(contestId);
      await _saveConfig(
        harness,
        contestId,
        base: 1,
        options: {'public_update_mode': mode.json},
      );
      await harness.uploadAll(contestId);
      await _publishFirst(harness, contestId);
      final matrix = await MatrixService(harness.clientRepository)
          .current(contestId);
      rounds = [
        for (final ordinal in [1, 2])
          [
            for (final a in matrix.assignments)
              if (a.scheduledRoundId ==
                  matrix.rounds.firstWhere((r) => r.ordinal == ordinal).id)
                a.id,
          ],
      ];
    }

    /// Enters scores on the client; returns the batch to send.
    Future<List<core.SyncMutation>> enter(Iterable<core.Id> assignments) async {
      for (final id in assignments) {
        final mutation = 'pending-score-${_mutations++}';
        await ScoresService(harness.clientRepository).enterOfficialScore(
          contestId,
          id,
          clientMutationId: mutation,
          baseScoreRevision: 0,
          components: const {
            'time_flown': 500,
            'launch_height': 200,
            'landing': 'points_50',
          },
          actorId: harness.account,
          metadata: core.MutationMetadata(
            clientMutationId: mutation,
            authority: core.Authority.director,
            clientTime: DateTime.utc(2026, 10, 15),
            actorId: harness.account,
          ),
        );
      }
      return harness.outbox(scope);
    }

    Future<List<core.PendingPublication>> pending() => harness
        .serverRepository
        .publicationPendingRepository
        .listForContest(contestId);

    test('a failed publish after a synced score is recovered by the '
        'replayed exchange, which then publishes nothing more', () async {
      await open(core.PublicUpdateMode.automatic);
      final before = await projectionRevision();
      final sent = await enter(rounds[0].take(1));
      failing.failures = 1;

      final first = await harness.exchange(scope, mutations: sent);

      expect(
        first.results.every((r) => r.outcome == core.MutationOutcome.accepted),
        isTrue,
      );
      expect(await projectionRevision(), before);
      expect(await pending(), hasLength(1));

      final again = await harness.exchange(scope, mutations: sent);
      expect(again.results.every((r) => r.replayed), isTrue);
      expect(await projectionRevision(), before + 1);
      expect(await pending(), isEmpty);

      await harness.exchange(scope, mutations: sent);
      expect(await projectionRevision(), before + 1);
    });

    test(
      'startup recovery publishes a synced score whose publish failed',
      () async {
        await open(core.PublicUpdateMode.automatic);
        final before = await projectionRevision();
        final sent = await enter(rounds[0].take(1));
        failing.failures = 1;
        await harness.exchange(scope, mutations: sent);
        expect(await projectionRevision(), before);

        final published = await PublicUpdateService(harness.serverRepository)
            .recoverAll();

        expect(published, 1);
        expect(await projectionRevision(), before + 1);
        expect(await pending(), isEmpty);
      },
    );

    test('a discard marks its round with the move, and a replay does not '
        'mark it again', () async {
      await open(core.PublicUpdateMode.automatic);
      final source = rounds[0].first;
      core.MutationMetadata meta(String id) => core.MutationMetadata(
        clientMutationId: id,
        authority: core.Authority.director,
        clientTime: DateTime.utc(2026, 10, 15),
        actorId: harness.account,
      );
      await ScoresService(harness.serverRepository).enterOfficialScore(
        contestId,
        source,
        clientMutationId: 'server-score',
        baseScoreRevision: 0,
        components: const {'time_flown': 500, 'launch_height': 200},
        actorId: harness.account,
        metadata: meta('server-score'),
      );
      final assignment = (await harness
          .serverRepository
          .matrixAssignmentRepository
          .findById(source))!;
      final replacement = core.Id.create();
      Future<void> discard() =>
          AssignmentMoveService(harness.serverRepository).move(
            contestId,
            source,
            id: replacement,
            group: assignment.group,
            lane: assignment.lane,
            reason: core.discardScoreReason,
            expectedScoreRevision: 1,
            actorId: harness.account,
            metadata: meta('discard'),
          );
      final beforeVersion = (await pending()).single.version;

      await discard();
      final marked = (await pending()).single.version;
      expect(marked, greaterThan(beforeVersion));

      await discard();
      expect((await pending()).single.version, marked);
    });

    test('an exact retry of a batch with an earlier accepted configuration '
        'beside a fresh score publishes nothing more', () async {
      await open(core.PublicUpdateMode.automatic);
      await _saveConfig(
        harness,
        contestId,
        base: await publishedConfigRevision(),
        options: {
          'public_update_mode': core.PublicUpdateMode.automatic.json,
          'drop_after_rounds': [1],
        },
      );
      // The configuration is accepted, but its acknowledgment is lost.
      await harness.exchange(scope, mutations: await harness.outbox(scope));
      final sent = await enter(rounds[0].take(1));
      final before = await projectionRevision();

      final first = await harness.exchange(scope, mutations: sent);
      expect(first.results.where((r) => r.replayed), isNotEmpty);
      expect(await projectionRevision(), before + 1);

      final retry = await harness.exchange(scope, mutations: sent);
      expect(retry.results.every((r) => r.replayed), isTrue);
      expect(await projectionRevision(), before + 1);
    });

    test('an exact retry after a fresh configuration and score exhausted '
        'their publishes does not store a second revision', () async {
      await open(core.PublicUpdateMode.automatic);
      await _saveConfig(
        harness,
        contestId,
        base: await publishedConfigRevision(),
        options: {
          'public_update_mode': core.PublicUpdateMode.automatic.json,
          'drop_after_rounds': [1],
        },
      );
      final sent = await enter(rounds[0].take(1));
      final before = await projectionRevision();
      failing.failures = 1; // the one attempt

      await harness.exchange(scope, mutations: sent);
      expect(await projectionRevision(), before);

      final retry = await harness.exchange(scope, mutations: sent);
      expect(retry.results.every((r) => r.replayed), isTrue);
      expect(await projectionRevision(), before + 1);

      await harness.exchange(scope, mutations: sent);
      expect(await projectionRevision(), before + 1);
    });

    test('an exact retry beside an earlier published rename and a fresh '
        'score does not store a second revision', () async {
      await open(core.PublicUpdateMode.automatic);
      final contest = (await harness.clientRepository.contestRepository
          .findById(contestId))!;
      await ContestsService(harness.clientRepository).updateContest(
        contestId,
        ContestDetails(
          name: 'Renamed Open',
          host: contest.host,
          city: contest.city,
          startDateTime: contest.startDateTime,
          endDateTime: contest.endDateTime,
        ),
        baseRevision: contest.revision,
        metadata: core.MutationMetadata(
          clientMutationId: 'rename-${_mutations++}',
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 15),
          actorId: harness.account,
        ),
      );
      // Accepted and published, but its acknowledgment is lost.
      await harness.exchange(scope, mutations: await harness.outbox(scope));
      final sent = await enter(rounds[0].take(1));
      final before = await projectionRevision();

      await harness.exchange(scope, mutations: sent);
      expect(await projectionRevision(), before + 1);

      final retry = await harness.exchange(scope, mutations: sent);
      expect(retry.results.every((r) => r.replayed), isTrue);
      expect(await projectionRevision(), before + 1);
    });

    test('a marker left behind by a stored exchange publish is cleared by '
        'the exact retry without a second revision', () async {
      await open(core.PublicUpdateMode.automatic);
      await _saveConfig(
        harness,
        contestId,
        base: await publishedConfigRevision(),
        options: {
          'public_update_mode': core.PublicUpdateMode.automatic.json,
          'drop_after_rounds': [1],
        },
      );
      final sent = await enter(rounds[0].take(1));
      final before = await projectionRevision();
      await harness.exchange(scope, mutations: sent);
      expect(await projectionRevision(), before + 1);
      final current = (await currentProjection()).id;
      // The clearing after the stored publish failed: the round is marked
      // again, as that leaves it.
      await PublicationPendingStore(harness.server.db)
          .markForAssignment(rounds[0].first, DateTime.utc(2026, 10, 15));
      expect(await pending(), hasLength(1));

      await harness.exchange(scope, mutations: sent);
      expect(await projectionRevision(), before + 1);
      expect((await currentProjection()).id, current);
      expect(await pending(), isEmpty);

      await harness.exchange(scope, mutations: sent);
      expect((await currentProjection()).id, current);
    });

    Future<void> stageHostedTitle(String name) async {
      final hosted = (await harness.serverRepository.contestRepository.findById(
        contestId,
      ))!;
      await ContestsService(harness.serverRepository).updateContest(
        contestId,
        ContestDetails(
          name: name,
          host: hosted.host,
          city: hosted.city,
          startDateTime: hosted.startDateTime,
          endDateTime: hosted.endDateTime,
        ),
        baseRevision: hosted.revision,
        metadata: core.MutationMetadata(
          clientMutationId: 'hosted-${_mutations++}',
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 15),
          actorId: harness.account,
        ),
      );
    }

    Future<Object?> publicTitle() async =>
        (await currentProjection()).contestIdentity['name'];

    test('a staged hosted title stays out of an exact replay and of a '
        'leftover marker\'s recovery', () async {
      await open(core.PublicUpdateMode.automatic);
      await _saveConfig(
        harness,
        contestId,
        base: await publishedConfigRevision(),
        options: {
          'public_update_mode': core.PublicUpdateMode.automatic.json,
          'drop_after_rounds': [1],
        },
      );
      // The configuration is accepted earlier, its acknowledgment lost.
      await harness.exchange(scope, mutations: await harness.outbox(scope));
      final sent = await enter(rounds[0].take(1));
      await harness.exchange(scope, mutations: sent);
      final title = await publicTitle();
      final current = (await currentProjection()).id;
      final revision = await projectionRevision();

      await stageHostedTitle('Staged Hosted Title');
      await harness.exchange(scope, mutations: sent);

      expect(
        (await harness.serverRepository.contestRepository.findById(contestId))!
            .name,
        'Staged Hosted Title',
      );
      expect(await publicTitle(), title);
      expect((await currentProjection()).id, current);
      expect(await projectionRevision(), revision);

      // A marker left by a failed cleanup does not expose it either.
      await PublicationPendingStore(harness.server.db)
          .markForAssignment(rounds[0].first, DateTime.utc(2026, 10, 15));
      await harness.exchange(scope, mutations: sent);
      expect(await publicTitle(), title);
      expect((await currentProjection()).id, current);
      expect(await pending(), isEmpty);
    });

    test('hiding results reaches the publication when the first publishes '
        'failed and the exchange is replayed', () async {
      await open(core.PublicUpdateMode.automatic);
      // A started round gives hiding its cutoff.
      final scores = await enter(rounds[0].take(1));
      final scored = await harness.exchange(scope, mutations: scores);
      await harness.acknowledge(scores, scored.results);
      final contest = (await harness.clientRepository.contestRepository
          .findById(contestId))!;
      await ContestsService(harness.clientRepository).applyAction(
        contestId,
        core.ContestAction.hideResults,
        baseRevision: contest.revision,
        metadata: core.MutationMetadata(
          clientMutationId: 'hide-${_mutations++}',
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 15),
          actorId: harness.account,
        ),
      );
      final sent = await harness.outbox(scope);
      failing.failures = 1; // the one attempt
      await harness.exchange(scope, mutations: sent);

      Future<int?> hiddenThrough() async =>
          (await harness.serverRepository.publicationIdentityRepository
                  .findForContest(contestId))!
              .resultsHiddenThroughRound;
      expect(await hiddenThrough(), isNull);

      await harness.exchange(scope, mutations: sent);
      expect(await hiddenThrough(), isNotNull);
      final revision = await projectionRevision();

      await harness.exchange(scope, mutations: sent);
      expect(await projectionRevision(), revision);
      expect(await hiddenThrough(), isNotNull);

      // Showing the results again, with the same two failures first.
      final hidden = (await harness.clientRepository.contestRepository.findById(
        contestId,
      ))!;
      await ContestsService(harness.clientRepository).applyAction(
        contestId,
        core.ContestAction.showResults,
        baseRevision: hidden.revision,
        metadata: core.MutationMetadata(
          clientMutationId: 'show-${_mutations++}',
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 16),
          actorId: harness.account,
        ),
      );
      final showSent = await harness.outbox(scope);
      failing.failures = 1;
      await harness.exchange(scope, mutations: showSent);
      expect(await hiddenThrough(), isNotNull);

      await harness.exchange(scope, mutations: showSent);
      expect(await hiddenThrough(), isNull);
      final shown = await projectionRevision();

      await harness.exchange(scope, mutations: showSent);
      expect(await projectionRevision(), shown);
      expect(await hiddenThrough(), isNull);
    });

    test('a native discard is marked with the reset, and recovery without '
        'resending it publishes the reset once', () async {
      await open(core.PublicUpdateMode.automatic);
      // A second score keeps standings in the results after the reset.
      final scores = await enter(rounds[0].take(2));
      final scored = await harness.exchange(scope, mutations: scores);
      await harness.acknowledge(scores, scored.results);
      int scoreCount(core.PublicationProjection p) =>
          (p.scores ?? const []).length;
      final withScore = scoreCount(await currentProjection());
      final revision = await projectionRevision();

      final source = (await harness.serverRepository.matrixAssignmentRepository
          .findById(rounds[0].first))!;
      final replacementId = core.Id.create();
      final oldSlot = (await harness.serverRepository.scorePlaceholderRepository
          .findForAssignment(source.id))!;
      final reset = {
        ...source.toJson(),
        'id': replacementId.value,
        'assignment_type': 'Moved',
        'source_assignment_id': source.id.value,
        'reason': core.discardScoreReason,
        'created_at': '2026-10-14T16:00:00Z',
        'existing_score_handling': 'Reset',
        'reset_score_revision': 1,
      };
      failing.failures = 1;
      final out = await harness.exchange(
        scope,
        mutations: [
          harness.save('MatrixAssignment', reset, supersedes: source.id.value),
          harness.save('ScorePlaceholder', {
            'id': core.Id.create().value,
            'contest_id': contestId.value,
            'contest_participation_id': oldSlot.contestParticipationId.value,
            'assignment_id': replacementId.value,
          }),
        ],
      );

      expect(
        out.results.map((r) => r.outcome),
        everyElement(core.MutationOutcome.accepted),
      );
      expect(await projectionRevision(), revision);
      expect(scoreCount(await currentProjection()), withScore);
      expect(await pending(), hasLength(1));

      // As at the server's start: recalculate, then publish what is marked.
      final published = await PublicUpdateService(
        harness.serverRepository,
        recalculation: RecalculationService(
          ResultsService(harness.serverRepository),
        ),
      ).recoverAll();

      expect(published, 1);
      expect(await projectionRevision(), revision + 1);
      expect(scoreCount(await currentProjection()), lessThan(withScore));
      expect(await pending(), isEmpty);
    });

    Future<void> renameOnClient(String name) async {
      final contest = (await harness.clientRepository.contestRepository
          .findById(contestId))!;
      await ContestsService(harness.clientRepository).updateContest(
        contestId,
        ContestDetails(
          name: name,
          host: contest.host,
          city: contest.city,
          startDateTime: contest.startDateTime,
          endDateTime: contest.endDateTime,
        ),
        baseRevision: contest.revision,
        metadata: core.MutationMetadata(
          clientMutationId: 'rename-${_mutations++}',
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 15),
          actorId: harness.account,
        ),
      );
    }

    test('a replayed exchange publishes nothing of a later staged title, '
        'whatever its own changes were (#1206)', () async {
      await open(core.PublicUpdateMode.automatic);
      final sent = await enter(rounds[0].take(1));
      // Whatever the batch carries besides the score, none of it was public:
      // the replay must not judge it against the live contest.
      await harness.exchange(scope, mutations: sent);
      final server = harness.serverRepository;

      // The director publishes rename B, then stages rename C.
      await stageHostedTitle('Title B');
      final contest = (await server.contestRepository.findById(contestId))!;
      await PublicationService(server).publish(
        contestId,
        actorId: harness.account,
        authority: core.Authority.director,
        clientMutationId: 'publish-b',
        sourceContestRevision: contest.revision,
      );
      expect(await publicTitle(), 'Title B');
      final current = (await currentProjection()).id;
      final revision = await projectionRevision();
      await stageHostedTitle('Title C');

      for (var i = 0; i < 2; i++) {
        final retry = await harness.exchange(scope, mutations: sent);
        expect(retry.results.every((r) => r.replayed), isTrue);
        expect(await publicTitle(), 'Title B');
        expect((await currentProjection()).id, current);
        expect(await projectionRevision(), revision);
      }
      expect(
        (await server.contestRepository.findById(contestId))!.name,
        'Title C',
      );
    });

    test('hide then show with lost acknowledgments, then a staged title and '
        'an exact replay of the whole batch, publishes nothing more '
        '(#1206)', () async {
      await open(core.PublicUpdateMode.automatic);
      final scores = await enter(rounds[0].take(1));
      final scored = await harness.exchange(scope, mutations: scores);
      await harness.acknowledge(scores, scored.results);

      Future<void> action(core.ContestAction a, int day) async {
        final c = (await harness.clientRepository.contestRepository.findById(
          contestId,
        ))!;
        await ContestsService(harness.clientRepository).applyAction(
          contestId,
          a,
          baseRevision: c.revision,
          metadata: core.MutationMetadata(
            clientMutationId: '${a.name}-${_mutations++}',
            authority: core.Authority.director,
            clientTime: DateTime.utc(2026, 10, day),
            actorId: harness.account,
          ),
        );
      }

      await action(core.ContestAction.hideResults, 15);
      // Published, acknowledgment lost.
      await harness.exchange(scope, mutations: await harness.outbox(scope));
      await action(core.ContestAction.showResults, 16);
      await harness.exchange(scope, mutations: await harness.outbox(scope));
      // A fresh score joins the unacknowledged hide and show.
      await enter(rounds[0].skip(1).take(1));
      final batch = await harness.outbox(scope);
      await harness.exchange(scope, mutations: batch);
      final title = await publicTitle();
      final current = (await currentProjection()).id;
      final revision = await projectionRevision();

      await stageHostedTitle('Staged Hosted Title');
      final retry = await harness.exchange(scope, mutations: batch);

      expect(retry.results.every((r) => r.replayed), isTrue);
      expect(await publicTitle(), title);
      expect((await currentProjection()).id, current);
      expect(await projectionRevision(), revision);
      expect(await pending(), isEmpty);
    });

    test('an unpublished synced title edit is recovered once by a replay '
        '(#1206)', () async {
      await open(core.PublicUpdateMode.automatic);
      final title = await publicTitle();
      final before = await projectionRevision();
      await renameOnClient('Synced Title');
      final sent = await harness.outbox(scope);
      failing.failures = 1;

      await harness.exchange(scope, mutations: sent);
      expect(await publicTitle(), title);
      expect(await projectionRevision(), before);
      expect(await pending(), hasLength(1));

      await harness.exchange(scope, mutations: sent);
      expect(await publicTitle(), 'Synced Title');
      expect(await projectionRevision(), before + 1);
      expect(await pending(), isEmpty);

      await harness.exchange(scope, mutations: sent);
      expect(await projectionRevision(), before + 1);
    });

    test('a synced configuration change marks the contest, and startup '
        'recovery publishes it (#1206)', () async {
      await open(core.PublicUpdateMode.automatic);
      final before = await projectionRevision();
      await _saveConfig(
        harness,
        contestId,
        base: await publishedConfigRevision(),
        options: {
          'public_update_mode': core.PublicUpdateMode.automatic.json,
          'drop_after_rounds': [1],
        },
      );
      failing.failures = 1;
      await harness.exchange(scope, mutations: await harness.outbox(scope));

      final marked = await pending();
      expect(marked.single.roundId, contestId);
      expect(await projectionRevision(), before);

      expect(
        await PublicUpdateService(harness.serverRepository).recoverAll(),
        1,
      );
      expect(await projectionRevision(), before + 1);
      expect(await pending(), isEmpty);
    });

    test('an ordinary synced move marks the contest and recovers once '
        '(#1206)', () async {
      await open(core.PublicUpdateMode.automatic);
      final before = await projectionRevision();
      final source = (await harness.serverRepository.matrixAssignmentRepository
          .findById(rounds[0].first))!;
      final replacementId = core.Id.create();
      final oldSlot = (await harness.serverRepository.scorePlaceholderRepository
          .findForAssignment(source.id))!;
      final moved = {
        ...source.toJson(),
        'id': replacementId.value,
        'assignment_type': 'Moved',
        'source_assignment_id': source.id.value,
        'reason': 'Moved by the director',
        'created_at': '2026-10-14T16:00:00Z',
        'existing_score_handling': 'None',
        'group': source.group + 1,
        'lane': null,
      };
      failing.failures = 1;
      final sent = [
        harness.save('MatrixAssignment', moved, supersedes: source.id.value),
        harness.save('ScorePlaceholder', {
          'id': core.Id.create().value,
          'contest_id': contestId.value,
          'contest_participation_id': oldSlot.contestParticipationId.value,
          'assignment_id': replacementId.value,
        }),
      ];
      final out = await harness.exchange(scope, mutations: sent);
      expect(
        out.results.map((r) => r.outcome),
        everyElement(core.MutationOutcome.accepted),
      );
      expect(await projectionRevision(), before);
      expect((await pending()).single.roundId, contestId);

      await harness.exchange(scope, mutations: sent);
      expect(await projectionRevision(), before + 1);
      expect(await pending(), isEmpty);
      await harness.exchange(scope, mutations: sent);
      expect(await projectionRevision(), before + 1);
    });

    test('a synced move that also resets a score marks the draw change, but '
        'a reset that keeps the slot marks only its round (#1206)', () async {
      await open(core.PublicUpdateMode.automatic);
      final scores = await enter(rounds[0].take(2));
      final scored = await harness.exchange(scope, mutations: scores);
      await harness.acknowledge(scores, scored.results);

      Future<List<core.SyncMutation>> reset(
        core.Id assignmentId,
        int group,
      ) async {
        final source = (await harness
            .serverRepository
            .matrixAssignmentRepository
            .findById(assignmentId))!;
        final replacementId = core.Id.create();
        final oldSlot = (await harness
            .serverRepository
            .scorePlaceholderRepository
            .findForAssignment(source.id))!;
        return [
          harness.save('MatrixAssignment', {
            ...source.toJson(),
            'id': replacementId.value,
            'assignment_type': 'Moved',
            'source_assignment_id': source.id.value,
            'group': group,
            'reason': core.discardScoreReason,
            'created_at': '2026-10-14T16:00:00Z',
            'existing_score_handling': 'Reset',
            'reset_score_revision': 1,
          }, supersedes: source.id.value),
          harness.save('ScorePlaceholder', {
            'id': core.Id.create().value,
            'contest_id': contestId.value,
            'contest_participation_id': oldSlot.contestParticipationId.value,
            'assignment_id': replacementId.value,
          }),
        ];
      }

      failing.failures = 2;
      final source = (await harness.serverRepository.matrixAssignmentRepository
          .findById(rounds[0].first))!;
      // Same slot: only the round is marked.
      await harness.exchange(
        scope,
        mutations: await reset(source.id, source.group),
      );
      expect((await pending()).where((e) => e.roundId == contestId), isEmpty);
      expect(await pending(), isNotEmpty);

      // Another group: the draw changed, so the contest is marked too.
      final second = rounds[0][1];
      final other = (await harness.serverRepository.matrixAssignmentRepository
          .findById(second))!;
      await harness.exchange(
        scope,
        mutations: await reset(other.id, other.group + 1),
      );
      expect(
        (await pending()).where((e) => e.roundId == contestId),
        hasLength(1),
      );
    });

    test('a later staged title does not replace the accepted one when a '
        'replay recovers it (#1206)', () async {
      await open(core.PublicUpdateMode.automatic);
      final scoreSent = await enter(rounds[0].take(1));
      final scored = await harness.exchange(scope, mutations: scoreSent);
      await harness.acknowledge(scoreSent, scored.results);
      final scoreBatch = await enter(rounds[0].skip(1).take(1));
      await harness.exchange(scope, mutations: scoreBatch);

      await renameOnClient('Title B');
      final renameSent = await harness.outbox(scope);
      failing.failures = 1;
      await harness.exchange(scope, mutations: renameSent);
      expect(await publicTitle(), isNot('Title B'));
      await stageHostedTitle('Title C');

      // An older, already published exchange is replayed.
      await harness.exchange(scope, mutations: scoreBatch);

      expect(await publicTitle(), 'Title B');
      expect(
        (await harness.serverRepository.contestRepository.findById(contestId))!
            .name,
        'Title C',
      );
      expect(await pending(), isEmpty);
    });

    test('a recovery that stores a new projection for another public change '
        'keeps the published title (#1206)', () async {
      await open(core.PublicUpdateMode.automatic);
      await renameOnClient('Title B');
      final renameSent = await harness.outbox(scope);
      final renamed = await harness.exchange(scope, mutations: renameSent);
      await harness.acknowledge(renameSent, renamed.results);
      expect(await publicTitle(), 'Title B');

      await _saveConfig(
        harness,
        contestId,
        base: await publishedConfigRevision(),
        options: {
          'public_update_mode': core.PublicUpdateMode.automatic.json,
          'drop_after_rounds': [1],
        },
      );
      final configSent = await harness.outbox(scope);
      failing.failures = 1;
      await harness.exchange(scope, mutations: configSent);
      final before = await projectionRevision();
      await stageHostedTitle('Title C');

      await harness.exchange(scope, mutations: configSent);

      expect(await projectionRevision(), before + 1);
      expect(await publicTitle(), 'Title B');
      expect(
        (await harness.serverRepository.contestRepository.findById(contestId))!
            .name,
        'Title C',
      );
      expect(await pending(), isEmpty);
    });

    test('a hosted Hide Results reaches the next automatic publication '
        'while the published title stays (#1206)', () async {
      await open(core.PublicUpdateMode.automatic);
      final first = await enter(rounds[0].take(1));
      final done = await harness.exchange(scope, mutations: first);
      await harness.acknowledge(first, done.results);

      final hosted = (await harness.serverRepository.contestRepository.findById(
        contestId,
      ))!;
      await ContestsService(harness.serverRepository).applyAction(
        contestId,
        core.ContestAction.hideResults,
        baseRevision: hosted.revision,
        metadata: core.MutationMetadata(
          clientMutationId: 'hosted-hide-${_mutations++}',
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 15),
          actorId: harness.account,
        ),
      );

      final next = await enter(rounds[0].skip(1).take(1));
      await harness.exchange(scope, mutations: next);

      final identity = (await harness
          .serverRepository
          .publicationIdentityRepository
          .findForContest(contestId))!;
      expect(identity.resultsHiddenThroughRound, isNotNull);
    });

    Future<void> hostedAction(core.ContestAction action) async {
      final hosted = (await harness.serverRepository.contestRepository.findById(
        contestId,
      ))!;
      await ContestsService(harness.serverRepository).applyAction(
        contestId,
        action,
        baseRevision: hosted.revision,
        metadata: core.MutationMetadata(
          clientMutationId: 'hosted-${action.name}-${_mutations++}',
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 15),
          actorId: harness.account,
        ),
      );
    }

    Future<int?> hiddenThroughNow() async =>
        (await harness.serverRepository.publicationIdentityRepository
                .findForContest(contestId))!
            .resultsHiddenThroughRound;

    test('recovering an accepted title carries a hosted Hide Results made '
        'since (#1206)', () async {
      await open(core.PublicUpdateMode.automatic);
      final first = await enter(rounds[0].take(1));
      final done = await harness.exchange(scope, mutations: first);
      await harness.acknowledge(first, done.results);

      await renameOnClient('Title B');
      failing.failures = 1;
      await harness.exchange(scope, mutations: await harness.outbox(scope));
      expect(await publicTitle(), isNot('Title B'));
      await hostedAction(core.ContestAction.hideResults);

      await harness.exchange(
        scope,
        mutations: await enter(rounds[0].skip(1).take(1)),
      );

      expect(await publicTitle(), 'Title B');
      expect(await hiddenThroughNow(), isNotNull);
    });

    test('recovering an accepted Hide Results carries a hosted Show Results '
        'made since (#1206)', () async {
      await open(core.PublicUpdateMode.automatic);
      final first = await enter(rounds[0].take(1));
      final done = await harness.exchange(scope, mutations: first);
      await harness.acknowledge(first, done.results);

      final client = (await harness.clientRepository.contestRepository.findById(
        contestId,
      ))!;
      await ContestsService(harness.clientRepository).applyAction(
        contestId,
        core.ContestAction.hideResults,
        baseRevision: client.revision,
        metadata: core.MutationMetadata(
          clientMutationId: 'client-hide-${_mutations++}',
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 15),
          actorId: harness.account,
        ),
      );
      failing.failures = 1;
      await harness.exchange(scope, mutations: await harness.outbox(scope));
      expect(await hiddenThroughNow(), isNull);
      await hostedAction(core.ContestAction.showResults);

      await harness.exchange(
        scope,
        mutations: await enter(rounds[0].skip(1).take(1)),
      );

      expect(await hiddenThroughNow(), isNull);
    });

    test('recovering an accepted title keeps the live lifecycle state '
        '(#1206)', () async {
      await open(core.PublicUpdateMode.automatic);
      expect(
        (await currentProjection()).contestIdentity['lifecycle_state'],
        'Ready',
      );
      await renameOnClient('Title B');
      failing.failures = 1;
      await harness.exchange(scope, mutations: await harness.outbox(scope));
      expect(await publicTitle(), isNot('Title B'));

      // The first hosted official score moves the contest to Running.
      await ScoresService(harness.serverRepository).enterOfficialScore(
        contestId,
        rounds[0].first,
        clientMutationId: 'hosted-score-${_mutations++}',
        baseScoreRevision: 0,
        components: const {'time_flown': 500, 'launch_height': 200},
        actorId: harness.account,
        metadata: core.MutationMetadata(
          clientMutationId: 'hosted-score-meta-${_mutations++}',
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 15),
          actorId: harness.account,
        ),
      );
      await ResultsService(harness.serverRepository).recalculate(contestId);
      await PublicUpdateService(harness.serverRepository)
          .recoverPending(contestId);

      final shown = await currentProjection();
      expect(shown.contestIdentity['name'], 'Title B');
      expect(shown.contestIdentity['lifecycle_state'], 'Running');
    });

    test('a sync whose changes are not public marks nothing (#1206)', () async {
      await open(core.PublicUpdateMode.automatic);
      final before = await projectionRevision();
      final sent = await enter(rounds[0].take(1));
      failing.failures = 0;
      // Marked only by the score itself, never by a lifecycle change.
      await harness.exchange(scope, mutations: sent);
      expect(await pending(), isEmpty);
      expect(await projectionRevision(), before + 1);
    });

    test('a round RoundCompletion withholds stays pending', () async {
      await open(core.PublicUpdateMode.roundCompletion);
      final before = await projectionRevision();

      final sent = await enter(rounds[0].take(1));
      await harness.exchange(scope, mutations: sent);

      expect(await projectionRevision(), before);
      expect(await pending(), hasLength(1));
    });

    test(
      'the batch that completes a round publishes and clears the marker',
      () async {
        await open(core.PublicUpdateMode.roundCompletion);
        final before = await projectionRevision();
        final first = await enter(rounds[0].take(2));
        await harness.exchange(scope, mutations: first);
        await harness.acknowledge(
          first,
          (await harness.exchange(scope, mutations: first)).results,
        );

        final rest = await enter(rounds[0].skip(2));
        await harness.exchange(scope, mutations: rest);

        expect(await projectionRevision(), before + 1);
        expect(await pending(), isEmpty);
      },
    );
  });

  test(
    'without the update service the projection stays as published',
    () async {
      await setUp0(publishes: false);
      addTearDown(harness.close);
      final before = await projectionRevision();

      await syncConfigChange(await publishedConfigRevision());

      expect(await projectionRevision(), before);
    },
  );
}

var _mutations = 0;

Future<void> _saveConfig(
  AcceptorHarness harness,
  core.Id contestId, {
  required int base,
  required Map<String, Object?> options,
}) => ContestConfigurationService(harness.clientRepository).save(
  contestId,
  ConfigurationInput(
    baseRevisionNumber: base,
    disciplineProfileId: core.SystemDisciplineProfiles.f5jId,
    config: core.ContestConfig(
      core: options,
      discipline: const {'working_time': 600},
    ),
  ),
  createdBy: harness.account,
  metadata: core.MutationMetadata(
    clientMutationId: 'config-${_mutations++}',
    authority: core.Authority.director,
    clientTime: DateTime.utc(2026, 10, 15),
    actorId: harness.account,
  ),
);

Future<void> _publishFirst(AcceptorHarness harness, core.Id contestId) async {
  final contest = (await harness.serverRepository.contestRepository.findById(
    contestId,
  ))!;
  await PublicationService(harness.serverRepository).publish(
    contestId,
    actorId: harness.account,
    authority: core.Authority.director,
    clientMutationId: 'first',
    sourceContestRevision: contest.revision,
  );
}

/// A publication service whose automatic publishes fail while [failures]
/// remain.
class _FailingPublication {
  var failures = 0;

  PublicationService over(Repository server) => _FailingService(server, this);
}

class _FailingService extends PublicationService {
  _FailingService(super.repository, this._owner);

  final _FailingPublication _owner;

  @override
  Future<PublishResult?> publishAutomatically(
    core.Id contestId, {
    required String clientMutationId,
    HoldBack? holdBack,
    bool skipIfUnchanged = false,
    bool compareContestIdentity = false,
    core.Contest? identityContest,
  }) {
    if (_owner.failures > 0) {
      _owner.failures--;
      throw StateError('the database went away');
    }
    return super.publishAutomatically(
      contestId,
      clientMutationId: clientMutationId,
      skipIfUnchanged: skipIfUnchanged,
      compareContestIdentity: compareContestIdentity,
      identityContest: identityContest,
      holdBack: holdBack,
    );
  }
}

/// A recalculation that reports a failure (and leaves the results stale)
/// while [failuresLeft] remain.
class _FailingRecalculation extends RecalculationService {
  _FailingRecalculation(super.results);

  var failuresLeft = 0;

  @override
  Future<String?> recalculateAfterEntry(
    core.Id contestId, {
    String cause = 'a score entry',
    void Function(Object)? onAcceptanceFailure,
  }) {
    if (failuresLeft > 0) {
      failuresLeft--;
      return Future.value('Recalculation failed after $cause; stale');
    }
    return super.recalculateAfterEntry(
      contestId,
      cause: cause,
      onAcceptanceFailure: onAcceptanceFailure,
    );
  }
}

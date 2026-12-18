import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/drawn_contest.dart';
import '../support/fixtures.dart';
import '../support/matrix_slot.dart';

void main() => forEachBackend(_tests);

/// When a score entry reaches the public projection, by update mode, against
/// the real repositories.
void _tests(Backend backend) {
  group('PublicUpdateService', () {
    late Installation inst;
    late Repository repository;
    late ResultsService results;
    late PublicationService publishing;
    late PublicUpdateService updates;
    late core.Id contestId;
    late core.Id publicationId;
    late List<MatrixSlot> round1;
    late List<MatrixSlot> round2;
    final actor = core.Id.create();
    var now = DateTime.utc(2026, 10, 17, 15);
    var mutations = 0;

    setUp(() async {
      inst = await Installation.open(backend, profile: DatabaseProfile.server);
      await SystemDataSeeder(inst.db).seed();
      repository = Repository(inst.db);
      now = DateTime.utc(2026, 10, 17, 15);
      results = ResultsService(repository, clock: () => now);
      publishing = PublicationService(repository, clock: () => now);
      updates = PublicUpdateService(
        repository,
        publication: publishing,
        clock: () => now,
      );
      await repository.accountRepository.save(
        core.Account(
          id: actor,
          firstName: 'Dana',
          lastName: 'Director',
          kind: core.AccountKind.registered,
          createdAt: now,
          updatedAt: now,
        ),
      );
      contestId = await drawnContest(repository, actor);
    });

    tearDown(() => inst.close());

    core.MutationMetadata metadata(String id) => core.MutationMetadata(
      clientMutationId: '$id-${mutations++}',
      authority: core.Authority.director,
      clientTime: now,
      actorId: actor,
    );

    Future<void> useMode(core.PublicUpdateMode mode) =>
        ContestConfigurationService(repository).save(
          contestId,
          ConfigurationInput(
            baseRevisionNumber: 1,
            disciplineProfileId: core.SystemDisciplineProfiles.f5jId,
            config: core.ContestConfig(
              core: {'public_update_mode': mode.json},
              discipline: const {'working_time': 600},
            ),
          ),
          createdBy: actor,
          metadata: metadata('mode'),
        );

    /// Draws the matrix slots and publishes the empty contest once.
    Future<void> publishFirst() async {
      final matrix = await MatrixService(repository).current(contestId);
      List<MatrixSlot> slotsOf(int ordinal) {
        final round = matrix.rounds.firstWhere((r) => r.ordinal == ordinal);
        return [
          for (final a in matrix.assignments)
            if (a.scheduledRoundId == round.id)
              MatrixSlot(a.id, a.contestParticipationId),
        ];
      }

      round1 = slotsOf(1);
      round2 = slotsOf(2);
      final revision = (await repository.contestRepository.findById(
        contestId,
      ))!;
      final result = await publishing.publish(
        contestId,
        actorId: actor,
        authority: core.Authority.director,
        clientMutationId: 'first',
        sourceContestRevision: revision.revision,
      );
      publicationId = result.view.identity.id;
    }

    /// Enters a score, recalculates like the handler, and runs the update.
    Future<PublishResult?> enter(
      MatrixSlot slot,
      int seconds, {
      int base = 0,
      bool recalculate = true,
      String? mutation,
    }) async {
      final id = mutation ?? 'entry-${mutations++}';
      await ScoresService(repository, clock: () => now).enterOfficialScore(
        contestId,
        slot.assignmentId,
        clientMutationId: id,
        baseScoreRevision: base,
        components: {
          'time_flown': seconds,
          'launch_height': 200,
          'landing': 'points_50',
        },
        reason: base == 0 ? null : 'Timer misread',
        actorId: actor,
        metadata: metadata('meta'),
      );
      if (recalculate) await results.recalculate(contestId);
      now = now.add(const Duration(minutes: 1));
      return updates.afterScoreEntry(
        contestId,
        assignmentId: slot.assignmentId,
        entryMutationId: id,
      );
    }

    /// A participant's submission waiting for the director: the slot is
    /// Submitted, with no official score.
    Future<void> submitPending(MatrixSlot slot) async {
      final placeholder = (await repository.scorePlaceholderRepository
          .findForAssignment(slot.assignmentId))!;
      final assignment = (await repository.matrixAssignmentRepository.findById(
        slot.assignmentId,
      ))!;
      await repository.scoreAttemptRepository.recordAttempt(
        core.ScoreAttempt(
          id: core.Id.create(),
          contestId: contestId,
          scorePlaceholderId: placeholder.id,
          configRevisionId:
              (await repository.contestConfigurationRevisionRepository
                      .latestForContest(contestId))!
                  .id,
          matrixRevisionId: assignment.matrixRevisionId,
          rawComponents: const {'time_flown': 580, 'launch_height': 100},
          actorId: core.Id.create(),
          authority: core.Authority.participant,
          clientMutationId: 'pending-${mutations++}',
          baseScoreRevision: 0,
          acceptedAt: now,
        ),
        core.ScorePlaceholder(
          id: placeholder.id,
          contestId: contestId,
          contestParticipationId: placeholder.contestParticipationId,
          assignmentId: placeholder.assignmentId,
          state: core.ScorePlaceholderState.submitted,
          scoreRevision: 0,
          revision: placeholder.revision,
        ),
        metadata: metadata('pending'),
      );
    }

    Future<List<core.PublicationProjection>> projections() => repository
        .publicationProjectionRepository
        .listForPublication(publicationId);

    test('a contest that was never published is never published', () async {
      final slots = await _firstRound(repository, contestId);

      final published = await enter(slots.first, 500);

      expect(published, isNull);
      expect(
        await repository.publicationIdentityRepository.findForContest(
          contestId,
        ),
        isNull,
      );
    });

    Future<void> completeContest() async {
      final contests = ContestsService(repository);
      final running = await contests.getContest(contestId);
      await contests.applyAction(
        contestId,
        core.ContestAction.complete,
        baseRevision: running.revision,
        metadata: metadata('complete'),
      );
    }

    test('completing a published contest marks it, and the update publishes '
        'it again, once', () async {
      await publishFirst();
      await enter(round1.first, 500);
      await completeContest();

      expect(
        (await repository.publicationPendingRepository.listForContest(
          contestId,
        )).where((e) => e.roundId == contestId),
        hasLength(1),
        reason: 'the commit that completed the contest marked it',
      );
      final first = await updates.afterCompletion(contestId, revision: 7);
      final again = await updates.afterCompletion(contestId, revision: 7);

      expect(first!.created, isTrue);
      expect(first.view.current!.projectionRevision, 2);
      expect(again, isNull, reason: 'nothing is pending any more');
      expect(await projections(), hasLength(2));
      expect(
        (await repository.publicationPendingRepository.listForContest(
          contestId,
        )).where((e) => e.roundId == contestId),
        isEmpty,
        reason: 'round 1 was never finished: its marker waits, held back',
      );
    });

    test('a failed publish after completion leaves the marker; the next '
        'recovery publishes the Completed status', () async {
      await publishFirst();
      await enter(round1.first, 500);
      await completeContest();
      final failing = PublicUpdateService(
        repository,
        publication: _FailingPublication(repository),
        clock: () => now,
      );

      await expectLater(
        failing.afterCompletion(contestId, revision: 7),
        throwsA(isA<StateError>()),
      );

      expect(await projections(), hasLength(1));
      expect(
        (await repository.publicationPendingRepository.listForContest(
          contestId,
        )).where((e) => e.roundId == contestId),
        hasLength(1),
        reason: 'the failed publish keeps the marker',
      );
      final events = await repository.auditEventRepository.listForPublication(
        publicationId,
      );
      expect(events.last.reason, 'publish_failed');

      final recovered = await updates.recoverAll();

      expect(recovered, 1);
      expect(await projections(), hasLength(2));
      expect(
        (await repository.publicationPendingRepository.listForContest(
          contestId,
        )).where((e) => e.roundId == contestId),
        isEmpty,
        reason: 'round 1 was never finished: its marker waits, held back',
      );
    });

    test('completing a contest that was never published marks nothing and '
        'publishes nothing', () async {
      await enter((await _firstRound(repository, contestId)).first, 500);
      await completeContest();
      expect(
        await repository.publicationPendingRepository.listForContest(contestId),
        isEmpty,
        reason: 'a contest that was never published has no marker',
      );
      expect(await updates.afterCompletion(contestId, revision: 7), isNull);
    });

    test('completing in Manual publishes nothing', () async {
      await useMode(core.PublicUpdateMode.manual);
      await publishFirst();
      await enter(round1.first, 500);
      await completeContest();

      expect(await updates.afterCompletion(contestId, revision: 7), isNull);
      expect(await projections(), hasLength(1));
    });

    /// A director's correction through a lock or after completion.
    Future<PublishResult?> correct(
      MatrixSlot slot,
      int seconds, {
      required int base,
      required String mutation,
    }) async {
      await ScoresService(repository, clock: () => now).enterOfficialScore(
        contestId,
        slot.assignmentId,
        clientMutationId: mutation,
        baseScoreRevision: base,
        components: {
          'time_flown': seconds,
          'launch_height': 200,
          'landing': 'points_50',
        },
        reason: 'late protest',
        correctLocked: true,
        actorId: actor,
        metadata: metadata('correct'),
      );
      await results.recalculate(contestId);
      now = now.add(const Duration(minutes: 1));
      return updates.afterScoreEntry(
        contestId,
        assignmentId: slot.assignmentId,
        entryMutationId: mutation,
      );
    }

    test('RoundCompletion keeps an incomplete, never-public round private '
        'after completion', () async {
      await publishFirst();
      await enter(round1.first, 500);
      expect(await projections(), hasLength(1));
      await completeContest();
      await updates.afterCompletion(contestId, revision: 7);
      expect(await projections(), hasLength(2), reason: 'the Completed status');

      final corrected = await correct(
        round1.first,
        590,
        base: 1,
        mutation: 'fix-1',
      );

      expect(corrected, isNull, reason: 'round 1 was never finished');
      expect(await projections(), hasLength(2));
    });

    test('RoundCompletion still waits in a running contest, and Manual '
        'needs an explicit publish after completion', () async {
      await publishFirst();
      await enter(round1.first, 500);
      // Running, round 1 incomplete: a correction waits.
      expect(
        await correct(round1.first, 590, base: 1, mutation: 'fix-run'),
        isNull,
      );
      await useMode(core.PublicUpdateMode.manual);
      await completeContest();
      expect(
        await correct(round1.first, 595, base: 2, mutation: 'fix-manual'),
        isNull,
      );
      expect(await projections(), hasLength(1));
    });

    test('Manual never publishes after an entry', () async {
      await useMode(core.PublicUpdateMode.manual);
      await publishFirst();

      for (final slot in round1) {
        expect(await enter(slot, 500), isNull);
      }

      expect(await projections(), hasLength(1));
    });

    test('Automatic publishes after every entry', () async {
      await useMode(core.PublicUpdateMode.automatic);
      await publishFirst();

      for (var i = 0; i < round1.length; i++) {
        final published = await enter(round1[i], 500 + i);
        expect(published!.created, isTrue);
        expect(published.view.current!.projectionRevision, i + 2);
        expect(published.view.current!.scores, hasLength(i + 1));
      }

      expect(await projections(), hasLength(5));
    });

    test('RoundCompletion publishes when a round has all its scores', () async {
      await publishFirst();

      for (var i = 0; i < round1.length - 1; i++) {
        expect(await enter(round1[i], 500 + i), isNull);
      }
      expect(await projections(), hasLength(1));

      final completed = await enter(round1.last, 590);
      expect(completed!.view.current!.projectionRevision, 2);
      expect(completed.view.current!.scores, hasLength(4));

      expect(await enter(round2.first, 500), isNull);
      expect(await projections(), hasLength(2));

      // A correction in the complete round 1 publishes while round 2 is
      // partly entered: the projection keeps round 2 private.
      final corrected = await enter(round1.first, 595, base: 1);
      expect(corrected!.view.current!.projectionRevision, 3);
      expect(await projections(), hasLength(3));
      expect(
        corrected.view.current!.scores!.every((s) => (s! as Map)['round'] == 1),
        isTrue,
      );

      // The round that completes shows the entries held back with it.
      PublishResult? published;
      for (var i = 1; i < round2.length; i++) {
        published = await enter(round2[i], 500 + i) ?? published;
      }
      expect(published!.view.current!.projectionRevision, 4);
      expect(
        published.view.current!.scores!.any((s) => (s! as Map)['round'] == 2),
        isTrue,
      );
    });

    test(
      'RoundCompletion counts a waiting submission as entered, unchanged',
      () async {
        await publishFirst();

        // Every slot but the last is official; the last has a participant
        // submission the director has not made official. The round counts as
        // entered, so the next entry in it publishes (the all-entered policy
        // of #929, which counts entered, not official).
        for (var i = 0; i < round1.length - 1; i++) {
          expect(await enter(round1[i], 500 + i), isNull);
        }
        await submitPending(round1.last);
        expect(await projections(), hasLength(1));

        final published = await enter(round1.first, 595, base: 1);

        expect(published, isNotNull);
        expect(published!.view.current!.projectionRevision, 2);
        // Only official scores are projected; the submission is not.
        expect(published.view.current!.scores, hasLength(round1.length - 1));
      },
    );

    test(
      'the last official entry of a round publishes while a slot waits',
      () async {
        await publishFirst();

        // One slot has only a participant submission. The director enters
        // the rest; the entry that finishes the round publishes, because the
        // waiting slot already counts as entered.
        await submitPending(round1.last);
        for (var i = 0; i < round1.length - 2; i++) {
          expect(await enter(round1[i], 500 + i), isNull);
        }
        expect(await projections(), hasLength(1));

        final published = await enter(round1[round1.length - 2], 590);

        expect(published, isNotNull);
        expect(published!.view.current!.projectionRevision, 2);
        expect(published.view.current!.scores, hasLength(round1.length - 1));
      },
    );

    test(
      'discard republishes an incomplete round except in Manual mode',
      () async {
        await useMode(core.PublicUpdateMode.roundCompletion);
        await publishFirst();
        for (final slot in round1) {
          await enter(slot, 500);
        }
        final source = (await repository.matrixAssignmentRepository.findById(
          round1.first.assignmentId,
        ))!;
        await AssignmentMoveService(repository).move(
          contestId,
          source.id,
          id: core.Id.create(),
          group: source.group,
          lane: source.lane,
          reason: 'Discarded by the contest director.',
          expectedScoreRevision: 1,
          actorId: actor,
          metadata: metadata('discard'),
        );
        await results.recalculate(contestId);
        final published = await updates.afterSync(
          contestId,
          exchangeMutationId: 'discard-public',
        );
        expect(published, isNotNull);
        expect(await projections(), hasLength(3));
      },
    );

    Future<List<MatrixSlot>> slotsOfRound(int ordinal) async {
      final matrix = await MatrixService(repository).current(contestId);
      final round = matrix.rounds.firstWhere((r) => r.ordinal == ordinal);
      return [
        for (final a in matrix.assignments)
          if (a.scheduledRoundId == round.id)
            MatrixSlot(a.id, a.contestParticipationId),
      ];
    }

    Future<core.PublicationProjection> latestProjection() async =>
        (await repository.publicationProjectionRepository.latestForPublication(
          publicationId,
        ))!;

    List<int> standingRounds(core.PublicationProjection projection) => [
      for (final round in (projection.standings!['rounds']! as List))
        (round as Map)['as_of_round']! as int,
    ];

    Set<int> scoreRounds(core.PublicationProjection projection) => {
      for (final score in projection.scores!) (score! as Map)['round']! as int,
    };

    for (final rounds in [3, 4]) {
      test('held-back rounds stay out of later cumulative standings '
          '($rounds rounds)', () async {
        contestId = await drawnContest(
          repository,
          actor,
          rounds: rounds,
          mutationPrefix: 'long-$rounds',
        );
        await publishFirst();
        var seconds = 500;
        for (final slot in round1) {
          await enter(slot, seconds++);
        }
        expect((await projections()), hasLength(2), reason: 'round 1 public');
        // One distinctive round 2 score; the other round 2 slots are empty.
        expect(await enter(round2.first, 300), isNull);
        // The last round completes and publishes.
        for (final slot in await slotsOfRound(rounds)) {
          await enter(slot, seconds++);
        }
        final shown = await latestProjection();
        expect(shown.projectionRevision, 3);
        expect(scoreRounds(shown), {1, rounds});
        expect(standingRounds(shown), isNotEmpty);
        expect(standingRounds(shown).every((r) => r < 2), isTrue);
        expect(shown.calculationMetadata!['as_of_round'], 1);

        // Changing only the hidden score changes nothing public.
        expect(await enter(round2.first, 100, base: 1), isNull);
        expect((await latestProjection()).projectionRevision, 3);

        // Completing the hidden rounds lets the standings catch up.
        for (var round = 2; round < rounds; round++) {
          for (final slot in await slotsOfRound(round)) {
            if (round == 2 && slot.assignmentId == round2.first.assignmentId)
              continue;
            await enter(slot, seconds++);
          }
        }
        final caughtUp = await latestProjection();
        expect(scoreRounds(caughtUp), {for (var r = 1; r <= rounds; r++) r});
        expect(standingRounds(caughtUp), contains(rounds));
        expect(caughtUp.calculationMetadata!['as_of_round'], rounds);
      });
    }

    test('a discard that races the holdback decision keeps a never-published '
        'round private', () async {
      await publishFirst();
      for (final slot in round1) {
        await enter(slot, 500);
      }
      for (final slot in round2.take(round2.length - 1)) {
        expect(await enter(slot, 450), isNull);
      }
      // The last round 2 score completes the round; its own follow-up has
      // not stored a publication yet.
      await ScoresService(repository, clock: () => now).enterOfficialScore(
        contestId,
        round2.last.assignmentId,
        clientMutationId: 'last-r2',
        baseScoreRevision: 0,
        components: const {
          'time_flown': 450,
          'launch_height': 200,
          'landing': 'points_50',
        },
        actorId: actor,
        metadata: metadata('last'),
      );
      await results.recalculate(contestId);
      final before = (await projections()).length;
      expect(scoreRounds(await latestProjection()), {1});

      final racing = _RefreshingPublication(
        repository,
        clock: () => now,
        afterRead: true,
        race: () async {
          // The round 2 decision saw a complete round; now a discard makes
          // it incomplete and the results are recalculated, with the
          // publication identity untouched.
          final source = (await repository.matrixAssignmentRepository.findById(
            round2.first.assignmentId,
          ))!;
          await AssignmentMoveService(repository).move(
            contestId,
            source.id,
            id: core.Id.create(),
            group: source.group,
            lane: source.lane,
            reason: 'Discarded by the contest director.',
            expectedScoreRevision: 1,
            actorId: actor,
            metadata: metadata('discard'),
          );
          await results.recalculate(contestId);
        },
      );
      updates = PublicUpdateService(
        repository,
        publication: racing,
        clock: () => now,
      );
      final published = await enter(round1.first, 590, base: 1);

      expect(published, isNotNull);
      expect(
        (await projections()).length,
        before + 1,
        reason: 'the rebuild is one publication',
      );
      final latest = await latestProjection();
      expect(scoreRounds(latest), {1}, reason: 'round 2 never became public');
      expect(standingRounds(latest).every((r) => r < 2), isTrue);
    });

    test('an exhausted holdback rebuild stores nothing and a stable retry '
        'publishes', () async {
      contestId = await drawnContest(
        repository,
        actor,
        rounds: 5,
        mutationPrefix: 'five',
      );
      await publishFirst();
      for (final slot in round1) {
        await enter(slot, 500);
      }
      // Rounds 2 to 5 complete without a publication of their own.
      final later = <int, List<MatrixSlot>>{};
      for (var round = 2; round <= 5; round++) {
        later[round] = await slotsOfRound(round);
        for (final slot in later[round]!) {
          await ScoresService(repository, clock: () => now).enterOfficialScore(
            contestId,
            slot.assignmentId,
            clientMutationId: 'quiet-$round-${slot.assignmentId.value}',
            baseScoreRevision: 0,
            components: const {
              'time_flown': 450,
              'launch_height': 200,
              'landing': 'points_50',
            },
            actorId: actor,
            metadata: metadata('quiet'),
          );
        }
      }
      await results.recalculate(contestId);
      final before = (await projections()).length;
      expect(scoreRounds(await latestProjection()), {1});

      Future<void> discard(int round) async {
        final source = (await repository.matrixAssignmentRepository.findById(
          later[round]!.first.assignmentId,
        ))!;
        await AssignmentMoveService(repository).move(
          contestId,
          source.id,
          id: core.Id.create(),
          group: source.group,
          lane: source.lane,
          reason: 'Discarded by the contest director.',
          expectedScoreRevision: 1,
          actorId: actor,
          metadata: metadata('discard-$round'),
        );
        await results.recalculate(contestId);
      }

      // Another round loses a score after each holdback decision, on every
      // build of the attempt: the holdback never settles.
      final racing = _SequencedRacePublication(
        repository,
        clock: () => now,
        races: [for (var round = 2; round <= 5; round++) () => discard(round)],
        beforeCall: (_) async {},
      );
      updates = PublicUpdateService(
        repository,
        publication: racing,
        clock: () => now,
      );
      await expectLater(
        enter(round1.first, 590, base: 1),
        throwsA(isA<StateError>()),
      );

      expect(racing.calls, 1);
      expect((await projections()).length, before, reason: 'none stored');
      expect(scoreRounds(await latestProjection()), {1});
      // The update stays pending: a later attempt that settles publishes it.
      updates = PublicUpdateService(
        repository,
        publication: publishing,
        clock: () => now,
      );
      expect(await updates.recoverPending(contestId), isNotNull);
      expect((await projections()).length, before + 1);
    });

    test('a retried entry publishes once', () async {
      await useMode(core.PublicUpdateMode.automatic);
      await publishFirst();
      final first = await enter(round1.first, 500, mutation: 'same');

      final again = await updates.afterScoreEntry(
        contestId,
        assignmentId: round1.first.assignmentId,
        entryMutationId: 'same',
      );

      // The first request's publish cleared its marker: nothing is left to
      // publish, and the retry adds no projection.
      expect(first, isNotNull);
      expect(again, isNull);
      expect(await projections(), hasLength(2));
    });

    test(
      'a refused automatic publish is audited and changes nothing',
      () async {
        await useMode(core.PublicUpdateMode.automatic);
        await publishFirst();

        await expectLater(
          enter(round1.first, 500, recalculate: false),
          throwsA(
            isA<core.ContestStateError>().having(
              (e) => e.code,
              'code',
              'results_stale',
            ),
          ),
        );

        expect(await projections(), hasLength(1));
        final identity = await repository.publicationIdentityRepository
            .findById(publicationId);
        expect(identity!.currentProjectionId, (await projections()).single.id);
        final events = await repository.auditEventRepository.listForPublication(
          publicationId,
        );
        expect(events.last.outcome, core.AuditOutcome.rejected);
        expect(events.last.reason, 'results_stale');
        expect(events.last.authority, core.Authority.system);
        expect(events.last.actorId, isNull);
        // The score itself was kept.
        final scores = await ScoresService(repository).list(contestId);
        expect(
          scores.slots.where((s) => s.officialScore != null),
          hasLength(1),
        );
      },
    );

    test('an unexpected failure is audited as publish_failed', () async {
      await publishFirst();
      final failing = PublicUpdateService(
        repository,
        publication: _FailingPublication(repository),
        clock: () => now,
      );
      for (var i = 0; i < round1.length; i++) {
        await ScoresService(repository, clock: () => now).enterOfficialScore(
          contestId,
          round1[i].assignmentId,
          clientMutationId: 'e-$i',
          baseScoreRevision: 0,
          components: {
            'time_flown': 500 + i,
            'launch_height': 200,
            'landing': 'points_50',
          },
          actorId: actor,
          metadata: metadata('m'),
        );
      }
      await results.recalculate(contestId);

      await expectLater(
        failing.afterScoreEntry(
          contestId,
          assignmentId: round1.last.assignmentId,
          entryMutationId: 'e-3',
        ),
        throwsA(isA<StateError>()),
      );

      final events = await repository.auditEventRepository.listForPublication(
        publicationId,
      );
      expect(events.last.reason, 'publish_failed');
      expect(events.last.outcome, core.AuditOutcome.rejected);
      expect(await projections(), hasLength(1));
    });

    /// Marks the contest the way the sync acceptor does for a stored change
    /// that is not a score.
    Future<void> markContest() =>
        PublicationPendingStore(inst.db).markForContest(contestId, now);

    test('a synced change publishes by mode, once per exchange', () async {
      await publishFirst();
      // A real public change (the update mode is in the configuration).
      await useMode(core.PublicUpdateMode.automatic);
      await markContest();

      final config = await updates.afterSync(
        contestId,
        exchangeMutationId: 'm1',
      );
      final retried = await updates.afterSync(
        contestId,
        exchangeMutationId: 'm1',
      );

      expect(config!.created, isTrue);
      // The publish cleared the marker: a replay reads nothing pending.
      expect(retried, isNull);
      expect(await projections(), hasLength(2));
    });

    test(
      'a synced score waits for a complete round in RoundCompletion mode',
      () async {
        await publishFirst();
        final store = PublicationPendingStore(inst.db);

        await store.markForAssignment(round1.first.assignmentId, now);
        final waiting = await updates.afterSync(
          contestId,
          exchangeMutationId: 'm1',
        );
        for (final slot in round1) {
          await enter(slot, 500);
        }
        final complete = await updates.afterSync(
          contestId,
          exchangeMutationId: 'm2',
        );

        expect(waiting, isNull);
        // The entry that completed the round already published it and cleared
        // its marker, so the sync's publish has nothing left to do (#1193).
        expect(complete, isNull);
        expect(await projections(), hasLength(2));
      },
    );

    Future<void> stageTitle(String name) async {
      final hosted = (await repository.contestRepository.findById(contestId))!;
      await ContestsService(repository, clock: () => now).updateContest(
        contestId,
        ContestDetails(
          name: name,
          host: hosted.host,
          city: hosted.city,
          startDateTime: hosted.startDateTime,
          endDateTime: hosted.endDateTime,
        ),
        baseRevision: hosted.revision,
        metadata: metadata('title'),
      );
    }

    Future<Object?> publicName() async =>
        (await repository.publicationProjectionRepository.latestForPublication(
          publicationId,
        ))!.contestIdentity['name'];

    test('a pending roster or matrix change never publishes a staged title; '
        'a pending identity change does (#1206)', () async {
      await useMode(core.PublicUpdateMode.automatic);
      await publishFirst();
      final title = await publicName();
      await markContest();
      await stageTitle('Staged Title');

      final first = await updates.afterSync(
        contestId,
        exchangeMutationId: 'm1',
      );

      // Nothing public changed: the marker is cleared, no revision stored.
      expect(first?.created ?? false, isFalse);
      expect(await publicName(), title);
      expect(
        await repository.publicationPendingRepository.listForContest(contestId),
        isEmpty,
      );

      await PublicationPendingStore(inst.db)
          .markForContest(contestId, now, identity: true);
      final second = await updates.afterSync(
        contestId,
        exchangeMutationId: 'm2',
      );
      expect(second!.created, isTrue);
      expect(await publicName(), 'Staged Title');
    });

    test(
      'a sync with nothing marked, or in Manual mode, is left alone',
      () async {
        await publishFirst();
        final unmarked = await updates.afterSync(
          contestId,
          exchangeMutationId: 'm1',
        );
        await useMode(core.PublicUpdateMode.manual);
        await markContest();
        final manual = await updates.afterSync(
          contestId,
          exchangeMutationId: 'm2',
        );

        expect(unmarked, isNull);
        expect(manual, isNull);
        expect(await projections(), hasLength(1));
      },
    );

    test('a delisted publication is left alone', () async {
      await useMode(core.PublicUpdateMode.automatic);
      await publishFirst();
      final identity = (await repository.publicationIdentityRepository.findById(
        publicationId,
      ))!;
      await repository.publicationIdentityRepository.save(
        core.PublicationIdentity(
          id: identity.id,
          contestId: identity.contestId,
          ownerPublicProfileId: identity.ownerPublicProfileId,
          claimStatus: identity.claimStatus,
          visibility: core.PublicationVisibility.delisted,
          publishedAt: identity.publishedAt,
          currentProjectionId: identity.currentProjectionId,
          revision: identity.revision,
        ),
      );

      expect(await enter(round1.first, 500), isNull);
      expect(await projections(), hasLength(1));
    });
  });
}

Future<List<MatrixSlot>> _firstRound(
  Repository repository,
  core.Id contestId,
) async {
  final matrix = await MatrixService(repository).current(contestId);
  final first = matrix.rounds.firstWhere((round) => round.ordinal == 1);
  return [
    for (final a in matrix.assignments)
      if (a.scheduledRoundId == first.id)
        MatrixSlot(a.id, a.contestParticipationId),
  ];
}

/// A publication service whose automatic publish fails the way a database
/// error would.
class _FailingPublication extends PublicationService {
  _FailingPublication(super.repository);

  @override
  Future<PublishResult?> publishAutomatically(
    core.Id contestId, {
    required String clientMutationId,
    HoldBack? holdBack,
    bool skipIfUnchanged = false,
    bool compareContestIdentity = false,
    core.Contest? identityContest,
  }) => throw StateError('the database went away');
}

/// A publication service whose first automatic publish is overtaken by a
/// director refresh: before it reads the publication revision, or (with
/// [afterRead]) after its build read the replaced projection. The overtaken
/// write fails as stale, as the repository does.
class _RefreshingPublication extends PublicationService {
  _RefreshingPublication(
    super.repository, {
    required this.race,
    required this.afterRead,
    required DateTime Function() clock,
  }) : super(clock: clock);

  final Future<void> Function() race;
  final bool afterRead;
  int reads = 0;
  var _raced = false;

  @override
  Future<PublishResult?> publishAutomatically(
    core.Id contestId, {
    required String clientMutationId,
    HoldBack? holdBack,
    bool skipIfUnchanged = false,
    bool compareContestIdentity = false,
    core.Contest? identityContest,
  }) async {
    reads++;
    if (!_raced && !afterRead) {
      _raced = true;
      await race();
    }
    return super.publishAutomatically(
      contestId,
      clientMutationId: clientMutationId,
      skipIfUnchanged: skipIfUnchanged,
      compareContestIdentity: compareContestIdentity,
      identityContest: identityContest,
      holdBack: holdBack == null || !afterRead
          ? holdBack
          : (latest) async {
              final held = await holdBack(latest);
              if (!_raced) {
                _raced = true;
                await race();
              }
              return held;
            },
    );
  }
}

/// A publication service that runs one of [races] after each holdback
/// decision, as concurrent scoring changes would, and tells [beforeCall] the
/// number of each automatic publish it is asked for.
class _SequencedRacePublication extends PublicationService {
  _SequencedRacePublication(
    super.repository, {
    required this.races,
    required this.beforeCall,
    required DateTime Function() clock,
  }) : super(clock: clock);

  final List<Future<void> Function()> races;
  final Future<void> Function(int call) beforeCall;
  int calls = 0;

  @override
  Future<PublishResult?> publishAutomatically(
    core.Id contestId, {
    required String clientMutationId,
    HoldBack? holdBack,
    bool skipIfUnchanged = false,
    bool compareContestIdentity = false,
    core.Contest? identityContest,
  }) async {
    await beforeCall(++calls);
    return super.publishAutomatically(
      contestId,
      clientMutationId: clientMutationId,
      skipIfUnchanged: skipIfUnchanged,
      compareContestIdentity: compareContestIdentity,
      identityContest: identityContest,
      holdBack: holdBack == null
          ? null
          : (latest) async {
              final held = await holdBack(latest);
              if (races.isNotEmpty) await races.removeAt(0)();
              return held;
            },
    );
  }
}

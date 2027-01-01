import 'dart:convert';

import 'package:drift/drift.dart' show QueryExecutor, QueryInterceptor;
import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/drawn_contest.dart';
import '../support/fixtures.dart';

void main() => forEachBackend(_tests);

void _tests(Backend backend) {
  group('random draw re-flight', () {
    late Installation inst;
    late Repository repository;
    late ReFlightService service;
    late core.Id contestId;
    late core.Round round;
    final actor = core.Id.create();
    var mutations = 0;
    final failure = _FailAuditWrite();

    core.MutationMetadata meta() => core.MutationMetadata(
      clientMutationId: 'draw-${mutations++}',
      authority: core.Authority.director,
      clientTime: DateTime.utc(2026, 10, 17, 15),
      actorId: actor,
    );

    /// Eight pilots in two groups of four: the recommended size is 4 and so
    /// is the maximum.
    Future<void> draw({
      Map<String, Object?> coreOptions = const {},
      int pilots = 8,
      int groups = 2,
      String prefix = 'setup',
    }) async {
      contestId = await drawnContest(
        repository,
        actor,
        pilots: pilots,
        groupsPerRound: groups,
        mutationPrefix: prefix,
        coreOptions: coreOptions,
      );
      round = (await MatrixService(repository).current(contestId)).rounds
          .firstWhere((r) => r.ordinal == 1);
      // Both groups have flown: only a flown group's pilot can claim.
      final rows = await repository.matrixAssignmentRepository.listLiveForRound(
        round.id,
      );
      for (final group in [1, 2]) {
        final last = rows.lastWhere((a) => a.group == group);
        await ScoresService(repository).enterOfficialScore(
          contestId,
          last.id,
          clientMutationId: 'flown-${mutations++}',
          baseScoreRevision: 0,
          components: const {
            'time_flown': 540,
            'launch_height': 200,
            'landing': 'points_50',
          },
          actorId: actor,
          metadata: meta(),
        );
      }
    }

    Future<List<core.MatrixAssignment>> groupOf(int group) async {
      final rows = await repository.matrixAssignmentRepository.listLiveForRound(
        round.id,
      );
      return [
        for (final row in rows)
          if (row.group == group &&
              row.assignmentType == core.AssignmentType.original)
            row,
      ];
    }

    Future<core.ContestParticipation> pilot(core.Id id) async =>
        (await repository.contestParticipationRepository.findById(id))!;

    Future<ReFlightDrawState> propose({
      int group = 1,
      int claimant = 0,
      int? size,
      bool confirm = false,
      int? seed = 11,
      core.Id? id,
    }) async {
      final members = await groupOf(group);
      return service.proposeRandomDraw(
        contestId,
        id: id ?? core.Id.create(),
        roundId: round.id,
        group: group,
        awardedParticipationIds: {members[claimant].contestParticipationId},
        reason: 'Mid-air collision',
        requestedGroupSize: size,
        sizeExceptionConfirmed: confirm,
        seed: seed,
        actorId: actor,
        metadata: meta(),
      );
    }

    Future<ReFlightDrawn> drawNext(core.Id id) =>
        service.drawPilot(contestId, id, actorId: actor, metadata: meta());

    Future<ReFlightDrawState> respond(
      core.Id id,
      core.Id participation, {
      required bool accepted,
      core.ResponseActor by = core.ResponseActor.director,
    }) => service.recordDrawResponse(
      contestId,
      id,
      participation,
      accepted: accepted,
      respondedBy: by,
      actorId: actor,
      metadata: meta(),
    );

    Future<core.ReFlight> finalize(
      core.Id id, {
      bool confirm = false,
      Map<core.Id, int> lanes = const {},
    }) => service.finalizeDraw(
      contestId,
      id,
      sizeExceptionConfirmed: confirm,
      lanes: lanes,
      actorId: actor,
      metadata: meta(),
    );

    Future<void> expectRefused(Future<Object?> call, String code) =>
        expectLater(
          call,
          throwsA(
            isA<core.ContestStateError>().having((e) => e.code, 'code', code),
          ),
        );

    Future<List<core.AuditEvent>> auditsOf(core.Id id) async => [
      for (final a in await repository.auditEventRepository.listForContest(
        contestId,
        action: core.AuditAction.stateTransition,
      ))
        if (a.entityId == id) a,
    ];

    Future<void> retire(core.Id participationId) async {
      final p = await pilot(participationId);
      await repository.contestParticipationRepository.save(
        core.ContestParticipation.fromJson({
          ...p.toJson(),
          'retired_at_round': 1,
        }),
        metadata: meta(),
      );
    }

    setUp(() async {
      failure.remaining = null;
      inst = await Installation.open(backend, interceptor: failure);
      await SystemDataSeeder(inst.db).seed();
      repository = Repository(inst.db);
      service = ReFlightService(repository);
      await draw();
    });
    tearDown(() => inst.close());

    group('the recommended size', () {
      /// Two groups of [size] pilots each, flown for F3K, one pilot of each
      /// scored.
      Future<void> drawF3k(int size) async {
        contestId = await drawnContest(
          repository,
          actor,
          pilots: size * 2,
          groupsPerRound: 2,
          mutationPrefix: 'f3k-$size',
          disciplineProfileId: core.SystemDisciplineProfiles.f3kId,
          disciplineOptions: const {},
          coreOptions: const {
            'round_tasks': [
              {'round': 1, 'task': 'A10'},
              {'round': 2, 'task': 'G'},
            ],
          },
        );
        round = (await MatrixService(repository).current(contestId)).rounds
            .firstWhere((r) => r.ordinal == 1);
        for (final group in [1, 2]) {
          await ScoresService(repository).enterOfficialScore(
            contestId,
            (await groupOf(group)).last.id,
            clientMutationId: 'flown-${mutations++}',
            baseScoreRevision: 0,
            components: const {'attempt_1_time': 200.0},
            actorId: actor,
            metadata: meta(),
          );
        }
      }

      test('is 4 for F3K, whatever the groups of the round', () async {
        await drawF3k(7);

        final context = await service.drawContext(contestId, round.id);
        expect(context.recommendedSize, 4);
        expect(context.maximumSize, 7);

        final id = core.Id.create();
        final proposed = await propose(id: id);
        expect(proposed.recommendedSize, 4);
        expect(proposed.reFlight.requestedGroupSize, 4);
        final stored = await service.drawState(contestId, id);
        expect(stored.recommendedSize, 4);
      });

      test('an F3K group below 4 needs a confirmation', () async {
        await drawF3k(7);
        final id = core.Id.create();
        await propose(id: id, size: 3);
        for (var i = 0; i < 2; i++) {
          final drawn = (await drawNext(id)).participant;
          await respond(id, drawn.contestParticipationId, accepted: true);
        }

        await expectRefused(finalize(id), 'size_exception_required');
        final reFlight = await finalize(id, confirm: true);
        expect(reFlight.status, core.ReFlightStatus.readyToFly);
      });

      test('the F3K draw asks for no more than the round allows', () async {
        await drawF3k(3);

        final context = await service.drawContext(contestId, round.id);
        expect(context.recommendedSize, 4);
        expect(context.maximumSize, 3);
        final proposed = await propose();
        expect(proposed.reFlight.requestedGroupSize, 3);
      });

      test('stays the median group size for another discipline', () async {
        await draw(pilots: 14, prefix: 'seven');

        final context = await service.drawContext(contestId, round.id);
        expect(context.recommendedSize, 7);
        final proposed = await propose();
        expect(proposed.reFlight.requestedGroupSize, 7);
      });

      test('above the maximum still asks for another discipline', () async {
        await draw(prefix: 'uneven-round');
        // Three groups, one of them empty: the usual group of 4 is now more
        // than the round allows.
        await inst.db.customUpdate(
          'UPDATE rounds SET group_count = 3 WHERE ordinal = 1',
        );
        final context = await service.drawContext(contestId, round.id);
        expect(context.recommendedSize, 4);
        expect(context.maximumSize, 3);

        await expectRefused(propose(), 'size_exceeds_maximum');
        final proposed = await propose(confirm: true);
        expect(proposed.reFlight.requestedGroupSize, 4);
        expect(proposed.reFlight.sizeExceptionConfirmed, isTrue);
      });
    });

    group('created in one step', () {
      Future<core.ReFlightDrawPilot> pilotIn(int group, [int index = 0]) async {
        final flown = await groupOf(group);
        final context = await service.drawContext(contestId, round.id);
        return context.pilots.firstWhere(
          (p) => p.participationId == flown[index].contestParticipationId,
        );
      }

      Future<core.ReFlight> create(
        List<ReFlightDrawAction> history, {
        int size = 4,
        bool confirm = false,
        int seed = 11,
        core.Id? id,
        String reason = 'Mid-air collision',
      }) => service.createRandomDraw(
        contestId,
        id: id ?? core.Id.create(),
        roundId: round.id,
        history: history,
        seed: seed,
        requestedGroupSize: size,
        sizeExceptionConfirmed: confirm,
        reason: reason,
        actorId: actor,
        metadata: meta(),
      );

      /// Granted [claimant], then [count] uses of "Add Random", each pilot
      /// accepting, as the app records them.
      Future<List<ReFlightDrawAction>> drawn(
        core.Id claimant,
        int count, {
        int seed = 11,
      }) async {
        final context = await service.drawContext(contestId, round.id);
        final listed = {claimant};
        final history = [ReFlightDrawAction.added(claimant)];
        for (var n = 1; n <= count; n++) {
          final pool = reFlightDrawCandidates(
            context.pilots,
            listed: listed,
            counted: listed,
          );
          final pick = reFlightDrawPick(pool, reFlightDrawSeed(seed, n));
          history.addAll([
            ReFlightDrawAction.drawn(pick),
            ReFlightDrawAction.chose(pick, ReFlightDrawChoice.accepts),
          ]);
          listed.add(pick);
        }
        return history;
      }

      /// Pilots added by hand: the first granted, the second accepting.
      List<ReFlightDrawAction> pair(core.Id granted, core.Id accepting) => [
        ReFlightDrawAction.added(granted),
        ReFlightDrawAction.added(accepting),
        ReFlightDrawAction.chose(accepting, ReFlightDrawChoice.accepts),
      ];

      Future<core.Id> otherThan(Set<core.Id> taken) async =>
          (await service.drawContext(contestId, round.id)).pilots
              .map((p) => p.participationId)
              .firstWhere((p) => !taken.contains(p));

      test('says what a draw can be made of', () async {
        final context = await service.drawContext(contestId, round.id);

        expect(context.recommendedSize, 4);
        expect(context.maximumSize, 4);
        expect(context.pilots, hasLength(8));
        expect(context.pilots.map((p) => p.claimBlock), everyElement(isNull));
        expect(context.pilots.map((p) => p.group).toSet(), {1, 2});
      });

      test('grants pilots of both groups and keeps a decline', () async {
        final first = (await pilotIn(2)).participationId;
        final context = await service.drawContext(contestId, round.id);
        core.Id pickAfter(Set<core.Id> listed, Set<core.Id> counted, int n) =>
            reFlightDrawPick(
              reFlightDrawCandidates(
                context.pilots,
                listed: listed,
                counted: counted,
              ),
              reFlightDrawSeed(11, n),
            );
        final declining = pickAfter({first}, {first}, 1);
        final accepting = pickAfter({first, declining}, {first}, 2);
        final second = await otherThan({first, declining, accepting});
        final history = [
          ReFlightDrawAction.added(first),
          ReFlightDrawAction.drawn(declining),
          ReFlightDrawAction.chose(declining, ReFlightDrawChoice.declines),
          ReFlightDrawAction.drawn(accepting),
          ReFlightDrawAction.chose(accepting, ReFlightDrawChoice.accepts),
          ReFlightDrawAction.added(second),
        ];
        final id = core.Id.create();

        final reFlight = await create(history, confirm: true, id: id);

        expect(reFlight.status, core.ReFlightStatus.readyToFly);
        expect(reFlight.type, core.ReFlightType.randomDraw);
        expect(reFlight.sourceGroup, 2);
        expect(reFlight.flownGroup, 3);
        final participants = await repository.reFlightParticipantRepository
            .listForReFlight(id);
        final declined = participants.singleWhere(
          (p) => p.contestParticipationId == declining,
        );
        expect(declined.role, core.ReFlightParticipantRole.excluded);
        expect(declined.assignmentId, isNull);
        expect(declined.drawPosition, 1);
        final flights =
            (await repository.matrixAssignmentRepository.listLiveForRound(
              round.id,
            )).where((a) => a.reFlightId == id).toList();
        expect(flights, hasLength(3));
        expect(await auditsOf(id), hasLength(3));
        // Repeating the request stores nothing more.
        await create(history, confirm: true, id: id);
        expect(await auditsOf(id), hasLength(3));
      });

      test('a pilot drawn and removed again stays in the history', () async {
        final claimant = (await pilotIn(1)).participationId;
        final context = await service.drawContext(contestId, round.id);
        core.Id pick(int n) => reFlightDrawPick(
          reFlightDrawCandidates(
            context.pilots,
            listed: {claimant},
            counted: {claimant},
          ),
          reFlightDrawSeed(11, n),
        );
        final removed = pick(1);
        final kept = pick(2);
        final id = core.Id.create();

        await create(
          [
            ReFlightDrawAction.added(claimant),
            ReFlightDrawAction.drawn(removed),
            ReFlightDrawAction.removed(removed),
            ReFlightDrawAction.drawn(kept),
            ReFlightDrawAction.chose(kept, ReFlightDrawChoice.accepts),
          ],
          confirm: true,
          id: id,
        );

        final participants = await repository.reFlightParticipantRepository
            .listForReFlight(id);
        expect(participants.map((p) => p.contestParticipationId).toSet(), {
          claimant,
          kept,
        });
        expect(await auditsOf(id), hasLength(3));
      });

      test(
        'stores nothing when the audit of a draw cannot be written',
        () async {
          final claimant = (await pilotIn(1)).participationId;
          final history = await drawn(claimant, 2);
          final id = core.Id.create();
          Future<core.ReFlight> attempt() =>
              create(history, confirm: true, id: id);
          final before = await repository.matrixAssignmentRepository
              .listLiveForRound(round.id);
          // The group and its `created` event are written, then the first
          // `drawn` event is, and the second one fails.
          failure.remaining = 2;

          await expectLater(attempt(), throwsA(anything));

          expect(failure.remaining, isNull, reason: 'the failure was injected');
          expect(
            await repository.reFlightRepository.listForContest(contestId),
            isEmpty,
          );
          expect(await auditsOf(id), isEmpty);
          expect(
            await repository.matrixAssignmentRepository.listLiveForRound(
              round.id,
            ),
            hasLength(before.length),
          );
          expect(
            (await repository.roundGroupRepository.listForRound(round.id))
                .map((g) => g.groupNumber),
            isNot(contains(3)),
          );

          await attempt();

          expect(await auditsOf(id), hasLength(3));
        },
      );

      test(
        'a pick does not follow from pilots the history never listed',
        () async {
          final claimant = (await pilotIn(1)).participationId;
          final honest = (await drawn(claimant, 1))[1].participationId;
          final wanted = await otherThan({claimant, honest});

          // The pool of a call is what the actions before it leave, so claiming
          // another pick is refused however the request is put together.
          await expectRefused(
            create([
              ReFlightDrawAction.added(claimant),
              ReFlightDrawAction.drawn(wanted),
              ReFlightDrawAction.chose(wanted, ReFlightDrawChoice.accepts),
            ], confirm: true),
            'draw_changed',
          );
          expect(
            await repository.reFlightRepository.listForContest(contestId),
            isEmpty,
          );
        },
      );

      test('refuses an action the list does not allow', () async {
        final one = (await pilotIn(1)).participationId;
        final two = (await pilotIn(2)).participationId;

        for (final history in [
          [...pair(one, two), ReFlightDrawAction.added(one)],
          [
            ...pair(one, two),
            ReFlightDrawAction.removed(await otherThan({one, two})),
          ],
          [ReFlightDrawAction.chose(one, ReFlightDrawChoice.granted)],
        ]) {
          await expectLater(
            create(history, confirm: true),
            throwsArgumentError,
          );
        }
      });

      test('never draws a pilot who declined again', () async {
        final claimant = (await pilotIn(1)).participationId;
        final context = await service.drawContext(contestId, round.id);
        List<core.Id> pool(Set<core.Id> listed) => reFlightDrawCandidates(
          context.pilots,
          listed: listed,
          counted: {claimant},
        );
        // A seed whose second call would pick the first pilot again if that
        // pilot were still in its pool.
        core.Id pick(int seed, int n) =>
            reFlightDrawPick(pool({claimant}), reFlightDrawSeed(seed, n));
        final seed = Iterable<int>.generate(1000)
            .firstWhere((s) => pick(s, 1) == pick(s, 2));
        final declining = pick(seed, 1);
        List<ReFlightDrawAction> declined() => [
          ReFlightDrawAction.added(claimant),
          ReFlightDrawAction.drawn(declining),
          ReFlightDrawAction.chose(declining, ReFlightDrawChoice.declines),
        ];

        // A pilot who declined stays listed.
        await expectLater(
          create(
            [
              ...declined(),
              ReFlightDrawAction.removed(declining),
              ReFlightDrawAction.drawn(declining),
              ReFlightDrawAction.chose(declining, ReFlightDrawChoice.accepts),
            ],
            seed: seed,
            confirm: true,
          ),
          throwsArgumentError,
        );
        // Correcting the choice allows removing, but not drawing, the pilot.
        await expectRefused(
          create(
            [
              ...declined(),
              ReFlightDrawAction.chose(declining, ReFlightDrawChoice.accepts),
              ReFlightDrawAction.removed(declining),
              ReFlightDrawAction.drawn(declining),
              ReFlightDrawAction.chose(declining, ReFlightDrawChoice.accepts),
            ],
            seed: seed,
            confirm: true,
          ),
          'draw_changed',
        );
        expect(
          await repository.reFlightRepository.listForContest(contestId),
          isEmpty,
        );
      });

      test('a repeated id must ask for the group it stored', () async {
        final one = (await pilotIn(1)).participationId;
        final two = (await pilotIn(2)).participationId;
        final three = await otherThan({one, two});
        final id = core.Id.create();
        final history = [
          ReFlightDrawAction.added(one),
          ReFlightDrawAction.added(two),
          ReFlightDrawAction.added(three),
          ReFlightDrawAction.chose(three, ReFlightDrawChoice.accepts),
        ];
        final stored = await create(history, confirm: true, id: id);

        for (final retry in [
          // Another choice, another pilot, one fewer.
          [
            ...history,
            ReFlightDrawAction.chose(three, ReFlightDrawChoice.declines),
          ],
          [
            ...history,
            ReFlightDrawAction.removed(three),
            ReFlightDrawAction.added(await otherThan({one, two, three})),
          ],
          [...history, ReFlightDrawAction.removed(three)],
          // The same pilots, with another one listed first: the group would
          // be named after the other group of the round.
          [
            ...history,
            ReFlightDrawAction.removed(one),
            ReFlightDrawAction.added(one),
          ],
        ]) {
          await expectRefused(
            create(retry, confirm: true, id: id),
            'already_created',
          );
        }
        await expectRefused(
          create(history, confirm: true, id: id, size: 3),
          'already_created',
        );
        await expectRefused(
          create(history, confirm: true, id: id, seed: 12),
          'already_created',
        );
        await expectRefused(
          create(history, confirm: true, id: id, reason: 'Timer failure'),
          'already_created',
        );

        // The same group, reached another way, is the stored one.
        final again = await create(
          [
            ...history,
            ReFlightDrawAction.removed(three),
            ReFlightDrawAction.added(three),
            ReFlightDrawAction.chose(three, ReFlightDrawChoice.accepts),
          ],
          confirm: true,
          id: id,
          reason: ' Mid-air collision ',
        );

        expect(again.id, stored.id);
        expect(await auditsOf(id), hasLength(1));
        expect(
          await repository.reFlightParticipantRepository.listForReFlight(id),
          hasLength(3),
        );
      });

      test('needs a confirmation below the recommended size', () async {
        final one = (await pilotIn(1)).participationId;
        final two = (await pilotIn(2)).participationId;
        final history = pair(one, two);

        await expectRefused(create(history), 'size_exception_required');
        final reFlight = await create(history, confirm: true);

        expect(reFlight.sizeExceptionConfirmed, isTrue);
      });

      test('needs a confirmation below the requested size', () async {
        // Groups of 4, 3 and 3: a group of 3 is usual and 4 is allowed.
        await draw(pilots: 10, groups: 3, prefix: 'uneven');
        final one = (await pilotIn(1)).participationId;
        final two = (await pilotIn(2)).participationId;
        final three = await otherThan({one, two});
        final history = [
          ...pair(one, two),
          ReFlightDrawAction.added(three),
          ReFlightDrawAction.chose(three, ReFlightDrawChoice.accepts),
        ];
        final context = await service.drawContext(contestId, round.id);
        expect(context.recommendedSize, 3);
        expect(context.maximumSize, 4);

        // Three pilots meet the usual size, but four places were asked for.
        await expectRefused(create(history), 'size_exception_required');
        expect(
          await repository.reFlightRepository.listForContest(contestId),
          isEmpty,
        );
        final reFlight = await create(history, confirm: true);

        expect(reFlight.requestedGroupSize, 4);
        expect(reFlight.sizeExceptionConfirmed, isTrue);
      });

      test('needs two pilots, somebody granted and an allowed size', () async {
        final one = (await pilotIn(1)).participationId;
        final two = (await pilotIn(2)).participationId;

        await expectRefused(
          create([ReFlightDrawAction.added(one)]),
          'group_too_small',
        );
        await expectLater(
          create([
            ...pair(one, two),
            ReFlightDrawAction.chose(one, ReFlightDrawChoice.accepts),
          ]),
          throwsArgumentError,
        );
        await expectLater(create(pair(one, two), size: 5), throwsArgumentError);
      });

      test('refuses a claimant who was re-flown meanwhile', () async {
        final one = (await pilotIn(1)).participationId;
        final two = (await pilotIn(2)).participationId;
        await service.reflyGroup(
          contestId,
          id: core.Id.create(),
          roundId: round.id,
          group: 1,
          awardedParticipationIds: {one},
          reason: 'Another way',
          actorId: actor,
          metadata: meta(),
        );

        // The pilot's latest flight is now the one in the new group, which
        // has not flown.
        await expectRefused(
          create(pair(one, two), confirm: true),
          'group_not_flown',
        );
      });
    });

    group('proposing', () {
      test('stores the pending draw with its seed and sizes', () async {
        final id = core.Id.create();
        final state = await propose(id: id, seed: 99);

        final reFlight = state.reFlight;
        expect(reFlight.type, core.ReFlightType.randomDraw);
        expect(reFlight.status, core.ReFlightStatus.proposed);
        expect(reFlight.randomSeed, 99);
        expect(reFlight.algorithmVersion, reFlightDrawAlgorithmVersion);
        expect(reFlight.requestedGroupSize, 4);
        expect(reFlight.achievableMaxSize, 4);
        expect(reFlight.sourceGroup, 1);
        expect(reFlight.sequence, 1);
        expect(reFlight.flownGroup, 3);
        expect(reFlight.groupFinalizedAt, isNull);
        expect(state.recommendedSize, 4);
        expect(
          state.participants.single.role,
          core.ReFlightParticipantRole.awarded,
        );
        expect(await repository.reFlightRepository.findById(id), reFlight);

        // No flights and no group exist before the group is created.
        expect(
          await repository.roundGroupRepository.listForRound(round.id),
          isNot(
            contains(predicate<core.RoundGroup>((g) => g.groupNumber == 3)),
          ),
        );
        final audit = (await auditsOf(id)).single;
        expect(audit.reason, contains('"event":"proposed"'));
        expect(audit.reason, contains('"seed":99'));
      });

      test('repeating the request returns the stored draw', () async {
        final id = core.Id.create();
        final first = await propose(id: id);

        final again = await propose(id: id);

        expect(again.reFlight, first.reFlight);
        expect(
          await repository.reFlightRepository.listForContest(contestId),
          hasLength(1),
        );
      });

      test('makes a seed when none is given', () async {
        final state = await propose(seed: null);

        expect(state.reFlight.randomSeed, isNotNull);
      });

      test('refuses a second draw for the same claimant', () async {
        await propose();

        await expectRefused(propose(), 'draw_in_progress');
      });

      test('refuses a size above the maximum unless confirmed', () async {
        await expectRefused(propose(size: 5), 'size_exceeds_maximum');
        final state = await propose(size: 5, confirm: true);

        expect(state.reFlight.requestedGroupSize, 5);
        expect(state.reFlight.sizeExceptionConfirmed, isTrue);
        expect(state.sizeNotice, isNotNull);
      });

      test('refuses a size below 2 and a blank reason', () async {
        await expectLater(propose(size: 1), throwsArgumentError);
        final members = await groupOf(1);
        await expectLater(
          service.proposeRandomDraw(
            contestId,
            id: core.Id.create(),
            roundId: round.id,
            group: 1,
            awardedParticipationIds: {members.first.contestParticipationId},
            reason: ' ',
            actorId: actor,
            metadata: meta(),
          ),
          throwsArgumentError,
        );
      });

      test('refuses a claimant who does not fly the group', () async {
        final other = (await groupOf(2)).first;

        await expectRefused(
          service.proposeRandomDraw(
            contestId,
            id: core.Id.create(),
            roundId: round.id,
            group: 1,
            awardedParticipationIds: {other.contestParticipationId},
            reason: 'x',
            actorId: actor,
            metadata: meta(),
          ),
          'not_in_group',
        );
      });
    });

    group('drawing', () {
      test('draws one pilot per call and records the call', () async {
        final id = core.Id.create();
        final seed = 5;
        await propose(id: id, seed: seed);

        final first = await drawNext(id);

        final drawn = first.participant;
        expect(drawn.role, core.ReFlightParticipantRole.drawn);
        expect(drawn.drawPosition, 1);
        expect(drawn.response, core.ReFlightResponse.pending);
        expect(first.state.reFlight.status, core.ReFlightStatus.drawPending);
        expect(first.state.size, 2);

        final audit = (await auditsOf(id))
            .firstWhere((a) => a.reason!.contains('"event":"drawn"'));
        expect(audit.reason, contains('"seed":${reFlightDrawSeed(seed, 1)}'));
        expect(
          audit.reason,
          contains('"algorithm_version":"$reFlightDrawAlgorithmVersion"'),
        );
        expect(audit.reason, contains(drawn.contestParticipationId.value));
        // The pool holds the seven pilots who are not the claimant.
        expect(
          RegExp('"pool":\\[([^\\]]*)\\]')
              .firstMatch(audit.reason!)!
              .group(1)!
              .split(',')
              .length,
          7,
        );
      });

      test('the group reaches the requested size and then stops', () async {
        final id = core.Id.create();
        await propose(id: id);
        late ReFlightDrawn last;
        for (var i = 0; i < 3; i++) {
          last = await drawNext(id);
        }

        expect(last.state.size, 4);
        expect(
          last.state.reFlight.status,
          core.ReFlightStatus.awaitingResponses,
        );
        expect(last.state.awaitingResponse, hasLength(3));
        final ids = {
          for (final p in last.state.members) p.contestParticipationId,
        };
        expect(ids, hasLength(4));
        await expectRefused(drawNext(id), 'group_full');
      });

      test('can be reproduced from the recorded seed', () async {
        final id = core.Id.create();
        await propose(id: id, seed: 4242);
        final picks = [
          for (var i = 0; i < 3; i++)
            (await drawNext(id)).participant.contestParticipationId,
        ];

        // Each call's audit holds its pool; the seed picks the same pilot.
        final audits = [
          for (final a in await auditsOf(id))
            if (a.reason!.contains('"event":"drawn"')) a,
        ];
        expect(audits, hasLength(3));
        audits.sort(
          (a, b) => (jsonOf(a.reason!)['position'] as int).compareTo(
            jsonOf(b.reason!)['position'] as int,
          ),
        );
        for (var i = 0; i < 3; i++) {
          final json = jsonOf(audits[i].reason!);
          final pool = [
            for (final p in json['pool'] as List) core.Id.parse(p as String),
          ];
          expect(
            reFlightDrawPick(pool, reFlightDrawSeed(4242, i + 1)),
            picks[i],
          );
        }

        // A new draw with the same seed makes the same picks.
        await service.cancel(
          contestId,
          id,
          reason: 'Start again',
          actorId: actor,
          metadata: meta(),
        );
        final again = await propose(seed: 4242);
        final repeated = [
          for (var i = 0; i < 3; i++)
            (await drawNext(again.reFlight.id))
                .participant
                .contestParticipationId,
        ];
        expect(repeated, picks);
      });

      test('leaves out retired pilots and teammates', () async {
        // Teams of two: the claimant's teammate and one retired pilot.
        await inst.close();
        inst = await Installation.open(backend);
        await SystemDataSeeder(inst.db).seed();
        repository = Repository(inst.db);
        service = ReFlightService(repository);
        await draw(
          coreOptions: const {
            'teams_enabled': true,
            'team_pilot_count': 2,
            'team_protection': true,
          },
        );
        final claimant = (await groupOf(1)).first.contestParticipationId;
        final all = [
          for (final a in [...await groupOf(1), ...await groupOf(2)])
            a.contestParticipationId,
        ];
        final mate = all.firstWhere((p) => p != claimant);
        final retiree = all.firstWhere((p) => p != claimant && p != mate);
        final teams = TeamsService(repository);
        final team = await teams.createTeam(
          contestId,
          id: core.Id.create(),
          name: 'Red',
          metadata: meta(),
        );
        for (final member in [claimant, mate]) {
          await teams.addMember(
            contestId,
            id: core.Id.create(),
            teamId: team.id,
            participationId: member,
            metadata: meta(),
          );
        }
        await retire(retiree);

        final id = core.Id.create();
        await propose(id: id, size: 6, confirm: true);
        final picked = <core.Id>{};
        for (var i = 0; i < 5; i++) {
          picked.add((await drawNext(id)).participant.contestParticipationId);
        }
        await expectRefused(drawNext(id), 'group_full');

        expect(picked, isNot(contains(mate)));
        expect(picked, isNot(contains(retiree)));
        expect(picked, isNot(contains(claimant)));
        final audit = (await auditsOf(id))
            .firstWhere((a) => a.reason!.contains('"event":"drawn"'));
        expect(audit.reason, contains('"reason":"sameTeam"'));
        expect(audit.reason, contains('"reason":"retired"'));
      });

      test('says so when nobody is left', () async {
        final id = core.Id.create();
        await propose(id: id, size: 8, confirm: true);
        for (var i = 0; i < 7; i++) {
          await drawNext(id);
        }

        await expectRefused(drawNext(id), 'group_full');
        await service.setDrawGroupSize(
          contestId,
          id,
          9,
          sizeExceptionConfirmed: true,
          actorId: actor,
          metadata: meta(),
        );
        await expectRefused(drawNext(id), 'no_candidates');
      });
    });

    group('answers', () {
      test('a decline excludes the pilot and is never drawn again', () async {
        final id = core.Id.create();
        await propose(id: id, size: 2);
        final drawn = (await drawNext(id)).participant;
        final claimantFirst = (await groupOf(1)).first.contestParticipationId;

        final after = await respond(
          id,
          drawn.contestParticipationId,
          accepted: false,
        );

        final declined = after.participants.firstWhere(
          (p) => p.contestParticipationId == drawn.contestParticipationId,
        );
        expect(declined.role, core.ReFlightParticipantRole.excluded);
        expect(declined.excludedReason, core.ExcludedReason.declined);
        expect(declined.response, core.ReFlightResponse.declined);
        expect(declined.respondedBy, core.ResponseActor.director);
        expect(declined.drawPosition, 1);
        expect(after.size, 1);
        expect(after.reFlight.status, core.ReFlightStatus.drawPending);

        final next = (await drawNext(id)).participant;
        expect(
          next.contestParticipationId,
          isNot(drawn.contestParticipationId),
        );
        expect(next.drawPosition, 2);
        expect(next.contestParticipationId, isNot(claimantFirst));
        await expectRefused(
          respond(id, drawn.contestParticipationId, accepted: true),
          'already_declined',
        );
      });

      test(
        'a decline of a drawn pilot never lets them back in the pool',
        () async {
          final id = core.Id.create();
          await propose(id: id, size: 8, confirm: true);
          final declined = <core.Id>{};
          final others = <core.Id>{};
          for (var i = 0; i < 7; i++) {
            final pick = (await drawNext(id)).participant;
            if (i.isEven) {
              await respond(id, pick.contestParticipationId, accepted: false);
              declined.add(pick.contestParticipationId);
            } else {
              others.add(pick.contestParticipationId);
            }
          }

          // Pool is gone: the claimant, 3 accepted-or-pending, 4 declined.
          expect(declined.intersection(others), isEmpty);
          expect(declined, hasLength(4));
          await expectRefused(drawNext(id), 'no_candidates');
        },
      );

      test(
        'repeating a response returns the same state and stores nothing',
        () async {
          final id = core.Id.create();
          await propose(id: id);
          final drawn = (await drawNext(id)).participant;
          final first = await respond(
            id,
            drawn.contestParticipationId,
            accepted: false,
          );
          final audits = (await auditsOf(id)).length;

          final again = await respond(
            id,
            drawn.contestParticipationId,
            accepted: false,
          );

          final fresh = await service.drawState(contestId, id);
          expect(again.recommendedSize, fresh.recommendedSize);
          expect(again.recommendedSize, 4);
          expect(again.sizeExceptionNeeded, isTrue);
          expect(again.sizeNotice, fresh.sizeNotice);
          expect(again.sizeNotice, 'below_discipline_size');
          expect(again.reFlight, first.reFlight);
          expect(again.participants, first.participants);
          expect((await auditsOf(id)).length, audits);
        },
      );

      test('an acceptance is recorded for the pilot or by the pilot', () async {
        final id = core.Id.create();
        await propose(id: id);
        final drawn = (await drawNext(id)).participant;

        final after = await respond(
          id,
          drawn.contestParticipationId,
          accepted: true,
          by: core.ResponseActor.participant,
        );

        final accepted = after.participants.firstWhere(
          (p) => p.contestParticipationId == drawn.contestParticipationId,
        );
        expect(accepted.response, core.ReFlightResponse.accepted);
        expect(accepted.respondedBy, core.ResponseActor.participant);
        expect(accepted.role, core.ReFlightParticipantRole.drawn);
        // Repeating it changes nothing; an acceptance can still be declined.
        expect(
          (await respond(
            id,
            drawn.contestParticipationId,
            accepted: true,
          )).participants,
          after.participants,
        );
        final changed = await respond(
          id,
          drawn.contestParticipationId,
          accepted: false,
        );
        expect(changed.size, 1);
      });

      test('a claimant has no answer to give', () async {
        final id = core.Id.create();
        await propose(id: id);
        final claimant = (await groupOf(1)).first.contestParticipationId;

        await expectRefused(
          respond(id, claimant, accepted: false),
          'not_drawn',
        );
      });
    });

    group('a locked round', () {
      test('takes no change to the draw', () async {
        final id = core.Id.create();
        await propose(id: id);
        final drawn = (await drawNext(id)).participant;
        final before = await repository.reFlightRepository.findById(id);
        final audits = (await auditsOf(id)).length;
        final locked = core.Round.fromJson({
          ...round.toJson(),
          'status': 'Locked',
        });
        await repository.roundRepository.save(locked, metadata: meta());

        await expectRefused(
          respond(id, drawn.contestParticipationId, accepted: false),
          'round_locked',
        );
        await expectRefused(
          service.setDrawGroupSize(
            contestId,
            id,
            3,
            actorId: actor,
            metadata: meta(),
          ),
          'round_locked',
        );

        expect(await repository.reFlightRepository.findById(id), before);
        expect((await auditsOf(id)).length, audits);
      });
    });

    group('size', () {
      test('is changed within the group and the maximum', () async {
        final id = core.Id.create();
        await propose(id: id, size: 3);
        await drawNext(id);
        await drawNext(id);

        await expectRefused(
          service.setDrawGroupSize(
            contestId,
            id,
            2,
            actorId: actor,
            metadata: meta(),
          ),
          'size_below_group',
        );
        await expectRefused(
          service.setDrawGroupSize(
            contestId,
            id,
            5,
            actorId: actor,
            metadata: meta(),
          ),
          'size_exceeds_maximum',
        );
        final bigger = await service.setDrawGroupSize(
          contestId,
          id,
          4,
          actorId: actor,
          metadata: meta(),
        );
        expect(bigger.reFlight.requestedGroupSize, 4);
        expect(bigger.reFlight.status, core.ReFlightStatus.drawPending);
      });
    });

    group('creating the group', () {
      Future<core.Id> fullDraw({bool accept = true}) async {
        final id = core.Id.create();
        await propose(id: id);
        for (var i = 0; i < 3; i++) {
          final drawn = (await drawNext(id)).participant;
          if (accept) {
            await respond(id, drawn.contestParticipationId, accepted: true);
          }
        }
        return id;
      }

      test(
        'creates the group at the end of the round with its flights',
        () async {
          final id = await fullDraw();

          final reFlight = await finalize(id);

          expect(reFlight.status, core.ReFlightStatus.readyToFly);
          expect(reFlight.groupFinalizedBy, actor);
          expect(reFlight.flownGroup, 3);
          final groups = await repository.roundGroupRepository.listForRound(
            round.id,
          );
          expect(groups.map((g) => g.groupNumber), contains(3));
          final participants = await repository.reFlightParticipantRepository
              .listForReFlight(id);
          expect(participants, hasLength(4));
          expect(participants.map((p) => p.role).toSet(), {
            core.ReFlightParticipantRole.awarded,
            core.ReFlightParticipantRole.drawn,
          });
          for (final p in participants) {
            final flight = (await repository.matrixAssignmentRepository
                .findById(p.assignmentId!))!;
            expect(flight.assignmentType, core.AssignmentType.reflight);
            expect(flight.group, 3);
            expect(flight.reFlightId, id);
            expect(flight.flightSequence, 2);
            expect(flight.creditedRoundId, round.id);
            final source = (await repository.matrixAssignmentRepository
                .findById(flight.sourceAssignmentId!))!;
            expect(source.contestParticipationId, p.contestParticipationId);
            expect(source.assignmentType, core.AssignmentType.original);
            final placeholder = (await repository.scorePlaceholderRepository
                .findForAssignment(flight.id))!;
            expect(placeholder.state, core.ScorePlaceholderState.notEntered);
          }
          final audit = (await auditsOf(
            id,
          )).firstWhere((a) => a.reason!.contains('"event":"group_finalized"'));
          expect(audit.reason, contains('"event":"group_finalized"'));
          // The pilots' revisions advanced; the draw reads back as one piece.
          final state = await service.drawState(contestId, id);
          expect(state.canFinalize, isFalse);
        },
      );

      test('keeps a declined pilot in the history, without a flight', () async {
        final id = await fullDraw(accept: false);
        final participants = await repository.reFlightParticipantRepository
            .listForReFlight(id);
        final drawn = participants
            .where((p) => p.role == core.ReFlightParticipantRole.drawn)
            .toList();
        await respond(id, drawn[0].contestParticipationId, accepted: false);
        await respond(id, drawn[1].contestParticipationId, accepted: true);
        await respond(id, drawn[2].contestParticipationId, accepted: true);

        await expectRefused(finalize(id), 'size_exception_required');
        final reFlight = await finalize(id, confirm: true);

        expect(reFlight.sizeExceptionConfirmed, isTrue);
        final stored = await repository.reFlightParticipantRepository
            .listForReFlight(id);
        expect(stored, hasLength(4));
        final out = stored.firstWhere(
          (p) => p.contestParticipationId == drawn[0].contestParticipationId,
        );
        expect(out.role, core.ReFlightParticipantRole.excluded);
        expect(out.assignmentId, isNull);
        expect(stored.where((p) => p.assignmentId != null), hasLength(3));
      });

      test('waits for every answer and for two pilots', () async {
        final id = await fullDraw(accept: false);
        await expectRefused(finalize(id, confirm: true), 'responses_pending');

        final alone = core.Id.create();
        await propose(group: 2, id: alone);
        await expectRefused(finalize(alone, confirm: true), 'group_too_small');
      });

      test('can be created with just the right two pilots', () async {
        final id = core.Id.create();
        await propose(id: id, size: 2);
        final drawn = (await drawNext(id)).participant;
        await respond(id, drawn.contestParticipationId, accepted: true);

        await expectRefused(finalize(id), 'size_exception_required');
        final reFlight = await finalize(id, confirm: true);

        expect(reFlight.status, core.ReFlightStatus.readyToFly);
      });

      test(
        'refuses a claimant who was re-flown since the draw began',
        () async {
          final id = await fullDraw();
          final claimant = (await groupOf(1)).first;
          await service.reflyGroup(
            contestId,
            id: core.Id.create(),
            roundId: round.id,
            group: 1,
            awardedParticipationIds: {claimant.contestParticipationId},
            reason: 'Another way',
            actorId: actor,
            metadata: meta(),
          );

          await expectRefused(finalize(id), 'already_re_flown');
        },
      );

      test('the draw ends once the group exists', () async {
        final id = await fullDraw();
        await finalize(id);

        await expectRefused(drawNext(id), 're_flight_not_drawing');
        await expectRefused(
          respond(
            id,
            (await groupOf(2)).first.contestParticipationId,
            accepted: true,
          ),
          're_flight_not_drawing',
        );
        await expectRefused(finalize(id), 're_flight_not_drawing');
      });

      test('finalizes by itself once every flight is official', () async {
        final id = await fullDraw();
        await finalize(id);
        final flights = [
          for (final p
              in await repository.reFlightParticipantRepository.listForReFlight(
                id,
              ))
            p.assignmentId!,
        ];
        for (final flight in flights) {
          await ScoresService(repository).enterOfficialScore(
            contestId,
            flight,
            clientMutationId: 'score-${mutations++}',
            baseScoreRevision: 0,
            components: const {
              'time_flown': 540,
              'launch_height': 200,
              'landing': 'points_50',
            },
            actorId: actor,
            metadata: meta(),
          );
        }

        final reFlight = (await repository.reFlightRepository.findById(id))!;
        expect(reFlight.status, core.ReFlightStatus.finalized);
      });

      test('goes last even when another group was created meanwhile', () async {
        final id = await fullDraw();
        final members = await groupOf(2);
        final other = await service.reflyGroup(
          contestId,
          id: core.Id.create(),
          roundId: round.id,
          group: 2,
          awardedParticipationIds: {members.first.contestParticipationId},
          reason: 'Another group',
          actorId: actor,
          metadata: meta(),
        );

        final reFlight = await finalize(id);

        expect(reFlight.flownGroup, greaterThan(other.flownGroup));
        final groups = await repository.roundGroupRepository.listForRound(
          round.id,
        );
        expect(
          groups.map((g) => g.groupNumber).reduce((a, b) => a > b ? a : b),
          reFlight.flownGroup,
        );
        final flights = await repository.matrixAssignmentRepository
            .listForRevision(round.matrixRevisionId);
        expect(
          flights.where((a) => a.reFlightId == id).map((a) => a.group).toSet(),
          {reFlight.flownGroup},
        );
      });

      test('an undersized group needs its own confirmation', () async {
        final id = core.Id.create();
        await propose(id: id, size: 5, confirm: true);
        final drawn = (await drawNext(id)).participant;
        await respond(id, drawn.contestParticipationId, accepted: true);
        await service.setDrawGroupSize(
          contestId,
          id,
          2,
          actorId: actor,
          metadata: meta(),
        );

        await expectRefused(finalize(id), 'size_exception_required');
        final reFlight = await finalize(id, confirm: true);

        expect(reFlight.sizeExceptionConfirmed, isTrue);
      });

      test(
        'a larger oversize is confirmed again, an unchanged one is not',
        () async {
          final id = core.Id.create();
          await propose(id: id, size: 5, confirm: true);

          await expectRefused(
            service.setDrawGroupSize(
              contestId,
              id,
              6,
              actorId: actor,
              metadata: meta(),
            ),
            'size_exceeds_maximum',
          );
          final same = await service.setDrawGroupSize(
            contestId,
            id,
            5,
            actorId: actor,
            metadata: meta(),
          );
          expect(same.reFlight.sizeExceptionConfirmed, isTrue);
          final smaller = await service.setDrawGroupSize(
            contestId,
            id,
            4,
            actorId: actor,
            metadata: meta(),
          );
          expect(smaller.reFlight.sizeExceptionConfirmed, isFalse);
          await expectRefused(
            service.setDrawGroupSize(
              contestId,
              id,
              5,
              actorId: actor,
              metadata: meta(),
            ),
            'size_exceeds_maximum',
          );
        },
      );

      test('refuses lanes for pilots outside the group', () async {
        await inst.close();
        inst = await Installation.open(backend);
        await SystemDataSeeder(inst.db).seed();
        repository = Repository(inst.db);
        service = ReFlightService(repository);
        await draw(coreOptions: const {'lane_mode': 'Random'});
        final id = await fullDraw();
        final claimant = (await groupOf(1)).first.contestParticipationId;
        final outsider = core.Id.create();

        await expectLater(
          finalize(id, lanes: {outsider: 1}),
          throwsArgumentError,
        );
        await expectLater(
          finalize(id, lanes: {claimant: 5}),
          throwsA(isA<core.ContestStateError>()),
        );
        await expectLater(
          finalize(id, lanes: {claimant: 0}),
          throwsA(isA<core.ContestStateError>()),
        );

        // Nothing was stored by the refused calls.
        expect(
          (await repository.reFlightRepository.findById(id))!.status,
          core.ReFlightStatus.awaitingResponses,
        );
        expect(
          await repository.roundGroupRepository.listForRound(round.id),
          isNot(
            contains(predicate<core.RoundGroup>((g) => g.groupNumber == 3)),
          ),
        );
        final reFlight = await finalize(id, lanes: {claimant: 2});
        expect(reFlight.status, core.ReFlightStatus.readyToFly);
      });

      test('gives pilots lanes when the contest has them', () async {
        await inst.close();
        inst = await Installation.open(backend);
        await SystemDataSeeder(inst.db).seed();
        repository = Repository(inst.db);
        service = ReFlightService(repository);
        await draw(coreOptions: const {'lane_mode': 'Random'});
        final id = await fullDraw();
        final claimant = (await groupOf(1)).first.contestParticipationId;

        await finalize(id, lanes: {claimant: 4});

        final lanes = [
          for (final p
              in await repository.reFlightParticipantRepository.listForReFlight(
                id,
              ))
            (await repository.matrixAssignmentRepository.findById(
              p.assignmentId!,
            ))!.lane,
        ];
        expect(lanes.toSet(), {1, 2, 3, 4});
        final claimantFlight =
            (await repository.matrixAssignmentRepository.listForParticipation(
              claimant,
            )).firstWhere((a) => a.reFlightId == id);
        expect(claimantFlight.lane, 4);
      });
    });

    group('cancelling', () {
      test('a pending draw is undone and its number is kept', () async {
        final id = core.Id.create();
        await propose(id: id);
        await drawNext(id);

        final cancelled = await service.cancel(
          contestId,
          id,
          reason: 'Flown on the day instead',
          actorId: actor,
          metadata: meta(),
        );

        expect(cancelled.status, core.ReFlightStatus.cancelled);
        expect(
          await repository.reFlightParticipantRepository.listForReFlight(id),
          hasLength(2),
        );
        await expectRefused(drawNext(id), 're_flight_not_drawing');
        // The claimant can be awarded again, with the next number and group.
        final again = await propose();
        expect(again.reFlight.sequence, 2);
        expect(again.reFlight.flownGroup, 4);
      });
    });
  });
}

Map<String, Object?> jsonOf(String text) =>
    Map<String, Object?>.from(jsonDecode(text) as Map);

/// Fails the write of the audit event that follows [remaining] others.
class _FailAuditWrite extends QueryInterceptor {
  int? remaining;

  void _check(String statement) {
    final left = remaining;
    if (left == null ||
        !RegExp(
          r'^\s*INSERT( OR \w+)? INTO\s+"?audit_events"?',
          caseSensitive: false,
        ).hasMatch(statement)) {
      return;
    }
    if (left == 0) {
      remaining = null;
      throw StateError('injected audit write failure');
    }
    remaining = left - 1;
  }

  @override
  Future<int> runInsert(QueryExecutor e, String s, List<Object?> a) {
    _check(s);
    return super.runInsert(e, s, a);
  }

  @override
  Future<void> runCustom(QueryExecutor e, String s, List<Object?> a) {
    _check(s);
    return super.runCustom(e, s, a);
  }
}

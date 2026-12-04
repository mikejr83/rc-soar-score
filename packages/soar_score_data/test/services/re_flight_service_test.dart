import 'dart:async';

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
  group('ReFlightService', () {
    late Installation inst;
    late Repository repository;
    late ReFlightService service;
    late core.Id contestId;
    late core.Round round;
    late int big;
    late int small;
    final actor = core.Id.create();
    var mutations = 0;
    final failure = _FailReFlightWrite();

    core.MutationMetadata meta() => core.MutationMetadata(
      clientMutationId: 'reflight-${mutations++}',
      authority: core.Authority.director,
      clientTime: DateTime.utc(2026, 10, 17, 15),
      actorId: actor,
    );

    /// A contest of five pilots in two groups: three fly group 1 and two
    /// fly group 2 (the capacity of a group is three).
    Future<void> draw({
      int pilots = 5,
      int groups = 2,
      Map<String, Object?> coreOptions = const {},
      String prefix = 'setup',
    }) async {
      contestId = await drawnContest(
        repository,
        actor,
        pilots: pilots,
        groupsPerRound: groups,
        coreOptions: coreOptions,
        mutationPrefix: prefix,
      );
      round = (await MatrixService(repository).current(contestId)).rounds
          .firstWhere((r) => r.ordinal == 1);
      // The draw decides which group has the extra pilot.
      final rows = await repository.matrixAssignmentRepository.listLiveForRound(
        round.id,
      );
      big = rows.where((r) => r.group == 1).length == 3 ? 1 : 2;
      small = 3 - big;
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

    Future<core.ScoreEntryResult?> enter(
      core.Id assignmentId, {
      int timeFlown = 540,
    }) => ScoresService(repository)
        .enterOfficialScore(
          contestId,
          assignmentId,
          clientMutationId: 'score-${mutations++}',
          baseScoreRevision: 0,
          components: {
            'time_flown': timeFlown,
            'launch_height': 200,
            'landing': 'points_50',
          },
          actorId: actor,
          metadata: meta(),
        )
        .then<core.ScoreEntryResult?>((r) => r);

    /// Scores the last pilot of [group], so the group has flown and its
    /// pilots can be awarded a re-flight.
    Future<void> fly(int group) async => enter((await groupOf(group)).last.id);

    /// Scores one flight of [reFlight]'s own group, so that it has flown.
    Future<void> flyAgain(core.ReFlight reFlight) async {
      final rows = await repository.matrixAssignmentRepository.listLiveForRound(
        round.id,
      );
      await enter(rows.lastWhere((a) => a.reFlightId == reFlight.id).id);
    }

    Future<void> expectRefused(Future<Object?> call, String code) async {
      await expectLater(
        call,
        throwsA(
          isA<core.ContestStateError>().having((e) => e.code, 'code', code),
        ),
      );
    }

    Future<core.ReFlight> move(
      core.MatrixAssignment source,
      int group, {
      bool allowNotIdeal = false,
      core.Id? id,
    }) => service.moveToGroup(
      contestId,
      id: id ?? core.Id.create(),
      sourceAssignmentIds: [source.id],
      targetGroup: group,
      reason: 'Interference',
      allowNotIdeal: allowNotIdeal,
      actorId: actor,
      metadata: meta(),
    );

    Future<core.ReFlight> refly(
      int group,
      Set<core.Id> awarded, {
      core.Id? id,
    }) => service.reflyGroup(
      contestId,
      id: id ?? core.Id.create(),
      roundId: round.id,
      group: group,
      awardedParticipationIds: awarded,
      reason: 'Re-fly whole group',
      actorId: actor,
      metadata: meta(),
    );

    Future<void> saveJson<T extends core.Synchronizable>(
      T entity,
      Map<String, Object?> changes,
      T Function(Map<String, Object?>) decode,
      Future<Object?> Function(T) save,
    ) async {
      final json = (entity as dynamic).toJson() as Map<String, Object?>;
      await save(decode({...json, ...changes}));
    }

    Future<void> lockScore(core.MatrixAssignment assignment) async {
      final placeholder = (await repository.scorePlaceholderRepository
          .findForAssignment(assignment.id))!;
      await saveJson<core.ScorePlaceholder>(
        placeholder,
        {
          'locked_by': actor.value,
          'locked_at': DateTime.utc(2026, 10, 17, 16).toIso8601String(),
        },
        core.ScorePlaceholder.fromJson,
        (p) => repository.scorePlaceholderRepository.save(p, metadata: meta()),
      );
    }

    setUp(() async {
      failure.armed = false;
      inst = await Installation.open(backend, interceptor: failure);
      await SystemDataSeeder(inst.db).seed();
      repository = Repository(inst.db);
      service = ReFlightService(repository);
      await draw();
    });
    tearDown(() => inst.close());

    group('the source group must have flown', () {
      test('nothing is awarded before the group flies', () async {
        final members = await groupOf(big);
        final before = await repository.matrixAssignmentRepository
            .listLiveForRound(round.id);

        final targets = await service.moveTargets(contestId, members[0].id);
        expect(
          targets.map((t) => t.fit),
          everyElement(ReFlightMoveFit.blocked),
        );
        expect(targets.map((t) => t.code), everyElement('group_not_flown'));
        await expectRefused(move(members[0], small), 'group_not_flown');
        await expectRefused(
          refly(big, {members[0].contestParticipationId}),
          'group_not_flown',
        );

        expect(
          await repository.reFlightRepository.listForContest(contestId),
          isEmpty,
        );
        expect(
          await repository.matrixAssignmentRepository.listLiveForRound(
            round.id,
          ),
          hasLength(before.length),
        );
      });

      test('a full group is offered as not ideal', () async {
        await fly(small);
        final source = (await groupOf(small)).first;

        final targets = await service.moveTargets(contestId, source.id);

        expect(targets[big - 1].fit, ReFlightMoveFit.notIdeal);
        expect(targets[big - 1].code, 'group_full');
      });

      test('refuses a full group unless the director accepts it', () async {
        await fly(small);
        final source = (await groupOf(small)).first;

        await expectRefused(move(source, big), 'group_full');
        final reFlight = await move(source, big, allowNotIdeal: true);

        expect(reFlight.flownGroup, big);
      });

      test('any score of the group shows it flew', () async {
        final members = await groupOf(big);
        await enter(members[1].id);

        final reFlight = await move(members[0], small);

        expect(reFlight.flownGroup, small);
      });

      test('a re-flight of a re-flight waits for that flight', () async {
        final members = await groupOf(big);
        await enter(members[1].id);
        final claimant = members[0].contestParticipationId;
        final first = await refly(big, {claimant});

        await expectRefused(
          refly(first.flownGroup, {claimant}),
          'group_not_flown',
        );
        final flights = await repository.matrixAssignmentRepository
            .listLiveForRound(round.id);
        await enter(
          flights
              .firstWhere(
                (a) =>
                    a.group == first.flownGroup &&
                    a.contestParticipationId == claimant,
              )
              .id,
        );

        final second = await refly(first.flownGroup, {claimant});
        expect(second.previousReflightId, first.id);
      });
    });

    group('move to group', () {
      setUp(() => fly(big));

      test('stores the re-flight, its flight and the audit together', () async {
        final bigRows = await groupOf(big);
        expect((await groupOf(small)).length, 2);
        expect(bigRows.length, 3);
        final source = bigRows.first;
        final id = core.Id.create();

        final reFlight = await move(source, small, id: id);

        expect(reFlight.status, core.ReFlightStatus.readyToFly);
        expect(reFlight.type, core.ReFlightType.moveToGroup);
        expect(reFlight.sequence, 1);
        expect(reFlight.sourceGroup, big);
        expect(reFlight.flownGroup, small);
        expect(reFlight.creditedRoundId, round.id);
        expect(reFlight.groupFinalizedBy, actor);
        expect(reFlight.previousReflightId, isNull);
        expect(await repository.reFlightRepository.findById(id), reFlight);

        final participants = await repository.reFlightParticipantRepository
            .listForReFlight(id);
        expect(participants, hasLength(1));
        expect(participants.single.role, core.ReFlightParticipantRole.awarded);
        expect(
          participants.single.contestParticipationId,
          source.contestParticipationId,
        );

        final flight = (await repository.matrixAssignmentRepository.findById(
          participants.single.assignmentId!,
        ))!;
        expect(flight.assignmentType, core.AssignmentType.reflight);
        expect(flight.sourceAssignmentId, source.id);
        expect(flight.reFlightId, id);
        expect(flight.group, small);
        expect(flight.flightSequence, 2);
        expect(flight.creditedRoundId, round.id);
        expect(flight.reason, 'Interference');
        final placeholder = (await repository.scorePlaceholderRepository
            .findForAssignment(flight.id))!;
        expect(placeholder.state, core.ScorePlaceholderState.notEntered);

        // The original is untouched, and no group was added.
        expect(
          await repository.matrixAssignmentRepository.findById(source.id),
          source,
        );
        final groups = await repository.roundGroupRepository.listForRound(
          round.id,
        );
        expect(groups.map((g) => g.groupNumber), isNot(contains(3)));

        final audits = await repository.auditEventRepository.listForContest(
          contestId,
          action: core.AuditAction.stateTransition,
        );
        final audit = audits.firstWhere((a) => a.entityId == id);
        expect(audit.entityType, 'ReFlight');
        expect(audit.actorId, actor);
        expect(audit.reason, contains('"event":"created"'));
      });

      test('repeating the request stores nothing more', () async {
        final source = (await groupOf(big)).first;
        final id = core.Id.create();
        final first = await move(source, small, id: id);

        final again = await move(source, small, id: id);

        expect(again, first);
        expect(
          await repository.reFlightRepository.listForContest(contestId),
          hasLength(1),
        );
      });

      test('refuses the group the pilot is in and unknown groups', () async {
        final source = (await groupOf(big)).first;

        await expectRefused(move(source, big), 'already_in_group');
        await expectLater(move(source, 3), throwsArgumentError);
      });

      test('refuses a group that has flown', () async {
        final source = (await groupOf(big)).first;
        await enter((await groupOf(small)).first.id);

        await expectRefused(move(source, small), 'group_already_flown');
      });

      test('refuses a blank reason and no claimant', () async {
        final source = (await groupOf(big)).first;

        await expectLater(
          service.moveToGroup(
            contestId,
            id: core.Id.create(),
            sourceAssignmentIds: [source.id],
            targetGroup: 2,
            reason: '  ',
            actorId: actor,
            metadata: meta(),
          ),
          throwsArgumentError,
        );
        await expectLater(
          service.moveToGroup(
            contestId,
            id: core.Id.create(),
            sourceAssignmentIds: const [],
            targetGroup: 2,
            reason: 'x',
            actorId: actor,
            metadata: meta(),
          ),
          throwsArgumentError,
        );
      });

      test('a pilot is re-flown from the latest flight only', () async {
        final source = (await groupOf(big)).first;
        await move(source, small);

        await expectRefused(
          move(source, small, allowNotIdeal: true),
          'already_re_flown',
        );
      });

      test('lists how each group suits the pilot', () async {
        final source = (await groupOf(big)).first;

        final targets = await service.moveTargets(contestId, source.id);

        expect(targets.map((t) => t.group), [1, 2]);
        expect(targets[big - 1].fit, ReFlightMoveFit.blocked);
        expect(targets[big - 1].code, 'already_in_group');
        expect(targets[small - 1].fit, ReFlightMoveFit.open);
        expect(targets[small - 1].pilots, 2);
        expect(targets[small - 1].capacity, 3);
        expect(targets[small - 1].freeLanes, isNull);
      });
    });

    group('a repeated id', () {
      Future<void> expectOneReFlight() async => expect(
        await repository.reFlightRepository.listForContest(contestId),
        hasLength(1),
      );

      test('of a move must ask for the move it stored', () async {
        await fly(big);
        final members = await groupOf(big);
        final source = members.first;
        final id = core.Id.create();
        Future<core.ReFlight> attempt({
          core.Id? assignment,
          int? target,
          Map<core.Id, int> lanes = const {},
          String reason = 'Interference',
          bool acknowledged = false,
        }) => service.moveToGroup(
          contestId,
          id: id,
          sourceAssignmentIds: [assignment ?? source.id],
          targetGroup: target ?? small,
          lanes: lanes,
          reason: reason,
          deviationAcknowledged: acknowledged,
          actorId: actor,
          metadata: meta(),
        );
        final stored = await attempt();

        for (final retry in [
          () => attempt(assignment: members[1].id),
          () => attempt(target: big),
          () => attempt(lanes: {source.id: 1}),
          () => attempt(reason: 'Timer failure'),
          () => attempt(acknowledged: true),
          () => refly(big, {source.contestParticipationId}, id: id),
        ]) {
          await expectRefused(retry(), 'already_created');
        }
        expect((await attempt(reason: ' Interference ')).id, stored.id);
        await expectOneReFlight();
      });

      test('of a whole group must ask for the group it stored', () async {
        await fly(big);
        final members = await groupOf(big);
        final claimant = members.first.contestParticipationId;
        final other = members[1].contestParticipationId;
        final id = core.Id.create();
        Future<core.ReFlight> attempt({
          core.Id? roundId,
          int? group,
          Set<core.Id>? awarded,
          String reason = 'Re-fly whole group',
          bool acknowledged = false,
        }) => service.reflyGroup(
          contestId,
          id: id,
          roundId: roundId ?? round.id,
          group: group ?? big,
          awardedParticipationIds: awarded ?? {claimant},
          reason: reason,
          deviationAcknowledged: acknowledged,
          actorId: actor,
          metadata: meta(),
        );
        final stored = await attempt();

        for (final retry in [
          () => attempt(awarded: {claimant, other}),
          () => attempt(awarded: {other}),
          () => attempt(group: small),
          () => attempt(roundId: core.Id.create()),
          () => attempt(reason: 'Timer failure'),
          () => attempt(acknowledged: true),
          () => move(members.first, small, id: id),
        ]) {
          await expectRefused(retry(), 'already_created');
        }
        expect((await attempt()).id, stored.id);
        await expectOneReFlight();
      });
    });

    group('re-fly the whole group', () {
      setUp(() => fly(big));

      test('creates a group of its own with every pilot', () async {
        final members = await groupOf(big);
        final claimant = members.first;

        final reFlight = await refly(big, {claimant.contestParticipationId});

        expect(reFlight.type, core.ReFlightType.reflyEntireGroup);
        expect(reFlight.status, core.ReFlightStatus.readyToFly);
        expect(reFlight.sourceGroup, big);
        expect(reFlight.sequence, 1);
        expect(reFlight.flownGroup, 3);
        final participants = await repository.reFlightParticipantRepository
            .listForReFlight(reFlight.id);
        expect(participants, hasLength(3));
        expect(
          participants
              .where((p) => p.role == core.ReFlightParticipantRole.awarded)
              .map((p) => p.contestParticipationId),
          [claimant.contestParticipationId],
        );
        expect(
          participants
              .where((p) => p.role == core.ReFlightParticipantRole.groupMember)
              .length,
          2,
        );
        final flights = await repository.matrixAssignmentRepository
            .listLiveForRound(round.id);
        final reFlown = flights
            .where((a) => a.reFlightId == reFlight.id)
            .toList();
        expect(reFlown, hasLength(3));
        expect(reFlown.every((a) => a.group == 3), isTrue);
        expect(
          reFlown.map((a) => a.sourceAssignmentId),
          unorderedEquals(members.map((m) => m.id)),
        );
        for (final flight in reFlown) {
          expect(
            await repository.scorePlaceholderRepository.findForAssignment(
              flight.id,
            ),
            isNotNull,
          );
        }
        final groups = await repository.roundGroupRepository.listForRound(
          round.id,
        );
        expect(groups.map((g) => g.groupNumber), contains(3));
      });

      test('a re-flown group is re-flown from its re-flight group', () async {
        final members = await groupOf(big);
        final first = await refly(big, {members[0].contestParticipationId});
        await flyAgain(first);

        await expectRefused(
          refly(big, {members[1].contestParticipationId}),
          'already_re_flown',
        );
        final second = await refly(3, {members[1].contestParticipationId});

        expect(second.sequence, 2);
        expect(second.previousReflightId, first.id);
        expect(first.flownGroup, 3);
        expect(second.flownGroup, 4);
      });

      test('a re-flight of a re-flight follows its predecessor', () async {
        final members = await groupOf(big);
        final first = await refly(big, {members[0].contestParticipationId});
        await flyAgain(first);

        final second = await refly(3, {members[0].contestParticipationId});

        expect(second.previousReflightId, first.id);
        expect(second.sourceGroup, big);
        expect(second.sequence, 2);
        expect(second.flownGroup, 4);
        final flights = await repository.matrixAssignmentRepository
            .listForParticipation(members[0].contestParticipationId);
        expect(
          flights
              .where((a) => a.creditedRoundId == round.id)
              .map((a) => a.flightSequence)
              .toList()
            ..sort(),
          [1, 2, 3],
        );
        final order = ReFlightPlacement.groupOrder(
          round,
          await repository.reFlightRepository.listForContest(contestId),
        );
        expect(order, big == 1 ? [1, 3, 4, 2] : [1, 2, 3, 4]);
      });

      test('leaves out a pilot who retired', () async {
        final members = await groupOf(big);
        final retiring = (await repository.contestParticipationRepository
            .findById(members[2].contestParticipationId))!;
        await saveJson<core.ContestParticipation>(
          retiring,
          {'retired_at_round': 1},
          core.ContestParticipation.fromJson,
          (p) => repository.contestParticipationRepository.save(
            p,
            metadata: meta(),
          ),
        );

        final reFlight = await refly(big, {members[0].contestParticipationId});

        expect(
          await repository.reFlightParticipantRepository.listForReFlight(
            reFlight.id,
          ),
          hasLength(2),
        );
      });

      test('refuses a claimant who does not fly the group', () async {
        final other = (await groupOf(small)).first;

        await expectRefused(
          refly(big, {other.contestParticipationId}),
          'not_in_group',
        );
      });

      test('allows an official score that is not locked', () async {
        final members = await groupOf(big);
        await enter(members[0].id);

        final reFlight = await refly(big, {members[0].contestParticipationId});

        expect(reFlight.status, core.ReFlightStatus.readyToFly);
      });
    });

    group('locks', () {
      setUp(() => fly(big));

      test('a locked score of the claimant', () async {
        final members = await groupOf(big);
        await lockScore(members[0]);

        await expectRefused(
          refly(big, {members[0].contestParticipationId}),
          'score_locked',
        );
        await expectRefused(move(members[0], small), 'score_locked');
        final targets = await service.moveTargets(contestId, members[0].id);
        expect(
          targets.map((t) => t.fit),
          everyElement(ReFlightMoveFit.blocked),
        );
        expect(targets.map((t) => t.code), everyElement('score_locked'));
      });

      test('a locked group', () async {
        final members = await groupOf(big);
        final groups = await repository.roundGroupRepository.listForRound(
          round.id,
        );
        for (final number in [1, 2]) {
          final group = groups.firstWhere((g) => g.groupNumber == number);
          await saveJson<core.RoundGroup>(
            group,
            {
              'status': 'Locked',
              'locked_by': actor.value,
              'locked_at': DateTime.utc(2026, 10, 17, 16).toIso8601String(),
            },
            core.RoundGroup.fromJson,
            (g) => repository.roundGroupRepository.save(g, metadata: meta()),
          );
        }

        await expectRefused(
          refly(big, {members[0].contestParticipationId}),
          'group_locked',
        );
        await expectRefused(move(members[0], small), 'group_locked');
        final targets = await service.moveTargets(contestId, members[0].id);
        expect(
          targets.map((t) => t.fit),
          everyElement(ReFlightMoveFit.blocked),
        );
        expect(targets.map((t) => t.code), everyElement('group_locked'));
      });

      test('a locked round', () async {
        final members = await groupOf(big);
        await saveJson<core.Round>(
          round,
          {'status': 'Locked'},
          core.Round.fromJson,
          (r) => repository.roundRepository.save(r, metadata: meta()),
        );

        await expectRefused(
          refly(big, {members[0].contestParticipationId}),
          'round_locked',
        );
      });

      test('a locked or completed contest', () async {
        final members = await groupOf(big);
        final contest = (await repository.contestRepository.findById(
          contestId,
        ))!;
        await saveJson<core.Contest>(
          contest,
          {'admin_lock': 'Locked'},
          core.Contest.fromJson,
          (c) => repository.contestRepository.save(c, metadata: meta()),
        );
        await expectRefused(
          refly(big, {members[0].contestParticipationId}),
          'contest_locked',
        );

        final locked = (await repository.contestRepository.findById(
          contestId,
        ))!;
        await saveJson<core.Contest>(
          locked,
          {'admin_lock': 'Unlocked', 'lifecycle_state': 'Completed'},
          core.Contest.fromJson,
          (c) => repository.contestRepository.save(c, metadata: meta()),
        );
        await expectRefused(
          refly(big, {members[0].contestParticipationId}),
          'contest_completed',
        );
      });
    });

    group('cancel', () {
      setUp(() => fly(big));

      test('is an undo: the originals count again', () async {
        final members = await groupOf(big);
        final claimant = members.first;
        final first = await move(claimant, small);
        await expectRefused(
          move(claimant, small, allowNotIdeal: true),
          'already_re_flown',
        );

        final cancelled = await service.cancel(
          contestId,
          first.id,
          reason: 'Entered by mistake',
          actorId: actor,
          metadata: meta(),
        );

        expect(cancelled.status, core.ReFlightStatus.cancelled);
        expect(cancelled.cancelledBy, actor);
        expect(cancelled.cancelReason, 'Entered by mistake');
        // The rows stay.
        expect(
          await repository.reFlightParticipantRepository.listForReFlight(
            first.id,
          ),
          hasLength(1),
        );
        final audits = await repository.auditEventRepository.listForContest(
          contestId,
          action: core.AuditAction.stateTransition,
        );
        expect(
          audits.where(
            (a) => a.entityId == first.id && a.reason!.contains('cancelled'),
          ),
          hasLength(1),
        );

        // The same flight can be re-flown again, and numbering goes on.
        final again = await refly(big, {claimant.contestParticipationId});
        expect(again.sequence, 2);
        expect(again.flownGroup, 3);
        // The pilot's next flight sequence ignores the cancelled flight.
        final flight =
            (await repository.matrixAssignmentRepository.listForParticipation(
              claimant.contestParticipationId,
            )).firstWhere((a) => a.reFlightId == again.id);
        expect(flight.flightSequence, 2);
        // Repeating the cancel changes nothing.
        expect(
          await service.cancel(
            contestId,
            first.id,
            reason: 'again',
            actorId: actor,
            metadata: meta(),
          ),
          cancelled,
        );
      });

      test('a cancelled group is not listed', () async {
        final members = await groupOf(big);
        final reFlight = await refly(big, {members[0].contestParticipationId});
        await service.cancel(
          contestId,
          reFlight.id,
          reason: 'Mistake',
          actorId: actor,
          metadata: meta(),
        );

        final order = ReFlightPlacement.groupOrder(
          round,
          await repository.reFlightRepository.listForContest(contestId),
        );

        expect(order, [1, 2]);
      });

      test('after scores it needs an authorized correction', () async {
        final members = await groupOf(big);
        final reFlight = await refly(big, {members[0].contestParticipationId});
        final flight =
            (await repository.matrixAssignmentRepository.listLiveForRound(
              round.id,
            )).firstWhere((a) => a.reFlightId == reFlight.id);
        await enter(flight.id);

        await expectRefused(
          service.cancel(
            contestId,
            reFlight.id,
            reason: 'Mistake',
            actorId: actor,
            metadata: meta(),
          ),
          'has_scores',
        );
        final cancelled = await service.cancel(
          contestId,
          reFlight.id,
          reason: 'Mistake',
          authorizedCorrection: true,
          actorId: actor,
          metadata: meta(),
        );
        expect(cancelled.isCancelled, isTrue);
      });

      test('is refused while a later re-flight follows', () async {
        final members = await groupOf(big);
        final first = await refly(big, {members[0].contestParticipationId});
        await flyAgain(first);
        await refly(3, {members[0].contestParticipationId});

        await expectRefused(
          service.cancel(
            contestId,
            first.id,
            reason: 'Mistake',
            actorId: actor,
            metadata: meta(),
          ),
          'has_follow_up',
        );
      });

      test('refuses an unknown re-flight and a blank reason', () async {
        await expectLater(
          service.cancel(
            contestId,
            core.Id.create(),
            reason: 'x',
            actorId: actor,
            metadata: meta(),
          ),
          throwsA(isA<core.EntityNotFoundError>()),
        );
        await expectLater(
          service.cancel(
            contestId,
            core.Id.create(),
            reason: ' ',
            actorId: actor,
            metadata: meta(),
          ),
          throwsArgumentError,
        );
      });
    });

    group('review follow-ups', () {
      setUp(() => fly(big));

      test(
        'a cancelled re-flight leaves the results and the live flights',
        () async {
          final members = await groupOf(big);
          final claimant = members.first;
          await enter(claimant.id, timeFlown: 300);
          await enter(members[1].id);
          final reFlight = await refly(big, {claimant.contestParticipationId});
          final flight =
              (await repository.matrixAssignmentRepository.listLiveForRound(
                round.id,
              )).firstWhere(
                (a) =>
                    a.reFlightId == reFlight.id &&
                    a.contestParticipationId == claimant.contestParticipationId,
              );
          await enter(flight.id, timeFlown: 590);
          final results = ResultsService(repository);
          double total(core.ContestResults r) => r.standings
              .firstWhere(
                (s) =>
                    s.contestParticipationId == claimant.contestParticipationId,
              )
              .rawTotal;
          final withReFlight = total(await results.recalculate(contestId));
          expect(withReFlight, 1000);

          await service.cancel(
            contestId,
            reFlight.id,
            reason: 'Mistake',
            authorizedCorrection: true,
            actorId: actor,
            metadata: meta(),
          );

          final after = total(await results.read(contestId));
          expect(after, lessThan(1000));
          expect(
            (await repository.matrixAssignmentRepository.listLiveForRound(
              round.id,
            )).where((a) => a.reFlightId == reFlight.id),
            isEmpty,
          );
          // History stays stored.
          expect(
            await repository.matrixAssignmentRepository.findById(flight.id),
            isNotNull,
          );
        },
      );

      test(
        'a move into an existing group adds no group to the order',
        () async {
          final source = (await groupOf(big)).first;
          await move(source, small);

          final order = ReFlightPlacement.groupOrder(
            round,
            await repository.reFlightRepository.listForContest(contestId),
          );

          expect(order, [1, 2]);
        },
      );

      test('claimants from different re-flights are refused', () async {
        final members = await groupOf(big);
        await move(members[0], small);
        await move(members[1], small, allowNotIdeal: true);
        final flights =
            (await repository.matrixAssignmentRepository.listLiveForRound(
              round.id,
            )).where((a) => a.reFlightId != null).toList();

        await expectRefused(
          service.moveToGroup(
            contestId,
            id: core.Id.create(),
            sourceAssignmentIds: [for (final f in flights) f.id],
            targetGroup: big,
            reason: 'Both again',
            allowNotIdeal: true,
            actorId: actor,
            metadata: meta(),
          ),
          'mixed_re_flights',
        );
      });

      // Two connections, as two server instances: the late add starts while
      // the re-flight holds the contest gate and finishes after it committed.
      test(
        'a late add on another connection cannot take a re-flight lane',
        () async {
          await draw(coreOptions: {'lane_mode': 'Random'}, prefix: 'race');
          await fly(big);
          final taken = (await groupOf(small)).map((a) => a.lane).toSet();
          final free = [1, 2, 3].firstWhere((l) => !taken.contains(l));
          final profile = await ParticipantsService(repository).create(
            actor,
            core.Id.create(),
            const ParticipantDetails(firstName: 'Late', lastName: 'Pilot'),
            metadata: meta(),
          );
          final late = await ParticipationsService(repository).add(
            contestId,
            actor,
            id: core.Id.create(),
            participantProfileId: profile.id,
            metadata: meta(),
          );
          final source = (await groupOf(big)).first;
          final peer = await inst.reopen();
          addTearDown(peer.db.close);
          Future<Object?>? lateAdd;

          await repository.officialScoreRepository.withContestGate(
            contestId,
            () async {
              lateAdd = LateAddService(Repository(peer.db))
                  .add(
                    contestId,
                    id: core.Id.create(),
                    participationId: late.id,
                    scheduledRoundId: round.id,
                    group: small,
                    lane: free,
                    reason: 'Arrived late',
                    actorId: actor,
                    metadata: meta(),
                  )
                  .then<Object?>((_) => null, onError: (Object e) => e);
              await Future<void>.delayed(const Duration(milliseconds: 500));
              await service.moveToGroup(
                contestId,
                id: core.Id.create(),
                sourceAssignmentIds: [source.id],
                targetGroup: small,
                lanes: {source.id: free},
                reason: 'Interference',
                actorId: actor,
                metadata: meta(),
              );
            },
          );

          final outcome = await lateAdd;
          expect(outcome, isA<core.ContestStateError>());
          expect(
            (outcome as core.ContestStateError).code,
            anyOf('lane_taken', 'group_full'),
          );
          final live = await repository.matrixAssignmentRepository
              .listLiveForRound(round.id);
          expect(
            live.where((a) => a.group == small && a.lane == free),
            hasLength(1),
          );
        },
        skip: backend == Backend.postgres
            ? null
            : 'needs a second connection to the same database',
      );

      test('a cancelled move gives its lane back', () async {
        await draw(coreOptions: {'lane_mode': 'Random'}, prefix: 'lanes');
        await fly(big);
        final target = await groupOf(small);
        final taken = target.map((a) => a.lane).toSet();
        final free = [1, 2, 3].firstWhere((l) => !taken.contains(l));
        final members = await groupOf(big);
        Future<core.ReFlight> moveInto(core.MatrixAssignment source) =>
            service.moveToGroup(
              contestId,
              id: core.Id.create(),
              sourceAssignmentIds: [source.id],
              targetGroup: small,
              lanes: {source.id: free},
              reason: 'Interference',
              actorId: actor,
              metadata: meta(),
            );

        Future<ReFlightMoveTarget> offered() async =>
            (await service.moveTargets(contestId, members[1].id))[small - 1];

        expect((await offered()).freeLanes, [free]);
        final first = await moveInto(members[0]);
        await expectRefused(moveInto(members[1]), 'lane_taken');
        final none = await offered();
        expect(none.fit, ReFlightMoveFit.blocked);
        expect(none.code, 'lane_taken');
        expect(none.freeLanes, isEmpty);
        await service.cancel(
          contestId,
          first.id,
          reason: 'Mistake',
          actorId: actor,
          metadata: meta(),
        );
        expect((await offered()).freeLanes, [free]);
        final second = await moveInto(members[1]);

        expect(second.flownGroup, small);
        // The cancelled flight stays stored.
        expect(
          await repository.reFlightParticipantRepository.listForReFlight(
            first.id,
          ),
          hasLength(1),
        );
      });

      test(
        'a re-flight id that is already stored is not stored twice',
        () async {
          final source = (await groupOf(big)).first;
          final first = await move(source, small);
          final twin = core.FinalizedReFlight(
            reFlight: first,
            participants: const [],
            assignments: const [],
            placeholders: const [],
          );

          await expectLater(
            repository.reFlightRepository.appendFinalized(
              twin,
              metadata: meta(),
              audit: core.AuditEvent(
                id: core.Id.create(),
                entityType: 'ReFlight',
                entityId: first.id,
                contestId: contestId,
                action: core.AuditAction.stateTransition,
                authority: core.Authority.director,
                serverTimestamp: DateTime.utc(2026, 10, 17, 15),
              ),
            ),
            throwsA(isA<core.AlreadyStoredError>()),
          );
          expect(await repository.reFlightRepository.findById(first.id), first);
        },
      );
    });

    group('finalization recovery', () {
      setUp(() => fly(big));

      Future<(core.ReFlight, List<core.MatrixAssignment>)>
      readyReFlight() async {
        final members = await groupOf(big);
        final reFlight = await refly(big, {members[0].contestParticipationId});
        final flights =
            (await repository.matrixAssignmentRepository.listLiveForRound(
              round.id,
            )).where((a) => a.reFlightId == reFlight.id).toList();
        return (reFlight, flights);
      }

      Future<core.ReFlight> stored(core.ReFlight r) async =>
          (await repository.reFlightRepository.findById(r.id))!;

      Future<int> finalizedAudits(core.ReFlight r) async =>
          (await repository.auditEventRepository.listForContest(
                contestId,
                action: core.AuditAction.stateTransition,
              ))
              .where(
                (a) => a.entityId == r.id && a.reason!.contains('finalized'),
              )
              .length;

      Future<core.ScoreEntryResult?> enterLast(
        core.Id assignmentId,
        String clientMutationId,
      ) => ScoresService(repository)
          .enterOfficialScore(
            contestId,
            assignmentId,
            clientMutationId: clientMutationId,
            baseScoreRevision: 0,
            components: {
              'time_flown': 540,
              'launch_height': 200,
              'landing': 'points_50',
            },
            actorId: actor,
            metadata: core.MutationMetadata(
              clientMutationId: clientMutationId,
              authority: core.Authority.director,
              clientTime: DateTime.utc(2026, 10, 17, 15),
              actorId: actor,
            ),
          )
          .then<core.ScoreEntryResult?>((r) => r);

      test('repeating the last single entry finalizes the re-flight', () async {
        final (reFlight, flights) = await readyReFlight();
        for (final flight in flights.take(flights.length - 1)) {
          await enter(flight.id);
        }
        failure.armed = true;
        await enterLast(flights.last.id, 'last-entry');
        expect(failure.armed, isFalse, reason: 'the failure was injected');
        expect((await stored(reFlight)).status, core.ReFlightStatus.readyToFly);
        final placeholder = (await repository.scorePlaceholderRepository
            .findForAssignment(flights.last.id))!;
        expect(placeholder.state, core.ScorePlaceholderState.official);

        await enterLast(flights.last.id, 'last-entry');

        expect((await stored(reFlight)).status, core.ReFlightStatus.finalized);
        expect(await finalizedAudits(reFlight), 1);
        await enterLast(flights.last.id, 'last-entry');
        expect(await finalizedAudits(reFlight), 1);
      });

      test('repeating the last bulk entry finalizes the re-flight', () async {
        final (reFlight, flights) = await readyReFlight();
        for (final flight in flights.take(flights.length - 1)) {
          await enter(flight.id);
        }
        Future<List<core.BulkScoreOutcome>> bulk() =>
            ScoresService(repository).enterOfficialScores(
              contestId,
              [
                core.BulkScoreEntry(
                  assignmentId: flights.last.id,
                  clientMutationId: 'last-bulk',
                  baseScoreRevision: 0,
                  components: const {
                    'time_flown': 540,
                    'launch_height': 200,
                    'landing': 'points_50',
                  },
                ),
              ],
              actorId: actor,
              metadata: meta(),
            );
        failure.armed = true;
        expect((await bulk()).single.isSaved, isTrue);
        expect((await stored(reFlight)).status, core.ReFlightStatus.readyToFly);

        expect((await bulk()).single.isSaved, isTrue);

        expect((await stored(reFlight)).status, core.ReFlightStatus.finalized);
        expect(await finalizedAudits(reFlight), 1);
        await bulk();
        expect(await finalizedAudits(reFlight), 1);
      });

      test('an automatic run with nothing to accept finalizes it', () async {
        final (reFlight, flights) = await readyReFlight();
        for (final flight in flights.take(flights.length - 1)) {
          await enter(flight.id);
        }
        failure.armed = true;
        await enterLast(flights.last.id, 'last-entry');
        expect((await stored(reFlight)).status, core.ReFlightStatus.readyToFly);

        final run = await ScoresService(repository)
            .officializeAndRecalculate(contestId);

        expect(run.changedScores, isFalse);
        expect((await stored(reFlight)).status, core.ReFlightStatus.finalized);
        expect(await finalizedAudits(reFlight), 1);
      });
    });

    group('finalization', () {
      setUp(() => fly(big));

      test('happens once every flight has an official score', () async {
        final members = await groupOf(big);
        final reFlight = await refly(big, {members[0].contestParticipationId});
        final flights =
            (await repository.matrixAssignmentRepository.listLiveForRound(
              round.id,
            )).where((a) => a.reFlightId == reFlight.id).toList();
        Future<core.ReFlight> stored() async =>
            (await repository.reFlightRepository.findById(reFlight.id))!;

        for (final flight in flights.take(2)) {
          await enter(flight.id);
        }
        expect((await stored()).status, core.ReFlightStatus.readyToFly);
        expect(
          await service.finalizeCompleted(
            contestId,
            actorId: actor,
            metadata: meta(),
          ),
          isEmpty,
        );

        // The last official score finalizes it, with no further call.
        await enter(flights.last.id);
        final done = await stored();
        expect(done.status, core.ReFlightStatus.finalized);
        expect(done.finalizedBy, actor);
        expect(
          await service.finalizeCompleted(
            contestId,
            actorId: actor,
            metadata: meta(),
          ),
          isEmpty,
        );
        final audits = await repository.auditEventRepository.listForContest(
          contestId,
          action: core.AuditAction.stateTransition,
        );
        expect(
          audits.where(
            (a) => a.entityId == reFlight.id && a.reason!.contains('finalized'),
          ),
          hasLength(1),
        );
        await expectRefused(
          service.cancel(
            contestId,
            reFlight.id,
            reason: 'Too late',
            authorizedCorrection: true,
            actorId: actor,
            metadata: meta(),
          ),
          're_flight_finalized',
        );
      });

      test('a cancelled re-flight takes no score', () async {
        final members = await groupOf(big);
        final reFlight = await refly(big, {members[0].contestParticipationId});
        final flight =
            (await repository.matrixAssignmentRepository.listLiveForRound(
              round.id,
            )).firstWhere((a) => a.reFlightId == reFlight.id);
        await service.cancel(
          contestId,
          reFlight.id,
          reason: 'Mistake',
          actorId: actor,
          metadata: meta(),
        );

        await expectRefused(enter(flight.id), 're_flight_cancelled');
      });
    });

    test(
      'two re-flights cannot take the same source group and number',
      () async {
        await fly(big);
        final members = await groupOf(big);
        final first = await refly(big, {members[0].contestParticipationId});
        final twin = core.ReFlight.fromJson({
          ...first.toJson(),
          'id': core.Id.create().value,
          'revision': 0,
        });

        await expectRefused(
          repository.reFlightRepository.appendFinalized(
            core.FinalizedReFlight(
              reFlight: twin,
              participants: const [],
              assignments: const [],
              placeholders: const [],
            ),
            metadata: meta(),
            audit: core.AuditEvent(
              id: core.Id.create(),
              entityType: 'ReFlight',
              entityId: twin.id,
              contestId: contestId,
              action: core.AuditAction.stateTransition,
              authority: core.Authority.director,
              serverTimestamp: DateTime.utc(2026, 10, 17, 15),
            ),
          ),
          're_flight_conflict',
        );
        expect(await repository.reFlightRepository.findById(twin.id), isNull);
      },
    );
  });
}

/// Fails the next write to the `re_flights` table once [armed].
class _FailReFlightWrite extends QueryInterceptor {
  bool armed = false;

  void _check(String statement) {
    if (armed &&
        RegExp(
          r'^\s*(INSERT INTO|UPDATE)\s+"?re_flights"?\b',
          caseSensitive: false,
        ).hasMatch(statement)) {
      armed = false;
      throw StateError('injected re-flight write failure');
    }
  }

  @override
  Future<int> runInsert(QueryExecutor e, String s, List<Object?> a) {
    _check(s);
    return super.runInsert(e, s, a);
  }

  @override
  Future<int> runUpdate(QueryExecutor e, String s, List<Object?> a) {
    _check(s);
    return super.runUpdate(e, s, a);
  }

  @override
  Future<void> runCustom(QueryExecutor e, String s, List<Object?> a) {
    _check(s);
    return super.runCustom(e, s, a);
  }
}

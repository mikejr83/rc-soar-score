import 'dart:async';

import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../../support/acceptor_harness.dart';
import '../../support/backends.dart';
import '../../support/drawn_contest.dart';
import '../../support/fixtures.dart';

void main() => forEachBackend(_tests);

/// The director's read path and acknowledgement of the silent records the
/// acceptor keeps when an official score beats a participant's (#1128).
void _tests(Backend backend) {
  late AcceptorHarness harness;
  late core.Id contestId;
  late core.ContestScopeKey scope;
  late core.Id slot;

  setUp(() async {
    harness = await AcceptorHarness.open(backend);
    contestId = await harness.drawContestOnClient();
    scope = core.ContestScopeKey(contestId);
    await harness.uploadAll(contestId);
    final matrix = await MatrixService(harness.clientRepository)
        .current(contestId);
    final first = matrix.rounds.firstWhere((round) => round.ordinal == 1);
    slot = matrix.assignments
        .firstWhere((assignment) => assignment.scheduledRoundId == first.id)
        .id;
    await ScoresService(harness.clientRepository).enterOfficialScore(
      contestId,
      slot,
      clientMutationId: 'entry-1',
      baseScoreRevision: 0,
      components: const {
        'time_flown': 540,
        'launch_height': 200,
        'landing': 'points_50',
      },
      actorId: harness.account,
      metadata: core.MutationMetadata(
        clientMutationId: 'entry-1',
        authority: core.Authority.director,
        clientTime: DateTime.utc(2026, 10, 14),
        actorId: harness.account,
      ),
    );
    await harness.exchange(scope, mutations: await harness.outbox(scope));
    final placeholder =
        (await harness.server.stores.of('ScorePlaceholder').all())
            .cast<core.ScorePlaceholder>()
            .firstWhere((p) => p.assignmentId == slot);
    final json = placeholder.toJson();
    await harness.serverRepository.syncAcceptorStore.transaction((tx) async {
      final next = {
        ...json,
        'revision': placeholder.revision + 1,
        'state': 'Submitted',
      };
      await tx.writeEntity('ScorePlaceholder', next);
      final sequence = await tx.highestSequence(scope) + 1;
      await tx.recordMutation(
        core.MutationRecord(
          id: core.Id.create(),
          contestId: contestId,
          sequence: sequence,
          entityType: 'ScorePlaceholder',
          entityId: placeholder.id,
          clientMutationId: 'participant-1',
          authority: core.Authority.participant,
          clientTime: DateTime.utc(2026, 10, 14, 9),
          serverAcceptanceTime: DateTime.utc(2026, 10, 14, 9),
          payload: MutationPayload.save(next).toJson(),
          outcome: core.MutationOutcome.accepted,
        ),
      );
    });
    await harness.exchange(
      scope,
      mutations: [
        harness.save('ScorePlaceholder', {
          ...json,
          'state': 'Official',
          'score_revision': 2,
        }, base: placeholder.revision),
      ],
    );
  });
  tearDown(() => harness.close());

  Future<List<core.AuditEvent>> audits() async =>
      (await harness.server.stores.of('AuditEvent').all())
          .cast<core.AuditEvent>();

  test('the kept submission is listed as pending with both sides', () async {
    final list = await harness.service.submissionConflicts(
      accountId: harness.account,
      contestId: contestId,
    );

    final conflict = list.single;
    expect(conflict.record.isAcknowledged, isFalse);
    expect(conflict.record.reasonCode, 'director_over_participant');
    expect(conflict.assignmentId, slot);
    expect(conflict.round, 1);
    expect(conflict.accepted.authority, core.Authority.director);
    expect(conflict.competing.authority, core.Authority.participant);
    expect(conflict.competing.at, DateTime.utc(2026, 10, 14, 9));
    expect(conflict.pilotName, isNotEmpty);
    expect(conflict.competing.actorName, conflict.pilotName);
  });

  test('acknowledging keeps the record, streams it and audits once', () async {
    final id = (await harness.service.submissionConflicts(
      accountId: harness.account,
      contestId: contestId,
    )).single.record.id;
    final before = await harness.serverRepository.syncAcceptorStore.transaction(
      (tx) => tx.highestSequence(scope),
    );
    final auditsBefore = (await audits()).length;

    final done = await harness.service.acknowledgeConflict(
      accountId: harness.account,
      contestId: contestId,
      conflictId: id,
    );

    expect(done.isAcknowledged, isTrue);
    expect(done.acknowledgedBy, harness.account);
    expect(done.requiresAction, isFalse);
    final stored = await harness.serverRepository.syncAcceptorStore.transaction(
      (tx) => tx.findConflict(id),
    );
    expect(stored!.acknowledgedAt, done.acknowledgedAt);
    expect(stored.competingPayload, isNotNull);
    final after = await harness.serverRepository.syncAcceptorStore.transaction(
      (tx) => tx.highestSequence(scope),
    );
    expect(after, before + 1);
    final events = await audits();
    expect(events.length, auditsBefore + 1);
    final event = events.firstWhere(
      (e) => e.reason?.startsWith('acknowledge:') ?? false,
    );
    expect(event.action, core.AuditAction.conflictRejected);
    expect(event.actorId, harness.account);

    // Repeating changes and audits nothing more.
    final again = await harness.service.acknowledgeConflict(
      accountId: harness.account,
      contestId: contestId,
      conflictId: id,
    );
    expect(again.acknowledgedAt, done.acknowledgedAt);
    expect(
      await harness.serverRepository.syncAcceptorStore.transaction(
        (tx) => tx.highestSequence(scope),
      ),
      after,
    );
    expect((await audits()).length, auditsBefore + 1);

    expect(
      await harness.service.submissionConflicts(
        accountId: harness.account,
        contestId: contestId,
        pendingOnly: true,
      ),
      isEmpty,
    );
    expect(
      (await harness.service.submissionConflicts(
        accountId: harness.account,
        contestId: contestId,
      )).single.record.isAcknowledged,
      isTrue,
    );
  });

  test('only the contest director reads or acknowledges', () async {
    final id = (await harness.service.submissionConflicts(
      accountId: harness.account,
      contestId: contestId,
    )).single.record.id;
    final stranger = core.Id.create();

    await expectLater(
      harness.service.submissionConflicts(
        accountId: stranger,
        contestId: contestId,
      ),
      throwsA(isA<core.ForbiddenError>()),
    );
    await expectLater(
      harness.service.acknowledgeConflict(
        accountId: stranger,
        contestId: contestId,
        conflictId: id,
      ),
      throwsA(isA<core.ForbiddenError>()),
    );
  });

  test('an unknown record or another contest\'s is not found', () async {
    final id = (await harness.service.submissionConflicts(
      accountId: harness.account,
      contestId: contestId,
    )).single.record.id;

    await expectLater(
      harness.service.acknowledgeConflict(
        accountId: harness.account,
        contestId: contestId,
        conflictId: core.Id.create(),
      ),
      throwsA(isA<core.EntityNotFoundError>()),
    );
    await expectLater(
      harness.service.acknowledgeConflict(
        accountId: harness.account,
        contestId: core.Id.create(),
        conflictId: id,
      ),
      throwsA(anything),
    );
  });

  test('a conflict that needs a decision is not acknowledged', () async {
    final pending = core.ConflictRecord(
      id: core.Id.create(),
      contestId: contestId,
      entityType: 'Contest',
      entityId: contestId,
      competingMutationId: core.Id.create(),
      reasonCode: 'stale_base',
      createdAt: DateTime.utc(2026, 10, 14),
    );
    await harness.serverRepository.syncAcceptorStore.transaction(
      (tx) => tx.saveConflict(pending),
    );

    await expectLater(
      harness.service.acknowledgeConflict(
        accountId: harness.account,
        contestId: contestId,
        conflictId: pending.id,
      ),
      throwsA(
        isA<core.ContestStateError>().having(
          (e) => e.code,
          'code',
          'not_acknowledgeable',
        ),
      ),
    );
  });

  group('an official score that replaced one of another id', () {
    final scoreA = core.Id.create(); // the participant's, replaced
    final scoreB = core.Id.create(); // the director's, which stands
    final participantActor = core.Id.create();
    final directorActor = core.Id.create();
    final mutationA = core.Id.create();
    final mutationB = core.Id.create();

    core.MutationRecord record(
      core.Id id,
      core.Id entityId,
      core.Authority authority,
      core.Id actor,
      DateTime at, {
      core.Id? contest,
      required int sequence,
    }) => core.MutationRecord(
      id: id,
      contestId: contest ?? contestId,
      sequence: sequence,
      entityType: 'OfficialScore',
      entityId: entityId,
      clientMutationId: 'm-${id.value}',
      actorId: actor,
      authority: authority,
      clientTime: at,
      serverAcceptanceTime: at,
      payload: MutationPayload.save({'id': entityId.value}).toJson(),
      outcome: core.MutationOutcome.accepted,
    );

    Future<core.ScorePlaceholder> placeholderRowOf({
      bool foreign = false,
    }) async => (await harness.server.stores.of('ScorePlaceholder').all())
        .cast<core.ScorePlaceholder>()
        .firstWhere((p) => (p.contestId == contestId) != foreign);

    /// A placeholder of the contest under review, or of another contest.
    Future<core.Id> placeholderOf({bool foreign = false}) async =>
        (await harness.server.stores.of('ScorePlaceholder').all())
            .cast<core.ScorePlaceholder>()
            .firstWhere((p) => (p.contestId == contestId) != foreign)
            .id;

    Future<core.Id> keep({
      required List<core.MutationRecord> mutations,
      core.Id? acceptedAttempt,
      core.Id? competingAttempt,
    }) async {
      final source = await placeholderOf();
      final conflict = core.ConflictRecord(
        id: core.Id.create(),
        contestId: contestId,
        entityType: 'OfficialScore',
        entityId: scoreB,
        acceptedMutationId: mutationB,
        competingMutationId: mutationA,
        reasonCode: 'director_over_participant',
        requiresAction: false,
        resolution: core.ConflictResolution.automatic,
        createdAt: DateTime.utc(2026, 10, 14, 11),
        acceptedPayload: {
          'id': scoreB.value,
          if (acceptedAttempt == null) 'score_placeholder_id': source.value,
          'score_attempt_id': ?acceptedAttempt?.value,
          'score_revision': 3,
          'components': {'time_flown': 540},
        },
        competingPayload: {
          'id': scoreA.value,
          if (competingAttempt == null) 'score_placeholder_id': source.value,
          'score_attempt_id': ?competingAttempt?.value,
          'score_revision': 3,
          'components': {'time_flown': 500},
        },
      );
      await harness.serverRepository.syncAcceptorStore.transaction((tx) async {
        for (final m in mutations) {
          await tx.recordMutation(m);
        }
        await tx.saveConflict(conflict);
      });
      return conflict.id;
    }

    Future<core.SubmissionConflict> read(core.Id id) async =>
        (await harness.service.submissionConflicts(
          accountId: harness.account,
          contestId: contestId,
        )).firstWhere((c) => c.record.id == id);

    core.MutationRecord mA() => record(
      mutationA,
      scoreA,
      core.Authority.participant,
      participantActor,
      DateTime.utc(2026, 10, 14, 9),
      sequence: 900,
    );
    core.MutationRecord mB() => record(
      mutationB,
      scoreB,
      core.Authority.director,
      directorActor,
      DateTime.utc(2026, 10, 14, 10),
      sequence: 901,
    );

    test('each side is attributed through its own entity', () async {
      final seen = await read(await keep(mutations: [mA(), mB()]));

      expect(seen.competing.authority, core.Authority.participant);
      expect(seen.competing.actorId, participantActor);
      expect(seen.competing.at, DateTime.utc(2026, 10, 14, 9));
      expect(seen.competing.components, {'time_flown': 500});
      expect(seen.accepted.authority, core.Authority.director);
      expect(seen.accepted.actorId, directorActor);
      expect(seen.accepted.at, DateTime.utc(2026, 10, 14, 10));
      expect(seen.accepted.components, {'time_flown': 540});
    });

    test(
      'a director who redeemed a pilot link is not named as the pilot',
      () async {
        final participations = await harness
            .serverRepository
            .contestParticipationRepository
            .listForContest(contestId);
        Future<void> redeemed(core.ContestParticipation p, core.Id account) =>
            harness.serverRepository.invitationRepository.save(
              core.Invitation(
                id: core.Id.create(),
                contestId: contestId,
                contestParticipationId: p.id,
                protectedCredential: core.ProtectedCredential(
                  'hash-${p.id.value}',
                ),
                issuedBy: harness.account,
                issuedAt: DateTime.utc(2026, 10, 1),
                redeemedByAccountId: account,
                clientMutationId: 'issue-${p.id.value}',
              ),
            );
        // The director's own account redeemed one pilot's link; the
        // participant's account redeemed another's.
        final subject = await placeholderRowOf();
        final other = participations.firstWhere(
          (p) => p.id != subject.contestParticipationId,
        );
        final pilot = participations.firstWhere(
          (p) => p.id == subject.contestParticipationId,
        );
        await redeemed(other, directorActor);
        await redeemed(pilot, participantActor);
        final seen = await read(await keep(mutations: [mA(), mB()]));

        expect(seen.accepted.authority, core.Authority.director);
        expect(seen.accepted.actorId, directorActor);
        expect(seen.accepted.actorParticipationId, isNull);
        expect(seen.accepted.actorName, isNull);
        expect(seen.competing.actorParticipationId, pilot.id);
        expect(seen.competing.actorName, isNotEmpty);
      },
    );

    Future<core.Invitation> redeemedLink(
      core.ContestParticipation p,
      core.Id account,
    ) => harness.serverRepository.invitationRepository.save(
      core.Invitation(
        id: core.Id.create(),
        contestId: contestId,
        contestParticipationId: p.id,
        protectedCredential: core.ProtectedCredential('hash-${p.id.value}'),
        issuedBy: harness.account,
        issuedAt: DateTime.utc(2026, 10, 1),
        redeemedByAccountId: account,
        clientMutationId: 'issue-${p.id.value}',
      ),
    );

    Future<core.Id> attemptUnder(
      core.Invitation invitation,
      core.Id account,
      core.Authority authority,
    ) async {
      final template = (await harness.server.stores.of('ScoreAttempt').all())
          .cast<core.ScoreAttempt>()
          .first
          .toJson();
      final id = core.Id.create();
      await harness.server.stores.of('ScoreAttempt').upsertJson({
        ...template,
        'id': id.value,
        'actor_id': account.value,
        'authority': authority == core.Authority.helper
            ? 'Helper'
            : 'Participant',
        'invitation_id': invitation.id.value,
        'client_mutation_id': 'attempt-${id.value}',
      });
      return id;
    }

    core.MutationRecord entryBy(
      core.Id id,
      core.Id entity,
      core.Authority authority,
      core.Id account,
      int sequence,
    ) => record(
      id,
      entity,
      authority,
      account,
      DateTime.utc(2026, 10, 14, 9),
      sequence: sequence,
    );

    test('one account holding two links is told apart by the entry\'s own '
        'invitation', () async {
      final helper = core.Id.create();
      final participations = await harness
          .serverRepository
          .contestParticipationRepository
          .listForContest(contestId);
      // The later row would win an account map; the entries must not. The
      // participant's link is the placeholder's pilot's; the helper's is
      // another pilot's, and a helper may enter for someone else.
      final templateAttempt =
          (await harness.server.stores.of('ScoreAttempt').all())
              .cast<core.ScoreAttempt>()
              .first;
      final subject = (await harness.server.stores.of('ScorePlaceholder').all())
          .cast<core.ScorePlaceholder>()
          .firstWhere((p) => p.id == templateAttempt.scorePlaceholderId);
      final mine = participations.firstWhere(
        (p) => p.id == subject.contestParticipationId,
      );
      final others = participations.firstWhere((p) => p.id != mine.id);
      final second = await redeemedLink(mine, helper);
      final first = await redeemedLink(others, helper);
      final forFirst = await attemptUnder(first, helper, core.Authority.helper);
      final forSecond = await attemptUnder(
        second,
        helper,
        core.Authority.participant,
      );
      final seen = await read(
        await keep(
          mutations: [
            entryBy(mutationA, scoreA, core.Authority.helper, helper, 910),
            entryBy(mutationB, scoreB, core.Authority.participant, helper, 911),
          ],
          competingAttempt: forFirst,
          acceptedAttempt: forSecond,
        ),
      );

      expect(seen.competing.actorParticipationId, others.id);
      expect(seen.accepted.actorParticipationId, mine.id);
      expect(
        seen.competing.actorName,
        isNot(seen.accepted.actorName),
        reason: 'two different pilots',
      );
    });

    test('an account holding two links with no attempt to say which names '
        'neither', () async {
      final helper = core.Id.create();
      final participations = await harness
          .serverRepository
          .contestParticipationRepository
          .listForContest(contestId);
      await redeemedLink(participations[0], helper);
      await redeemedLink(participations[1], helper);
      final seen = await read(
        await keep(
          mutations: [
            entryBy(mutationA, scoreA, core.Authority.helper, helper, 910),
            mB(),
          ],
        ),
      );

      expect(seen.competing.actorId, helper);
      expect(seen.competing.actorParticipationId, isNull);
      expect(seen.competing.actorName, isNull);
    });

    /// An attempt (with raw components) that belongs to another contest.
    Future<core.ScoreAttempt> foreignAttempt() async {
      final other = await drawnContest(
        harness.clientRepository,
        harness.account,
        mutationPrefix: 'other',
      );
      await harness.uploadAll(other);
      final matrix = await MatrixService(harness.clientRepository)
          .current(other);
      final round = matrix.rounds.firstWhere((r) => r.ordinal == 1);
      final slotB = matrix.assignments
          .firstWhere((a) => a.scheduledRoundId == round.id)
          .id;
      await ScoresService(harness.clientRepository).enterOfficialScore(
        other,
        slotB,
        clientMutationId: 'entry-other',
        baseScoreRevision: 0,
        components: const {
          'time_flown': 123,
          'launch_height': 99,
          'landing': 'points_50',
        },
        actorId: harness.account,
        metadata: core.MutationMetadata(
          clientMutationId: 'entry-other',
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 14),
          actorId: harness.account,
        ),
      );
      await harness.exchange(
        core.ContestScopeKey(other),
        mutations: await harness.outbox(core.ContestScopeKey(other)),
      );
      return (await harness.server.stores.of('ScoreAttempt').all())
          .cast<core.ScoreAttempt>()
          .firstWhere((a) => a.contestId == other);
    }

    test("a payload cannot borrow another contest's attempt", () async {
      final foreign = await foreignAttempt();
      final record = core.ConflictRecord(
        id: core.Id.create(),
        contestId: contestId,
        entityType: 'ScorePlaceholder',
        entityId: core.Id.create(),
        acceptedMutationId: mutationB,
        competingMutationId: mutationA,
        reasonCode: 'director_over_participant',
        requiresAction: false,
        resolution: core.ConflictResolution.automatic,
        createdAt: DateTime.utc(2026, 10, 14, 11),
        acceptedPayload: {'score_attempt_id': foreign.id.value},
        competingPayload: {'current_attempt_id': foreign.id.value},
      );
      await harness.serverRepository.syncAcceptorStore.transaction(
        (tx) => tx.saveConflict(record),
      );

      final seen = await read(record.id);

      expect(seen.accepted.components, isNull);
      expect(seen.competing.components, isNull);
    });

    Future<core.Id> keepPayloads(
      Map<String, Object?> accepted,
      Map<String, Object?> competing,
    ) async {
      final record = core.ConflictRecord(
        id: core.Id.create(),
        contestId: contestId,
        entityType: 'OfficialScore',
        entityId: core.Id.create(),
        acceptedMutationId: mutationB,
        competingMutationId: mutationA,
        reasonCode: 'director_over_participant',
        requiresAction: false,
        resolution: core.ConflictResolution.automatic,
        createdAt: DateTime.utc(2026, 10, 14, 11),
        acceptedPayload: accepted,
        competingPayload: competing,
      );
      await harness.serverRepository.syncAcceptorStore.transaction(
        (tx) => tx.saveConflict(record),
      );
      return record.id;
    }

    test('a payload with its own components is not trusted when it names '
        "another contest's attempt", () async {
      final foreign = await foreignAttempt();
      final seen = await read(
        await keepPayloads(
          {
            'score_attempt_id': foreign.id.value,
            'components': {'time_flown': 123},
            'score_revision': 4,
          },
          {
            'contest_id': foreign.contestId.value,
            'components': {'time_flown': 123},
          },
        ),
      );

      for (final side in [seen.accepted, seen.competing]) {
        expect(side.components, isNull);
        expect(side.scoreRevision, isNull);
        expect(side.actorParticipationId, isNull);
        expect(side.actorName, isNull);
      }
    });

    test(
      "a same-contest official score keeps the payload's components",
      () async {
        final seen = await read(
          await keepPayloads(
            {
              'contest_id': contestId.value,
              'score_placeholder_id': (await placeholderOf()).value,
              'components': {'time_flown': 540},
              'score_revision': 4,
            },
            {
              'contest_id': contestId.value,
              'score_placeholder_id': (await placeholderOf()).value,
              'components': {'time_flown': 500},
            },
          ),
        );

        expect(seen.accepted.components, {'time_flown': 540});
        expect(seen.accepted.scoreRevision, 4);
        expect(seen.competing.components, {'time_flown': 500});
      },
    );

    test('direct components with no source entity are not trusted', () async {
      final seen = await read(
        await keepPayloads(
          {
            'contest_id': contestId.value,
            'components': {'time_flown': 540},
            'score_revision': 4,
          },
          {
            'components': {'time_flown': 500},
            'score_revision': 4,
            'score_attempt_id': core.Id.create().value,
          },
        ),
      );

      for (final side in [seen.accepted, seen.competing]) {
        expect(side.components, isNull);
        expect(side.scoreRevision, isNull);
        expect(side.actorParticipationId, isNull);
        expect(side.actorName, isNull);
      }
    });

    test("a placeholder of another contest is not trusted even when the "
        'payload names this contest', () async {
      await foreignAttempt();
      final seen = await read(
        await keepPayloads(
          {
            'contest_id': contestId.value,
            'score_placeholder_id': (await placeholderOf(foreign: true)).value,
            'components': {'time_flown': 540},
            'score_revision': 4,
          },
          {
            'score_placeholder_id': (await placeholderOf(foreign: true)).value,
            'components': {'time_flown': 500},
          },
        ),
      );

      for (final side in [seen.accepted, seen.competing]) {
        expect(side.components, isNull);
        expect(side.scoreRevision, isNull);
        expect(side.actorParticipationId, isNull);
      }
    });

    group('conflict metadata with one invalid source', () {
      Future<Map<String, Object?>> bad() async => {
        'contest_id': contestId.value,
        'score_placeholder_id': core.Id.create().value,
        'components': {'time_flown': 1},
      };

      Future<Map<String, Object?>> good(int time) async => {
        'contest_id': contestId.value,
        'score_placeholder_id': (await placeholderOf()).value,
        'components': {'time_flown': time},
        'score_revision': 4,
      };

      for (final badFirst in [true, false]) {
        test('comes from the valid side when the '
            '${badFirst ? 'accepted' : 'competing'} side is invalid', () async {
          final own = await placeholderRowOf();
          final seen = await read(
            await keepPayloads(
              badFirst ? await bad() : await good(540),
              badFirst ? await good(500) : await bad(),
            ),
          );

          expect(seen.assignmentId, own.assignmentId);
          expect(seen.participationId, own.contestParticipationId);
          expect(seen.pilotName, isNotNull);
          final valid = badFirst ? seen.competing : seen.accepted;
          final invalid = badFirst ? seen.accepted : seen.competing;
          expect(valid.components, {'time_flown': badFirst ? 500 : 540});
          expect(invalid.components, isNull);
        });
      }

      test('stays empty when both sides are invalid', () async {
        final seen = await read(await keepPayloads(await bad(), await bad()));

        expect(seen.assignmentId, isNull);
        expect(seen.participationId, isNull);
      });

      test('comes from the competing side when both are valid', () async {
        final own = await placeholderRowOf();
        final seen = await read(
          await keepPayloads(await good(540), await good(500)),
        );

        expect(seen.assignmentId, own.assignmentId);
        expect(seen.accepted.components, {'time_flown': 540});
        expect(seen.competing.components, {'time_flown': 500});
      });
    });

    group('a stored placeholder', () {
      /// Rewrites a stored placeholder with [changes], as a stale row would be.
      Future<void> corrupt(
        core.ScorePlaceholder row,
        Map<String, Object?> changes,
      ) => harness.serverRepository.syncAcceptorStore.transaction(
        (tx) => tx.writeEntity('ScorePlaceholder', {
          ...row.toJson(),
          'revision': row.revision + 1,
          ...changes,
        }),
      );

      Future<core.SubmissionConflict> readVia(
        core.Id placeholder, {
        core.Id? attempt,
      }) async => read(
        await keepPayloads(
          {
            'score_placeholder_id': placeholder.value,
            'score_attempt_id': ?attempt?.value,
            'components': {'time_flown': 540},
            'score_revision': 4,
          },
          {
            'score_placeholder_id': placeholder.value,
            'score_attempt_id': ?attempt?.value,
            'components': {'time_flown': 500},
          },
        ),
      );

      void expectUntrusted(core.SubmissionConflict seen) {
        for (final side in [seen.accepted, seen.competing]) {
          expect(side.components, isNull);
          expect(side.scoreRevision, isNull);
          expect(side.actorParticipationId, isNull);
        }
        expect(seen.assignmentId, isNull);
        expect(seen.participationId, isNull);
        expect(seen.pilotName, isNull);
      }

      test('claiming this contest with another contest\'s assignment and '
          'participation is not trusted', () async {
        await foreignAttempt();
        final other = await placeholderRowOf(foreign: true);
        await corrupt(other, {'contest_id': contestId.value});

        expectUntrusted(await readVia(other.id));
      });

      test('with a participation of another contest is not trusted', () async {
        await foreignAttempt();
        final own = await placeholderRowOf();
        final other = await placeholderRowOf(foreign: true);
        await corrupt(own, {
          'contest_participation_id': other.contestParticipationId.value,
        });

        expectUntrusted(await readVia(own.id));
      });

      test('that is inconsistent is not trusted even beside this contest\'s '
          'attempt', () async {
        final attempt = (await harness.server.stores.of('ScoreAttempt').all())
            .cast<core.ScoreAttempt>()
            .firstWhere((a) => a.contestId == contestId);
        await foreignAttempt();
        final own = await placeholderRowOf();
        final other = await placeholderRowOf(foreign: true);
        await corrupt(own, {
          'contest_participation_id': other.contestParticipationId.value,
        });

        expectUntrusted(await readVia(own.id, attempt: attempt.id));
      });

      test('that is consistent is trusted', () async {
        final own = await placeholderRowOf();
        final seen = await readVia(own.id);

        expect(seen.accepted.components, {'time_flown': 540});
        expect(seen.assignmentId, own.assignmentId);
        expect(seen.participationId, own.contestParticipationId);
      });
    });

    group('an attempt and a placeholder together', () {
      void expectNothing(core.SubmissionConflict seen) {
        for (final side in [seen.accepted, seen.competing]) {
          expect(side.components, isNull);
          expect(side.scoreRevision, isNull);
          expect(side.actorParticipationId, isNull);
          expect(side.actorName, isNull);
        }
        expect(seen.assignmentId, isNull);
        expect(seen.roundId, isNull);
        expect(seen.participationId, isNull);
        expect(seen.pilotName, isNull);
      }

      Future<core.ScoreAttempt> ownAttempt() async =>
          (await harness.server.stores.of('ScoreAttempt').all())
              .cast<core.ScoreAttempt>()
              .firstWhere((a) => a.contestId == contestId);

      Map<String, Object?> payload(Map<String, Object?> ids) => {
        ...ids,
        'components': {'time_flown': 540},
        'score_revision': 4,
      };

      test('that agree are trusted', () async {
        final attempt = await ownAttempt();
        final own = await placeholderRowOf();
        final ids = {
          'score_attempt_id': attempt.id.value,
          'score_placeholder_id': attempt.scorePlaceholderId.value,
        };
        final seen = await read(await keepPayloads(payload(ids), payload(ids)));

        expect(seen.accepted.components, {'time_flown': 540});
        expect(seen.assignmentId, isNotNull);
        expect(own.contestId, contestId);
      });

      test('are not combined with a foreign placeholder', () async {
        await foreignAttempt();
        final attempt = await ownAttempt();
        final other = await placeholderRowOf(foreign: true);
        final ids = {
          'score_attempt_id': attempt.id.value,
          'score_placeholder_id': other.id.value,
        };

        expectNothing(
          await read(await keepPayloads(payload(ids), payload(ids))),
        );
      });

      test('that name different placeholders are not trusted', () async {
        final attempt = await ownAttempt();
        final placeholders =
            (await harness.server.stores.of('ScorePlaceholder').all())
                .cast<core.ScorePlaceholder>()
                .where(
                  (p) =>
                      p.contestId == contestId &&
                      p.id != attempt.scorePlaceholderId,
                );
        final ids = {
          'score_attempt_id': attempt.id.value,
          'score_placeholder_id': placeholders.first.id.value,
        };

        expectNothing(
          await read(await keepPayloads(payload(ids), payload(ids))),
        );
      });

      test('with an attempt that does not exist are not trusted', () async {
        final own = await placeholderRowOf();
        final ids = {
          'score_attempt_id': core.Id.create().value,
          'score_placeholder_id': own.id.value,
        };

        expectNothing(
          await read(await keepPayloads(payload(ids), payload(ids))),
        );
      });
    });

    group('a placeholder and assignment naming different pilots', () {
      Future<core.Id> otherPilot(core.ScorePlaceholder of) async =>
          (await harness.serverRepository.contestParticipationRepository
                  .listForContest(contestId))
              .firstWhere((p) => p.id != of.contestParticipationId)
              .id;

      Future<void> disagree(core.ScorePlaceholder row, core.Id pilot) =>
          harness.serverRepository.syncAcceptorStore.transaction(
            (tx) => tx.writeEntity('ScorePlaceholder', {
              ...row.toJson(),
              'revision': row.revision + 1,
              'contest_participation_id': pilot.value,
            }),
          );

      void expectUntrusted(core.SubmissionConflict seen) {
        for (final side in [seen.accepted, seen.competing]) {
          expect(side.components, isNull);
          expect(side.scoreRevision, isNull);
          expect(side.actorParticipationId, isNull);
        }
        expect(seen.assignmentId, isNull);
        expect(seen.participationId, isNull);
        expect(seen.pilotName, isNull);
      }

      Map<String, Object?> payload(Map<String, Object?> ids) => {
        ...ids,
        'components': {'time_flown': 540},
        'score_revision': 4,
      };

      test('is not trusted as a stored placeholder', () async {
        final own = await placeholderRowOf();
        await disagree(own, await otherPilot(own));
        final ids = {'score_placeholder_id': own.id.value};

        expectUntrusted(
          await read(await keepPayloads(payload(ids), payload(ids))),
        );
      });

      test('is not trusted as a placeholder-shaped payload', () async {
        final own = await placeholderRowOf();
        final ids = {
          'contest_id': contestId.value,
          'assignment_id': own.assignmentId.value,
          'contest_participation_id': (await otherPilot(own)).value,
        };

        expectUntrusted(
          await read(await keepPayloads(payload(ids), payload(ids))),
        );
      });

      test('is not trusted through an attempt either', () async {
        final attempt = (await harness.server.stores.of('ScoreAttempt').all())
            .cast<core.ScoreAttempt>()
            .firstWhere((a) => a.contestId == contestId);
        final own = (await harness.server.stores.of('ScorePlaceholder').all())
            .cast<core.ScorePlaceholder>()
            .firstWhere((p) => p.id == attempt.scorePlaceholderId);
        await disagree(own, await otherPilot(own));
        final ids = {'score_attempt_id': attempt.id.value};

        expectUntrusted(
          await read(await keepPayloads(payload(ids), payload(ids))),
        );
      });

      test(
        'is omitted from the waiting list beside a valid neighbour',
        () async {
          final mine =
              (await harness.server.stores.of('ScorePlaceholder').all())
                  .cast<core.ScorePlaceholder>()
                  .where((p) => p.contestId == contestId)
                  .toList();
          final bad = mine[0];
          final good = mine[1];
          final template =
              (await harness.server.stores.of('ScoreAttempt').all())
                  .cast<core.ScoreAttempt>()
                  .firstWhere((a) => a.contestId == contestId)
                  .toJson();
          Future<void> submit(
            core.ScorePlaceholder row, [
            core.Id? pilot,
          ]) async {
            final id = core.Id.create();
            await harness.server.stores.of('ScoreAttempt').upsertJson({
              ...template,
              'id': id.value,
              'score_placeholder_id': row.id.value,
              'client_mutation_id': 'attempt-${id.value}',
            });
            await harness.serverRepository.syncAcceptorStore.transaction(
              (tx) => tx.writeEntity('ScorePlaceholder', {
                ...row.toJson(),
                'revision': row.revision + 1,
                'state': 'Submitted',
                'current_attempt_id': id.value,
                if (pilot != null) 'contest_participation_id': pilot.value,
              }),
            );
          }

          await submit(bad, await otherPilot(bad));
          await submit(good);

          final list = await core.SubmissionReview(harness.serverRepository)
              .waiting(contestId);

          expect(list.map((w) => w.assignmentId), [good.assignmentId]);
        },
      );

      test('consistent ids stay trusted', () async {
        final own = await placeholderRowOf();
        final ids = {'score_placeholder_id': own.id.value};
        final seen = await read(await keepPayloads(payload(ids), payload(ids)));

        expect(seen.accepted.components, {'time_flown': 540});
        expect(seen.participationId, own.contestParticipationId);
      });
    });

    group('malformed stored identifiers', () {
      Map<String, Object?> valid(Map<String, Object?> more) => {
        'components': {'time_flown': 500},
        'score_revision': 4,
        ...more,
      };

      void expectUnresolved(core.SubmissionConflictSide side) {
        expect(side.components, isNull);
        expect(side.scoreRevision, isNull);
        expect(side.actorParticipationId, isNull);
        expect(side.actorName, isNull);
      }

      for (final key in [
        'score_attempt_id',
        'current_attempt_id',
        'score_placeholder_id',
      ]) {
        test(
          'in $key leave that side unresolved and the other intact',
          () async {
            final own = await placeholderRowOf();
            final seen = await read(
              await keepPayloads(
                valid({'score_placeholder_id': own.id.value, key: 'not-an-id'}),
                valid({'score_placeholder_id': own.id.value}),
              ),
            );

            expectUnresolved(seen.accepted);
            expect(seen.competing.components, {'time_flown': 500});
            expect(seen.assignmentId, own.assignmentId);
          },
        );
      }

      for (final key in ['assignment_id', 'contest_participation_id']) {
        test(
          'in a placeholder-shaped $key leave that side unresolved',
          () async {
            final own = await placeholderRowOf();
            final seen = await read(
              await keepPayloads(
                valid({
                  'contest_id': contestId.value,
                  'assignment_id': own.assignmentId.value,
                  'contest_participation_id': own.contestParticipationId.value,
                  key: 'not-an-id',
                }),
                valid({'score_placeholder_id': own.id.value}),
              ),
            );

            expectUnresolved(seen.accepted);
            expect(seen.competing.components, {'time_flown': 500});
          },
        );
      }

      test('in a non-string id are unresolved, not an error', () async {
        final own = await placeholderRowOf();
        final seen = await read(
          await keepPayloads(
            valid({'score_placeholder_id': 42}),
            valid({'score_placeholder_id': own.id.value}),
          ),
        );

        expectUnresolved(seen.accepted);
        expect(seen.competing.components, {'time_flown': 500});
      });

      test('in one record do not hide the valid records', () async {
        final own = await placeholderRowOf();
        await keepPayloads(
          valid({'score_placeholder_id': 'garbage'}),
          valid({'score_attempt_id': 'garbage'}),
        );
        await keepPayloads(
          valid({'score_placeholder_id': own.id.value}),
          valid({'score_placeholder_id': own.id.value}),
        );

        final list = await harness.service.submissionConflicts(
          accountId: harness.account,
          contestId: contestId,
        );

        // The seeded conflict, the malformed one and the valid one.
        expect(list, hasLength(3));
        expect(
          list.where((c) => c.accepted.components != null),
          hasLength(2),
          reason: 'the seeded and the valid record still resolve',
        );
        final bad = list.firstWhere(
          (c) =>
              c.accepted.components == null && c.competing.components == null,
        );
        expectUnresolved(bad.accepted);
        expectUnresolved(bad.competing);
        expect(bad.assignmentId, isNull);
      });
    });

    group('invitation attribution', () {
      Future<core.ScorePlaceholder> subjectOfTemplate() async {
        final template = (await harness.server.stores.of('ScoreAttempt').all())
            .cast<core.ScoreAttempt>()
            .first;
        return (await harness.server.stores.of('ScorePlaceholder').all())
            .cast<core.ScorePlaceholder>()
            .firstWhere((p) => p.id == template.scorePlaceholderId);
      }

      Future<core.ContestParticipation> pilotOtherThan(core.Id subject) async =>
          (await harness.serverRepository.contestParticipationRepository
                  .listForContest(contestId))
              .firstWhere((p) => p.id != subject);

      Future<core.SubmissionConflict> viaLink(
        core.ContestParticipation pilot,
        core.Authority authority,
      ) async {
        final account = core.Id.create();
        final link = await redeemedLink(pilot, account);
        final attempt = await attemptUnder(link, account, authority);
        return read(
          await keep(
            mutations: [
              entryBy(mutationA, scoreA, authority, account, 910),
              mB(),
            ],
            competingAttempt: attempt,
          ),
        );
      }

      test('a participant link of another pilot names nobody', () async {
        final subject = await subjectOfTemplate();
        final other = await pilotOtherThan(subject.contestParticipationId);

        final seen = await viaLink(other, core.Authority.participant);

        expect(seen.competing.actorParticipationId, isNull);
        expect(seen.competing.actorName, isNull);
        expect(seen.competing.components, isNotNull);
      });

      test(
        'a helper link of another pilot names the helper\'s pilot',
        () async {
          final subject = await subjectOfTemplate();
          final other = await pilotOtherThan(subject.contestParticipationId);

          final seen = await viaLink(other, core.Authority.helper);

          expect(seen.competing.actorParticipationId, other.id);
          expect(seen.competing.components, isNotNull);
        },
      );

      test(
        'a participant link of the subject pilot names that pilot',
        () async {
          final subject = await subjectOfTemplate();
          final pilot =
              (await harness.serverRepository.contestParticipationRepository
                      .listForContest(contestId))
                  .firstWhere((p) => p.id == subject.contestParticipationId);

          final seen = await viaLink(pilot, core.Authority.participant);

          expect(seen.competing.actorParticipationId, pilot.id);
        },
      );

      test('an invitation naming a participation of another contest names '
          'nobody and does not fall back to the account', () async {
        await foreignAttempt();
        final foreign = await placeholderRowOf(foreign: true);
        final account = core.Id.create();
        final link = await harness.serverRepository.invitationRepository.save(
          core.Invitation(
            id: core.Id.create(),
            contestId: contestId,
            contestParticipationId: foreign.contestParticipationId,
            protectedCredential: core.ProtectedCredential('hash-foreign'),
            issuedBy: harness.account,
            issuedAt: DateTime.utc(2026, 10, 1),
            redeemedByAccountId: account,
            clientMutationId: 'issue-foreign',
          ),
        );
        final attempt = await attemptUnder(
          link,
          account,
          core.Authority.helper,
        );
        final seen = await read(
          await keep(
            mutations: [
              entryBy(mutationA, scoreA, core.Authority.helper, account, 910),
              mB(),
            ],
            competingAttempt: attempt,
          ),
        );

        expect(seen.competing.actorParticipationId, isNull);
        expect(seen.competing.actorName, isNull);
        expect(seen.competing.components, isNotNull);
      });
    });

    group('the waiting list', () {
      Future<void> write(
        core.ScorePlaceholder row,
        Map<String, Object?> more,
      ) => harness.serverRepository.syncAcceptorStore.transaction(
        (tx) => tx.writeEntity('ScorePlaceholder', {
          ...row.toJson(),
          'revision': row.revision + 1,
          ...more,
        }),
      );

      /// Puts [row] in the submitted state with [current] as its current
      /// attempt.
      Future<void> submit(
        core.ScorePlaceholder row,
        core.Id? current, [
        Map<String, Object?> more = const {},
      ]) => write(row, {
        'state': 'Submitted',
        'current_attempt_id': current?.value,
        ...more,
      });

      Future<core.ScoreAttempt> templateAttempt() async =>
          (await harness.server.stores.of('ScoreAttempt').all())
              .cast<core.ScoreAttempt>()
              .firstWhere((a) => a.contestId == contestId);

      Future<core.Id> attemptFor(
        core.Id placeholder, {
        core.Id? contest,
        Map<String, Object?> more = const {},
      }) async {
        final template = await templateAttempt();
        final id = core.Id.create();
        await harness.server.stores.of('ScoreAttempt').upsertJson({
          ...template.toJson(),
          'id': id.value,
          'score_placeholder_id': placeholder.value,
          if (contest != null) 'contest_id': contest.value,
          'client_mutation_id': 'attempt-${id.value}',
          ...more,
        });
        return id;
      }

      Future<List<core.ScorePlaceholder>> ownPlaceholders() async =>
          (await harness.server.stores.of('ScorePlaceholder').all())
              .cast<core.ScorePlaceholder>()
              .where((p) => p.contestId == contestId)
              .toList();

      Future<core.ScorePlaceholder> templatePlaceholder() async {
        final template = await templateAttempt();
        return (await ownPlaceholders()).firstWhere(
          (p) => p.id == template.scorePlaceholderId,
        );
      }

      Future<List<core.WaitingSubmission>> waiting() =>
          core.SubmissionReview(harness.serverRepository).waiting(contestId);

      test('lists a same-contest submission with all its fields', () async {
        final template = await templateAttempt();
        final own = await templatePlaceholder();
        await submit(own, template.id);

        final list = await waiting();

        expect(list.single.assignmentId, own.assignmentId);
        expect(list.single.subjectParticipationId, own.contestParticipationId);
        expect(list.single.components, template.rawComponents);
        expect(list.single.actorId, template.actorId);
        expect(list.single.attemptId, template.id);
      });

      for (final pointToNewer in [false, true]) {
        test('follows the current-attempt pointer to the '
            '${pointToNewer ? 'newer' : 'older'} attempt', () async {
          final template = await templateAttempt();
          final own = await templatePlaceholder();
          final newer = await attemptFor(
            own.id,
            more: {
              'raw_components': {...template.rawComponents, 'time_flown': 111},
            },
          );
          await submit(own, pointToNewer ? newer : template.id);

          final list = await waiting();

          expect(list.single.attemptId, pointToNewer ? newer : template.id);
          expect(
            list.single.components['time_flown'],
            pointToNewer ? 111 : template.rawComponents['time_flown'],
          );
        });
      }

      test('omits a placeholder with no current attempt', () async {
        final own = await templatePlaceholder();
        await submit(own, null);

        expect(await waiting(), isEmpty);
      });

      test('omits a pointer at an attempt of another contest', () async {
        final other = await foreignAttempt();
        final own = await templatePlaceholder();
        await submit(own, other.id);

        expect(await waiting(), isEmpty);
      });

      test('omits a pointer at another placeholder\'s attempt', () async {
        final template = await templateAttempt();
        final mine = await ownPlaceholders();
        final own = mine.firstWhere((p) => p.id != template.scorePlaceholderId);
        await submit(own, template.id);

        expect(await waiting(), isEmpty);
      });

      test(
        'keeps the pointed attempt a newer foreign attempt would shadow',
        () async {
          final other = await foreignAttempt();
          final template = await templateAttempt();
          final own = await templatePlaceholder();
          await attemptFor(own.id, contest: other.contestId);
          await submit(own, template.id);

          final list = await waiting();

          expect(list.single.attemptId, template.id);
          expect(list.single.components, template.rawComponents);
        },
      );

      test('keeps a neighbour whose own attempt another placeholder\'s '
          'history surrounds', () async {
        final template = await templateAttempt();
        final mine = await ownPlaceholders();
        final own = mine.firstWhere((p) => p.id == template.scorePlaceholderId);
        final neighbour = mine.firstWhere((p) => p.id != own.id);
        final later = await attemptFor(neighbour.id);
        await submit(own, template.id);
        await submit(neighbour, later);

        final list = await waiting();

        expect(
          {for (final w in list) w.assignmentId: w.attemptId},
          {own.assignmentId: template.id, neighbour.assignmentId: later},
        );
      });

      test('omits a placeholder with a foreign participation and keeps its '
          'neighbour', () async {
        final other = await foreignAttempt();
        final foreign =
            (await harness.server.stores.of('ScorePlaceholder').all())
                .cast<core.ScorePlaceholder>()
                .firstWhere((p) => p.contestId == other.contestId);
        final mine = await ownPlaceholders();
        final bad = mine[0];
        final good = mine[1];
        final badAttempt = await attemptFor(bad.id);
        final goodAttempt = await attemptFor(good.id);
        await submit(bad, badAttempt, {
          'contest_participation_id': foreign.contestParticipationId.value,
        });
        await submit(good, goodAttempt);

        final list = await waiting();

        expect(list.map((w) => w.attemptId), [goodAttempt]);
      });

      test('a participant link of another pilot names nobody, a helper link '
          'keeps the helper\'s pilot', () async {
        final own = await templatePlaceholder();
        final other =
            (await harness.serverRepository.contestParticipationRepository
                    .listForContest(contestId))
                .firstWhere((p) => p.id != own.contestParticipationId);
        final account = core.Id.create();
        final link = await redeemedLink(other, account);
        final asParticipant = await attemptFor(
          own.id,
          more: {
            'authority': 'Participant',
            'actor_id': account.value,
            'invitation_id': link.id.value,
          },
        );
        await submit(own, asParticipant);

        final first = (await waiting()).single;
        expect(first.attemptId, asParticipant);
        expect(first.actorParticipationId, isNull);
        expect(first.components, isNotNull);

        final asHelper = await attemptFor(
          own.id,
          more: {
            'authority': 'Helper',
            'actor_id': account.value,
            'invitation_id': link.id.value,
          },
        );
        await submit(own, asHelper);
        final second = (await waiting()).single;
        expect(second.attemptId, asHelper);
        expect(second.actorParticipationId, other.id);
      });

      test(
        'keeps the distinct invitations of one account\'s two links',
        () async {
          final mine = await ownPlaceholders();
          final pilots = await harness
              .serverRepository
              .contestParticipationRepository
              .listForContest(contestId);
          final account = core.Id.create();
          final linkA = await redeemedLink(pilots[0], account);
          final linkB = await redeemedLink(pilots[1], account);
          for (final (placeholder, link) in [
            (mine[0], linkA),
            (mine[1], linkB),
          ]) {
            final attempt = await attemptFor(
              placeholder.id,
              more: {
                'authority': 'Helper',
                'actor_id': account.value,
                'invitation_id': link.id.value,
              },
            );
            await submit(placeholder, attempt);
          }

          final list = await waiting();

          expect(list, hasLength(2));
          expect(
            {for (final w in list) w.assignmentId: w.invitationId},
            {mine[0].assignmentId: linkA.id, mine[1].assignmentId: linkB.id},
          );
        },
      );

      test(
        'shows no pilot for an invitation that is not this contest\'s',
        () async {
          final own = (await ownPlaceholders()).first;
          final id = await attemptFor(
            own.id,
            more: {
              'authority': 'Participant',
              'invitation_id': core.Id.create().value,
            },
          );
          await submit(own, id);

          final list = await waiting();

          expect(list.single.attemptId, id);
          expect(list.single.actorParticipationId, isNull);
          expect(list.single.actorName, isNull);
        },
      );
    });

    group('a placeholder-shaped payload', () {
      Map<String, Object?> shaped(
        core.Id assignment,
        core.Id participation, {
        int time = 540,
      }) => {
        'contest_id': contestId.value,
        'assignment_id': assignment.value,
        'contest_participation_id': participation.value,
        'components': {'time_flown': time},
        'score_revision': 4,
      };

      void expectUntrusted(core.SubmissionConflict seen) {
        for (final side in [seen.accepted, seen.competing]) {
          expect(side.components, isNull);
          expect(side.scoreRevision, isNull);
          expect(side.actorParticipationId, isNull);
        }
        expect(seen.assignmentId, isNull);
        expect(seen.participationId, isNull);
        expect(seen.pilotName, isNull);
      }

      test('with ids of another contest is not trusted', () async {
        await foreignAttempt();
        final other = await placeholderRowOf(foreign: true);
        final seen = await read(
          await keepPayloads(
            shaped(other.assignmentId, other.contestParticipationId),
            shaped(other.assignmentId, other.contestParticipationId, time: 1),
          ),
        );

        expectUntrusted(seen);
      });

      test('with ids that do not exist is not trusted', () async {
        final seen = await read(
          await keepPayloads(
            shaped(core.Id.create(), core.Id.create()),
            shaped(core.Id.create(), core.Id.create(), time: 1),
          ),
        );

        expectUntrusted(seen);
      });

      test('with one local and one foreign id is not trusted', () async {
        await foreignAttempt();
        final own = await placeholderRowOf();
        final other = await placeholderRowOf(foreign: true);
        final seen = await read(
          await keepPayloads(
            shaped(own.assignmentId, other.contestParticipationId),
            shaped(other.assignmentId, own.contestParticipationId),
          ),
        );

        expectUntrusted(seen);
      });

      test(
        'with this contest\'s assignment and participation is trusted',
        () async {
          final own = await placeholderRowOf();
          final seen = await read(
            await keepPayloads(
              shaped(own.assignmentId, own.contestParticipationId),
              shaped(own.assignmentId, own.contestParticipationId, time: 500),
            ),
          );

          expect(seen.accepted.components, {'time_flown': 540});
          expect(seen.competing.components, {'time_flown': 500});
          expect(seen.accepted.scoreRevision, 4);
          expect(seen.assignmentId, own.assignmentId);
          expect(seen.participationId, own.contestParticipationId);
        },
      );
    });

    test('an attempt of this contest still supplies its components', () async {
      final own = (await harness.server.stores.of('ScoreAttempt').all())
          .cast<core.ScoreAttempt>()
          .firstWhere((a) => a.contestId == contestId);
      final record = core.ConflictRecord(
        id: core.Id.create(),
        contestId: contestId,
        entityType: 'ScorePlaceholder',
        entityId: core.Id.create(),
        acceptedMutationId: mutationB,
        competingMutationId: mutationA,
        reasonCode: 'director_over_participant',
        requiresAction: false,
        resolution: core.ConflictResolution.automatic,
        createdAt: DateTime.utc(2026, 10, 14, 11),
        acceptedPayload: {'current_attempt_id': own.id.value},
        competingPayload: {'current_attempt_id': own.id.value},
      );
      await harness.serverRepository.syncAcceptorStore.transaction(
        (tx) => tx.saveConflict(record),
      );

      final seen = await read(record.id);

      expect(seen.competing.components, own.rawComponents);
    });

    test('a record that names no attempt stays well formed', () async {
      final seen = await read(await keep(mutations: [mA(), mB()]));

      expect(seen.accepted.components, {'time_flown': 540});
      expect(seen.record.isAcknowledged, isFalse);
    });

    test('a mutation that is not stored leaves only its side bare', () async {
      final seen = await read(await keep(mutations: [mB()]));

      expect(seen.competing.authority, isNull);
      expect(seen.competing.actorId, isNull);
      expect(seen.competing.at, isNull);
      expect(seen.competing.components, {'time_flown': 500});
      expect(seen.accepted.actorId, directorActor);
    });

    test("another contest's mutation supplies no attribution", () async {
      final foreign = record(
        mutationA,
        scoreA,
        core.Authority.participant,
        participantActor,
        DateTime.utc(2026, 10, 14, 9),
        contest: core.Id.create(),
        sequence: 1,
      );
      final seen = await read(await keep(mutations: [foreign, mB()]));

      expect(seen.competing.actorId, isNull);
      expect(seen.accepted.actorId, directorActor);
    });
  });

  test(
    'two replicas acknowledging at once write one acknowledgement',
    () async {
      final id = (await harness.service.submissionConflicts(
        accountId: harness.account,
        contestId: contestId,
      )).single.record.id;
      final one = await harness.server.reopen();
      final two = await harness.server.reopen();
      addTearDown(one.db.close);
      addTearDown(two.db.close);
      SyncAcceptorService replica(Installation i, DateTime at) =>
          SyncAcceptorService(
            Repository(i.db),
            versions: const SyncVersions.exactly(1),
            clock: () => at,
          );
      final first = replica(one, DateTime.utc(2026, 10, 15, 8));
      final second = replica(two, DateTime.utc(2026, 10, 15, 9));
      final before = await harness.serverRepository.syncAcceptorStore
          .transaction((tx) => tx.highestSequence(scope));
      final auditsBefore = (await audits()).length;

      // Hold the scope's lock so both requests read the record before either
      // can write.
      final release = Completer<void>();
      final held = Completer<void>();
      final holder = harness.serverRepository.syncAcceptorStore.transaction((
        tx,
      ) async {
        await tx.highestSequence(scope);
        held.complete();
        await release.future;
      });
      await held.future;
      final a = first.acknowledgeConflict(
        accountId: harness.account,
        contestId: contestId,
        conflictId: id,
      );
      final b = second.acknowledgeConflict(
        accountId: harness.account,
        contestId: contestId,
        conflictId: id,
      );
      await Future<void>.delayed(const Duration(milliseconds: 500));
      release.complete();
      await holder;
      final results = await Future.wait([a, b]);

      expect(results[0].acknowledgedAt, results[1].acknowledgedAt);
      final stored = await harness.serverRepository.syncAcceptorStore
          .transaction((tx) => tx.findConflict(id));
      expect(stored!.acknowledgedAt, results[0].acknowledgedAt);
      expect(
        await harness.serverRepository.syncAcceptorStore.transaction(
          (tx) => tx.highestSequence(scope),
        ),
        before + 1,
      );
      expect((await audits()).length, auditsBefore + 1);
    },
    skip: backend == Backend.postgres ? false : 'needs two connections',
  );
}

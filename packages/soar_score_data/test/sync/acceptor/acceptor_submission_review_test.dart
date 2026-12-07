import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:test/test.dart';

import '../../support/acceptor_harness.dart';
import '../../support/backends.dart';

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
}

import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/services/sync/discard_operation.dart';
import 'package:soar_score_core/services/sync/exchange_context.dart';
import 'package:soar_score_core/services/sync/sync_log.dart';
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../../support/acceptor_harness.dart';
import '../../support/backends.dart';
import '../../support/fixtures.dart' show Installation, metadata;

class _ReceiptFailureStore implements core.SyncAcceptorStore {
  _ReceiptFailureStore(this.inner);
  final core.SyncAcceptorStore inner;

  @override
  Future<T> bufferedTransaction<T>(
    Map<String, Set<core.Id>> rows,
    Future<T> Function(core.SyncAcceptorTransaction tx) body,
  ) => inner.bufferedTransaction(rows, body);

  @override
  Future<T> transaction<T>(
    Future<T> Function(core.SyncAcceptorTransaction tx) body,
  ) => inner.transaction((tx) => body(_ReceiptFailureTransaction(tx)));

  @override
  Future<core.ContestArchiveBuild> buildContestArchive(
    core.Id contestId, {
    required bool full,
  }) => inner.buildContestArchive(contestId, full: full);

  @override
  Future<core.ContestImportReceipt> importContestArchive(
    core.ContestArchiveImport archive,
  ) => inner.importContestArchive(archive);
}

class _ReceiptFailureTransaction implements core.SyncAcceptorTransaction {
  _ReceiptFailureTransaction(this.inner);
  final core.SyncAcceptorTransaction inner;

  @override
  Future<core.MutationRecord?> findMutation(
    core.SyncScopeKey scope,
    String id,
  ) => inner.findMutation(scope, id);
  @override
  Future<List<core.MutationRecord>> decidedMutationsFor(
    core.SyncScopeKey scope,
    String type,
    core.Id id,
  ) => inner.decidedMutationsFor(scope, type, id);
  @override
  Future<void> markContestPublicationPending(
    core.Id contestId,
    DateTime at, {
    bool identity = false,
    Map<String, Object?>? identityContest,
  }) => inner.markContestPublicationPending(
    contestId,
    at,
    identity: identity,
    identityContest: identityContest,
  );
  @override
  Future<void> markPublicationPendingForAssignment(
    core.Id assignmentId,
    DateTime at,
  ) => inner.markPublicationPendingForAssignment(assignmentId, at);
  @override
  Future<void> lockParticipantOwner(core.Id ownerAccountId) =>
      inner.lockParticipantOwner(ownerAccountId);
  @override
  Future<core.Installation?> findInstallationForUpdate(core.Id id) =>
      inner.findInstallationForUpdate(id);
  @override
  Future<List<core.InstallationActivation>> listActivations(core.Id id) =>
      inner.listActivations(id);
  @override
  Future<int> highestSequence(core.SyncScopeKey scope) =>
      inner.highestSequence(scope);
  @override
  Future<void> recordMutation(core.MutationRecord record) {
    if (record.entityType == core.discardReceiptEntityType) {
      throw StateError('injected receipt failure');
    }
    return inner.recordMutation(record);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ReceiptFailureRepository extends Repository {
  _ReceiptFailureRepository(super.database);

  @override
  late final core.SyncAcceptorStore syncAcceptorStore = _ReceiptFailureStore(
    super.syncAcceptorStore,
  );
}

void main() => forEachBackend(_tests);

/// A pilot moved offline: the move reaches the server and the other
/// installations with the assignment it replaces.
void _tests(Backend backend) {
  late AcceptorHarness harness;
  late core.Id contestId;
  late core.ContestScopeKey scope;
  late core.MatrixAssignment source;

  setUp(() async {
    harness = await AcceptorHarness.open(
      backend,
      recalculation: RecalculationService.automatic,
    );
    contestId = await harness.drawContestOnClient(
      coreOptions: const {'review_requests_enabled': true},
    );
    scope = core.ContestScopeKey(contestId);
    await harness.uploadAll(contestId);
    source =
        (await harness.server.stores.of('MatrixAssignment').all()).first
            as core.MatrixAssignment;
  });
  tearDown(() => harness.close());

  Map<String, Object?> moveOf(core.MatrixAssignment from) => {
    ...from.toJson(),
    'id': core.Id.create().value,
    'assignment_type': 'Moved',
    'source_assignment_id': from.id.value,
    'reason': 'Moved to the later round',
    'created_at': '2026-10-14T16:00:00Z',
  };

  test(
    'a synced move closes the open review of the score it replaces',
    () async {
      final slot = (await harness.server.stores.of('ScorePlaceholder').all())
          .cast<core.ScorePlaceholder>()
          .firstWhere((p) => p.assignmentId == source.id);
      final review = core.ReviewRequest.fromJson({
        'id': core.Id.create().value,
        'contest_id': contestId.value,
        'score_placeholder_id': slot.id.value,
        'proposed_components': {'time_flown': 540},
        'participant_message': 'Please check',
        'requester_id': harness.account.value,
        'requester_kind': 'Account',
        'client_mutation_id': 'review-1',
        'base_score_revision': slot.scoreRevision,
        'requested_at': '2026-10-14T15:00:00Z',
        'state': 'Submitted',
        'revision': 0,
      });
      await harness.serverRepository.reviewRequestRepository.save(
        review,
        metadata: metadata(),
      );
      final before = await harness.serverRepository.reviewRequestRepository
          .listOpenForContest(contestId);
      expect(before.map((r) => r.id), [review.id]);

      final moved = moveOf(source);
      final out = await harness.exchange(
        scope,
        mutations: [
          harness.save('MatrixAssignment', moved, supersedes: source.id.value),
        ],
      );
      expect(out.results.single.outcome, core.MutationOutcome.accepted);

      final closed = await harness.serverRepository.reviewRequestRepository
          .findById(review.id);
      expect(closed!.state, core.ReviewRequestState.superseded);
      expect(closed.revision, before.single.revision + 1);
      expect(
        await harness.serverRepository.reviewRequestRepository
            .listOpenForContest(contestId),
        isEmpty,
      );
      // The review's change precedes the move's in the stream and reaches the
      // other installations.
      final pulled = await harness.exchange(
        scope,
        installation: harness.installationA,
        after: out.results.single.sequence! - 2,
      );
      expect(
        pulled.changes.where(
          (c) =>
              c.entityType == 'ReviewRequest' &&
              c.entityId == review.id &&
              c.payload['state'] == 'Superseded',
        ),
        hasLength(1),
      );
    },
  );

  core.MutationMetadata meta(String id, DateTime time) => core.MutationMetadata(
    clientMutationId: id,
    authority: core.Authority.director,
    clientTime: time,
    actorId: harness.account,
  );

  /// The director's installation scores [assignment] and uploads it.
  Future<void> scoreOnClient(
    core.MatrixAssignment assignment,
    String id,
  ) async {
    await ScoresService(harness.clientRepository).enterOfficialScore(
      contestId,
      assignment.id,
      clientMutationId: id,
      baseScoreRevision: 0,
      components: const {'time_flown': 540, 'launch_height': 200},
      actorId: harness.account,
      metadata: meta(id, DateTime.utc(2026, 10, 14, 8)),
    );
    final sent = await harness.outbox(scope);
    final out = await harness.exchange(scope, mutations: sent);
    await harness.acknowledge(sent, out.results);
  }

  /// A pilot's open review of the score on [assignment], stored on the server.
  Future<core.ReviewRequest> reviewOnServer(
    core.MatrixAssignment assignment,
    String id,
  ) async {
    final slot = (await harness.serverRepository.scorePlaceholderRepository
        .findForAssignment(assignment.id))!;
    return harness.serverRepository.reviewRequestRepository.save(
      core.ReviewRequest.fromJson({
        'id': core.Id.create().value,
        'contest_id': contestId.value,
        'score_placeholder_id': slot.id.value,
        'proposed_components': {'time_flown': 560},
        'participant_message': 'Please check',
        'requester_id': harness.account.value,
        'requester_kind': 'Account',
        'client_mutation_id': id,
        'base_score_revision': slot.scoreRevision,
        'requested_at': '2026-10-14T15:00:00Z',
        'state': 'Submitted',
        'revision': 0,
      }),
      metadata: metadata(),
    );
  }

  Future<List<core.MatrixAssignment>> assignments() async =>
      (await harness.server.stores.of('MatrixAssignment').all())
          .cast<core.MatrixAssignment>();

  test(
    'a native move after the review was pulled syncs, closing it once',
    () async {
      await scoreOnClient(source, 'score-1');
      final review = await reviewOnServer(source, 'review-1');
      // The director's installation pulls the open review.
      await harness.client.applier.apply(
        core.ReplicatedChange(
          scope: scope,
          sequence: await harness.server.count('mutation_records'),
          entityType: 'ReviewRequest',
          entityId: review.id,
          revision: review.revision,
          payload: (await harness.stored('ReviewRequest', review.id))!,
          isDelete: false,
        ),
      );

      final slot = (await harness.clientRepository.scorePlaceholderRepository
          .findForAssignment(source.id))!;
      await AssignmentMoveService(
        harness.clientRepository,
        clock: () => DateTime.utc(2026, 10, 14, 9),
      ).move(
        contestId,
        source.id,
        id: core.Id.create(),
        group: source.group,
        lane: source.lane,
        reason: core.discardScoreReason,
        expectedScoreRevision: slot.scoreRevision,
        actorId: harness.account,
        metadata: meta('move-1', DateTime.utc(2026, 10, 14, 9)),
      );
      final sent = await harness.outbox(scope);
      expect(sent.map((m) => m.entityType), contains('ReviewRequest'));

      final out = await harness.exchange(scope, mutations: sent);
      expect(
        out.results.map((r) => r.outcome),
        everyElement(core.MutationOutcome.accepted),
      );
      final closed = (await harness.serverRepository.reviewRequestRepository
          .findByClientMutationId(contestId, 'review-1'))!;
      expect(closed.id, review.id);
      expect(closed.state, core.ReviewRequestState.superseded);
      // The server's decision stands, and it is written once.
      expect(closed.decisionTime!.isAfter(DateTime.utc(2026, 10, 15)), isTrue);
      final audits = await harness.server.count('audit_events');
      final records = await harness.serverMutationCount();

      final again = await harness.exchange(scope, mutations: sent);
      expect(
        again.results.map((r) => r.outcome),
        everyElement(core.MutationOutcome.accepted),
      );
      expect(await harness.server.count('audit_events'), audits);
      expect(await harness.serverMutationCount(), records);
      expect(
        (await harness.serverRepository.reviewRequestRepository
            .listOpenForContest(contestId)),
        isEmpty,
      );

      // The originating installation and another replica end with the
      // server's row, the server's decision time included.
      await harness.acknowledge(sent, out.results);
      final canonical = (await harness.stored('ReviewRequest', review.id))!;
      Future<void> expectCanonical(Installation replica) async {
        final row = (await replica.stores
            .of('ReviewRequest')
            .findJson(review.id))!;
        for (final key in [
          'id',
          'revision',
          'state',
          'decision_time',
          'decision_actor_id',
          'decision_message',
        ]) {
          expect(row[key], canonical[key], reason: key);
        }
      }

      final pull = await harness.exchange(
        scope,
        installation: harness.installationA,
      );
      await harness.applyChanges(harness.client, scope, [
        for (final c in pull.changes)
          if (c.entityType == 'ReviewRequest') c,
      ]);
      await expectCanonical(harness.client);

      final receiver = await harness.openReceiver();
      final people = await harness.exchange(
        core.DirectorScopeKey(harness.account),
      );
      await harness.applyChanges(
        receiver,
        core.DirectorScopeKey(harness.account),
        people.changes,
      );
      final everything = await harness.exchange(scope);
      await harness.applyChanges(receiver, scope, everything.changes);
      await expectCanonical(receiver);

      // Pulling and applying again changes nothing, and the aggregate sent
      // again writes no second audit.
      await harness.applyChanges(harness.client, scope, [
        for (final c in pull.changes)
          if (c.entityType == 'ReviewRequest') c,
      ]);
      await harness.exchange(scope, mutations: sent);
      await expectCanonical(harness.client);
      expect(await harness.server.count('audit_events'), audits);
      await receiver.close();
    },
  );

  // An outbox written before corrections were grouped: the same records,
  // sent as separate operations.
  SyncMutation ungrouped(SyncMutation m) => SyncMutation(
    id: m.id,
    clientMutationId: m.clientMutationId,
    entityType: m.entityType,
    entityId: m.entityId,
    baseRevision: m.baseRevision,
    authority: m.authority,
    clientTime: m.clientTime,
    dependsOnMutationId: m.dependsOnMutationId,
    payload: m.payload,
  );

  for (final bulk in [false, true]) {
    test('a legacy ${bulk ? 'bulk entry' : 'correction'} sent in pieces never '
        'leaves a review open on the replaced score', () async {
      final target = (await assignments()).first;
      await scoreOnClient(target, 'score-1');
      final server = harness.serverRepository;
      // The score stands as one the contest accepted automatically, which a
      // participant may ask to have reviewed.
      final standing = (await server.officialScoreRepository
          .currentForPlaceholder(
            (await server.scorePlaceholderRepository.findForAssignment(
              target.id,
            ))!.id,
          ))!;
      await harness.server.stores.of('OfficialScore').upsertJson({
        ...standing.toJson(),
        'selection_origin': 'Automatic',
        'set_by': null,
      });
      await ContestsService(server).applyAction(
        contestId,
        core.ContestAction.openScoring,
        baseRevision: (await server.contestRepository.findById(contestId))!
            .revision,
        metadata: meta('open', DateTime.utc(2026, 10, 14, 8, 30)),
      );
      final invitations = InvitationService(
        server,
        core.InvitationCodec.fromText(
          'a-test-secret-that-is-at-least-32-bytes-long',
        ),
      );
      final issued = await invitations.issue(
        contestId: contestId,
        participationId: target.contestParticipationId,
        issuedBy: harness.account,
        clientMutationId: 'issue-1',
      );
      final access = (await invitations.resolve(issued.credential)).access;
      final round =
          (await harness.server.stores
                  .of('Round')
                  .findJson(target.scheduledRoundId))!['ordinal']!
              as int;
      Future<core.ReviewRequestResult> ask(String id) =>
          ReviewService(server).request(
            access,
            round,
            clientMutationId: id,
            baseScoreRevision: 1,
            components: const {'time_flown': 580, 'launch_height': 200},
            message: 'Please check',
          );

      // A real request, accepted before the correction arrives.
      final first = await ask('review-1');
      expect(first.replayed, isFalse);
      final slot = (await server.scorePlaceholderRepository.findForAssignment(
        target.id,
      ))!;
      expect(slot.state, core.ScorePlaceholderState.inReview);

      const corrected = {'time_flown': 560, 'launch_height': 200};
      final time = DateTime.utc(2026, 10, 14, 9);
      if (bulk) {
        await ScoresService(harness.clientRepository).enterOfficialScores(
          contestId,
          [
            core.BulkScoreEntry(
              assignmentId: target.id,
              clientMutationId: 'fix-1',
              baseScoreRevision: 1,
              components: corrected,
              reason: 'Timing fix',
            ),
          ],
          actorId: harness.account,
          metadata: meta('bulk-1', time),
        );
      } else {
        await ScoresService(harness.clientRepository).enterOfficialScore(
          contestId,
          target.id,
          clientMutationId: 'fix-1',
          baseScoreRevision: 1,
          components: corrected,
          reason: 'Timing fix',
          actorId: harness.account,
          metadata: meta('fix-1', time),
        );
      }
      final legacy = [
        for (final m in await harness.outbox(scope)) ungrouped(m),
      ];
      final scoreParts = [
        for (final m in legacy)
          if (m.entityType != 'ScorePlaceholder') m,
      ];
      final slotPart = [
        for (final m in legacy)
          if (m.entityType == 'ScorePlaceholder') m,
      ];
      expect(slotPart, hasLength(1));

      // The official score arrives alone.
      final one = await harness.exchange(scope, mutations: scoreParts);
      expect(
        one.results.map((r) => r.outcome),
        everyElement(core.MutationOutcome.accepted),
      );
      final reviews = server.reviewRequestRepository;
      expect(await reviews.listOpenForContest(contestId), isEmpty);

      // A participant asks for a review of the revision the slot still
      // holds: refused, while the score has moved ahead of the slot.
      await expectLater(
        ask('review-2'),
        throwsA(
          isA<core.ContestStateError>().having(
            (e) => e.code,
            'code',
            'score_changed',
          ),
        ),
      );
      // A request that slipped in some other way (an older service) is
      // closed when the slot advances.
      final held = (await server.scorePlaceholderRepository.findForAssignment(
        target.id,
      ))!;
      await reviews.recordRequest(
        core.ReviewRequest.fromJson({
          ...first.review.toJson(),
          'id': core.Id.create().value,
          'client_mutation_id': 'review-3',
          'state': 'Submitted',
          'decision_actor_id': null,
          'decision_time': null,
          'decision_message': null,
          'revision': 0,
        }),
        core.ScorePlaceholder.fromJson({...held.toJson(), 'state': 'InReview'}),
        metadata: core.MutationMetadata(
          clientMutationId: 'review-3',
          authority: core.Authority.participant,
          clientTime: DateTime.utc(2026, 10, 14, 8, 45),
        ),
      );
      expect(await reviews.listOpenForContest(contestId), hasLength(1));

      // The slot arrives in a later exchange.
      final two = await harness.exchange(scope, mutations: slotPart);
      expect(
        two.results.map((r) => r.outcome),
        everyElement(core.MutationOutcome.accepted),
      );
      final after = (await server.scorePlaceholderRepository.findForAssignment(
        target.id,
      ))!;
      final official = await server.officialScoreRepository
          .currentForPlaceholder(after.id);
      expect(after.scoreRevision, 2);
      expect(official!.scoreRevision, 2);
      expect(await reviews.listOpenForContest(contestId), isEmpty);

      // The accepted request still answers with its own id, closed.
      final replay = await ask('review-1');
      expect(replay.replayed, isTrue);
      expect(replay.review.id, first.review.id);
      expect(replay.review.state, core.ReviewRequestState.superseded);

      // Sending everything again adds no write and no audit.
      final audits = await harness.server.count('audit_events');
      final records = await harness.serverMutationCount();
      await harness.exchange(scope, mutations: scoreParts);
      await harness.exchange(scope, mutations: slotPart);
      expect(await harness.server.count('audit_events'), audits);
      expect(await harness.serverMutationCount(), records);
    });
  }

  for (final bulk in [false, true]) {
    test('a native ${bulk ? 'bulk entry' : 'correction'} is one aggregate with '
        'its placeholder and closes a review the server alone holds', () async {
      final target = (await assignments()).first;
      await scoreOnClient(target, 'score-1');
      final slot = (await harness.serverRepository.scorePlaceholderRepository
          .findForAssignment(target.id))!;
      // A participant's request, as the service records it: the review, and
      // the slot held in review, on the score the director is correcting.
      final review = core.ReviewRequest.fromJson({
        'id': core.Id.create().value,
        'contest_id': contestId.value,
        'score_placeholder_id': slot.id.value,
        'proposed_components': {'time_flown': 560},
        'participant_message': 'Please check',
        'requester_id': harness.account.value,
        'requester_kind': 'Account',
        'client_mutation_id': 'review-1',
        'base_score_revision': slot.scoreRevision,
        'requested_at': '2026-10-14T15:00:00Z',
        'state': 'Submitted',
        'revision': 0,
      });
      await harness.serverRepository.reviewRequestRepository.recordRequest(
        review,
        core.ScorePlaceholder.fromJson({...slot.toJson(), 'state': 'InReview'}),
        metadata: core.MutationMetadata(
          clientMutationId: 'review-1',
          authority: core.Authority.participant,
          clientTime: DateTime.utc(2026, 10, 14, 8, 30),
        ),
      );

      // The installation has not pulled it, so its correction knows no review.
      const corrected = {'time_flown': 560, 'launch_height': 200};
      final time = DateTime.utc(2026, 10, 14, 9);
      if (bulk) {
        final outcomes = await ScoresService(harness.clientRepository)
            .enterOfficialScores(
              contestId,
              [
                core.BulkScoreEntry(
                  assignmentId: target.id,
                  clientMutationId: 'fix-1',
                  baseScoreRevision: slot.scoreRevision,
                  components: corrected,
                  reason: 'Timing fix',
                ),
              ],
              actorId: harness.account,
              metadata: meta('bulk-1', time),
            );
        expect(outcomes.single.statusCode, 201);
      } else {
        await ScoresService(harness.clientRepository).enterOfficialScore(
          contestId,
          target.id,
          clientMutationId: 'fix-1',
          baseScoreRevision: slot.scoreRevision,
          components: corrected,
          reason: 'Timing fix',
          actorId: harness.account,
          metadata: meta('fix-1', time),
        );
      }
      final sent = await harness.outbox(scope);
      expect(sent.map((m) => m.entityType), isNot(contains('ReviewRequest')));
      // The attempt, the official score and the placeholder go together, so
      // the service never holds the new score under the old placeholder.
      final together = [
        for (final m in sent)
          if ({
            'ScoreAttempt',
            'OfficialScore',
            'ScorePlaceholder',
          }.contains(m.entityType))
            m,
      ];
      expect(together.map((m) => m.entityType).toSet(), {
        'ScoreAttempt',
        'OfficialScore',
        'ScorePlaceholder',
      });
      expect(together.map((m) => m.aggregateId).toSet(), hasLength(1));
      expect(together.first.aggregateId, isNotNull);

      final out = await harness.exchange(scope, mutations: sent);
      expect(
        out.results.map((r) => r.outcome),
        everyElement(core.MutationOutcome.accepted),
      );
      final after = (await harness.serverRepository.scorePlaceholderRepository
          .findForAssignment(target.id))!;
      final official = await harness.serverRepository.officialScoreRepository
          .currentForPlaceholder(after.id);
      expect(after.scoreRevision, slot.scoreRevision + 1);
      expect(official!.scoreRevision, after.scoreRevision);
      expect(after.state, isNot(core.ScorePlaceholderState.inReview));
      final closed = (await harness.serverRepository.reviewRequestRepository
          .findByClientMutationId(contestId, 'review-1'))!;
      expect(closed.id, review.id);
      expect(closed.state, core.ReviewRequestState.superseded);
      expect(
        await harness.serverRepository.reviewRequestRepository
            .listOpenForContest(contestId),
        isEmpty,
      );
      // The closing travels with the correction, in its aggregate.
      await harness.register(harness.installationB, 'Phone');
      final pulled = await harness.exchange(
        scope,
        installation: harness.installationB,
      );
      final aggregate = pulled.changes
          .firstWhere(
            (c) =>
                c.entityType == 'OfficialScore' &&
                c.payload['score_revision'] == slot.scoreRevision + 1,
          )
          .aggregateId;
      expect(
        pulled.changes
            .where((c) => c.entityType == 'ReviewRequest')
            .map((c) => c.aggregateId),
        contains(aggregate),
      );
    });

    test(
      'a native ${bulk ? 'bulk entry' : 'correction'} closes a review it never '
      'saw',
      () async {
        final target = (await assignments()).first;
        await scoreOnClient(target, 'score-1');
        final review = await reviewOnServer(target, 'review-1');
        final slot = (await harness.serverRepository.scorePlaceholderRepository
            .findForAssignment(target.id))!;

        // The correction is made on the installation before it pulls.
        final time = DateTime.utc(2026, 10, 14, 9);
        const corrected = {'time_flown': 560, 'launch_height': 200};
        if (bulk) {
          final outcomes = await ScoresService(harness.clientRepository)
              .enterOfficialScores(
                contestId,
                [
                  core.BulkScoreEntry(
                    assignmentId: target.id,
                    clientMutationId: 'fix-1',
                    baseScoreRevision: slot.scoreRevision,
                    components: corrected,
                    reason: 'Timing fix',
                  ),
                ],
                actorId: harness.account,
                metadata: meta('bulk-1', time),
              );
          expect(outcomes.single.statusCode, 201);
        } else {
          await ScoresService(harness.clientRepository).enterOfficialScore(
            contestId,
            target.id,
            clientMutationId: 'fix-1',
            baseScoreRevision: slot.scoreRevision,
            components: corrected,
            reason: 'Timing fix',
            actorId: harness.account,
            metadata: meta('fix-1', time),
          );
        }
        final sent = await harness.outbox(scope);
        final out = await harness.exchange(scope, mutations: sent);
        expect(
          out.results.map((r) => r.outcome),
          everyElement(core.MutationOutcome.accepted),
        );

        final closed = (await harness.serverRepository.reviewRequestRepository
            .findByClientMutationId(contestId, 'review-1'))!;
        expect(closed.id, review.id);
        expect(closed.state, core.ReviewRequestState.superseded);
        expect(
          await harness.serverRepository.reviewRequestRepository
              .listOpenForContest(contestId),
          isEmpty,
        );
        final audits = await harness.server.count('audit_events');
        final records = await harness.serverMutationCount();
        await harness.exchange(scope, mutations: sent);
        expect(await harness.server.count('audit_events'), audits);
        expect(await harness.serverMutationCount(), records);
      },
    );
  }

  test(
    'marks the old assignment and sends both to the other installation',
    () async {
      final moved = moveOf(source);

      final out = await harness.exchange(
        scope,
        mutations: [
          harness.save('MatrixAssignment', moved, supersedes: source.id.value),
        ],
      );

      expect(out.results.single.outcome, core.MutationOutcome.accepted);
      final old = await harness.stored('MatrixAssignment', source.id);
      expect(old!['superseded_by_assignment_id'], moved['id']);
      final pulled = await harness.exchange(
        scope,
        installation: harness.installationA,
        after: out.results.single.sequence! - 1,
      );
      expect(pulled.changes.single.payload['supersedes'], source.id.value);

      final receiver = await harness.openReceiver();
      final people = await harness.exchange(
        core.DirectorScopeKey(harness.account),
      );
      await harness.applyChanges(
        receiver,
        core.DirectorScopeKey(harness.account),
        people.changes,
      );
      final all = await harness.exchange(scope);
      await harness.applyChanges(receiver, scope, all.changes);
      final received = await receiver.stores
          .of('MatrixAssignment')
          .findJson(source.id);
      expect(received!['superseded_by_assignment_id'], moved['id']);
      await receiver.close();
    },
  );

  test('a second move of the same assignment is a conflict', () async {
    await harness.exchange(
      scope,
      mutations: [
        harness.save(
          'MatrixAssignment',
          moveOf(source),
          supersedes: source.id.value,
        ),
      ],
    );

    final out = await harness.exchange(
      scope,
      mutations: [
        harness.save(
          'MatrixAssignment',
          moveOf(source),
          supersedes: source.id.value,
        ),
      ],
    );

    expect(out.results.single.outcome, core.MutationOutcome.conflict);
    expect(out.results.single.reasonCode, 'unique_violation');
    expect(out.conflicts.single.requiresAction, isTrue);
  });

  test('a discard intent resets the confirmed score once', () async {
    await ScoresService(harness.serverRepository).enterOfficialScore(
      contestId,
      source.id,
      clientMutationId: 'score-before-discard',
      baseScoreRevision: 0,
      components: const {'time_flown': 540, 'launch_height': 200},
      actorId: harness.account,
      metadata: core.MutationMetadata(
        clientMutationId: 'score-before-discard',
        authority: core.Authority.director,
        clientTime: DateTime.utc(2026, 10, 14),
        actorId: harness.account,
      ),
    );
    final slotBefore = (await harness
        .serverRepository
        .scorePlaceholderRepository
        .findForAssignment(source.id))!;
    final results = ResultsService(harness.serverRepository);
    await results.recalculate(contestId);
    expect(
      await harness.serverRepository.flightResultRepository.findForPlaceholder(
        slotBefore.id,
      ),
      isNotNull,
    );
    final operationId = core.Id.create();
    final replacementId = core.Id.create();
    final mutation = SyncMutation(
      id: core.Id.create(),
      clientMutationId: 'discard-intent',
      entityType: core.discardReceiptEntityType,
      entityId: operationId,
      authority: core.Authority.director,
      clientTime: DateTime.utc(2026, 10, 14),
      payload: core.VersionedPayload(
        version: 1,
        data: {
          'operation': core.SyncCapabilities.discardScore,
          'operation_version': 1,
          'assignment_id': source.id.value,
          'replacement_assignment_id': replacementId.value,
          'expected_score_revision': 1,
        },
      ).toJson(),
    );

    final first = await harness.exchange(scope, mutations: [mutation]);
    expect(first.results.single.outcome, core.MutationOutcome.accepted);
    expect(
      await harness.serverRepository.flightResultRepository.findForPlaceholder(
        slotBefore.id,
      ),
      isNull,
    );
    expect(
      (await harness.stored(
        'MatrixAssignment',
        source.id,
      ))!['superseded_by_assignment_id'],
      replacementId.value,
    );
    final second = await harness.exchange(scope, mutations: [mutation]);
    expect(second.results.single.outcome, core.MutationOutcome.accepted);
    expect(second.results.single.replayed, isTrue);
    final oldSlot = (await harness.serverRepository.scorePlaceholderRepository
        .findForAssignment(source.id))!;
    final lateWrite = await harness.exchange(
      scope,
      mutations: [
        harness.save(
          'ScorePlaceholder',
          oldSlot.toJson(),
          base: oldSlot.revision,
        ),
      ],
    );
    expect(lateWrite.results.single.outcome, core.MutationOutcome.conflict);
    expect(lateWrite.conflicts.single.requiresAction, isTrue);
    expect(
      lateWrite.results.single.reasonCode,
      core.SyncReasonCode.staleSource.code,
    );
    final conflictId = lateWrite.conflicts.single.id;
    final unsafe = await harness.service.resolveConflict(
      accountId: harness.account,
      conflictId: conflictId,
      clientMutationId: 'late-score-take-competing',
      choice: core.ConflictResolutionChoice.tookCompeting,
    );
    expect(unsafe.outcome, core.MutationOutcome.rejected);
    final acknowledged = await harness.service.resolveConflict(
      accountId: harness.account,
      conflictId: conflictId,
      clientMutationId: 'late-score-acknowledge',
      choice: core.ConflictResolutionChoice.keptAccepted,
    );
    expect(acknowledged.outcome, core.MutationOutcome.accepted);
  });

  test('a receipt failure rolls back the discard before retry', () async {
    await ScoresService(harness.serverRepository).enterOfficialScore(
      contestId,
      source.id,
      clientMutationId: 'before-receipt-failure',
      baseScoreRevision: 0,
      components: const {'time_flown': 540, 'launch_height': 200},
      actorId: harness.account,
      metadata: core.MutationMetadata(
        clientMutationId: 'before-receipt-failure',
        authority: core.Authority.director,
        clientTime: DateTime.utc(2026),
        actorId: harness.account,
      ),
    );
    final replacement = core.Id.create();
    final mutation = SyncMutation(
      id: core.Id.create(),
      clientMutationId: 'discard-receipt-failure',
      entityType: core.discardReceiptEntityType,
      entityId: replacement,
      authority: core.Authority.director,
      clientTime: DateTime.utc(2026),
      payload: core.VersionedPayload(
        version: 1,
        data: {
          'operation': core.SyncCapabilities.discardScore,
          'operation_version': 1,
          'assignment_id': source.id.value,
          'replacement_assignment_id': replacement.value,
          'expected_score_revision': 1,
        },
      ).toJson(),
    );
    final failing = _ReceiptFailureRepository(harness.server.db);
    final operation = DiscardOperation(
      failing.syncAcceptorStore,
      failing,
      SyncLog(),
    );
    final context = ExchangeContext(
      scope: scope,
      accountId: harness.account,
      installationId: harness.installationA,
      clock: () => DateTime.utc(2026),
      newId: core.Id.create,
    );
    await expectLater(operation.decide(context, mutation), throwsStateError);
    expect(await harness.stored('MatrixAssignment', replacement), isNull);
    expect(
      (await harness.stored(
        'MatrixAssignment',
        source.id,
      ))!['superseded_by_assignment_id'],
      isNull,
    );
    final retried = await harness.exchange(scope, mutations: [mutation]);
    expect(retried.results.single.outcome, core.MutationOutcome.accepted);
    expect(
      (await harness.stored(
        'MatrixAssignment',
        source.id,
      ))!['superseded_by_assignment_id'],
      replacement.value,
    );
  });

  test('a late score for a pilot moved to another group is refused', () async {
    final sourceSlot = (await harness
        .serverRepository
        .scorePlaceholderRepository
        .findForAssignment(source.id))!;
    final moved = {
      ...moveOf(source),
      'group': source.group == 1 ? 2 : 1,
      'reason': 'Discarded by the contest director.',
    };
    final move = await harness.exchange(
      scope,
      mutations: [
        harness.save('MatrixAssignment', moved, supersedes: source.id.value),
      ],
    );
    expect(move.results.single.outcome, core.MutationOutcome.accepted);
    final late = await harness.exchange(
      scope,
      mutations: [
        harness.save(
          'ScorePlaceholder',
          sourceSlot.toJson(),
          base: sourceSlot.revision,
        ),
      ],
    );
    expect(late.results.single.outcome, core.MutationOutcome.rejected);
    expect(
      late.results.single.reasonCode,
      core.SyncReasonCode.staleSource.code,
    );
    expect(late.conflicts, isEmpty);
  });

  test(
    'same-slot reset identifies a discarded score independently of reason',
    () async {
      await ScoresService(harness.serverRepository).enterOfficialScore(
        contestId,
        source.id,
        clientMutationId: 'before-reset',
        baseScoreRevision: 0,
        components: const {'time_flown': 540, 'launch_height': 200},
        actorId: harness.account,
        metadata: core.MutationMetadata(
          clientMutationId: 'before-reset',
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026),
          actorId: harness.account,
        ),
      );
      final oldSlot = (await harness.serverRepository.scorePlaceholderRepository
          .findForAssignment(source.id))!;
      await AssignmentMoveService(harness.serverRepository).move(
        contestId,
        source.id,
        id: core.Id.create(),
        group: source.group,
        lane: source.lane,
        reason: 'Incorrect entry',
        expectedScoreRevision: 1,
        actorId: harness.account,
        metadata: core.MutationMetadata(
          clientMutationId: 'reset-with-other-reason',
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026),
          actorId: harness.account,
        ),
      );
      final late = await harness.exchange(
        scope,
        mutations: [
          harness.save(
            'ScorePlaceholder',
            oldSlot.toJson(),
            base: oldSlot.revision,
          ),
        ],
      );
      expect(late.results.single.outcome, core.MutationOutcome.conflict);
      expect(late.conflicts.single.requiresAction, isTrue);
    },
  );

  test('a stale discard intent leaves the source assignment current', () async {
    final replacementId = core.Id.create();
    final mutation = SyncMutation(
      id: core.Id.create(),
      clientMutationId: 'discard-stale',
      entityType: core.discardReceiptEntityType,
      entityId: core.Id.create(),
      authority: core.Authority.director,
      clientTime: DateTime.utc(2026, 10, 14),
      payload: core.VersionedPayload(
        version: 1,
        data: {
          'operation': core.SyncCapabilities.discardScore,
          'operation_version': 1,
          'assignment_id': source.id.value,
          'replacement_assignment_id': replacementId.value,
          'expected_score_revision': 1,
        },
      ).toJson(),
    );

    final out = await harness.exchange(scope, mutations: [mutation]);

    expect(out.results.single.outcome, core.MutationOutcome.rejected);
    expect(out.results.single.reasonCode, core.SyncReasonCode.staleSource.code);
    expect(
      (await harness.stored(
        'MatrixAssignment',
        source.id,
      ))!['superseded_by_assignment_id'],
      isNull,
    );
    expect(await harness.stored('MatrixAssignment', replacementId), isNull);
  });

  test('discard preserves the contest lock reason', () async {
    final contest = await harness.server.stores
        .of('Contest')
        .findJson(contestId);
    await harness.server.stores.of('Contest').upsertJson({
      ...contest!,
      'admin_lock': 'Locked',
    });
    final replacementId = core.Id.create();
    final mutation = SyncMutation(
      id: core.Id.create(),
      clientMutationId: 'discard-locked',
      entityType: core.discardReceiptEntityType,
      entityId: replacementId,
      authority: core.Authority.director,
      clientTime: DateTime.utc(2026, 10, 14),
      payload: core.VersionedPayload(
        version: 1,
        data: {
          'operation': core.SyncCapabilities.discardScore,
          'operation_version': 1,
          'assignment_id': source.id.value,
          'replacement_assignment_id': replacementId.value,
          'expected_score_revision': 1,
        },
      ).toJson(),
    );
    final result = await harness.exchange(scope, mutations: [mutation]);
    expect(result.results.single.outcome, core.MutationOutcome.rejected);
    expect(result.results.single.reasonCode, 'contest_locked');
  });

  test('malformed cancellation is refused as invalid payload', () async {
    final replacementId = core.Id.create();
    final mutation = SyncMutation(
      id: core.Id.create(),
      clientMutationId: 'discard-invalid-cancellation',
      entityType: core.discardReceiptEntityType,
      entityId: replacementId,
      authority: core.Authority.director,
      clientTime: DateTime.utc(2026, 10, 14),
      payload: core.VersionedPayload(
        version: 1,
        data: {
          'operation': core.SyncCapabilities.discardScore,
          'operation_version': 1,
          'assignment_id': source.id.value,
          'replacement_assignment_id': replacementId.value,
          'expected_score_revision': 1,
          'cancel_pending_score_write_ids': [42],
        },
      ).toJson(),
    );
    final result = await harness.exchange(scope, mutations: [mutation]);
    expect(result.results.single.outcome, core.MutationOutcome.rejected);
    expect(result.results.single.reasonCode, 'invalid_payload');
  });

  test('discard refuses an incomplete synced score correction', () async {
    final score = await ScoresService(harness.serverRepository)
        .enterOfficialScore(
          contestId,
          source.id,
          clientMutationId: 'initial-score',
          baseScoreRevision: 0,
          components: const {'time_flown': 540, 'launch_height': 200},
          actorId: harness.account,
          metadata: core.MutationMetadata(
            clientMutationId: 'initial-score',
            authority: core.Authority.director,
            clientTime: DateTime.utc(2026, 10, 14),
            actorId: harness.account,
          ),
        );
    final firstAttempt = await harness.serverRepository.scoreAttemptRepository
        .findById(score.officialScore.scoreAttemptId);
    final inFlight = core.ScoreAttempt.fromJson({
      ...firstAttempt!.toJson(),
      'id': core.Id.create().value,
      'client_mutation_id': 'unfinished-correction',
      'base_score_revision': 1,
    });
    await harness.serverRepository.scoreAttemptRepository.append(
      inFlight,
      metadata: core.MutationMetadata(
        clientMutationId: 'unfinished-correction',
        authority: core.Authority.director,
        clientTime: DateTime.utc(2026, 10, 14),
        actorId: harness.account,
      ),
    );
    final replacementId = core.Id.create();
    final mutation = SyncMutation(
      id: core.Id.create(),
      clientMutationId: 'discard-during-correction',
      entityType: core.discardReceiptEntityType,
      entityId: core.Id.create(),
      authority: core.Authority.director,
      clientTime: DateTime.utc(2026, 10, 14),
      payload: core.VersionedPayload(
        version: 1,
        data: {
          'operation': core.SyncCapabilities.discardScore,
          'operation_version': 1,
          'assignment_id': source.id.value,
          'replacement_assignment_id': replacementId.value,
          'expected_score_revision': 1,
        },
      ).toJson(),
    );

    final result = await harness.exchange(scope, mutations: [mutation]);

    expect(
      result.results.single.reasonCode,
      core.SyncReasonCode.staleSource.code,
    );
    expect(await harness.stored('MatrixAssignment', replacementId), isNull);
    expect(
      (await harness.stored(
        'MatrixAssignment',
        source.id,
      ))!['superseded_by_assignment_id'],
      isNull,
    );
    final conflict = result.conflicts.single;
    expect(conflict.requiresAction, isTrue);
    final staleRetryId = core.Id.create();
    final staleRetry = SyncMutation(
      id: core.Id.create(),
      clientMutationId: 'discard-wrong-cancellation',
      entityType: core.discardReceiptEntityType,
      entityId: staleRetryId,
      authority: core.Authority.director,
      clientTime: DateTime.utc(2026, 10, 14),
      payload: core.VersionedPayload(
        version: 1,
        data: {
          'operation': core.SyncCapabilities.discardScore,
          'operation_version': 1,
          'assignment_id': source.id.value,
          'replacement_assignment_id': staleRetryId.value,
          'expected_score_revision': 1,
          'recovery_conflict_id': conflict.id.value,
          'cancel_pending_score_write_ids': [
            'attempt:${core.Id.create().value}',
          ],
        },
      ).toJson(),
    );
    final refused = await harness.exchange(scope, mutations: [staleRetry]);
    expect(refused.results.single.outcome, core.MutationOutcome.rejected);
    expect(await harness.stored('MatrixAssignment', staleRetryId), isNull);
    final retryId = core.Id.create();
    final retry = SyncMutation(
      id: core.Id.create(),
      clientMutationId: 'discard-confirmed-cancellation',
      entityType: core.discardReceiptEntityType,
      entityId: retryId,
      authority: core.Authority.director,
      clientTime: DateTime.utc(2026, 10, 14),
      payload: core.VersionedPayload(
        version: 1,
        data: {
          'operation': core.SyncCapabilities.discardScore,
          'operation_version': 1,
          'assignment_id': source.id.value,
          'replacement_assignment_id': retryId.value,
          'expected_score_revision': 1,
          'recovery_conflict_id': conflict.id.value,
          'cancel_pending_score_write_ids': ['attempt:${inFlight.id.value}'],
        },
      ).toJson(),
    );
    final accepted = await harness.exchange(scope, mutations: [retry]);
    expect(accepted.results.single.outcome, core.MutationOutcome.accepted);
    expect(
      (await harness.stored(
        'MatrixAssignment',
        source.id,
      ))!['superseded_by_assignment_id'],
      retryId.value,
    );
  });

  test('a direct recovery without a conflict id cancels the pending writes '
      'it names', () async {
    final score = await ScoresService(harness.serverRepository)
        .enterOfficialScore(
          contestId,
          source.id,
          clientMutationId: 'initial-score',
          baseScoreRevision: 0,
          components: const {'time_flown': 540, 'launch_height': 200},
          actorId: harness.account,
          metadata: core.MutationMetadata(
            clientMutationId: 'initial-score',
            authority: core.Authority.director,
            clientTime: DateTime.utc(2026, 10, 14),
            actorId: harness.account,
          ),
        );
    final firstAttempt = await harness.serverRepository.scoreAttemptRepository
        .findById(score.officialScore.scoreAttemptId);
    final inFlight = core.ScoreAttempt.fromJson({
      ...firstAttempt!.toJson(),
      'id': core.Id.create().value,
      'client_mutation_id': 'unfinished-correction',
      'base_score_revision': 1,
    });
    await harness.serverRepository.scoreAttemptRepository.append(
      inFlight,
      metadata: core.MutationMetadata(
        clientMutationId: 'unfinished-correction',
        authority: core.Authority.director,
        clientTime: DateTime.utc(2026, 10, 14),
        actorId: harness.account,
      ),
    );
    SyncMutation discard(String name, core.Id replacement, List<String> ids) =>
        SyncMutation(
          id: core.Id.create(),
          clientMutationId: name,
          entityType: core.discardReceiptEntityType,
          entityId: replacement,
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 14),
          payload: core.VersionedPayload(
            version: 1,
            data: {
              'operation': core.SyncCapabilities.discardScore,
              'operation_version': 1,
              'assignment_id': source.id.value,
              'replacement_assignment_id': replacement.value,
              'expected_score_revision': 1,
              'cancel_pending_score_write_ids': ids,
            },
          ).toJson(),
        );

    // The Scoring page read the pending writes itself; nothing names a
    // conflict. Writes that are not the pending ones leave the score.
    final wrongId = core.Id.create();
    final wrong = await harness.exchange(
      scope,
      mutations: [
        discard('direct-wrong', wrongId, ['attempt:${core.Id.create().value}']),
      ],
    );
    expect(wrong.results.single.outcome, isNot(core.MutationOutcome.accepted));
    expect(await harness.stored('MatrixAssignment', wrongId), isNull);

    final replacementId = core.Id.create();
    final accepted = await harness.exchange(
      scope,
      mutations: [
        discard('direct-recovery', replacementId, [
          'attempt:${inFlight.id.value}',
        ]),
      ],
    );
    expect(accepted.results.single.outcome, core.MutationOutcome.accepted);
    expect(
      (await harness.stored(
        'MatrixAssignment',
        source.id,
      ))!['superseded_by_assignment_id'],
      replacementId.value,
    );
  });

  test(
    'a recovery conflict id is honoured only with the writes it cancels',
    () async {
      final score = await ScoresService(harness.serverRepository)
          .enterOfficialScore(
            contestId,
            source.id,
            clientMutationId: 'initial-score',
            baseScoreRevision: 0,
            components: const {'time_flown': 540, 'launch_height': 200},
            actorId: harness.account,
            metadata: core.MutationMetadata(
              clientMutationId: 'initial-score',
              authority: core.Authority.director,
              clientTime: DateTime.utc(2026, 10, 14),
              actorId: harness.account,
            ),
          );
      final firstAttempt = await harness.serverRepository.scoreAttemptRepository
          .findById(score.officialScore.scoreAttemptId);
      final inFlight = core.ScoreAttempt.fromJson({
        ...firstAttempt!.toJson(),
        'id': core.Id.create().value,
        'client_mutation_id': 'unfinished-correction',
        'base_score_revision': 1,
      });
      await harness.serverRepository.scoreAttemptRepository.append(
        inFlight,
        metadata: core.MutationMetadata(
          clientMutationId: 'unfinished-correction',
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 14),
          actorId: harness.account,
        ),
      );
      SyncMutation discard(
        String name,
        core.MatrixAssignment of,
        core.Id replacement, {
        core.Id? conflictId,
        List<String>? ids,
      }) => SyncMutation(
        id: core.Id.create(),
        clientMutationId: name,
        entityType: core.discardReceiptEntityType,
        entityId: replacement,
        authority: core.Authority.director,
        clientTime: DateTime.utc(2026, 10, 14),
        payload: core.VersionedPayload(
          version: 1,
          data: {
            'operation': core.SyncCapabilities.discardScore,
            'operation_version': 1,
            'assignment_id': of.id.value,
            'replacement_assignment_id': replacement.value,
            'expected_score_revision': 1,
            'recovery_conflict_id': ?conflictId?.value,
            'cancel_pending_score_write_ids': ?ids,
          },
        ).toJson(),
      );
      Future<core.ConflictResolution> resolutionOf(core.Id id) async =>
          (await harness.serverRepository.syncAcceptorStore.transaction(
            (tx) => tx.findConflict(id),
          ))!.resolution;

      // The source's discard is blocked by its unfinished write: a conflict.
      final blocked = await harness.exchange(
        scope,
        mutations: [discard('blocked', source, core.Id.create())],
      );
      final conflictId = blocked.conflicts.single.id;

      // Another pilot's score, with nothing pending.
      final other = (await harness.server.stores.of('MatrixAssignment').all())
          .cast<core.MatrixAssignment>()
          .firstWhere((a) => a.id != source.id);
      await ScoresService(harness.serverRepository).enterOfficialScore(
        contestId,
        other.id,
        clientMutationId: 'other-score',
        baseScoreRevision: 0,
        components: const {'time_flown': 500, 'launch_height': 200},
        actorId: harness.account,
        metadata: core.MutationMetadata(
          clientMutationId: 'other-score',
          authority: core.Authority.director,
          clientTime: DateTime.utc(2026, 10, 14),
          actorId: harness.account,
        ),
      );

      // Naming the conflict without the writes it cancels is refused.
      final bareId = core.Id.create();
      final bare = await harness.exchange(
        scope,
        mutations: [discard('bare', other, bareId, conflictId: conflictId)],
      );
      expect(bare.results.single.outcome, core.MutationOutcome.rejected);
      expect(
        bare.results.single.reasonCode,
        core.SyncReasonCode.invalidPayload.code,
      );
      expect(await harness.stored('MatrixAssignment', bareId), isNull);

      // Naming another assignment's conflict is refused too.
      final foreignId = core.Id.create();
      final foreign = await harness.exchange(
        scope,
        mutations: [
          discard('foreign', other, foreignId, conflictId: conflictId, ids: []),
        ],
      );
      expect(foreign.results.single.outcome, core.MutationOutcome.rejected);
      expect(await harness.stored('MatrixAssignment', foreignId), isNull);
      expect(await resolutionOf(conflictId), core.ConflictResolution.pending);

      // The matching recovery discards the score and closes the conflict.
      final recoveredId = core.Id.create();
      final recovered = await harness.exchange(
        scope,
        mutations: [
          discard(
            'recovered',
            source,
            recoveredId,
            conflictId: conflictId,
            ids: ['attempt:${inFlight.id.value}'],
          ),
        ],
      );
      expect(recovered.results.single.outcome, core.MutationOutcome.accepted);
      expect(
        await resolutionOf(conflictId),
        isNot(core.ConflictResolution.pending),
      );
    },
  );

  test(
    'a reset based on a different score revision leaves the source live',
    () async {
      final moved = {
        ...moveOf(source),
        'existing_score_handling': 'Reset',
        'reset_score_revision': 1,
      };

      final out = await harness.exchange(
        scope,
        mutations: [
          harness.save('MatrixAssignment', moved, supersedes: source.id.value),
        ],
      );

      expect(out.results.single.outcome, core.MutationOutcome.conflict);
      expect(out.results.single.reasonCode, 'stale_base');
      expect(
        (await harness.stored(
          'MatrixAssignment',
          source.id,
        ))!['superseded_by_assignment_id'],
        isNull,
      );
      expect(
        await harness.stored(
          'MatrixAssignment',
          core.Id.parse(moved['id']! as String),
        ),
        isNull,
      );
    },
  );

  test(
    'a move of a scored assignment without a recorded reset is refused',
    () async {
      await scoreOnClient(source, 'score-1');
      final moved = moveOf(source);

      final out = await harness.exchange(
        scope,
        mutations: [
          harness.save('MatrixAssignment', moved, supersedes: source.id.value),
        ],
      );

      expect(out.results.single.outcome, core.MutationOutcome.rejected);
      expect(
        out.results.single.reasonCode,
        core.SyncReasonCode.scoredAssignment.code,
      );
      expect(out.conflicts, isEmpty);
      expect(
        (await harness.stored(
          'MatrixAssignment',
          source.id,
        ))!['superseded_by_assignment_id'],
        isNull,
      );
      expect(
        await harness.stored(
          'MatrixAssignment',
          core.Id.parse(moved['id']! as String),
        ),
        isNull,
      );
    },
  );

  test('the same move with the reset it cleared records is accepted', () async {
    await scoreOnClient(source, 'score-1');
    final slot = (await harness.serverRepository.scorePlaceholderRepository
        .findForAssignment(source.id))!;
    final moved = {
      ...moveOf(source),
      'existing_score_handling': 'Reset',
      'reset_score_revision': slot.scoreRevision,
    };

    final out = await harness.exchange(
      scope,
      mutations: [
        harness.save('MatrixAssignment', moved, supersedes: source.id.value),
      ],
    );

    expect(out.results.single.outcome, core.MutationOutcome.accepted);
    expect(
      (await harness.stored(
        'MatrixAssignment',
        source.id,
      ))!['superseded_by_assignment_id'],
      moved['id'],
    );
  });
}

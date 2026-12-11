import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/example_entities.dart';
import '../support/example_rows.dart';
import '../support/fixtures.dart';

void main() => forEachBackend(_tests);

void _tests(Backend backend) {
  late Installation inst;
  late core.ReviewRequestRepository repo;

  setUp(() async {
    inst = await Installation.open(backend, profile: DatabaseProfile.server);
    await loadExamples(inst);
    repo = Repository(inst.db).reviewRequestRepository;
  });
  tearDown(() => inst.close());

  final examples = [
    for (final row in exampleRows('review_request'))
      core.ReviewRequest.fromJson(row),
  ];
  final first = examples.first;

  /// A new request for [first]'s score that is still waiting on a decision.
  core.ReviewRequest openRequest({String state = 'Submitted'}) =>
      core.ReviewRequest.fromJson({
        ...first.toJson(),
        'id': core.Id.create().value,
        'state': state,
        'decision_actor_id': null,
        'decision_time': null,
        'decision_message': null,
        'resulting_attempt_id': null,
        'revision': 0,
      });

  test('reads back every example request unchanged', () async {
    for (final request in examples) {
      expect(await repo.findById(request.id), request);
    }
    expect(await repo.findById(core.Id.create()), isNull);
  });

  test('lists by contest and by score', () async {
    expect(await repo.listForContest(first.contestId), examples);
    expect(await repo.listForContest(core.Id.create()), isEmpty);
    expect(await repo.listForScorePlaceholder(first.scorePlaceholderId), [
      first,
    ]);
    expect(await repo.listForScorePlaceholder(core.Id.create()), isEmpty);
  });

  test('examples read as account requests with no retry key', () {
    expect(first.requesterKind, core.ReviewRequesterKind.account);
    expect(first.invitationId, isNull);
    expect(first.clientMutationId, isNull);
  });

  test('stores a guest requester and its retry key', () async {
    final invitation = core.Id.create();
    final guest = core.ReviewRequest.fromJson({
      ...openRequest().toJson(),
      'requester_kind': 'GuestHelper',
      'invitation_id': invitation.value,
      'client_mutation_id': 'retry-1',
    });
    final saved = await repo.save(guest, metadata: metadata());
    final found = await repo.findById(saved.id);
    expect(found?.requesterKind, core.ReviewRequesterKind.guestHelper);
    expect(found?.invitationId, invitation);
    expect(found?.clientMutationId, 'retry-1');
  });

  test('a retry key is unique within a contest', () async {
    final invitation = core.Id.create().value;
    core.ReviewRequest withKey(String state) => core.ReviewRequest.fromJson({
      ...openRequest(state: state).toJson(),
      'requester_kind': 'GuestPilot',
      'invitation_id': invitation,
      'client_mutation_id': 'retry-1',
    });
    await repo.save(withKey('Superseded'), metadata: metadata());
    await expectLater(
      repo.save(withKey('Superseded'), metadata: metadata()),
      throwsA(anything),
    );
  });

  test('the database refuses an invitation that does not match the kind', () async {
    for (final (kind, invitation) in [
      ('Account', 'invitation-1'),
      ('GuestPilot', null),
    ]) {
      await expectLater(
        inst.db.customStatement(
          'INSERT INTO review_requests (id, contest_id, score_placeholder_id, '
          'proposed_components, requester_id, requester_kind, invitation_id, '
          'base_score_revision, requested_at, state, revision) VALUES '
          "('${core.Id.create().value}', '${first.contestId.value}', "
          "'${first.scorePlaceholderId.value}', '{}', 'pilot', '$kind', "
          "${invitation == null ? 'NULL' : "'$invitation'"}, 1, "
          "'2026-01-01T00:00:00Z', 'Superseded', 0)",
        ),
        throwsA(anything),
      );
    }
  });

  test('a guest requester must name its invitation', () {
    expect(
      () => core.ReviewRequest.fromJson({
        ...first.toJson(),
        'requester_kind': 'GuestPilot',
      }),
      throwsArgumentError,
    );
  });

  test('finds the open request of a score', () async {
    expect(
      await repo.findOpenForScorePlaceholder(first.scorePlaceholderId),
      isNull,
    );
    expect(await repo.listOpenForContest(first.contestId), isEmpty);

    final open = await repo.save(openRequest(), metadata: metadata());

    expect(
      await repo.findOpenForScorePlaceholder(first.scorePlaceholderId),
      open,
    );
    expect(await repo.listOpenForContest(first.contestId), [open]);
  });

  test(
    'save stores a request, bumps the revision, refuses a stale one',
    () async {
      final saved = await repo.save(openRequest(), metadata: metadata());
      expect(await repo.findById(saved.id), saved);

      final underReview = core.ReviewRequest.fromJson({
        ...saved.toJson(),
        'state': 'UnderReview',
      });
      final updated = await repo.save(underReview, metadata: metadata());
      expect(updated.revision, saved.revision + 1);
      expect(updated.state, core.ReviewRequestState.underReview);

      await expectLater(
        repo.save(underReview, metadata: metadata()),
        throwsA(isA<core.StaleRevisionError>()),
      );
    },
  );

  test('save writes a mutation record', () async {
    final before = await inst.count('mutation_records');

    await repo.save(openRequest(), metadata: metadata());

    expect(await inst.count('mutation_records'), before + 1);
  });

  test('a score cannot have a second open request', () async {
    await repo.save(openRequest(), metadata: metadata());

    await expectLater(
      repo.save(openRequest(state: 'UnderReview'), metadata: metadata()),
      throwsA(anything),
    );
  });

  test('save refuses a request filed under another contest', () async {
    final other = core.ReviewRequest.fromJson({
      ...openRequest().toJson(),
      'contest_id': core.Id.create().value,
    });

    await expectLater(
      repo.save(other, metadata: metadata()),
      throwsA(isA<ArgumentError>()),
    );
    expect(await repo.findById(other.id), isNull);
  });

  test('save refuses a request for an unknown score', () async {
    final unknown = core.ReviewRequest.fromJson({
      ...openRequest().toJson(),
      'score_placeholder_id': core.Id.create().value,
    });

    await expectLater(
      repo.save(unknown, metadata: metadata()),
      throwsA(isA<core.EntityNotFoundError>()),
    );
  });

  group('recordRequest', () {
    late core.ScorePlaceholder slot;
    final invitation = core.Id.create();

    setUp(() async {
      slot = (await Repository(inst.db).scorePlaceholderRepository
          .findById(first.scorePlaceholderId))!;
    });

    core.ScorePlaceholder held() => core.ScorePlaceholder(
      id: slot.id,
      contestId: slot.contestId,
      contestParticipationId: slot.contestParticipationId,
      assignmentId: slot.assignmentId,
      state: core.ScorePlaceholderState.inReview,
      scoreRevision: slot.scoreRevision,
      currentAttemptId: slot.currentAttemptId,
      lockedBy: slot.lockedBy,
      lockedAt: slot.lockedAt,
      reviewClosedScoreRevision: slot.reviewClosedScoreRevision,
      revision: slot.revision,
    );

    core.ReviewRequest guestRequest(String key) => core.ReviewRequest.fromJson({
      ...openRequest().toJson(),
      'requester_kind': 'GuestPilot',
      'invitation_id': invitation.value,
      'client_mutation_id': key,
    });

    core.AuditEvent audit(core.ReviewRequest request) => core.AuditEvent(
      id: core.Id.create(),
      entityType: request.entityType,
      entityId: request.id,
      contestId: request.contestId,
      action: core.AuditAction.scoreReview,
      authority: core.Authority.participant,
      serverTimestamp: DateTime.utc(2026, 12, 11),
      reason: 'review requested: round 1; by pilot',
    );

    test('stores the request, the held score and the audit event', () async {
      final request = guestRequest('rr-1');
      final events = await inst.count('audit_events');
      final stored = await repo.recordRequest(
        request,
        held(),
        audit: audit(request),
        metadata: metadata(),
      );

      expect(await repo.findById(stored.id), stored);
      expect(
        (await Repository(inst.db).scorePlaceholderRepository
                .findById(slot.id))!
            .state,
        core.ScorePlaceholderState.inReview,
      );
      expect(await inst.count('audit_events'), events + 1);
      expect(
        await repo.findByClientMutationId(first.contestId, 'rr-1'),
        stored,
      );
      expect(
        await repo.findByClientMutationId(first.contestId, 'other'),
        isNull,
      );
      expect(
        await repo.findByClientMutationId(core.Id.create(), 'rr-1'),
        isNull,
      );
    });

    test('a refused request leaves no held score and no audit', () async {
      await repo.save(openRequest(), metadata: metadata());
      final events = await inst.count('audit_events');
      final request = guestRequest('rr-2');

      await expectLater(
        repo.recordRequest(
          request,
          held(),
          audit: audit(request),
          metadata: metadata(),
        ),
        throwsA(
          isA<core.SyncConstraintError>().having(
            (e) => e.kind,
            'kind',
            core.SyncConstraintKind.unique,
          ),
        ),
      );

      expect(await repo.findById(request.id), isNull);
      expect(
        (await Repository(inst.db).scorePlaceholderRepository
                .findById(slot.id))!
            .state,
        slot.state,
      );
      expect(await inst.count('audit_events'), events);
    });

    test('a stale score is refused whole', () async {
      final request = guestRequest('rr-3');
      final stale = core.ScorePlaceholder(
        id: slot.id,
        contestId: slot.contestId,
        contestParticipationId: slot.contestParticipationId,
        assignmentId: slot.assignmentId,
        state: core.ScorePlaceholderState.inReview,
        scoreRevision: slot.scoreRevision,
        currentAttemptId: slot.currentAttemptId,
        revision: slot.revision + 5,
      );
      await expectLater(
        repo.recordRequest(request, stale, metadata: metadata()),
        throwsA(isA<core.StaleRevisionError>()),
      );
      expect(await repo.findById(request.id), isNull);
    });

    test('refuses a score that is not the request\'s', () async {
      final request = guestRequest('rr-4');
      final other = core.ScorePlaceholder(
        id: core.Id.create(),
        contestId: slot.contestId,
        contestParticipationId: slot.contestParticipationId,
        assignmentId: slot.assignmentId,
      );
      await expectLater(
        repo.recordRequest(request, other, metadata: metadata()),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}

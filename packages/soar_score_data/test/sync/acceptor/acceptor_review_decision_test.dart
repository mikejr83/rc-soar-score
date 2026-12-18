import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:test/test.dart';

import '../../support/acceptor_harness.dart';
import '../../support/backends.dart';
import '../../support/fixtures.dart' show metadata;

void main() => forEachBackend(_tests);

/// Review decisions are made only by the hosted decision service. A synced
/// write of a review request may not approve or reject one, and may not move
/// it to another requester or invitation.
void _tests(Backend backend) {
  late AcceptorHarness harness;
  late core.Id contestId;
  late core.ContestScopeKey scope;
  late List<core.ScorePlaceholder> slots;
  var nextSlot = 0;
  final invitation = core.Id.create();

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
    slots = (await harness.server.stores.of('ScorePlaceholder').all())
        .cast<core.ScorePlaceholder>()
        .toList();
    nextSlot = 0;
  });
  tearDown(() => harness.close());

  Future<core.ReviewRequest> reviewOnServer({
    String kind = 'Account',
    core.Id? invitationId,
  }) {
    final slot = slots[nextSlot++];
    return harness.serverRepository.reviewRequestRepository.save(
      core.ReviewRequest.fromJson({
        'id': core.Id.create().value,
        'contest_id': contestId.value,
        'score_placeholder_id': slot.id.value,
        'proposed_components': {'time_flown': 560},
        'participant_message': 'Please check',
        'requester_id': kind == 'Account'
            ? harness.account.value
            : core.Id.create().value,
        'requester_kind': kind,
        if (invitationId != null) 'invitation_id': invitationId.value,
        'client_mutation_id': 'review-${core.Id.create().value}',
        'base_score_revision': slot.scoreRevision,
        'requested_at': '2026-10-14T15:00:00Z',
        'state': 'Submitted',
        'revision': 0,
      }),
      metadata: metadata(),
    );
  }

  Future<core.MutationResult> send(
    Map<String, Object?> entity, {
    int? base,
  }) async {
    final out = await harness.exchange(
      scope,
      mutations: [harness.save('ReviewRequest', entity, base: base)],
    );
    return out.results.single;
  }

  core.Id idOf(Map<String, Object?> e) => core.Id.parse(e['id']! as String);

  Future<Map<String, Object?>> storedOf(core.ReviewRequest r) async =>
      (await harness.stored('ReviewRequest', r.id))!;

  Future<void> expectRefusedAndUnchanged(
    core.MutationResult result,
    Map<String, Object?> before,
    core.ReviewRequest review,
  ) async {
    expect(result.outcome, core.MutationOutcome.rejected);
    expect(result.reasonCode, 'unsupported_operation');
    expect(await storedOf(review), before);
  }

  group('a synced write cannot decide a review', () {
    for (final decision in ['Approved', 'Rejected']) {
      test('$decision is refused and the request stays open', () async {
        final review = await reviewOnServer();
        final before = await storedOf(review);
        final result = await send({
          ...before,
          'state': decision,
          'decision_actor_id': harness.account.value,
          'decision_time': '2026-10-14T16:00:00Z',
          'decision_message': 'Looks right',
          if (decision == 'Approved')
            'resulting_attempt_id': core.Id.create().value,
        }, base: before['revision'] as int);
        expect(result.outcome, core.MutationOutcome.rejected);
        expect(result.reasonCode, 'unsupported_operation');
        expect(await storedOf(review), before);
        final open = await harness.serverRepository.reviewRequestRepository
            .listOpenForContest(contestId);
        expect(open.map((r) => r.id), contains(review.id));
      });
    }

    test('a decision message added to an open request is refused', () async {
      final review = await reviewOnServer();
      final before = await storedOf(review);
      final result = await send({
        ...before,
        'decision_message': 'Looks right',
      }, base: before['revision'] as int);
      expect(result.outcome, core.MutationOutcome.rejected);
      expect(await storedOf(review), before);
    });

    test('a decided request cannot be reopened or changed', () async {
      final review = await reviewOnServer();
      final decided = await harness.serverRepository.reviewRequestRepository
          .save(
            core.ReviewRequest.fromJson({
              ...review.toJson(),
              'state': 'Rejected',
              'decision_actor_id': harness.account.value,
              'decision_time': '2026-10-14T16:00:00Z',
              'decision_message': 'No',
              'revision': review.revision,
            }),
            metadata: metadata(),
          );
      final before = await storedOf(decided);
      for (final change in <Map<String, Object?>>[
        {'state': 'Submitted'},
        {'state': 'Approved', 'resulting_attempt_id': core.Id.create().value},
        {'decision_message': 'Yes'},
      ]) {
        final result = await send({
          ...before,
          ...change,
        }, base: before['revision'] as int);
        expect(result.outcome, core.MutationOutcome.rejected);
      }
      expect(await storedOf(decided), before);
    });

    test('a new request cannot arrive already decided', () async {
      final review = await reviewOnServer();
      final fresh = {
        ...(await storedOf(review)),
        'id': core.Id.create().value,
        'client_mutation_id': 'review-fresh',
        'state': 'Rejected',
        'decision_actor_id': harness.account.value,
        'decision_time': '2026-10-14T16:00:00Z',
        'decision_message': 'No',
        'revision': 1,
      };
      final result = await send(fresh);
      expect(result.outcome, core.MutationOutcome.rejected);
      expect(await harness.stored('ReviewRequest', idOf(fresh)), isNull);
    });

    test(
      'a synced write cannot open a review, even an undecided one',
      () async {
        final review = await reviewOnServer();
        final base = await storedOf(review);
        final forged = <Map<String, Object?>>[
          // On an account's behalf, on a slot that has no request yet.
          {
            ...base,
            'id': core.Id.create().value,
            'score_placeholder_id': slots[nextSlot].id.value,
            'client_mutation_id': 'forged-account',
            'revision': 0,
          },
          // As a guest, with an invitation nobody issued.
          {
            ...base,
            'id': core.Id.create().value,
            'score_placeholder_id': slots[nextSlot].id.value,
            'client_mutation_id': 'forged-guest',
            'requester_kind': 'GuestPilot',
            'invitation_id': core.Id.create().value,
            'revision': 0,
          },
        ];
        for (final entity in forged) {
          final result = await send(entity);
          expect(result.outcome, core.MutationOutcome.rejected);
          expect(result.reasonCode, 'unsupported_operation');
          expect(await harness.stored('ReviewRequest', idOf(entity)), isNull);
        }
        final open = await harness.serverRepository.reviewRequestRepository
            .listOpenForContest(contestId);
        expect(open.map((r) => r.id), [review.id]);
      },
    );

    test(
      'a synced supersession without a replacing change leaves the review open',
      () async {
        final review = await reviewOnServer();
        final before = await storedOf(review);
        final result = await send({
          ...before,
          'state': 'Superseded',
          'decision_actor_id': harness.account.value,
          'decision_time': '2026-10-14T16:00:00Z',
          'decision_message': 'score_moved',
        }, base: before['revision'] as int);
        // Answered with the stored row; nothing was closed.
        expect(result.outcome, core.MutationOutcome.accepted);
        expect(await storedOf(review), before);
        final open = await harness.serverRepository.reviewRequestRepository
            .listOpenForContest(contestId);
        expect(open.map((r) => r.id), contains(review.id));
      },
    );
  });

  group('guest review requests keep their invitation', () {
    test('a guest row carries the invitation it was stored with', () async {
      final pilot = await reviewOnServer(
        kind: 'GuestPilot',
        invitationId: invitation,
      );
      final helper = await reviewOnServer(
        kind: 'GuestHelper',
        invitationId: invitation,
      );
      for (final review in [pilot, helper]) {
        final stored = await storedOf(review);
        expect(stored['invitation_id'], invitation.value);
      }
      final account = await reviewOnServer();
      expect((await storedOf(account))['invitation_id'], isNull);
    });

    test('sync cannot point a guest request at another invitation', () async {
      final review = await reviewOnServer(
        kind: 'GuestPilot',
        invitationId: invitation,
      );
      final before = await storedOf(review);
      final result = await send({
        ...before,
        'invitation_id': core.Id.create().value,
      }, base: before['revision'] as int);
      await expectRefusedAndUnchanged(result, before, review);
    });

    test('sync cannot change who asked or the kind of requester', () async {
      final review = await reviewOnServer(
        kind: 'GuestPilot',
        invitationId: invitation,
      );
      final before = await storedOf(review);
      for (final change in <Map<String, Object?>>[
        {'requester_kind': 'GuestHelper'},
        {'requester_id': core.Id.create().value},
        {'client_mutation_id': 'other'},
      ]) {
        final result = await send({
          ...before,
          ...change,
        }, base: before['revision'] as int);
        expect(result.outcome, core.MutationOutcome.rejected);
      }
      expect(await storedOf(review), before);
    });

    test('sync cannot turn an account request into a guest one', () async {
      final review = await reviewOnServer();
      final before = await storedOf(review);
      final result = await send({
        ...before,
        'requester_kind': 'GuestPilot',
        'invitation_id': invitation.value,
      }, base: before['revision'] as int);
      await expectRefusedAndUnchanged(result, before, review);
    });
  });
}

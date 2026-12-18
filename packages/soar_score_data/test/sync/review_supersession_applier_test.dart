import 'dart:async';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/drawn_contest.dart';
import '../support/fixtures.dart';

void main() => forEachBackend(_tests);

/// How an installation takes the review rows the service sends: a newer
/// revision always, and the service's own row when both closed the review
/// the same way on the same revision. Nothing else, and nothing twice.
void _tests(Backend backend) {
  late Installation inst;
  late core.Id contestId;
  late core.Id placeholderId;
  late int writes;
  late StreamSubscription<void> subscription;
  final review = core.Id.create();
  final requester = core.Id.create();
  final director = core.Id.create();

  Map<String, Object?> row({
    required int revision,
    String state = 'Superseded',
    String decidedAt = '2026-10-14T09:00:00Z',
    String message = 'superseded_by_move',
  }) => {
    'id': review.value,
    'contest_id': contestId.value,
    'score_placeholder_id': placeholderId.value,
    'proposed_components': {'time_flown': 560},
    'participant_message': 'Please check',
    'requester_id': requester.value,
    'requester_kind': 'Account',
    'client_mutation_id': 'review-1',
    'base_score_revision': 1,
    'requested_at': '2026-10-14T08:00:00Z',
    'state': state,
    'decision_actor_id': director.value,
    'decision_time': decidedAt,
    'decision_message': message,
    'revision': revision,
  };

  core.ReplicatedChange change(Map<String, Object?> json) =>
      core.ReplicatedChange(
        scope: core.ContestScopeKey(contestId),
        sequence: 1,
        entityType: 'ReviewRequest',
        entityId: review,
        revision: json['revision']! as int,
        payload: json,
        isDelete: false,
      );

  Future<Map<String, Object?>> stored() async =>
      (await inst.stores.of('ReviewRequest').findJson(review))!;

  /// Lets the table-update stream deliver what is already pending.
  Future<void> settle() async {
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
  }

  setUp(() async {
    inst = await Installation.open(backend);
    await SystemDataSeeder(inst.db).seed();
    contestId = await drawnContest(Repository(inst.db), core.Id.create());
    placeholderId =
        ((await inst.stores.of('ScorePlaceholder').all()).first
                as core.ScorePlaceholder)
            .id;
    // The director's installation closed the review itself, on its own clock.
    await inst.stores
        .of('ReviewRequest')
        .upsertJson(
          inst.stores
              .of('ReviewRequest')
              .encode(inst.stores.of('ReviewRequest').decode(row(revision: 3))),
        );
    writes = 0;
    subscription = inst.db
        .tableUpdates(TableUpdateQuery.onTable(inst.db.reviewRequests))
        .listen((_) => writes++);
  });
  tearDown(() async {
    await subscription.cancel();
    await inst.close();
  });

  test('an older revision changes nothing', () async {
    final before = await stored();
    expect(
      await inst.applier.apply(
        change(row(revision: 2, decidedAt: '2026-12-01T00:00:00Z')),
      ),
      isFalse,
    );
    await settle();
    expect(writes, 0);
    expect(await stored(), before);
  });

  test('the identical row at the same revision is no write', () async {
    final before = await stored();
    expect(await inst.applier.apply(change(row(revision: 3))), isFalse);
    await settle();
    expect(writes, 0);
    expect(await stored(), before);
  });

  test('the service\'s decision time replaces the local one once', () async {
    final canonical = row(revision: 3, decidedAt: '2026-12-14T17:30:00Z');
    expect(await inst.applier.apply(change(canonical)), isTrue);
    await settle();
    expect(writes, 1);
    expect((await stored())['decision_time'], '2026-12-14T17:30:00Z');

    // Delivered again, by a retry or as another record of the same
    // aggregate, it is no change and no write.
    expect(await inst.applier.apply(change(canonical)), isFalse);
    expect(
      await inst.applier.applyAggregate([change(canonical), change(canonical)]),
      isFalse,
    );
    await settle();
    expect(writes, 1);
    expect((await stored())['decision_time'], '2026-12-14T17:30:00Z');
  });

  test('the same change twice in one batch is one write', () async {
    final canonical = row(revision: 3, decidedAt: '2026-12-14T17:30:00Z');
    expect(
      await inst.applier.applyAggregate([change(canonical), change(canonical)]),
      isTrue,
    );
    await settle();
    expect(writes, 1);
  });

  test('a newer revision is taken', () async {
    expect(
      await inst.applier.apply(
        change(row(revision: 4, state: 'Rejected', message: 'no')),
      ),
      isTrue,
    );
    await settle();
    expect(writes, 1);
    expect((await stored())['state'], 'Rejected');
  });

  test('a different reason at the same revision is not taken', () async {
    final before = await stored();
    expect(
      await inst.applier.apply(
        change(
          row(
            revision: 3,
            decidedAt: '2026-12-14T17:30:00Z',
            message: 'superseded_by_official_selection',
          ),
        ),
      ),
      isFalse,
    );
    await settle();
    expect(writes, 0);
    expect(await stored(), before);
  });

  test('a newer local revision is kept', () async {
    // A local edit made after the revision the service is sending.
    await inst.stores
        .of('ReviewRequest')
        .upsertJson(
          inst.stores
              .of('ReviewRequest')
              .encode(
                inst.stores
                    .of('ReviewRequest')
                    .decode(
                      row(revision: 4, decidedAt: '2026-10-14T10:00:00Z'),
                    ),
              ),
        );
    await settle();
    final before = await stored();
    writes = 0;
    expect(
      await inst.applier.apply(
        change(row(revision: 3, decidedAt: '2026-12-14T17:30:00Z')),
      ),
      isFalse,
    );
    await settle();
    expect(writes, 0);
    expect(await stored(), before);
  });
}

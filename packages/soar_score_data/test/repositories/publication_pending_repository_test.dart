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
  late PublicationPendingStore store;
  late core.Id contestId;
  late core.Id placeholderId;
  final at = DateTime.utc(2026, 12, 15, 12);

  setUp(() async {
    inst = await Installation.open(backend, profile: DatabaseProfile.server);
    await loadExamples(inst);
    store = PublicationPendingStore(inst.db);
    final identity = core.PublicationIdentity.fromJson(
      exampleRows('publication_identity').single,
    );
    contestId = identity.contestId!;
    placeholderId = core.ScorePlaceholder.fromJson(
      exampleRows('score_placeholder')
          .firstWhere((row) => row['contest_id'] == contestId.value),
    ).id;
  });
  tearDown(() => inst.close());

  group('PublicationPendingStore', () {
    test('marks the round of a slot of a published contest', () async {
      expect(await store.listForContest(contestId), isEmpty);
      await store.markForPlaceholder(placeholderId, at);

      final marked = await store.listForContest(contestId);
      expect(marked, hasLength(1));
      expect(marked.single.markedAt, at);
      expect(await store.contestsWithPending(), [contestId]);
    });

    test('counts each mark of a round', () async {
      await store.markForPlaceholder(placeholderId, at);
      final first = (await store.listForContest(contestId)).single;
      await store.markForPlaceholder(
        placeholderId,
        at.add(const Duration(minutes: 1)),
      );

      final marked = (await store.listForContest(contestId)).single;
      expect(marked.version, greaterThan(first.version));
      expect(marked.markedAt, at.add(const Duration(minutes: 1)));
    });

    test('marks the same round by assignment as by slot (#1193)', () async {
      final slot = core.ScorePlaceholder.fromJson(
        exampleRows('score_placeholder')
            .firstWhere((row) => row['id'] == placeholderId.value),
      );
      await store.markForPlaceholder(placeholderId, at);
      final bySlot = (await store.listForContest(contestId)).single;

      await store.markForAssignment(slot.assignmentId, at);

      final marked = (await store.listForContest(contestId)).single;
      expect(marked.roundId, bySlot.roundId);
      expect(marked.version, bySlot.version + 1);
    });

    test('marks nothing by assignment for a contest never published', () async {
      final slot = core.ScorePlaceholder.fromJson(
        exampleRows('score_placeholder')
            .firstWhere((row) => row['id'] == placeholderId.value),
      );
      await inst.db.customStatement(
        'UPDATE publication_identities SET contest_id = NULL',
      );
      await store.markForAssignment(slot.assignmentId, at);
      expect(await store.listForContest(contestId), isEmpty);
    });

    test('never reuses a version after the round was cleared', () async {
      await store.markForPlaceholder(placeholderId, at);
      final first = await store.listForContest(contestId);
      await store.clear(contestId, first);
      // Marked again with the same score time: still another version.
      await store.markForPlaceholder(placeholderId, at);
      final second = (await store.listForContest(contestId)).single;
      expect(second.version, greaterThan(first.single.version));
    });

    test('marks nothing for a contest that was never published', () async {
      await inst.db.customStatement(
        'UPDATE publication_identities SET contest_id = NULL',
      );
      await store.markForPlaceholder(placeholderId, at);
      expect(await store.listForContest(contestId), isEmpty);
    });

    test('clears what was seen and keeps a round marked since', () async {
      await store.markForPlaceholder(placeholderId, at);
      final seen = await store.listForContest(contestId);
      // A score changes while the publish builds.
      await store.markForPlaceholder(placeholderId, at);

      expect(await store.clear(contestId, seen), 0);
      expect(await store.listForContest(contestId), hasLength(1));

      expect(
        await store.clear(contestId, await store.listForContest(contestId)),
        1,
      );
      expect(await store.listForContest(contestId), isEmpty);
      expect(await store.contestsWithPending(), isEmpty);
    });
  });
}

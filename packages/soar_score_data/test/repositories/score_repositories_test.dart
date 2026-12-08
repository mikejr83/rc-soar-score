import 'package:drift/drift.dart' show QueryExecutor, QueryInterceptor;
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
  late Repository repository;
  final counter = _StatementCounter();

  setUp(() async {
    inst = await Installation.open(
      backend,
      profile: DatabaseProfile.server,
      interceptor: counter,
    );
    await loadExamples(inst);
    repository = Repository(inst.db);
  });
  tearDown(() => inst.close());

  final placeholders = [
    for (final row in exampleRows('score_placeholder'))
      core.ScorePlaceholder.fromJson(row),
  ];
  final attempts = [
    for (final row in exampleRows('score_attempt'))
      core.ScoreAttempt.fromJson(row),
  ];
  final officials = [
    for (final row in exampleRows('official_score'))
      core.OfficialScore.fromJson(row),
  ];

  /// The placeholder no one has scored yet.
  final open = placeholders.firstWhere(
    (p) => p.state == core.ScorePlaceholderState.notEntered,
  );

  core.ScoreAttempt attemptAt(core.ScorePlaceholder placeholder) =>
      core.ScoreAttempt.fromJson({
        ...attempts.first.toJson(),
        'id': core.Id.create().value,
        'score_placeholder_id': placeholder.id.value,
        'client_mutation_id': 'attempt-${core.Id.create().value}',
        'base_score_revision': placeholder.scoreRevision,
      });

  core.ScorePlaceholder withState(
    core.ScorePlaceholder placeholder,
    String state, {
    int? scoreRevision,
  }) => core.ScorePlaceholder.fromJson({
    ...placeholder.toJson(),
    'state': state,
    'score_revision': ?scoreRevision,
  });

  group('ScorePlaceholderRepository', () {
    late core.ScorePlaceholderRepository repo;
    setUp(() => repo = repository.scorePlaceholderRepository);

    test('reads back the example placeholders unchanged', () async {
      for (final placeholder in placeholders) {
        expect(await repo.findById(placeholder.id), placeholder);
      }
      expect(await repo.findById(core.Id.create()), isNull);
    });

    test('finds the placeholder of an assignment', () async {
      final first = placeholders.first;

      expect(await repo.findForAssignment(first.assignmentId), first);
      expect(await repo.findForAssignment(core.Id.create()), isNull);
    });

    test('lists by contest and by participation', () async {
      final first = placeholders.first;

      expect(
        await repo.listForContest(first.contestId),
        unorderedEquals(placeholders),
      );
      expect(
        await repo.listForParticipation(first.contestParticipationId),
        unorderedEquals(
          placeholders.where(
            (p) => p.contestParticipationId == first.contestParticipationId,
          ),
        ),
      );
    });

    test('lists by assignments in creation order', () async {
      final ids = {for (final p in placeholders.take(2)) p.assignmentId};
      final expected =
          placeholders.where((p) => ids.contains(p.assignmentId)).toList()
            ..sort((a, b) => a.id.compareTo(b.id));

      expect(await repo.listForAssignments(ids), expected);
      expect(await repo.listForAssignments(const []), isEmpty);
    });

    test(
      'keeps creation order and the statement count across 400-id chunks',
      () async {
        final assignmentTemplate = exampleRows('matrix_assignment').first;
        final placeholderTemplate = placeholders.first.toJson();
        final supersededBy = assignmentTemplate['id'] as String;
        final created = <core.ScorePlaceholder>[];
        final assignmentIds = <core.Id>[];
        for (var i = 0; i < 401; i++) {
          final assignmentId = core.Id.create();
          // Superseded rows are excluded from the live-assignment unique
          // indexes, so they need no distinct participation or round.
          await inst.stores.of('MatrixAssignment').upsertJson({
            ...assignmentTemplate,
            'id': assignmentId.value,
            'superseded_by_assignment_id': supersededBy,
          });
          final placeholder = core.ScorePlaceholder.fromJson({
            ...placeholderTemplate,
            'id': core.Id.create().value,
            'assignment_id': assignmentId.value,
          });
          await inst.stores
              .of('ScorePlaceholder')
              .upsertJson(placeholder.toJson());
          assignmentIds.add(assignmentId);
          created.add(placeholder);
        }

        // Id.create is time-ordered, so created is in creation (id) order.
        final byId = created.toList()..sort((a, b) => a.id.compareTo(b.id));
        expect(created, byId);

        // The earliest-created placeholder's assignment is last, so its row
        // comes from the second 400-id chunk.
        final input = [...assignmentIds.sublist(1), assignmentIds.first];
        expect(await repo.listForAssignments(input), created);

        counter.reset();
        await repo.listForAssignments(input);
        expect(counter.selectsOf('score_placeholders'), 2);
        counter.reset();
        await repo.listForAssignments(input.take(400));
        expect(counter.selectsOf('score_placeholders'), 1);

        // The freshness-check reads of ResultsService.round: every
        // placeholder of the contest, then every current official score.
        counter.reset();
        await repo.listForContest(placeholders.first.contestId);
        expect(counter.selectsOf('score_placeholders'), 1);
        counter.reset();
        await repository.officialScoreRepository.currentForPlaceholders([
          for (final placeholder in created) placeholder.id,
        ]);
        expect(counter.selectsOf('official_scores'), 2);
      },
    );

    test('save bumps the revision and refuses a stale copy', () async {
      final saved = await repo.save(
        withState(open, 'Submitted'),
        metadata: metadata(),
      );

      expect(saved.revision, open.revision + 1);
      expect(
        repo.save(withState(open, 'InReview'), metadata: metadata()),
        throwsA(isA<core.StaleRevisionError>()),
      );
    });

    test('delete removes an unscored placeholder', () async {
      expect(await repo.delete(open.id, metadata: metadata()), isTrue);

      expect(await repo.findById(open.id), isNull);
      expect(await repo.delete(open.id, metadata: metadata()), isFalse);
    });

    test('delete refuses a placeholder that has attempts', () async {
      await expectLater(
        repo.delete(placeholders.first.id, metadata: metadata()),
        throwsA(anything),
      );
      expect(await repo.findById(placeholders.first.id), isNotNull);
    });
  });

  group('ScoreAttemptRepository', () {
    late core.ScoreAttemptRepository repo;
    setUp(() => repo = repository.scoreAttemptRepository);

    test('reads back the example attempts unchanged', () async {
      for (final attempt in attempts) {
        expect(await repo.findById(attempt.id), attempt);
      }
    });

    test('finds an attempt by its client mutation id', () async {
      final first = attempts.first;

      expect(
        await repo.findByClientMutationId(
          first.contestId,
          first.clientMutationId,
        ),
        first,
      );
      expect(
        await repo.findByClientMutationId(first.contestId, 'unknown'),
        isNull,
      );
    });

    test('append stores an attempt and refuses a stored id', () async {
      final attempt = attemptAt(open);

      expect(await repo.append(attempt, metadata: metadata()), attempt);
      expect(await repo.listForPlaceholder(open.id), [attempt]);
      expect(await repo.latestForPlaceholder(open.id), attempt);
      expect(
        repo.append(attempt, metadata: metadata()),
        throwsA(isA<core.AlreadyStoredError>()),
      );
    });

    test('reads the newest attempt of several placeholders at once', () async {
      final other = placeholders.firstWhere((p) => p.id != open.id);
      final older = attemptAt(open);
      final newer = attemptAt(open);
      final elsewhere = attemptAt(other);
      for (final attempt in [older, newer, elsewhere]) {
        await repo.append(attempt, metadata: metadata());
      }

      final latest = await repo.latestForPlaceholders([open.id, other.id]);
      expect(latest[open.id], newer);
      expect(latest[other.id], elsewhere);
      expect(await repo.latestForPlaceholders(const []), isEmpty);
      final byId = await repo.findByIds([
        older.id,
        elsewhere.id,
        core.Id.create(),
      ]);
      expect(byId.keys, {older.id, elsewhere.id});
      expect(byId[older.id], older);
    });

    test(
      'latestForPlaceholdersInContest ignores other contests\' attempts',
      () async {
        final own = attemptAt(open);
        await repo.append(own, metadata: metadata());

        final inContest = await repo.latestForPlaceholdersInContest(
          own.contestId,
          [open.id],
        );
        final elsewhere = await repo.latestForPlaceholdersInContest(
          core.Id.create(),
          [open.id],
        );

        expect(inContest[open.id], own);
        expect(elsewhere, isEmpty);
      },
    );

    test('latestForPlaceholder is null without attempts', () async {
      expect(await repo.latestForPlaceholder(open.id), isNull);
      expect(await repo.listForPlaceholder(open.id), isEmpty);
    });

    test('recordAttempt stores the attempt and the placeholder', () async {
      final before = await inst.count('mutation_records');
      final attempt = attemptAt(open);

      await repo.recordAttempt(
        attempt,
        withState(open, 'Submitted'),
        metadata: metadata(),
      );

      expect(await repo.findById(attempt.id), attempt);
      final stored = await repository.scorePlaceholderRepository.findById(
        open.id,
      );
      expect(stored?.state, core.ScorePlaceholderState.submitted);
      expect(await inst.count('mutation_records'), before + 2);
    });

    test(
      'recordAttempt stores neither when the placeholder is stale',
      () async {
        final attempt = attemptAt(open);
        final stale = core.ScorePlaceholder.fromJson({
          ...withState(open, 'Submitted').toJson(),
          'revision': open.revision + 5,
        });

        await expectLater(
          repo.recordAttempt(attempt, stale, metadata: metadata()),
          throwsA(isA<core.StaleRevisionError>()),
        );

        expect(await repo.findById(attempt.id), isNull);
      },
    );

    test('recordAttempt refuses another placeholder', () async {
      expect(
        () => repo.recordAttempt(
          attemptAt(open),
          placeholders.first,
          metadata: metadata(),
        ),
        throwsArgumentError,
      );
    });
  });

  group('OfficialScoreRepository', () {
    late core.OfficialScoreRepository repo;
    setUp(() => repo = repository.officialScoreRepository);

    core.OfficialScore officialFor(core.ScoreAttempt attempt, int revision) =>
        core.OfficialScore.fromJson({
          ...officials.first.toJson(),
          'id': core.Id.create().value,
          'score_placeholder_id': attempt.scorePlaceholderId.value,
          'score_attempt_id': attempt.id.value,
          'score_revision': revision,
        });

    test('reads back the example official scores unchanged', () async {
      for (final score in officials) {
        expect(await repo.findById(score.id), score);
      }
      expect(await repo.findById(core.Id.create()), isNull);
    });

    test('lists a placeholder scores by revision, newest is current', () async {
      final first = officials.first;
      final placeholder = placeholders.firstWhere(
        (p) => p.id == first.scorePlaceholderId,
      );
      final correction = await repo.append(
        officialFor(attempts.first, 2),
        metadata: metadata(),
      );

      expect(await repo.listForPlaceholder(placeholder.id), [
        first,
        correction,
      ]);
      expect(await repo.currentForPlaceholder(placeholder.id), correction);
      expect(await repo.currentForPlaceholder(open.id), isNull);

      final batch = await repo.currentForPlaceholders([
        placeholder.id,
        open.id,
      ]);
      expect(batch.keys, {placeholder.id});
      expect(batch[placeholder.id], correction);
      expect(await repo.currentForPlaceholders(const []), isEmpty);
    });

    test(
      'reports when each contest latest score was set, in one read',
      () async {
        final contestId = officials.first.contestId;
        final latest = officials
            .where((o) => o.contestId == contestId)
            .map((o) => o.setAt)
            .reduce((a, b) => a.isAfter(b) ? a : b);
        final unknown = core.Id.create();

        final found = await repo.latestSetAtForContests([contestId, unknown]);

        expect(found, {contestId: latest});
        expect(await repo.latestSetAtForContests([]), isEmpty);
      },
    );

    test('append refuses an id that is already stored', () async {
      expect(
        repo.append(officials.first, metadata: metadata()),
        throwsA(isA<core.AlreadyStoredError>()),
      );
    });

    test('recordOfficial stores the score and the placeholder', () async {
      final attempt = await repository.scoreAttemptRepository.append(
        attemptAt(open),
        metadata: metadata(),
      );
      final before = await inst.count('mutation_records');
      final official = officialFor(attempt, 1);

      await repo.recordOfficial(
        official,
        withState(open, 'Official', scoreRevision: 1),
        metadata: metadata(),
      );

      expect(await repo.currentForPlaceholder(open.id), official);
      final stored = await repository.scorePlaceholderRepository.findById(
        open.id,
      );
      expect(stored?.state, core.ScorePlaceholderState.official);
      expect(stored?.scoreRevision, 1);
      expect(await inst.count('mutation_records'), before + 2);
    });

    test('recordOfficial refuses a placeholder with another revision', () {
      expect(
        () => repo.recordOfficial(
          officialFor(attempts.first, 2),
          placeholders.first,
          metadata: metadata(),
        ),
        throwsArgumentError,
      );
    });

    test('recordOfficial refuses another placeholder', () async {
      final attempt = await repository.scoreAttemptRepository.append(
        attemptAt(open),
        metadata: metadata(),
      );

      expect(
        () => repo.recordOfficial(
          officialFor(attempt, 1),
          placeholders.first,
          metadata: metadata(),
        ),
        throwsArgumentError,
      );
    });
  });
}

/// Counts the SELECT statements a database runs, for the chunk-boundary
/// assertions.
class _StatementCounter extends QueryInterceptor {
  final List<String> _selects = [];

  void reset() => _selects.clear();

  /// How many SELECTs since the last [reset] read from [table].
  int selectsOf(String table) =>
      _selects.where((s) => RegExp('\\b$table\\b').hasMatch(s)).length;

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    _selects.add(statement);
    return super.runSelect(executor, statement, args);
  }
}

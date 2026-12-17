import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/drawn_contest.dart';
import '../support/fixtures.dart';

void main() => forEachBackend(_tests);

/// A submitted attempt and an official flight with an open review are
/// preliminary, and the flag reaches the pilot's contest total; an official
/// flight with the review closed is final.
void _tests(Backend backend) {
  group('results input review state', () {
    late Installation inst;
    late Repository repository;
    late core.Id contestId;
    final actor = core.Id.create();

    setUp(() async {
      inst = await Installation.open(backend);
      await SystemDataSeeder(inst.db).seed();
      repository = Repository(inst.db);
      contestId = await drawnContest(
        repository,
        actor,
        disciplineProfileId: core.SystemDisciplineProfiles.f3jId,
      );
    });
    tearDown(() => inst.close());

    /// Stores a flight on the first open placeholder in the given workflow
    /// state, bypassing the services.
    Future<void> store(
      Map<String, Object?> components, {
      required core.ScorePlaceholderState state,
      bool official = true,
    }) async {
      final stores = inst.stores;
      final revision = (await repository.contestConfigurationRevisionRepository
          .latestForContest(contestId))!;
      final matrix = (await repository.matrixRevisionRepository
          .latestForContest(contestId))!;
      final placeholder =
          (await repository.scorePlaceholderRepository.listForContest(
            contestId,
          )).first;
      final attempt = core.ScoreAttempt(
        id: core.Id.create(),
        contestId: contestId,
        scorePlaceholderId: placeholder.id,
        configRevisionId: revision.id,
        matrixRevisionId: matrix.id,
        rawComponents: components,
        actorId: actor,
        authority: core.Authority.director,
        clientMutationId: 'seed-${components.hashCode}',
        baseScoreRevision: 0,
        acceptedAt: DateTime.utc(2026, 10, 17, 15),
      );
      await stores
          .of('ScoreAttempt')
          .upsertJson(stores.of('ScoreAttempt').encode(attempt));
      if (official) {
        final officialScore = core.OfficialScore(
          id: core.Id.create(),
          contestId: contestId,
          scorePlaceholderId: placeholder.id,
          scoreAttemptId: attempt.id,
          scoreRevision: 1,
          components: components,
          setAt: DateTime.utc(2026, 10, 17, 15),
          setBy: actor,
          reason: 'Seeded',
        );
        await stores
            .of('OfficialScore')
            .upsertJson(stores.of('OfficialScore').encode(officialScore));
      }
      await stores
          .of('ScorePlaceholder')
          .upsertJson(
            stores
                .of('ScorePlaceholder')
                .encode(
                  core.ScorePlaceholder(
                    id: placeholder.id,
                    contestId: contestId,
                    contestParticipationId: placeholder.contestParticipationId,
                    assignmentId: placeholder.assignmentId,
                    state: state,
                    scoreRevision: 1,
                    revision: placeholder.revision + 1,
                  ),
                ),
          );
    }

    test('a submitted attempt is under review', () async {
      await store(
        {'time_flown': 500},
        state: core.ScorePlaceholderState.submitted,
        official: false,
      );

      final calculation = await PreliminaryResultsService(repository)
          .calculate(contestId);
      final f3j = calculation.input as core.F3jResultsInput;
      final entry = f3j.input.rounds
          .expand((r) => r.groups)
          .expand((g) => g)
          .single;
      expect(entry.underReview, isTrue);
      expect(calculation.input.scored.single.isPreliminary, isTrue);
      final total = calculation.recalculation!.standings.single.totals
          .singleWhere((t) => t.pilotId == entry.pilotId);
      expect(total.isPreliminary, isTrue);
    });

    test('an open review keeps an official flight preliminary', () async {
      await store({
        'time_flown': 500,
      }, state: core.ScorePlaceholderState.inReview);

      final calculation = await PreliminaryResultsService(repository)
          .calculate(contestId);
      final f3j = calculation.input as core.F3jResultsInput;
      final entry = f3j.input.rounds
          .expand((r) => r.groups)
          .expand((g) => g)
          .single;
      expect(entry.underReview, isTrue);
      final total = calculation.recalculation!.standings.single.totals
          .singleWhere((t) => t.pilotId == entry.pilotId);
      expect(total.isPreliminary, isTrue);
    });

    test('an official flight with review closed is final', () async {
      await store({
        'time_flown': 500,
      }, state: core.ScorePlaceholderState.official);

      final calculation = await PreliminaryResultsService(repository)
          .calculate(contestId);
      final f3j = calculation.input as core.F3jResultsInput;
      final entry = f3j.input.rounds
          .expand((r) => r.groups)
          .expand((g) => g)
          .single;
      expect(entry.underReview, isFalse);
      final total = calculation.recalculation!.standings.single.totals
          .singleWhere((t) => t.pilotId == entry.pilotId);
      expect(total.isPreliminary, isFalse);
    });
  });
}

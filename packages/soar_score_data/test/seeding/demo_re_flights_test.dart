import 'package:soar_score_core/services/services.dart' as services;
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/fixtures.dart';

void main() => forEachBackend(_tests);

void _tests(Backend backend) {
  late Installation inst;
  late Repository repository;
  late Map<String, core.Contest> contests;

  setUp(() async {
    inst = await Installation.open(backend);
    await SystemDataSeeder(inst.db).seed();
    repository = Repository(inst.db);
    await DemoDataSeeder(repository, localAccountId: core.Id.create()).seed();
    contests = {
      for (final c in await repository.contestRepository.getAll()) c.name: c,
    };
  });
  tearDown(() => inst.close());

  Future<List<core.ReFlight>> reFlightsOf(String contest) =>
      repository.reFlightRepository.listForContest(contests[contest]!.id);

  test(
    'the demo holds a re-flight of each type, every one finalized',
    () async {
      final all = [
        ...await reFlightsOf('Autumn F5J Classic'),
        ...await reFlightsOf('Mountain States Team F5J'),
      ];

      expect(all.map((r) => r.type).toSet(), core.ReFlightType.values.toSet());
      expect(all.map((r) => r.status).toSet(), {core.ReFlightStatus.finalized});
    },
  );

  test('a re-flown round counts once and marks the claimant', () async {
    final contest = contests['Autumn F5J Classic']!;
    final results = services.ResultsService(repository);

    // Round 4: the whole of group 2 was re-flown by two claimants.
    final round = await results.round(contest.id, 4);
    final reFlown = round.flights.where((f) => f.isReFlight).toList();
    expect(reFlown, hasLength(4));
    expect(reFlown.where((f) => f.claimed), hasLength(2));
    expect(
      reFlown.where((f) => f.mark != services.RoundScoreMark.none),
      isNotEmpty,
    );
    // One flight of each pilot counts.
    final counted = round.flights.where((f) => f.result.isSelected);
    expect(counted.map((f) => f.participationId).toSet(), hasLength(8));
    expect(counted, hasLength(8));
    expect(round.isStale, isFalse);
  });

  test(
    'the running contest holds a moved pilot in the unflown group',
    () async {
      final contest = contests['Mountain States Team F5J']!;
      final round = await services.ResultsService(repository)
          .round(contest.id, 5);

      final moved = round.flights.where((f) => f.isReFlight);
      expect(moved, hasLength(1));
      expect(moved.single.claimed, isTrue);
    },
  );
}

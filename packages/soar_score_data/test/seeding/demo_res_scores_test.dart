import 'package:soar_score_core/services/services.dart' as services;
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/fixtures.dart';

void main() => forEachBackend(_tests);

const _f3l = 'Rocky Mountain F3L Classic';
const _f5l = 'High Plains F5L Sprint';

typedef _Flight = ({Map<String, Object?> components, core.FlightResult result});

/// The F3L and F5L demo contests, read back through the same services the
/// apps use: the stored results are the real calculation's, and the cases a
/// director meets in these classes are present.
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

  /// Every scored flight of the contest called [name], with its result.
  Future<List<_Flight>> flightsOf(String name) async {
    final id = contests[name]!.id;
    final results = {
      for (final f in await repository.flightResultRepository.listForContest(
        id,
      ))
        f.scorePlaceholderId: f,
    };
    return [
      for (final slot in (await services.ScoresService(
        repository,
      ).list(id)).slots)
        if (slot.officialScore case final official?)
          (
            components: official.components,
            result: results[slot.placeholder.id]!,
          ),
    ];
  }

  test('there is one scored contest of each class', () {
    expect(contests[_f3l]!.lifecycleState, core.LifecycleState.completed);
    expect(contests[_f3l]!.scoringAccess, core.ScoringAccess.closed);
    expect(contests[_f5l]!.lifecycleState, core.LifecycleState.running);
    expect(contests[_f5l]!.scoringAccess, core.ScoringAccess.open);
  });

  for (final (name, maximum, zeros, version, scored) in [
    (
      _f3l,
      360,
      {'out_of_bounds', 'overflight_gt_30s'},
      core.f3lCalculationVersion,
      40,
    ),
    (
      _f5l,
      390,
      {'out_of_bounds', 'overflight_gt_30s', 'limiter_invalid'},
      core.f5lCalculationVersion,
      44,
    ),
  ]) {
    test('$name: every flight has the raw score of its rules', () async {
      final flights = await flightsOf(name);
      expect(flights, hasLength(scored));
      for (final (:components, :result) in flights) {
        expect(result.calculationVersion, version);
        if (zeros.any((zero) => components[zero] == true)) {
          expect(result.outcome, core.FlightOutcome.zero);
          expect(result.rawPoints, 0, reason: '$components');
          continue;
        }
        final flown = components['time_flown']! as int;
        final counted = flown <= maximum ? flown : 2 * maximum - flown;
        final noBonus =
            components['late_landing'] == true ||
            components['no_landing_bonus'] == true;
        final landing = noBonus
            ? 0
            : int.parse((components['landing']! as String).split('_').last);
        final penalty = components['flight_penalty'] as int? ?? 0;
        expect(
          result.rawPoints,
          2 * counted + landing - penalty,
          reason: '$components',
        );
      }
    });

    test('$name: the cases of the class are there', () async {
      final flights = await flightsOf(name);
      _Flight only(bool Function(Map<String, Object?> c) test) =>
          flights.where((f) => test(f.components)).single;

      // 2 points for each of the maximum less 5 seconds, and no landing.
      final late = only((c) => c['late_landing'] == true);
      expect(late.result.rawPoints, 2 * (maximum - 5));
      expect(late.result.landingPoints, 0);

      final noBonus = only((c) => c['no_landing_bonus'] == true);
      expect(noBonus.result.rawPoints, 2 * (maximum - 10));
      expect(noBonus.result.landingPoints, 0);

      // 75 seconds over the maximum still scores.
      final over = only((c) => c['time_flown'] == maximum + 75);
      expect(over.result.outcome, core.FlightOutcome.scored);
      expect(
        over.result.rawPoints,
        2 * (maximum - 75) + over.result.landingPoints!,
      );

      for (final zero in zeros) {
        expect(only((c) => c[zero] == true).components, {zero: true});
      }
      expect(only((c) => c['flight_penalty'] == 20).result.rawPoints, isNot(0));
      only((c) => c['cumulative_penalty'] == 30);
      for (final f in flights) {
        for (final key in [
          'launch_height',
          'motor_restart',
          'overflight_gt_one_min',
          if (!zeros.contains('limiter_invalid')) 'limiter_invalid',
        ]) {
          expect(f.components.keys, isNot(contains(key)));
        }
      }
    });
  }

  test(
    'the completed F3L contest drops a round and has final results',
    () async {
      final contest = contests[_f3l]!;
      final scores = await services.ScoresService(repository).list(contest.id);
      expect(scores.rounds, hasLength(5));
      expect(scores.rounds.every((round) => round.isComplete), isTrue);

      final results = await services.ResultsService(repository)
          .read(contest.id);
      expect(results.isStale, isFalse);
      final last = results.standings.where((s) => s.asOfRound == 5).toList();
      expect(last, hasLength(8));
      for (final standing in last) {
        expect(standing.droppedRounds, hasLength(1));
        expect(standing.isPreliminary, isFalse);
      }
    },
  );

  test('keeps the corrected scores and their reasons', () async {
    for (final name in [_f3l, _f5l]) {
      final scores = await services.ScoresService(repository)
          .list(contests[name]!.id);
      expect(
        [
          for (final slot in scores.slots)
            if (slot.officialScore?.scoreRevision == 2)
              slot.officialScore!.reason,
        ],
        unorderedEquals([
          'Timer misread',
          'Penalty removed: the timer slip was a misread',
        ]),
        reason: name,
      );
    }
  });

  test('the running F5L contest has submissions waiting', () async {
    final contest = contests[_f5l]!;
    final scores = await services.ScoresService(repository).list(contest.id);
    expect(scores.rounds.first.isComplete, isTrue);
    expect(scores.rounds.last.scored, 0);
    expect(scores.slots.where((s) => s.pendingAttempt != null), hasLength(3));
    expect(
      scores.slots.where(
        (s) => s.placeholder.state == core.ScorePlaceholderState.inReview,
      ),
      hasLength(1),
    );
    final results = await services.ResultsService(repository).read(contest.id);
    expect(results.isStale, isFalse);
    expect(results.standings, hasLength(10));
  });

  test('each class has a saved set of settings', () async {
    final presets = await repository.contestConfigurationPresetRepository
        .listForOwner(contests[_f3l]!.ownerAccountId!);
    final drops = {
      for (final p in presets) p.name: p.config.core['drop_after_rounds'],
    };
    expect(drops['Club F3L'], [5]);
    expect(drops['Club F5L'], [6]);
    expect(drops['Club F3J'], isEmpty);
  });
}

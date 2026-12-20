import 'package:soar_score_core/services/services.dart' as services;
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/fixtures.dart';

void main() => forEachBackend(_tests);

/// The ALES demo contests, read back through the same services
/// the apps use: the stored results are the real calculation's, and the
/// discipline's edge cases are present.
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

  test('there is one ALES contest in each of three states', () {
    expect(
      contests['Sawtooth ALES Classic']!.lifecycleState,
      core.LifecycleState.configuring,
    );
    expect(
      contests['High Plains ALES Sprint']!.lifecycleState,
      core.LifecycleState.running,
    );
    expect(
      contests['High Plains ALES Sprint']!.scoringAccess,
      core.ScoringAccess.open,
    );
    expect(
      contests['Winter ALES Classic']!.lifecycleState,
      core.LifecycleState.completed,
    );
    expect(
      contests['Winter ALES Classic']!.scoringAccess,
      core.ScoringAccess.closed,
    );
  });

  test(
    'the completed contest has every round scored and current results',
    () async {
      final contest = contests['Winter ALES Classic']!;

      final scores = await services.ScoresService(repository).list(contest.id);
      expect(scores.rounds, hasLength(5));
      expect(scores.rounds.every((round) => round.isComplete), isTrue);

      final results = await services.ResultsService(repository)
          .read(contest.id);
      expect(results.isStale, isFalse);
      expect(results.standings, hasLength(8));
      expect(results.standings.map((s) => s.calculationVersion).toSet(), {
        core.alesCalculationVersion,
      });
      expect(results.standings.every((s) => !s.isPreliminary), isTrue);
    },
  );

  test('the edge cases are scored through the ALES path', () async {
    final contest = contests['Winter ALES Classic']!;
    final scores = await services.ScoresService(repository).list(contest.id);
    final components = [
      for (final slot in scores.slots)
        if (slot.officialScore != null) slot.officialScore!.components,
    ];
    expect(
      components.where((c) => c['overflight_gt_one_min'] == true),
      isNotEmpty,
      reason: 'an over-flight of more than a minute',
    );
    expect(
      components.where((c) => c['out_of_bounds'] == true),
      isNotEmpty,
      reason: 'an out-of-bounds landing',
    );
    expect(
      components.where((c) => c['motor_restart'] == true),
      isNotEmpty,
      reason: 'a motor restart',
    );
    expect(
      components.where((c) => (c['flight_penalty'] as int?) == 20),
      isNotEmpty,
    );
    expect(
      components.where(
        (c) =>
            (c['time_flown'] as num? ?? 0) > 600 &&
            c['overflight_gt_one_min'] != true,
      ),
      isNotEmpty,
      reason: 'a flight just past the target that still scores',
    );
    // ALES records no launch height or late landing.
    for (final c in components) {
      expect(c.keys, isNot(contains('launch_height')));
      expect(c.keys, isNot(contains('late_landing')));
    }

    final flights = await repository.flightResultRepository.listForContest(
      contest.id,
    );
    final zero = flights.where((f) => f.outcome == core.FlightOutcome.zero);
    expect(zero, isNotEmpty);
    for (final f in zero) {
      expect(f.rawPoints, 0);
      expect(f.calculationVersion, core.alesCalculationVersion);
    }
    expect(
      flights.where((f) => f.outcome == core.FlightOutcome.scored),
      isNotEmpty,
    );
  });

  test('keeps the corrected score as the next revision', () async {
    final contest = contests['Winter ALES Classic']!;
    final scores = await services.ScoresService(repository).list(contest.id);
    final corrected = scores.slots
        .where((slot) => slot.officialScore?.scoreRevision == 2)
        .toList();
    expect(corrected, isNotEmpty);
    for (final slot in corrected) {
      expect(slot.officialScore!.components['time_flown'], 585);
    }
  });

  test('the running contest is partly scored with current results', () async {
    final contest = contests['High Plains ALES Sprint']!;

    final scores = await services.ScoresService(repository).list(contest.id);
    expect(scores.rounds.first.isComplete, isTrue);
    expect(scores.rounds.last.scored, 0);
    expect(
      scores.slots.where((s) => s.pendingAttempt != null),
      isNotEmpty,
      reason: 'waiting pilot submissions stay preliminary',
    );
    expect(
      scores.slots
          .where((s) => s.pendingAttempt != null)
          .every(
            (s) =>
                s.officialScore == null ||
                s.placeholder.state != core.ScorePlaceholderState.official,
          ),
      isTrue,
    );

    final results = await services.ResultsService(repository).read(contest.id);
    expect(results.isStale, isFalse);
    expect(results.standings, hasLength(10));
  });

  test('the configuring contest has pilots and no matrix or scores', () async {
    final contest = contests['Sawtooth ALES Classic']!;
    expect(
      (await services.MatrixService(repository).current(contest.id)).rounds,
      isEmpty,
    );
    final scores = await services.ScoresService(repository).list(contest.id);
    expect(scores.slots, isEmpty);
  });
}

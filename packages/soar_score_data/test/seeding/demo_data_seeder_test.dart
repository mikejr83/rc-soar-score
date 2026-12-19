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
  late DemoDataSeeder seeder;
  final owner = core.Id.create();

  setUp(() async {
    inst = await Installation.open(backend);
    await SystemDataSeeder(inst.db).seed();
    repository = Repository(inst.db);
    seeder = DemoDataSeeder(repository, localAccountId: owner);
  });
  tearDown(() => inst.close());

  Future<Map<String, core.Contest>> contestsByName() async => {
    for (final c in await repository.contestRepository.getAll()) c.name: c,
  };

  test(
    'saves one contest configuration per discipline for the director',
    () async {
      await seeder.seed();

      final presets = await repository.contestConfigurationPresetRepository
          .listForOwner(owner);
      expect(presets, isNotEmpty);
      expect(
        presets.map((p) => p.disciplineProfileId).toSet().length,
        presets.length,
        reason: 'one preset per discipline',
      );
      expect(presets.map((p) => p.name), contains('Club F5J'));
      // Loading the demo again leaves them alone.
      expect(await seeder.seed(), 0);
      expect(
        await repository.contestConfigurationPresetRepository.listForOwner(
          owner,
        ),
        hasLength(presets.length),
      );
    },
  );

  test('builds a contest in every lifecycle state', () async {
    expect(await seeder.seed(), 13);

    final contests = await contestsByName();
    expect(contests.values.map((c) => c.lifecycleState).toSet(), {
      core.LifecycleState.created,
      core.LifecycleState.configuring,
      core.LifecycleState.ready,
      core.LifecycleState.running,
      core.LifecycleState.completed,
    });
    expect(contests.values.map((c) => c.ownerAccountId), everyElement(owner));
    expect(
      contests['Autumn F5J Classic']!.scoringAccess,
      core.ScoringAccess.closed,
    );
    expect(
      contests['Mountain States Team F5J']!.scoringAccess,
      core.ScoringAccess.open,
    );
    expect(
      contests['Winter ALES Classic']!.lifecycleState,
      core.LifecycleState.completed,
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
      contests['Sawtooth ALES Classic']!.lifecycleState,
      core.LifecycleState.configuring,
    );
    expect(
      contests['Summer F3J Classic']!.lifecycleState,
      core.LifecycleState.completed,
    );
    expect(
      contests['High Plains F3J Sprint']!.lifecycleState,
      core.LifecycleState.running,
    );
    expect(
      contests['High Plains F3J Sprint']!.scoringAccess,
      core.ScoringAccess.open,
    );
    expect(
      contests['Sawtooth F3J Classic']!.lifecycleState,
      core.LifecycleState.configuring,
    );
  });

  test(
    'records the demo contests\' state transitions as audit events',
    () async {
      await seeder.seed();
      final contests = await contestsByName();
      final audits = repository.auditEventRepository;

      final completed = await audits.listForContest(
        contests['Autumn F5J Classic']!.id,
        action: core.AuditAction.stateTransition,
      );
      final running = await audits.listForContest(
        contests['Mountain States Team F5J']!.id,
        action: core.AuditAction.stateTransition,
      );

      // Finalized re-flights are logged as transitions too; they are no contest action.
      expect(completed.map(core.ContestTransitionAudit.actionOf).nonNulls, [
        core.ContestAction.complete,
      ]);
      expect(
        completed
            .singleWhere((e) => core.ContestTransitionAudit.actionOf(e) != null)
            .actorId,
        owner,
      );
      expect(running.map(core.ContestTransitionAudit.actionOf).nonNulls, [
        core.ContestAction.openScoring,
      ]);
    },
  );

  test(
    'records configuration saves and matrix draws as audit events',
    () async {
      await seeder.seed();
      final contests = await contestsByName();
      final audits = repository.auditEventRepository;

      final drawn = contests['Front Range F5J Open']!.id;
      final undrawn = contests['Club Thermal Fun Fly']!.id;
      expect(
        await audits.listForContest(
          drawn,
          action: core.AuditAction.configurationSaved,
        ),
        isNotEmpty,
      );
      expect(
        await audits.listForContest(
          drawn,
          action: core.AuditAction.matrixDrawn,
        ),
        hasLength(1),
      );
      expect(
        await audits.listForContest(
          undrawn,
          action: core.AuditAction.matrixDrawn,
        ),
        isEmpty,
      );
    },
  );

  test('logs the demo corrections, and only those, as score events', () async {
    await seeder.seed();
    final contests = await contestsByName();
    final audits = repository.auditEventRepository;

    final completed = await audits.listForContest(
      contests['Autumn F5J Classic']!.id,
      action: core.AuditAction.scoreAttempt,
    );
    // Every event is a correction naming pilot and round; first entries of
    // the many scored slots leave none.
    expect(completed, isNotEmpty);
    expect(
      completed.map((e) => services.ScoreCorrectionAudit.parse(e)),
      everyElement(isNotNull),
    );
    var corrections = 0;
    for (final placeholder
        in await repository.scorePlaceholderRepository.listForContest(
          contests['Autumn F5J Classic']!.id,
        )) {
      corrections +=
          (await repository.officialScoreRepository.listForPlaceholder(
            placeholder.id,
          )).length -
          1;
    }
    expect(completed, hasLength(corrections));
  });

  test('gives drawn contests a matrix and unnumbered ones none', () async {
    await seeder.seed();
    final contests = await contestsByName();
    final matrix = services.MatrixService(repository);

    final ready = await matrix.current(contests['Front Range F5J Open']!.id);
    expect(ready.rounds, hasLength(8));
    expect(ready.groups, hasLength(24));
    final configuring = await matrix.current(
      contests['Club Thermal Fun Fly']!.id,
    );
    expect(configuring.rounds, isEmpty);
    expect(
      (await matrix.current(contests['Sawtooth ALES Classic']!.id)).rounds,
      isEmpty,
    );
    expect(
      (await matrix.current(contests['Sawtooth F3J Classic']!.id)).rounds,
      isEmpty,
    );
  });

  test('adds participants, helpers and teams', () async {
    await seeder.seed();
    final contests = await contestsByName();

    final open = contests['Front Range F5J Open']!;
    final participations = await repository.contestParticipationRepository
        .listForContest(open.id);
    expect(participations, hasLength(16));
    expect(participations.where((p) => p.isPilot), hasLength(14));

    final team = contests['Mountain States Team F5J']!;
    expect(
      await repository.teamRepository.listForContest(team.id),
      hasLength(4),
    );
    expect(
      await repository.teamMembershipRepository.listForContest(team.id),
      hasLength(13),
    );
    // The first helper is on the first team, the second on none.
    final helpers =
        (await repository.contestParticipationRepository.listForContest(
          team.id,
        )).where((p) => p.isHelper).toList();
    expect(helpers, hasLength(2));
    final onTeam = (await repository.teamMembershipRepository.listForContest(
      team.id,
    )).map((m) => m.contestParticipationId).toSet();
    expect(helpers.where((h) => onTeam.contains(h.id)), hasLength(1));
  });

  test('is idempotent', () async {
    await seeder.seed();
    final first = await contestsByName();

    expect(await seeder.seed(), 0);
    expect(await contestsByName(), first);
  });
}

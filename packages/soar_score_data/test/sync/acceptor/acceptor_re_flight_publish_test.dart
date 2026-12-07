import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:test/test.dart';

import '../../support/acceptor_harness.dart';
import '../../support/backends.dart';

void main() => forEachBackend(_tests);

/// A re-flight made in the app reaches the public projection with the next
/// sync, with its results rebuilt first, like any other synced change.
void _tests(Backend backend) {
  late AcceptorHarness harness;
  late core.Id contestId;
  late core.ContestScopeKey scope;

  Future<core.PublicationProjection> projection() async {
    final identity = (await harness
        .serverRepository
        .publicationIdentityRepository
        .findForContest(contestId))!;
    return (await harness.serverRepository.publicationProjectionRepository
        .findById(identity.currentProjectionId!))!;
  }

  setUp(() async {
    harness = await AcceptorHarness.open(
      backend,
      recalculates: true,
      publishes: true,
    );
    contestId = await harness.drawContestOnClient();
    scope = core.ContestScopeKey(contestId);
    await harness.uploadAll(contestId);
    final contest = (await harness.serverRepository.contestRepository.findById(
      contestId,
    ))!;
    await PublicationService(harness.serverRepository).publish(
      contestId,
      actorId: harness.account,
      authority: core.Authority.director,
      clientMutationId: 'first',
      sourceContestRevision: contest.revision,
    );
  });

  tearDown(() => harness.close());

  test('a synced re-flight republishes with its flights marked', () async {
    final before = (await projection()).projectionRevision;
    final matrix = await MatrixService(harness.clientRepository)
        .current(contestId);
    final round = matrix.rounds.firstWhere((r) => r.ordinal == 1);
    final first = matrix.assignments.firstWhere(
      (a) => a.scheduledRoundId == round.id,
    );
    // The group has flown.
    await ScoresService(harness.clientRepository).enterOfficialScore(
      contestId,
      first.id,
      clientMutationId: 'flown',
      baseScoreRevision: 0,
      components: const {
        'time_flown': 540,
        'launch_height': 200,
        'landing': 'points_50',
      },
      actorId: harness.account,
      metadata: core.MutationMetadata(
        clientMutationId: 'flown',
        authority: core.Authority.director,
        clientTime: DateTime.utc(2026, 10, 14),
        actorId: harness.account,
      ),
    );
    await ReFlightService(harness.clientRepository).reflyGroup(
      contestId,
      id: core.Id.create(),
      roundId: round.id,
      group: first.group,
      awardedParticipationIds: {first.contestParticipationId},
      reason: 'Re-fly whole group',
      actorId: harness.account,
      metadata: core.MutationMetadata(
        clientMutationId: 'refly-1',
        authority: core.Authority.director,
        clientTime: DateTime.utc(2026, 10, 14),
        actorId: harness.account,
      ),
    );

    final sent = await harness.outbox(scope);
    final out = await harness.exchange(scope, mutations: sent);

    expect(out.results.map((r) => r.outcome).toSet(), {
      core.MutationOutcome.accepted,
    });
    final after = await projection();
    expect(after.projectionRevision, before + 1);
    final marked = [
      for (final r in (after.matrixInfo!['rounds']! as List).cast<Map>())
        for (final a in (r['assignments']! as List).cast<Map>())
          if (a['re_flight'] != null) a,
    ];
    expect(marked, isNotEmpty);
    expect(
      (await ResultsService(harness.serverRepository).read(contestId)).isStale,
      isFalse,
    );
  });
}

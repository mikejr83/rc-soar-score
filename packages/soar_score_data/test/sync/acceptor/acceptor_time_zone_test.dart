import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:test/test.dart';

import '../../support/acceptor_harness.dart';
import '../../support/backends.dart';

void main() => forEachBackend(_tests);

/// A synced contest carries the same zone rule as a contest created through
/// the API: its timezone must name a zone the service knows. A contest stored
/// before zones were validated keeps its old zone while a change leaves it as
/// it is, so such a contest never stops synchronizing.
void _tests(Backend backend) {
  late AcceptorHarness harness;
  late core.Id contestId;
  late core.ContestScopeKey scope;

  setUp(() async {
    harness = await AcceptorHarness.open(backend);
    contestId = await harness.drawContestOnClient();
    scope = core.ContestScopeKey(contestId);
  });
  tearDown(() => harness.close());

  SyncMutation withZone(SyncMutation m, String zone) {
    final payload = MutationPayload.parse(m.payload);
    return SyncMutation(
      id: m.id,
      clientMutationId: m.clientMutationId,
      entityType: m.entityType,
      entityId: m.entityId,
      baseRevision: m.baseRevision,
      authority: m.authority,
      clientTime: m.clientTime,
      dependsOnMutationId: m.dependsOnMutationId,
      aggregateId: m.aggregateId,
      payload: MutationPayload.save({
        ...payload.entity,
        'timezone': zone,
      }, supersedes: payload.supersedes).toJson(),
    );
  }

  /// The drawn contest's first upload with the contest's timezone rewritten
  /// to [zone], as an installation of an older app could have built it.
  Future<List<SyncMutation>> firstUploadWithZone(String zone) async {
    await harness.exchange(
      core.DirectorScopeKey(harness.account),
      mutations: await harness.outbox(core.DirectorScopeKey(harness.account)),
    );
    final pending = await harness.outbox(scope);
    return [
      for (final m in pending)
        if (m.entityType == 'Contest' && m.entityId == contestId)
          withZone(m, zone)
        else
          m,
    ];
  }

  test(
    'a first upload whose contest holds an unknown zone is refused',
    () async {
      final sent = await firstUploadWithZone('Mars/Olympus_Mons');

      final out = await harness.exchange(scope, mutations: sent);

      final contestIndex = sent.indexWhere((m) => m.entityType == 'Contest');
      final contest = out.results[contestIndex];
      expect(contest.outcome, core.MutationOutcome.rejected);
      expect(contest.reasonCode, 'invalid_payload');
      // Nothing of the upload lands: without the contest there is no
      // activation for the rest of it to ride on.
      expect(
        out.results.map((r) => r.outcome),
        everyElement(core.MutationOutcome.rejected),
      );
      expect(await harness.stored('Contest', contestId), isNull);
      expect(
        await harness.serverRepository.installationActivationRepository
            .listForContest(contestId),
        isEmpty,
      );
    },
  );

  test('a first upload whose contest holds a valid zone is accepted', () async {
    final sent = await firstUploadWithZone('Europe/Rome');

    final out = await harness.exchange(scope, mutations: sent);

    expect(
      out.results.map((r) => r.outcome),
      everyElement(core.MutationOutcome.accepted),
    );
    final stored = await harness.stored('Contest', contestId);
    expect(stored!['timezone'], 'Europe/Rome');
  });

  test('a first upload whose contest is held in UTC is accepted', () async {
    final sent = await firstUploadWithZone('UTC');

    final out = await harness.exchange(scope, mutations: sent);

    expect(
      out.results.map((r) => r.outcome),
      everyElement(core.MutationOutcome.accepted),
    );
    final stored = await harness.stored('Contest', contestId);
    expect(stored!['timezone'], 'UTC');
  });

  test('a change of a stored contest to an unknown zone is refused', () async {
    await harness.uploadAll(contestId);
    final contest = (await harness.stored('Contest', contestId))!;

    final out = await harness.exchange(
      scope,
      mutations: [
        harness.save('Contest', {
          ...contest,
          'timezone': 'Mars/Olympus_Mons',
        }, base: contest['revision'] as int),
      ],
    );

    final result = out.results.single;
    expect(result.outcome, core.MutationOutcome.rejected);
    expect(result.reasonCode, 'invalid_payload');
    final stored = await harness.stored('Contest', contestId);
    expect(stored!['timezone'], 'America/Denver');
  });

  test(
    'another edit of a contest stored with an unknown zone is accepted',
    () async {
      await harness.uploadAll(contestId);
      final contest = (await harness.stored('Contest', contestId))!;
      // A contest stored before zones were validated keeps its old zone.
      final legacy = {...contest, 'timezone': 'Mars/Olympus_Mons'};
      await harness.server.stores.of('Contest').upsertJson(legacy);

      final out = await harness.exchange(
        scope,
        mutations: [
          harness.save('Contest', {
            ...legacy,
            'name': 'Autumn Open',
          }, base: legacy['revision'] as int),
        ],
      );

      final result = out.results.single;
      expect(result.outcome, core.MutationOutcome.accepted);
      final stored = await harness.stored('Contest', contestId);
      expect(stored!['name'], 'Autumn Open');
      expect(stored['timezone'], 'Mars/Olympus_Mons');
    },
  );
}

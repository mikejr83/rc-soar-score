import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:test/test.dart';

import '../../support/acceptor_harness.dart';
import '../../support/backends.dart';

void main() => forEachBackend(_tests);

/// A queued offline create of a pilot past the director's cap is refused (#1073).
void _tests(Backend backend) {
  late AcceptorHarness harness;
  late core.DirectorScopeKey scope;
  final now = DateTime.utc(2026, 10);

  setUp(() async {
    harness = await AcceptorHarness.open(backend);
    scope = core.DirectorScopeKey(harness.account);
  });
  tearDown(() => harness.close());

  core.SyncMutation create() => harness.save(
    'ParticipantProfile',
    core.ParticipantProfile(
      id: core.Id.create(),
      ownerAccountId: harness.account,
      firstName: 'A',
      lastName: 'Pilot',
      createdAt: now,
      updatedAt: now,
    ).toJson(),
  );

  test('accepts up to the cap and refuses the next create', () async {
    final first = await harness.exchange(
      scope,
      mutations: [for (var i = 0; i < core.maxPilotsPerDirector; i++) create()],
    );
    expect(
      first.results.every((r) => r.outcome == core.MutationOutcome.accepted),
      isTrue,
    );

    final over = await harness.exchange(scope, mutations: [create()]);

    expect(over.results.single.outcome, core.MutationOutcome.rejected);
    expect(over.results.single.reasonCode, 'pilot_limit_reached');
  });

  test('edits of a full list are still accepted', () async {
    final mutations = [
      for (var i = 0; i < core.maxPilotsPerDirector; i++) create(),
    ];
    await harness.exchange(scope, mutations: mutations);
    final stored = await harness.serverRepository.participantProfileRepository
        .listForOwner(harness.account);
    final edit = harness.save('ParticipantProfile', {
      ...stored.first.toJson(),
      'first_name': 'Renamed',
    }, base: stored.first.revision);

    final result = await harness.exchange(scope, mutations: [edit]);

    expect(result.results.single.outcome, core.MutationOutcome.accepted);
  });
}

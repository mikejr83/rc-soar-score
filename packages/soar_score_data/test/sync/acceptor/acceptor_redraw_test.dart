import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../../support/acceptor_harness.dart';
import '../../support/backends.dart';
import '../../support/fixtures.dart';

void main() => forEachBackend(_tests);

/// A matrix redraw made on an installation uploads and replicates (#919).
void _tests(Backend backend) {
  late AcceptorHarness harness;
  late core.Id contestId;
  late core.ContestScopeKey scope;
  var counter = 0;

  setUp(() async {
    harness = await AcceptorHarness.open(backend);
    contestId = await harness.drawContestOnClient();
    scope = core.ContestScopeKey(contestId);
    await harness.uploadAll(contestId);
  });
  tearDown(() => harness.close());

  Future<void> redrawOnClient({
    required int firstRound,
    required int rounds,
    int groupsPerRound = 1,
  }) async {
    final matrix = await MatrixService(harness.clientRepository)
        .current(contestId);
    await MatrixRedrawService(harness.clientRepository).redraw(
      contestId,
      id: core.Id.create(),
      firstRound: firstRound,
      rounds: rounds,
      groupsPerRound: groupsPerRound,
      base: matrix.revision!.revisionNumber,
      actorId: harness.account,
      metadata: core.MutationMetadata(
        clientMutationId: 'redraw-${counter++}',
        authority: core.Authority.director,
        clientTime: DateTime.utc(2026, 10, 14),
        actorId: harness.account,
      ),
    );
  }

  Future<int> lastRound() async =>
      (await MatrixService(harness.clientRepository).current(contestId)).rounds
          .map((r) => r.ordinal)
          .reduce((a, b) => a > b ? a : b);

  void expectAllAccepted(List<SyncMutation> sent, SyncExchangeOutput out) {
    expect(out.results, hasLength(sent.length));
    for (var i = 0; i < sent.length; i++) {
      expect(
        out.results[i].outcome,
        core.MutationOutcome.accepted,
        reason: '${sent[i].entityType}: ${out.results[i].reasonCode}',
      );
    }
  }

  /// Applies [changes] as a client does: an aggregate in one transaction.
  Future<void> applyPulled(
    Installation target,
    List<AcceptedChange> changes,
  ) async {
    var i = 0;
    while (i < changes.length) {
      var j = i + 1;
      final aggregate = changes[i].aggregateId;
      while (aggregate != null &&
          j < changes.length &&
          changes[j].aggregateId == aggregate) {
        j++;
      }
      await target.applier.applyAggregate([
        for (final c in changes.sublist(i, j))
          core.ReplicatedChange(
            scope: scope,
            sequence: c.sequence,
            entityType: c.entityType,
            entityId: c.entityId,
            revision: c.revision,
            payload: c.payload,
            isDelete: c.payload['deleted'] == true,
            aggregateId: c.aggregateId,
          ),
      ]);
      i = j;
    }
  }

  /// Another installation pulls everything and holds the same matrix.
  Future<void> expectReplicated() async {
    await harness.register(harness.installationB, "B");
    final people = await harness.exchange(
      core.DirectorScopeKey(harness.account),
      installation: harness.installationB,
    );
    // Every page, as a client pulls them.
    final pulled = <AcceptedChange>[];
    String? token;
    while (true) {
      final page = await harness.exchange(
        scope,
        installation: harness.installationB,
        pageToken: token,
      );
      pulled.addAll(page.changes);
      token = page.nextPageToken;
      if (token == null) break;
    }
    final other = await harness.openReceiver();
    await harness.applyChanges(
      other,
      core.DirectorScopeKey(harness.account),
      people.changes,
    );
    await applyPulled(other, pulled);
    final a = await MatrixService(harness.clientRepository).current(contestId);
    final b = await MatrixService(Repository(other.db)).current(contestId);
    expect([for (final r in b.rounds) r.id], [for (final r in a.rounds) r.id]);
    expect(
      {for (final x in b.assignments) x.id},
      {for (final x in a.assignments) x.id},
    );
    await other.close();
  }

  test('a redraw uploads as accepted and replicates', () async {
    await redrawOnClient(firstRound: 1, rounds: 2);
    final sent = await harness.outbox(scope, storedOrder: true);
    expect(sent, isNotEmpty);
    expectAllAccepted(sent, await harness.exchange(scope, mutations: sent));
    await expectReplicated();
  });

  test(
    'a redraw larger than a page is pulled whole, with what follows',
    () async {
      // 60 pilots, 6 groups, 12 rounds: 1500+ records in one operation, more
      // than a page of 500 plus one read to finish it.
      await harness.close();
      harness = await AcceptorHarness.open(backend);
      contestId = await harness.drawContestOnClient(
        pilots: 60,
        groupsPerRound: 6,
      );
      scope = core.ContestScopeKey(contestId);
      await harness.uploadAll(contestId);
      await harness.register(harness.installationB, 'B');
      // The receiver has the original draw.
      String? token;
      var cursor = 0;
      do {
        final page = await harness.exchange(
          scope,
          installation: harness.installationB,
          pageToken: token,
        );
        cursor = page.serverSequence;
        token = page.nextPageToken;
      } while (token != null);

      await redrawOnClient(firstRound: 1, rounds: 12, groupsPerRound: 6);
      final sent = await harness.outbox(scope, storedOrder: true);
      expect(sent.length, greaterThan(1500));
      expectAllAccepted(sent, await harness.exchange(scope, mutations: sent));
      // An unrelated change after the redraw.
      final contest = (await harness.stored('Contest', contestId))!;
      final rename = [
        harness.save('Contest', {
          ...contest,
          'name': 'Renamed after redraw',
        }, base: contest['revision']! as int),
      ];
      expectAllAccepted(
        rename,
        await harness.exchange(scope, mutations: rename),
      );

      final pulled = <AcceptedChange>[];
      int highest;
      token = null;
      do {
        final page = await harness.exchange(
          scope,
          installation: harness.installationB,
          after: cursor,
          pageToken: token,
        );
        pulled.addAll(page.changes);
        highest = page.serverSequence;
        token = page.nextPageToken;
      } while (token != null);

      expect(pulled.last.sequence, highest);
      expect(pulled.last.entityType, 'Contest');
      expect(
        [for (final c in pulled) c.sequence],
        [for (var i = cursor + 1; i <= highest; i++) i],
      );
      expect(
        pulled.where((c) => c.entityType == 'ScorePlaceholder').length,
        greaterThanOrEqualTo(720),
      );
    },
  );

  test('an extension uploads as accepted and replicates', () async {
    await redrawOnClient(firstRound: await lastRound() + 1, rounds: 1);
    final sent = await harness.outbox(scope, storedOrder: true);
    expectAllAccepted(sent, await harness.exchange(scope, mutations: sent));
    await expectReplicated();
  });

  test('repeating a redraw upload returns the same answers', () async {
    await redrawOnClient(firstRound: 1, rounds: 2);
    final sent = await harness.outbox(scope, storedOrder: true);
    final first = await harness.exchange(scope, mutations: sent);
    final stored = await harness.serverMutationCount();
    final again = await harness.exchange(scope, mutations: sent);
    expect(
      [for (final r in again.results) (r.outcome, r.reasonCode)],
      [for (final r in first.results) (r.outcome, r.reasonCode)],
    );
    expect(await harness.serverMutationCount(), stored);
  });

  test('a redraw with a refused record stores none of it', () async {
    await redrawOnClient(firstRound: 1, rounds: 2);
    final sent = await harness.outbox(scope, storedOrder: true);
    final before = await harness.server.stores.of('Round').all();
    // The last record of the operation names another contest, so the
    // records accepted before it must not stay.
    final last = sent.last;
    final tampered = [
      ...sent.take(sent.length - 1),
      SyncMutation(
        id: last.id,
        clientMutationId: last.clientMutationId,
        entityType: last.entityType,
        entityId: last.entityId,
        baseRevision: last.baseRevision,
        authority: last.authority,
        clientTime: last.clientTime,
        dependsOnMutationId: last.dependsOnMutationId,
        aggregateId: last.aggregateId,
        payload: MutationPayload.save({
          ...MutationPayload.parse(last.payload).entity,
          'contest_id': core.Id.create().value,
        }).toJson(),
      ),
    ];
    final out = await harness.exchange(scope, mutations: tampered);
    expect(
      out.results.where((r) => r.outcome == core.MutationOutcome.accepted),
      isEmpty,
    );
    expect(
      await harness.server.stores.of('Round').all(),
      hasLength(before.length),
    );
  });
}

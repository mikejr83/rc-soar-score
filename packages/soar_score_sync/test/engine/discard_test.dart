import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

import '../support/fake_gateway.dart';
import '../support/fixtures.dart';

void main() {
  MutationRecord discard() => MutationRecord(
    id: idN(4001),
    contestId: contestId,
    entityType: 'ScoreDiscard',
    entityId: idN(5001),
    clientMutationId: 'discard-1',
    authority: Authority.director,
    clientTime: DateTime.utc(2026, 10, 13),
    payload: {
      'version': 1,
      'data': {
        'operation': 'discard_score',
        'operation_version': 1,
        'assignment_id': idN(6001).value,
        'replacement_assignment_id': idN(5001).value,
        'expected_score_revision': 1,
      },
    },
  );

  test('holds a discard until the service supports it', () async {
    final rig = Rig();
    rig.store.mutations.add(discard());
    expect(await rig.engine.syncScope(scope), isNull);
    expect(rig.gateway.exchanges.every((r) => r.mutations.isEmpty), isTrue);
    expect(rig.engine.state.scopes[scope]!.waitingForNewerService, 1);
  });

  test('settles a discard with its accepted aggregate', () async {
    final rig = Rig();
    rig.gateway.info = SyncInfoDto(
      protocolVersion: 1,
      minProtocolVersion: 1,
      minSchemaVersion: 1,
      maxSchemaVersion: 1,
      serverTime: DateTime.utc(2026, 10, 13),
      capabilities: const [SyncCapabilities.discardScore],
    );
    rig.store.mutations.add(discard());
    final aggregate = idN(5001);
    rig.gateway.onExchange = (request) async => request.mutations.isEmpty
        ? FakeGateway.response()
        : FakeGateway.response(
            results: [accepted('discard-1', 12)],
            changes: [
              SyncChangeDto(
                sequence: 10,
                entityType: 'MatrixAssignment',
                entityId: idN(5001),
                revision: 0,
                payload: {},
                aggregateId: aggregate,
              ),
              SyncChangeDto(
                sequence: 11,
                entityType: 'ScorePlaceholder',
                entityId: idN(9101),
                revision: 1,
                payload: {},
                aggregateId: aggregate,
              ),
              SyncChangeDto(
                sequence: 12,
                entityType: 'ScoreDiscard',
                entityId: idN(5001),
                revision: 0,
                payload: {},
                aggregateId: aggregate,
              ),
            ],
          );

    expect(await rig.engine.syncScope(scope), isNull);
    expect(rig.applier.aggregates.single.map((c) => c.sequence), [10, 11, 12]);
    expect(rig.store.mutations.single.outcome, MutationOutcome.accepted);
  });
}

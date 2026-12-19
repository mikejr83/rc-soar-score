import 'dart:async';

import 'package:soar_score_core/soar_score_core.dart';
import 'package:soar_score_sync/soar_score_sync.dart';
import 'package:test/test.dart';

import '../support/fake_gateway.dart';
import '../support/fixtures.dart';

void main() {
  test('refresh reads the store without contacting the service', () async {
    final rig = Rig();
    rig.store.mutations.add(mutation(1));

    await rig.engine.refresh(scope);

    expect(rig.engine.state.scopes[scope]!.pendingMutations, 1);
    expect(rig.gateway.exchanges, isEmpty);
    expect(rig.gateway.infoCalls, 0);
  });

  test('refresh keeps the failure of the last attempt', () async {
    final rig = Rig();
    rig.gateway.onExchange = (_) async => throw httpError(500);

    await rig.engine.syncScope(scope);
    await rig.engine.refresh(scope);

    expect(
      rig.engine.state.scopes[scope]!.failure,
      SyncFailureKind.serverError,
    );
  });

  test('refresh marks a scope that is not syncable', () async {
    final rig = Rig(syncable: (_) => false);

    await rig.engine.refresh(scope);

    expect(
      rig.engine.state.scopes[scope]!.skipReason,
      SyncSkipReason.accountless,
    );
  });

  test(
    'dismissing refusals updates the counts and keeps the records',
    () async {
      final rig = Rig();
      final locked = mutation(1);
      final unauthorized = mutation(2);
      rig.store.mutations.addAll([locked, unauthorized]);
      for (final (m, code) in [
        (locked, 'locked'),
        (unauthorized, 'unauthorized'),
      ]) {
        await rig.store.recordOutcome(
          mutationId: m.id,
          outcome: MutationOutcome.rejected,
          reasonCode: code,
        );
      }
      await rig.engine.refresh(scope);
      var state = rig.engine.state.scopes[scope]!;
      expect(state.rejectedMutations, 1);
      expect(state.refusedFinalMutations, 1);

      await rig.engine.acknowledgeRefusals(scope, {locked.id, unauthorized.id});

      state = rig.engine.state.scopes[scope]!;
      expect(state.rejectedMutations, 0);
      expect(state.refusedFinalMutations, 0);
      expect(await rig.engine.refusals(scope), hasLength(2));
    },
  );

  test('dispose waits for a dismissal and its refresh', () async {
    final rig = Rig();
    final refused = mutation(1);
    rig.store.mutations.add(refused);
    await rig.store.recordOutcome(
      mutationId: refused.id,
      outcome: MutationOutcome.rejected,
      reasonCode: 'locked',
    );
    await rig.engine.refresh(scope);
    final gate = Completer<void>();
    rig.store.acknowledgeGate = gate.future;

    final dismissal = rig.engine.acknowledgeRefusals(scope, {refused.id});
    var disposed = false;
    final disposing = rig.engine.dispose().then((_) => disposed = true);
    await pumpEventQueue();
    expect(disposed, isFalse);
    expect(rig.engine.state.scopes[scope]!.rejectedMutations, 1);

    gate.complete();
    await dismissal;
    await disposing;

    expect(disposed, isTrue);
    expect(rig.engine.state.scopes[scope]!.rejectedMutations, 0);
  });
}

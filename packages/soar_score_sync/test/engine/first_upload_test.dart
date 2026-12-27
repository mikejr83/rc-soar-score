import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:soar_score_sync/soar_score_sync.dart';
import 'package:test/test.dart';

import '../support/fake_gateway.dart';
import '../support/fixtures.dart';

final _owner = Id.parse('019c0000-0000-7000-8000-000000000050');

void main() {
  late Rig rig;

  Rig importRig({
    int maxMutations = syncExchangeMaxMutations,
    int maxBytes = syncExchangeMaxBodyBytes,
    bool Function(SyncScopeKey)? syncable,
  }) {
    final rig = Rig(
      maxMutations: maxMutations,
      maxBytes: maxBytes,
      syncable: syncable,
    );
    rig.store.importOwner = _owner;
    rig.store.mutations.addAll([mutation(1), mutation(2)]);
    rig.gateway.info = SyncInfoDto(
      protocolVersion: 1,
      minProtocolVersion: 1,
      minSchemaVersion: 1,
      maxSchemaVersion: 1,
      serverTime: DateTime.utc(2026, 10, 13),
      capabilities: const [SyncCapabilities.firstUpload],
    );
    return rig;
  }

  setUp(() => rig = importRig());

  SyncRefusedError refusal(SyncReasonCode reason, int status) =>
      SyncRefusedError(
        'refused',
        reason: reason,
        statusCode: status,
        body: '',
        requestUri: Uri.parse('http://localhost/x'),
      );

  test('syncs the director data, uploads, then pulls', () async {
    expect(await rig.engine.syncScope(scope), isNull);

    expect(rig.log, [
      'register',
      'exchange:0', // The director's data.
      'cursor:0',
      'begin',
      'first-upload:2',
      'complete:2',
      'exchange:0',
      'cursor:2',
    ]);
    expect(rig.gateway.exchanges.first.scope.ownerAccountId, _owner);
    expect(rig.gateway.exchanges.last.lastAcknowledgedSequence, 2);
    expect(rig.engine.state.scopes[scope]!.dataRevision, 1);
  });

  test('stops when the director data cannot be synced', () async {
    rig.gateway.onExchange = (_) async => throw httpError(503);

    expect(await rig.engine.syncScope(scope), SyncFailureKind.serverError);

    expect(rig.gateway.firstUploads, isEmpty);
    expect(rig.store.uploadMarked, isFalse);
    expect(
      rig.engine.state.scopes[DirectorScopeKey(_owner)]!.failure,
      SyncFailureKind.serverError,
    );
  });

  test('a scope that is not syncable is not uploaded', () async {
    rig = importRig(syncable: (_) => false);

    expect(await rig.engine.syncScope(scope), isNull);

    expect(rig.log, isEmpty);
  });

  for (final (status, failure) in [
    (401, SyncFailureKind.tokenExpired),
    (503, SyncFailureKind.serverError),
  ]) {
    test('an answer $status keeps the mark and is retried', () async {
      final answer = rig.gateway.onFirstUpload;
      rig.gateway.onFirstUpload = (_) async => throw httpError(status);
      expect(await rig.engine.syncScope(scope), failure);
      expect(rig.store.uploadMarked, isTrue);

      rig.gateway.onFirstUpload = answer;
      expect(await rig.engine.syncScope(scope), isNull);
      expect(rig.gateway.firstUploads, hasLength(2));
    });
  }

  test(
    'a refusal takes the mark back; only a manual sync repeats it',
    () async {
      rig.gateway.onFirstUpload = (_) async =>
          throw refusal(SyncReasonCode.firstUploadRefused, 422);

      for (var i = 0; i < 2; i++) {
        expect(
          await rig.engine.syncScope(scope),
          SyncFailureKind.firstUploadRefused,
        );
      }
      expect(rig.gateway.firstUploads, hasLength(1));
      expect(rig.store.uploadMarked, isFalse);
      expect(
        rig.engine.state.scopes[scope]!.failure,
        SyncFailureKind.firstUploadRefused,
      );

      await rig.engine.syncScope(scope, manual: true);
      expect(rig.gateway.firstUploads, hasLength(2));

      rig.store.mutations.add(mutation(3));
      await rig.engine.syncScope(scope);
      expect(rig.gateway.firstUploads, hasLength(3));
    },
  );

  group('sends the contest in an exchange', () {
    Future<void> expectExchange() async {
      expect(await rig.engine.syncScope(scope), isNull);
      expect(
        rig.gateway.exchanges.where((e) => e.mutations.isNotEmpty),
        isNotEmpty,
      );
    }

    test('when the service does not list the operation', () async {
      rig.gateway.info = FakeGateway([]).info;
      await expectExchange();
      expect(rig.gateway.firstUploads, isEmpty);
      expect(rig.log, isNot(contains('begin')));
    });

    test('when the service says it is not a first upload', () async {
      rig.gateway.onFirstUpload = (_) async =>
          throw refusal(SyncReasonCode.firstUploadNotApplicable, 409);
      await expectExchange();
    });

    test('when the service no longer has the operation', () async {
      rig.gateway.onFirstUpload = (_) async => throw httpError(404);
      await expectExchange();
      await rig.engine.syncScope(scope);
      expect(rig.gateway.firstUploads, hasLength(1));
    });

    for (final (limit, build) in [
      ('mutations', () => importRig(maxMutations: 1)),
      ('bytes', () => importRig(maxBytes: 600)),
    ]) {
      for (final marked in [false, true]) {
        test('over the limit of $limit, a lost connection leaves the mark '
            '${marked ? 'of an earlier upload' : 'unset'}', () async {
          rig = build();
          rig.store.uploadMarked = marked;
          rig.gateway.onExchange = (request) async =>
              request.scope.contestId == null
              ? FakeGateway.response()
              : throw ApiNetworkError(
                  'lost',
                  requestUri: Uri.parse('http://localhost/x'),
                );

          expect(await rig.engine.syncScope(scope), SyncFailureKind.offline);

          expect(rig.gateway.firstUploads, isEmpty);
          expect(
            rig.gateway.exchanges.where((e) => e.mutations.isNotEmpty),
            isEmpty,
          );
          expect(rig.store.uploadMarked, marked);
        });
      }
    }

    test('when it has too many changes for one request', () async {
      rig = importRig(maxMutations: 1);
      await expectExchange();
      expect(rig.gateway.firstUploads, isEmpty);
    });

    test('when it is too large for one request', () async {
      rig = importRig(maxBytes: 1700);
      rig.store.mutations
        ..clear()
        ..addAll([
          for (var i = 1; i <= 6; i++) mutation(i, payload: {'t': 'x' * 100}),
        ]);
      await expectExchange();
      expect(rig.gateway.firstUploads, isEmpty);
    });
  });
}

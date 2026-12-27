import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

import '../../models/contest/fixtures.dart' as fx;

class _FakeContestRepository implements ContestRepository {
  _FakeContestRepository(this.stored);

  final bool stored;

  @override
  Future<Contest?> findById(Id id) async => stored ? fx.makeContest() : null;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not faked');
}

class _FakeRepository implements Repository {
  _FakeRepository(this.contestRepository, this.syncAcceptorStore);

  @override
  final ContestRepository contestRepository;

  @override
  final SyncAcceptorStore syncAcceptorStore;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not faked');
}

class _FakeStore implements SyncAcceptorStore {
  _FakeStore({this.build, this.receipt});

  ContestArchiveBuild? build;
  final ContestImportReceipt? receipt;
  final imported = <ContestArchiveImport>[];

  @override
  Future<T> bufferedTransaction<T>(
    Map<String, Set<Id>> rows,
    Future<T> Function(SyncAcceptorTransaction tx) body,
  ) => throw UnimplementedError();

  @override
  Future<T> transaction<T>(
    Future<T> Function(SyncAcceptorTransaction tx) body,
  ) => throw UnimplementedError('transaction');

  @override
  Future<ContestArchiveBuild> buildContestArchive(
    Id contestId, {
    required bool full,
  }) async => build!;

  @override
  Future<ContestImportReceipt> importContestArchive(
    ContestArchiveImport archive,
  ) async {
    imported.add(archive);
    return receipt!;
  }
}

class _EmptyRepository implements Repository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not faked');
}

class _RecordingRecalculation extends RecalculationService {
  _RecordingRecalculation(super.results);

  final calls = <Id>[];

  @override
  Future<String?> recalculateWithoutOfficialization(
    Id contestId, {
    String cause = 'a score entry',
  }) async {
    calls.add(contestId);
    return null;
  }
}

class _ThrowingRecalculation extends RecalculationService {
  _ThrowingRecalculation(super.results);

  @override
  Future<String?> recalculateWithoutOfficialization(
    Id contestId, {
    String cause = 'a score entry',
  }) async => throw StateError('the results are down');
}

Map<String, Object?> _row(String id) => {'id': id, 'contest_id': fx.id(0x10)};

Map<String, Object?> _archiveTables({required String ownerId}) => {
  'contests': [
    {'id': fx.id(0x10).value, 'owner_account_id': ownerId},
  ],
};

void main() {
  final account = fx.id(1);
  final contest = fx.id(0x10);
  final other = fx.id(2);

  ContestArchiveService makeService({
    _FakeStore? store,
    bool contestStored = false,
    RecalculationService? recalculation,
    int pageSize = 500,
  }) => ContestArchiveService(
    _FakeRepository(
      _FakeContestRepository(contestStored),
      store ?? _FakeStore(),
    ),
    versions: const SyncVersions.exactly(1),
    pageSize: pageSize,
    recalculation: recalculation,
  );

  group('versions', () {
    test('the download refuses a protocol outside the range', () async {
      final service = makeService();
      expect(
        () => service.archive(
          accountId: account,
          contestId: contest,
          full: false,
          protocolVersion: 99,
          schemaVersion: 1,
        ),
        throwsA(
          isA<SyncRefusal>()
              .having((e) => e.statusCode, 'status', 426)
              .having((e) => e.code, 'code', 'unsupported_protocol_version'),
        ),
      );
    });

    test('the import refuses a schema above the range', () async {
      final service = makeService(store: _FakeStore(receipt: _receipt()));
      expect(
        () => service.importContest(
          accountId: account,
          contestId: contest,
          tables: _archiveTables(ownerId: account.value),
          protocolVersion: 1,
          schemaVersion: 2,
        ),
        throwsA(
          isA<SyncRefusal>()
              .having((e) => e.statusCode, 'status', 409)
              .having((e) => e.code, 'code', 'unsupported_protocol_version'),
        ),
      );
    });
  });

  group('paging', () {
    ContestArchiveBuild build() => ContestArchiveBuild(
      contestId: contest,
      serverSequence: 7,
      tables: {
        'contests': [_row('c1')],
        'rounds': [_row('r2'), _row('r3')],
      },
    );

    test('a page carries its rows and a token that continues', () async {
      final service = makeService(
        store: _FakeStore(build: build()),
        pageSize: 2,
      );

      final first = await service.archive(
        accountId: account,
        contestId: contest,
        full: false,
        protocolVersion: 1,
        schemaVersion: 1,
      );
      expect(first.serverSequence, 7);
      expect(first.data.keys, ['contests', 'rounds']);
      expect(first.data['contests'], hasLength(1));
      expect(first.data['rounds'], hasLength(1));
      expect(first.nextPageToken, isNotNull);

      final second = await service.archive(
        accountId: account,
        contestId: contest,
        full: false,
        protocolVersion: 1,
        schemaVersion: 1,
        pageToken: first.nextPageToken,
      );
      expect(second.data['rounds'], hasLength(1));
      expect(second.data['rounds']!.single['id'], 'r3');
      expect(second.nextPageToken, isNull);
    });

    test('a table the page holds no rows of is still a key', () async {
      final service = makeService(
        store: _FakeStore(
          build: ContestArchiveBuild(
            contestId: contest,
            serverSequence: 7,
            tables: {
              'contests': [_row('c1')],
              'rounds': [_row('r2')],
              'tombstones': <Map<String, Object?>>[],
            },
          ),
        ),
        pageSize: 1,
      );

      final first = await service.archive(
        accountId: account,
        contestId: contest,
        full: false,
        protocolVersion: 1,
        schemaVersion: 1,
      );
      expect(first.data.keys, ['contests', 'rounds', 'tombstones']);
      expect(first.data['tombstones'], isEmpty);

      final second = await service.archive(
        accountId: account,
        contestId: contest,
        full: false,
        protocolVersion: 1,
        schemaVersion: 1,
        pageToken: first.nextPageToken!,
      );
      expect(second.data.keys, ['contests', 'rounds', 'tombstones']);
      expect(second.data['rounds'], hasLength(1));
      expect(second.data['tombstones'], isEmpty);
      expect(second.nextPageToken, isNull);
    });

    test('a token of another kind or contest is refused', () async {
      final service = makeService(
        store: _FakeStore(build: build()),
        pageSize: 2,
      );
      final first = await service.archive(
        accountId: account,
        contestId: contest,
        full: false,
        protocolVersion: 1,
        schemaVersion: 1,
      );

      expect(
        () => service.archive(
          accountId: account,
          contestId: contest,
          full: true,
          protocolVersion: 1,
          schemaVersion: 1,
          pageToken: first.nextPageToken,
        ),
        throwsA(
          isA<SyncRefusal>()
              .having((e) => e.statusCode, 'status', 410)
              .having((e) => e.code, 'code', 'page_token_expired'),
        ),
      );
      expect(
        () => service.archive(
          accountId: account,
          contestId: other,
          full: false,
          protocolVersion: 1,
          schemaVersion: 1,
          pageToken: first.nextPageToken,
        ),
        throwsA(isA<SyncRefusal>()),
      );
    });

    test('a token past the end of a shortened archive is refused', () async {
      final store = _FakeStore(build: build());
      final service = makeService(store: store, pageSize: 2);
      final first = await service.archive(
        accountId: account,
        contestId: contest,
        full: false,
        protocolVersion: 1,
        schemaVersion: 1,
      );
      // The contest lost rows between the pages.
      store.build = ContestArchiveBuild(
        contestId: contest,
        serverSequence: 7,
        tables: {
          'contests': [_row('c1')],
        },
      );

      expect(
        () => service.archive(
          accountId: account,
          contestId: contest,
          full: false,
          protocolVersion: 1,
          schemaVersion: 1,
          pageToken: first.nextPageToken,
        ),
        throwsA(isA<SyncRefusal>()),
      );
    });

    test(
      'a continuation is refused when the archive changed between the pages',
      () async {
        final store = _FakeStore(build: build());
        final service = makeService(store: store, pageSize: 2);
        final first = await service.archive(
          accountId: account,
          contestId: contest,
          full: false,
          protocolVersion: 1,
          schemaVersion: 1,
        );
        expect(first.nextPageToken, isNotNull);
        // Stands in for a page-one score updated between the requests: the
        // write joined the contest's log, so the snapshot sequence moved and
        // the row page one carried is stale.
        store.build = ContestArchiveBuild(
          contestId: contest,
          serverSequence: 8,
          tables: {
            'contests': [_row('c1')],
            'rounds': [
              {'id': 'r2', 'contest_id': fx.id(0x10), 'score': 600},
              _row('r3'),
            ],
          },
        );

        // The client cannot advance past the unseen update.
        expect(
          () => service.archive(
            accountId: account,
            contestId: contest,
            full: false,
            protocolVersion: 1,
            schemaVersion: 1,
            pageToken: first.nextPageToken,
          ),
          throwsA(
            isA<SyncRefusal>()
                .having((e) => e.statusCode, 'status', 410)
                .having((e) => e.code, 'code', 'page_token_expired'),
          ),
        );

        // The restart works on the new snapshot.
        final restarted = await service.archive(
          accountId: account,
          contestId: contest,
          full: false,
          protocolVersion: 1,
          schemaVersion: 1,
        );
        expect(restarted.serverSequence, 8);
        expect(restarted.nextPageToken, isNotNull);
        final finalPage = await service.archive(
          accountId: account,
          contestId: contest,
          full: false,
          protocolVersion: 1,
          schemaVersion: 1,
          pageToken: restarted.nextPageToken,
        );
        expect(finalPage.data['rounds'], hasLength(1));
        expect(finalPage.data['rounds']!.single['id'], 'r3');
        expect(finalPage.nextPageToken, isNull);
      },
    );
  });

  group('import', () {
    test('an archive of another account is refused', () async {
      final store = _FakeStore(receipt: _receipt());
      final service = makeService(store: store);

      expect(
        () => service.importContest(
          accountId: account,
          contestId: contest,
          tables: _archiveTables(ownerId: other.value),
          protocolVersion: 1,
          schemaVersion: 1,
        ),
        throwsA(isA<ForbiddenError>()),
      );
      expect(store.imported, isEmpty);
    });

    test('a stored contest is refused before the store is touched', () async {
      final store = _FakeStore(receipt: _receipt());
      final service = makeService(store: store, contestStored: true);

      expect(
        () => service.importContest(
          accountId: account,
          contestId: contest,
          tables: _archiveTables(ownerId: account.value),
          protocolVersion: 1,
          schemaVersion: 1,
        ),
        throwsA(
          isA<SyncRefusal>()
              .having((e) => e.statusCode, 'status', 409)
              .having((e) => e.code, 'code', 'contest_exists'),
        ),
      );
      expect(store.imported, isEmpty);
    });

    test('an archive that is not exactly the contest is refused', () async {
      final service = makeService(store: _FakeStore(receipt: _receipt()));

      expect(
        () => service.importContest(
          accountId: account,
          contestId: contest,
          tables: const {},
          protocolVersion: 1,
          schemaVersion: 1,
        ),
        throwsA(isA<ArgumentError>()),
      );
      expect(
        () => service.importContest(
          accountId: account,
          contestId: contest,
          tables: {
            'contests': [
              {'id': fx.id(0x10).value, 'owner_account_id': account.value},
              {'id': fx.id(0x11).value, 'owner_account_id': account.value},
            ],
          },
          protocolVersion: 1,
          schemaVersion: 1,
        ),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('the import stores the archive and recalculates afterwards', () async {
      final receipt = _receipt();
      final store = _FakeStore(receipt: receipt);
      final recalculation = _RecordingRecalculation(
        ResultsService(_EmptyRepository()),
      );
      final service = makeService(store: store, recalculation: recalculation);

      final result = await service.importContest(
        accountId: account,
        contestId: contest,
        tables: _archiveTables(ownerId: account.value),
        protocolVersion: 1,
        schemaVersion: 1,
      );

      expect(result, same(receipt));
      expect(store.imported, hasLength(1));
      expect(store.imported.single.contestId, contest);
      expect(store.imported.single.ownerAccountId, account);
      expect(recalculation.calls, [contest]);
    });

    test('a failed recalculation never fails the import', () async {
      final receipt = _receipt();
      final service = makeService(
        store: _FakeStore(receipt: receipt),
        recalculation: _ThrowingRecalculation(
          ResultsService(_EmptyRepository()),
        ),
      );

      final result = await service.importContest(
        accountId: account,
        contestId: contest,
        tables: _archiveTables(ownerId: account.value),
        protocolVersion: 1,
        schemaVersion: 1,
      );

      expect(result, same(receipt));
    });
  });
}

ContestImportReceipt _receipt() => ContestImportReceipt(
  contestId: fx.id(0x10),
  serverSequence: 3,
  rowCount: 10,
);

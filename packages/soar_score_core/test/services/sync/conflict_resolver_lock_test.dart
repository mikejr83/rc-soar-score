import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

import 'package:soar_score_core/services/sync/conflict_resolver.dart';

import '../../models/sync/ids.dart';

/// Records the calls of a decision about a participant profile, and stops at
/// the first read after the lock.
class _Tx implements SyncAcceptorTransaction {
  _Tx(this.calls, this.conflict);

  final List<String> calls;
  final ConflictRecord conflict;

  @override
  Future<ConflictRecord?> findConflict(Id id) async {
    calls.add('findConflict');
    return conflict;
  }

  @override
  Future<void> lockParticipantOwner(Id ownerAccountId) async {
    calls.add('lock ${ownerAccountId.value}');
  }

  @override
  Future<MutationRecord?> findMutation(SyncScopeKey scope, String id) async {
    calls.add('findMutation');
    throw StateError('stop');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

class _Store implements SyncAcceptorStore {
  _Store(this.tx);
  final _Tx tx;

  @override
  Future<T> bufferedTransaction<T>(
    Map<String, Set<Id>> rows,
    Future<T> Function(SyncAcceptorTransaction tx) body,
  ) => throw UnimplementedError();

  @override
  Future<T> transaction<T>(
    Future<T> Function(SyncAcceptorTransaction tx) body,
  ) => body(tx);

  @override
  Future<ContestArchiveBuild> buildContestArchive(
    Id contestId, {
    required bool full,
  }) => throw UnimplementedError('buildContestArchive');

  @override
  Future<ContestImportReceipt> importContestArchive(
    ContestArchiveImport archive,
  ) => throw UnimplementedError('importContestArchive');
}

void main() {
  test('deciding a participant conflict locks the owner list first', () async {
    final owner = exampleId(0x20);
    final calls = <String>[];
    final conflict = ConflictRecord(
      id: exampleId(0xc4),
      ownerAccountId: owner,
      entityType: 'ParticipantProfile',
      entityId: exampleId(0x301),
      acceptedMutationId: exampleId(0xc3),
      competingMutationId: exampleId(0xc7),
      reasonCode: 'stale_base',
      requiresAction: true,
      resolution: ConflictResolution.pending,
      createdAt: DateTime.utc(2026, 12),
    );
    final resolver = ConflictResolver(
      _Store(_Tx(calls, conflict)),
      () => DateTime.utc(2026, 12),
      Id.create,
    );
    await expectLater(
      resolver.resolve(
        accountId: owner,
        conflictId: conflict.id,
        clientMutationId: 'm1',
        choice: ConflictResolutionChoice.keptAccepted,
      ),
      throwsStateError,
    );
    expect(calls, ['findConflict', 'lock ${owner.value}', 'findMutation']);
  });
}

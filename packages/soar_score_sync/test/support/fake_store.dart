import 'package:soar_score_core/soar_score_core.dart';

/// An in-memory [SyncStore] that keeps the real store's rules: the cursor
/// never moves back and only `Pending` rows are in the outbox.
class FakeSyncStore implements SyncStore {
  FakeSyncStore(this.log);

  /// Shared with the other fakes so a test can assert the order of events.
  final List<String> log;

  final mutations = <MutationRecord>[];
  final cursors = <SyncScopeKey, int>{};
  final syncedAt = <SyncScopeKey, DateTime>{};
  var conflicts = 0;

  /// What [conflictsNeedingAction] answers.
  var openConflictRecords = <ConflictRecord>[];

  @override
  Future<List<MutationRecord>> pendingMutations(SyncScopeKey scope) async => [
    for (final m in mutations)
      if (m.outcome == MutationOutcome.pending &&
          (importOwner == null ||
              (scope is ContestScopeKey) == (m.contestId != null)))
        m,
  ];

  @override
  Future<List<MutationRecord>> rejectedMutations(SyncScopeKey scope) async => [
    for (final m in mutations)
      if (m.outcome == MutationOutcome.rejected) m,
  ];

  /// When set, [acknowledgeRefusals] waits for it.
  Future<void>? acknowledgeGate;

  /// When each refusal was dismissed.
  final acknowledged = <Id, DateTime>{};

  @override
  Future<List<RefusedMutation>> refusals(SyncScopeKey scope) async => [
    for (final m in mutations)
      if (m.outcome == MutationOutcome.rejected)
        RefusedMutation(mutation: m, acknowledgedAt: acknowledged[m.id]),
  ];

  @override
  Future<void> acknowledgeRefusals(
    SyncScopeKey scope,
    Set<Id> mutationIds, {
    required DateTime at,
  }) async {
    await acknowledgeGate;
    for (final id in mutationIds) {
      acknowledged.putIfAbsent(id, () => at);
    }
  }

  @override
  Future<Set<Id>> refusedMutationIds(SyncScopeKey scope) async => {
    for (final m in mutations)
      if (m.outcome == MutationOutcome.rejected ||
          m.outcome == MutationOutcome.conflict)
        m.id,
  };

  @override
  Future<void> recordOutcome({
    required Id mutationId,
    required MutationOutcome outcome,
    int? sequence,
    DateTime? serverAcceptanceTime,
    DateTime? serverRejectionTime,
    String? reasonCode,
    String? errorMessage,
  }) async {
    log.add('outcome:${outcome.name}');
    final index = mutations.indexWhere((m) => m.id == mutationId);
    mutations[index] = MutationRecord.fromJson({
      ...mutations[index].toJson(),
      'outcome': switch (outcome) {
        MutationOutcome.pending => 'Pending',
        MutationOutcome.accepted => 'Accepted',
        MutationOutcome.rejected => 'Rejected',
        MutationOutcome.conflict => 'Conflict',
        MutationOutcome.skipped => 'Skipped',
      },
      'sequence': sequence,
      'reason_code': reasonCode,
    });
  }

  @override
  Future<void> reissueIntent(
    Id mutationId, {
    required String clientMutationId,
    required Id operationId,
  }) async {
    log.add('reissue');
    final index = mutations.indexWhere((m) => m.id == mutationId);
    mutations[index] = MutationRecord.fromJson({
      ...mutations[index].toJson(),
      'client_mutation_id': clientMutationId,
      'entity_id': operationId.value,
    });
  }

  /// Settles the pending intent [operationId] as accepted, like a receipt.
  bool settle(Id operationId, int sequence) {
    final index = mutations.indexWhere(
      (m) => m.entityId == operationId && m.outcome == MutationOutcome.pending,
    );
    if (index < 0) return false;
    log.add('settle:$sequence');
    mutations[index] = MutationRecord.fromJson({
      ...mutations[index].toJson(),
      'outcome': 'Accepted',
      'sequence': sequence,
    });
    return true;
  }

  /// Thrown by [writeCursor] when set.
  Object? cursorWriteError;

  @override
  Future<int> readCursor(SyncScopeKey scope) async => cursors[scope] ?? 0;

  @override
  Future<void> writeCursor(
    SyncScopeKey scope,
    int lastSyncedSequence, {
    DateTime? syncedAt,
  }) async {
    final error = cursorWriteError;
    if (error != null) throw error;
    if (lastSyncedSequence < (cursors[scope] ?? 0)) {
      throw ArgumentError.value(lastSyncedSequence, 'lastSyncedSequence');
    }
    log.add('cursor:$lastSyncedSequence');
    cursors[scope] = lastSyncedSequence;
    if (syncedAt != null) this.syncedAt[scope] = syncedAt;
  }

  /// Who owns the contest while it can go up in one first upload.
  Id? importOwner;

  /// Whether a first upload may have reached the service.
  var uploadMarked = false;

  @override
  Future<Id?> firstUploadOwner(Id contestId) async =>
      mutations.every((m) => m.outcome == MutationOutcome.pending)
      ? importOwner
      : null;

  @override
  Future<List<MutationRecord>?> beginFirstUpload(
    Id contestId, {
    required bool Function(List<MutationRecord> pending) fits,
  }) async {
    if (await firstUploadOwner(contestId) == null) return null;
    final pending = await pendingMutations(ContestScopeKey(contestId));
    if (!fits(pending)) return null;
    log.add('begin');
    uploadMarked = true;
    return pending;
  }

  @override
  Future<void> completeFirstUpload(
    Id contestId, {
    required Map<Id, int> accepted,
    required int acknowledgedSequence,
    required DateTime at,
  }) async {
    log.add('complete:${accepted.length}');
    for (final MapEntry(key: id, value: sequence) in accepted.entries) {
      final index = mutations.indexWhere((m) => m.id == id);
      mutations[index] = MutationRecord.fromJson({
        ...mutations[index].toJson(),
        'outcome': 'Accepted',
        'sequence': sequence,
      });
    }
    cursors[ContestScopeKey(contestId)] = acknowledgedSequence;
  }

  @override
  Future<void> abandonFirstUpload(Id contestId) async {
    log.add('abandon');
    uploadMarked = false;
  }

  @override
  Future<List<ConflictRecord>> conflictsNeedingAction(
    SyncScopeKey scope,
  ) async => openConflictRecords;

  @override
  Future<SyncStatus> status(SyncScopeKey scope) async => SyncStatus(
    pendingMutations: (await pendingMutations(scope)).length,
    conflictsNeedingAction: conflicts,
    rejectedMutations: [
      for (final r in await refusals(scope))
        if (r.open && r.actionable) r,
    ].length,
    refusedFinalMutations: [
      for (final r in await refusals(scope))
        if (r.open && !r.actionable) r,
    ].length,
    lastSyncedSequence: cursors[scope] ?? 0,
    lastSyncedAt: syncedAt[scope],
  );
}

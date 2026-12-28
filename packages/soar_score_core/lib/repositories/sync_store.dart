import '../enums/mutation_outcome.dart';
import '../models/id.dart';
import '../models/sync/conflict_record.dart';
import '../models/sync/mutation_record.dart';
import 'sync_scope_key.dart';
import 'refused_mutation.dart';
import 'sync_status.dart';

/// The client's view of synchronization state for one scope at a time.
abstract interface class SyncStore {
  /// Mutations still `Pending` in the outbox, oldest first.
  Future<List<MutationRecord>> pendingMutations(SyncScopeKey scope);

  /// Mutations the service `Rejected`, oldest first. They stay in the history
  /// so the director can see what was refused and why.
  Future<List<MutationRecord>> rejectedMutations(SyncScopeKey scope);

  /// Every mutation of [scope] the service `Rejected`, oldest first, with
  /// whether the director dismissed it and whether a later accepted change
  /// to the same entity made it moot.
  Future<List<RefusedMutation>> refusals(SyncScopeKey scope);

  /// Marks the refusals [mutationIds] of [scope] dismissed at [at]. Ids that
  /// are not rejected mutations of [scope], or already dismissed, are left
  /// alone. The mutation itself is untouched.
  Future<void> acknowledgeRefusals(
    SyncScopeKey scope,
    Set<Id> mutationIds, {
    required DateTime at,
  });

  /// The ids of the mutations of [scope] the service refused (`Rejected` or
  /// `Conflict`). A mutation that depends on one of them must not be sent.
  Future<Set<Id>> refusedMutationIds(SyncScopeKey scope);

  /// Records the service's answer for a mutation in the outbox.
  ///
  /// [sequence] accompanies an `Accepted` outcome only.
  Future<void> recordOutcome({
    required Id mutationId,
    required MutationOutcome outcome,
    int? sequence,
    DateTime? serverAcceptanceTime,
    DateTime? serverRejectionTime,
    String? reasonCode,
    String? errorMessage,
  });

  /// Gives the pending `promote_score` intent [mutationId] a new client
  /// mutation id and a new operation id, nothing else changing.
  ///
  /// Used when a service that did not know the operation refused the intent
  /// and recorded that refusal under the old ids: the refusal was a decision
  /// about an unknown entity type, not about the slot, so the intent is asked
  /// again under ids the service has no decision for. Never used on an intent
  /// the service may have adopted. Throws an [ArgumentError] for a mutation
  /// that is not a pending `ScorePromotion`.
  Future<void> reissueIntent(
    Id mutationId, {
    required String clientMutationId,
    required Id operationId,
  });

  /// The highest sequence of [scope] stored locally; 0 before any sync.
  Future<int> readCursor(SyncScopeKey scope);

  /// Advances the cursor. Call it only after the returned changes are durably
  /// stored. The position never decreases; writing a lower one is an error.
  Future<void> writeCursor(
    SyncScopeKey scope,
    int lastSyncedSequence, {
    DateTime? syncedAt,
  });

  /// The account that owns the contest [contestId] when the contest can go up
  /// in one first upload, else null.
  ///
  /// It can when it was imported from another program, its creation is still
  /// pending, the service has decided none of its mutations, nothing of it was
  /// pulled, and no `promote_score` or `discard_score` intent waits.
  Future<Id?> firstUploadOwner(Id contestId);

  /// Starts the first upload of [contestId]: marks that it may have reached
  /// the service and returns the pending mutations to send, oldest first, both
  /// in one transaction. Returns null, writing nothing, when the contest no
  /// longer qualifies (see [firstUploadOwner]) or [fits] refuses the
  /// mutations, which it is asked before anything is marked. A mark an earlier
  /// upload left stays either way.
  ///
  /// While the mark stands, the contest counts as synced: an import does not
  /// replace it.
  Future<List<MutationRecord>?> beginFirstUpload(
    Id contestId, {
    required bool Function(List<MutationRecord> pending) fits,
  });

  /// Records that the service stored the first upload of [contestId], in one
  /// transaction: exactly the mutations in [accepted] (their ids with their
  /// sequences) become `Accepted`, and the cursor moves to
  /// [acknowledgedSequence]. Mutations made since stay pending.
  Future<void> completeFirstUpload(
    Id contestId, {
    required Map<Id, int> accepted,
    required int acknowledgedSequence,
    required DateTime at,
  });

  /// Takes back the mark of [beginFirstUpload] after the service answered that
  /// it stored nothing. The mutations stay pending.
  Future<void> abandonFirstUpload(Id contestId);

  /// Conflicts in [scope] that the director has to decide.
  Future<List<ConflictRecord>> conflictsNeedingAction(SyncScopeKey scope);

  Future<SyncStatus> status(SyncScopeKey scope);
}

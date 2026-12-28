import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_sync/soar_score_sync.dart';

import '../server/profile_access.dart';
import 'acting_account.dart';
import 'auth_epoch.dart';
import 'sync_pin.dart';

/// Ties the local writes of a sync (changes applied from a response, the
/// cursor, the outcomes of sent mutations) to the profile and the sign-in the
/// exchange was made under.
///
/// The gateway records a [SyncPin] when a request starts. Each write then runs
/// as an operation pinned to it, so the database refuses the statement or the
/// commit once the profile has changed (a claim, a mismatch, another account)
/// or the sign-in has ended (signing out, signing in again). A refused write
/// ends the sync as a lost connection, which leaves everything in place for
/// the scope to be tried again later: applying a change twice is a no-op, and
/// the cursor only moves after its changes are stored.
class SyncProfileBinding {
  SyncProfileBinding(this._acting);

  final ActingAccount _acting;

  /// The pin of the exchange in progress. Only the gateway calls that the
  /// engine queues one after another (exchanges, first uploads and system
  /// data, which are followed by local writes) set it; see
  /// [ProfileBoundSyncGateway].
  SyncPin? _pin;

  /// Pins the exchange about to be sent for the data of [owner]. [generation]
  /// is read by the caller before any await, so a change while the owner is
  /// looked up counts.
  void pin({required int generation, required core.Id? owner}) {
    _pin = SyncPin(
      generation: generation,
      owner: owner,
      lease: owner == null ? _acting.lease() : _acting.leaseFor(owner),
    );
  }

  int get generation => _acting.profileGeneration;

  /// A pin for work the director starts now, not part of an exchange: what
  /// the profile and the sign-in are at this moment. Read [generation] before
  /// any await and pass it in.
  SyncPin pinNow({required int generation, required core.Id? owner}) => SyncPin(
    generation: generation,
    owner: owner,
    lease: owner == null ? _acting.lease() : _acting.leaseFor(owner),
  );

  /// Runs [write] pinned to the exchange in progress.
  Future<T> write<T>(Future<T> Function() write) => writeUnder(_pin, write);

  /// Runs [write] pinned to [pin]; unpinned when there is none.
  Future<T> writeUnder<T>(SyncPin? pin, Future<T> Function() write) async {
    if (pin == null) return write();
    try {
      return await _acting.runPinned(pin, write);
    } on ProfileUnavailableError {
      throw SessionChangedError('a sync write');
    }
  }
}

/// A [SyncGateway] that pins each exchange for [SyncProfileBinding].
class ProfileBoundSyncGateway implements SyncGateway {
  ProfileBoundSyncGateway(this._inner, this._binding, this._ownerOf);

  final SyncGateway _inner;
  final SyncProfileBinding _binding;
  final Future<core.Id?> Function(core.SyncScopeKey scope) _ownerOf;

  Future<void> _pinScope(core.SyncScopeKey scope) async {
    final generation = _binding.generation;
    _binding.pin(generation: generation, owner: await _ownerOf(scope));
  }

  @override
  Future<SyncInfoDto> syncInfo() => _inner.syncInfo();

  @override
  Future<core.Installation> registerInstallation(
    RegisterInstallationRequest request,
  ) => _inner.registerInstallation(request);

  @override
  Future<SyncExchangeResponse> exchange(SyncExchangeRequest request) async {
    final scope = request.scope;
    await _pinScope(
      scope.contestId != null
          ? core.ContestScopeKey(scope.contestId!)
          : core.DirectorScopeKey(scope.ownerAccountId!),
    );
    return _inner.exchange(request);
  }

  @override
  Future<SyncFirstUploadResponse> firstUpload(
    SyncFirstUploadRequest request,
  ) async {
    await _pinScope(core.ContestScopeKey(request.contestId));
    return _inner.firstUpload(request);
  }

  @override
  Future<SystemDataResponse> systemData({
    required int afterSequence,
    String? pageToken,
  }) async {
    _binding.pin(generation: _binding.generation, owner: null);
    return _inner.systemData(
      afterSequence: afterSequence,
      pageToken: pageToken,
    );
  }

  /// Not pinned: the decision writes nothing locally, and the engine does not
  /// queue it behind the syncs, so pinning here would replace the pin of a
  /// sync in progress. The sync that stores its answer pins its own exchange.
  @override
  Future<SyncMutationResult> resolveConflict(
    core.Id conflictId,
    ResolveConflictRequest request, {
    required core.SyncScopeKey scope,
  }) => _inner.resolveConflict(conflictId, request, scope: scope);
}

/// A [ReplicatedChangeApplier] whose every change is written pinned.
class ProfileBoundChangeApplier implements core.ReplicatedChangeApplier {
  ProfileBoundChangeApplier(this._inner, this._binding);

  final core.ReplicatedChangeApplier _inner;
  final SyncProfileBinding _binding;

  @override
  Future<bool> apply(core.ReplicatedChange change) =>
      _binding.write(() => _inner.apply(change));

  @override
  Future<bool> applyAggregate(List<core.ReplicatedChange> changes) =>
      _binding.write(() => _inner.applyAggregate(changes));
}

/// A [core.SyncStore] whose writes are pinned; reads are not.
class ProfileBoundSyncStore implements core.SyncStore {
  ProfileBoundSyncStore(this._inner, this._binding, {this.ownerOf});

  final core.SyncStore _inner;
  final SyncProfileBinding _binding;

  /// Tells whose data a contest scope holds, for pinning a dismissal.
  final Future<core.Id?> Function(core.SyncScopeKey scope)? ownerOf;

  @override
  Future<List<core.MutationRecord>> pendingMutations(core.SyncScopeKey scope) =>
      _inner.pendingMutations(scope);

  @override
  Future<List<core.MutationRecord>> rejectedMutations(
    core.SyncScopeKey scope,
  ) => _inner.rejectedMutations(scope);

  @override
  Future<List<core.RefusedMutation>> refusals(core.SyncScopeKey scope) =>
      _inner.refusals(scope);

  @override
  Future<void> acknowledgeRefusals(
    core.SyncScopeKey scope,
    Set<core.Id> mutationIds, {
    required DateTime at,
  }) async {
    // The director's own action, not part of an exchange: it is pinned to the
    // profile and sign-in at the moment it was requested, never to the pin
    // an earlier sync left behind. The generation is read before any await,
    // so a change while the owner is looked up counts.
    final generation = _binding.generation;
    final owner = switch (scope) {
      core.DirectorScopeKey(:final ownerAccountId) => ownerAccountId,
      _ => await ownerOf?.call(scope),
    };
    final pin = _binding.pinNow(generation: generation, owner: owner);
    return _binding.writeUnder(
      pin,
      () => _inner.acknowledgeRefusals(scope, mutationIds, at: at),
    );
  }

  @override
  Future<Set<core.Id>> refusedMutationIds(core.SyncScopeKey scope) =>
      _inner.refusedMutationIds(scope);

  @override
  Future<void> recordOutcome({
    required core.Id mutationId,
    required core.MutationOutcome outcome,
    int? sequence,
    DateTime? serverAcceptanceTime,
    DateTime? serverRejectionTime,
    String? reasonCode,
    String? errorMessage,
  }) => _binding.write(
    () => _inner.recordOutcome(
      mutationId: mutationId,
      outcome: outcome,
      sequence: sequence,
      serverAcceptanceTime: serverAcceptanceTime,
      serverRejectionTime: serverRejectionTime,
      reasonCode: reasonCode,
      errorMessage: errorMessage,
    ),
  );

  @override
  Future<void> reissueIntent(
    core.Id mutationId, {
    required String clientMutationId,
    required core.Id operationId,
  }) => _binding.write(
    () => _inner.reissueIntent(
      mutationId,
      clientMutationId: clientMutationId,
      operationId: operationId,
    ),
  );

  @override
  Future<int> readCursor(core.SyncScopeKey scope) => _inner.readCursor(scope);

  @override
  Future<void> writeCursor(
    core.SyncScopeKey scope,
    int lastSyncedSequence, {
    DateTime? syncedAt,
  }) => _binding.write(
    () => _inner.writeCursor(scope, lastSyncedSequence, syncedAt: syncedAt),
  );

  @override
  Future<core.Id?> firstUploadOwner(core.Id contestId) =>
      _inner.firstUploadOwner(contestId);

  /// Pinned to the sync of the owner's director data, which the engine runs
  /// right before it.
  @override
  Future<List<core.MutationRecord>?> beginFirstUpload(
    core.Id contestId, {
    required bool Function(List<core.MutationRecord> pending) fits,
  }) => _binding.write(() => _inner.beginFirstUpload(contestId, fits: fits));

  @override
  Future<void> completeFirstUpload(
    core.Id contestId, {
    required Map<core.Id, int> accepted,
    required int acknowledgedSequence,
    required DateTime at,
  }) => _binding.write(
    () => _inner.completeFirstUpload(
      contestId,
      accepted: accepted,
      acknowledgedSequence: acknowledgedSequence,
      at: at,
    ),
  );

  @override
  Future<void> abandonFirstUpload(core.Id contestId) =>
      _binding.write(() => _inner.abandonFirstUpload(contestId));

  @override
  Future<List<core.ConflictRecord>> conflictsNeedingAction(
    core.SyncScopeKey scope,
  ) => _inner.conflictsNeedingAction(scope);

  @override
  Future<core.SyncStatus> status(core.SyncScopeKey scope) =>
      _inner.status(scope);
}

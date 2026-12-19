import 'package:soar_score_core/soar_score_core.dart';

import 'app_sync_state.dart';
import 'conflict_answer.dart';
import 'open_conflict.dart';
import 'refused_change.dart';

/// What the screens may ask of synchronization.
///
/// The native build backs it with the sync engine; the web build has nothing
/// to synchronize and refreshes from the service (`RevisionAppSync`); tests
/// without sync use [NoAppSync]. Screens depend on this and never on
/// the engine, so the web build contains no engine.
abstract interface class AppSync {
  /// False when this build does not synchronize (web).
  bool get available;

  /// True when this build has no engine but can ask the service whether the
  /// data on screen changed and reload it: the web build. The screens then
  /// show a Refresh entry in place of the sync status, and pages wrapped in
  /// `ReloadOnSync` reload when [AppSyncState] says the data moved.
  bool get refreshable;

  AppSyncState get state;

  /// The signed-in account's own data scope, whose status the shell shows
  /// outside a contest; null when nobody is signed in or nothing syncs.
  SyncScopeKey? get accountScope;

  /// A state after every step that changes what the director sees.
  Stream<AppSyncState> get states;

  /// Reads [scope] from the local store, without contacting the service.
  Future<void> refresh(SyncScopeKey scope);

  /// Syncs [scope] now. Failures show up in [state], not as errors.
  Future<void> syncNow(SyncScopeKey scope);

  /// The changes the service refused in [scope], oldest first.
  Future<List<RefusedChange>> refusedChanges(SyncScopeKey scope);

  /// Dismisses the refused changes [mutationIds] of [scope]: they leave the
  /// attention counts and move to the dismissed list. Nothing is deleted.
  Future<void> dismissRefusals(SyncScopeKey scope, Set<Id> mutationIds);

  /// The conflicts in [scope] that wait for a decision, oldest first.
  Future<List<OpenConflict>> openConflicts(SyncScopeKey scope);

  /// Sends the director's decision for [conflict]. [payload] is the edited
  /// value and goes with [ConflictResolutionChoice.merged] only.
  Future<ConflictAnswer> resolveConflict(
    SyncScopeKey scope,
    OpenConflict conflict,
    ConflictResolutionChoice choice, {
    Map<String, Object?>? payload,
  });
}

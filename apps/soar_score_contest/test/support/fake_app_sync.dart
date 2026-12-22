import 'dart:async';

import 'package:soar_score_contest/services/sync/app_sync.dart';
import 'package:soar_score_contest/services/sync/app_sync_state.dart';
import 'package:soar_score_contest/services/sync/conflict_answer.dart';
import 'package:soar_score_contest/services/sync/open_conflict.dart';
import 'package:soar_score_contest/services/sync/refused_change.dart';
import 'package:soar_score_core/soar_score_core.dart';

/// An [AppSync] with a state the test sets, recording what screens ask.
class FakeAppSync implements AppSync {
  FakeAppSync({
    this.available = true,
    this.refreshable = false,
    AppSyncState? state,
  }) : _state = state ?? const AppSyncState();

  @override
  final bool available;

  @override
  final bool refreshable;

  AppSyncState _state;
  final _controller = StreamController<AppSyncState>.broadcast();

  /// The scopes screens asked to refresh, and to sync now.
  final refreshed = <SyncScopeKey>[];
  final synced = <SyncScopeKey>[];

  /// Runs when [syncNow] is asked, like a pull that changes the local store.
  FutureOr<void> Function(SyncScopeKey scope)? onSyncNow;

  /// What [refusedChanges] answers.
  List<RefusedChange> refused = const [];

  /// What [openConflicts] answers.
  List<OpenConflict> conflicts = const [];

  /// What [resolveConflict] answers, and what it was asked.
  ConflictAnswer answer = const ConflictAnswer.resolved();
  final resolutions =
      <
        ({
          OpenConflict conflict,
          ConflictResolutionChoice choice,
          Map<String, Object?>? payload,
        })
      >[];

  /// The account scope the shell shows outside a contest.
  @override
  SyncScopeKey? accountScope;

  @override
  AppSyncState get state => _state;

  set state(AppSyncState next) {
    _state = next;
    _controller.add(next);
  }

  @override
  Stream<AppSyncState> get states => _controller.stream;

  @override
  Future<void> refresh(SyncScopeKey scope) async => refreshed.add(scope);

  @override
  Future<void> syncNow(SyncScopeKey scope) async {
    synced.add(scope);
    await onSyncNow?.call(scope);
  }

  @override
  Future<List<RefusedChange>> refusedChanges(SyncScopeKey scope) async =>
      refused;

  /// The mutation ids [dismissRefusals] was asked to dismiss, in order.
  final dismissed = <Set<Id>>[];

  /// When set, [dismissRefusals] waits for it, like a dismissal queued
  /// behind a running sync.
  Future<void>? dismissGate;

  /// When set, [dismissRefusals] throws it, like a session that ended.
  Object? dismissError;

  @override
  Future<void> dismissRefusals(SyncScopeKey scope, Set<Id> mutationIds) async {
    dismissed.add(mutationIds);
    await dismissGate;
    final error = dismissError;
    if (error != null) throw error;
    refused = [
      for (final change in refused)
        mutationIds.contains(change.mutationId)
            ? RefusedChange(
                mutationId: change.mutationId,
                entityType: change.entityType,
                entityId: change.entityId,
                madeAt: change.madeAt,
                reasonCode: change.reasonCode,
                message: change.message,
                acknowledgedAt: DateTime.utc(2026, 12, 19),
              )
            : change,
    ];
  }

  @override
  Future<List<OpenConflict>> openConflicts(SyncScopeKey scope) async =>
      conflicts;

  @override
  Future<ConflictAnswer> resolveConflict(
    SyncScopeKey scope,
    OpenConflict conflict,
    ConflictResolutionChoice choice, {
    Map<String, Object?>? payload,
  }) async {
    resolutions.add((conflict: conflict, choice: choice, payload: payload));
    return answer;
  }
}

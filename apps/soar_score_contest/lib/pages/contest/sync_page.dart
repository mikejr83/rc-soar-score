import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../api_client_provider.dart';
import '../../app_sync_provider.dart';
import '../../l10n/app_localizations.dart';
import '../../services/sync/app_sync.dart';
import '../../services/sync/conflict_answer.dart';
import '../../services/sync/open_conflict.dart';
import '../../services/sync/refused_change.dart';
import '../../services/sync/sync_scope_summary.dart';
import '../../widgets/app_version_label.dart';
import '../../widgets/sync/conflict_resolve_dialog.dart';
import '../../widgets/sync/conflicts_card.dart';
import '../../widgets/sync/refused_changes_card.dart';
import '../../widgets/sync/sync_details_card.dart';
import '../../widgets/sync/sync_summary_builder.dart';

/// Changes whenever the list of refused changes may have changed. The counts
/// alone are not enough: one sync can accept a correction for one change and
/// refuse another in the same category, leaving every count as it was. Each
/// sync that finished moves [SyncScopeSummary.lastSyncedAt], and a local
/// change or an accepted push moves the pending count or the data revision.
Object _refusedVersion(SyncScopeSummary? summary) => Object.hash(
  summary?.rejectedChanges ?? 0,
  summary?.refusedFinal ?? 0,
  summary?.pendingChanges ?? 0,
  summary?.lastSyncedAt,
  summary?.dataRevision ?? 0,
);

/// The sync details of one contest: what is waiting, what was refused, why a
/// sync failed, and a button to sync now.
class ContestSyncPage extends StatelessWidget {
  const ContestSyncPage({super.key, required this.contestId});

  final String contestId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scope = ContestScopeKey(Id.parse(contestId));
    return Scaffold(
      body: SyncSummaryBuilder(
        scope: scope,
        builder: (context, sync, summary, syncing) {
          if (!sync.available) {
            return Center(child: Text(l10n.syncWindowsOnly));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SyncDetailsCard(
                summary: summary,
                syncing: syncing,
                onSyncNow: syncing || (summary?.localOnly ?? true)
                    ? null
                    : () => unawaited(sync.syncNow(scope)),
              ),
              const SizedBox(height: 16),
              _Conflicts(
                sync: sync,
                scope: scope,
                version: summary?.conflicts ?? 0,
              ),
              const SizedBox(height: 16),
              _Refused(
                sync: sync,
                scope: scope,
                version: _refusedVersion(summary),
              ),
              const SizedBox(height: 16),
              const Align(
                alignment: Alignment.centerLeft,
                child: AppVersionLabel(),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The account's own sync page: what its devices could not decide alone,
/// such as which participant a GliderScore pilot is linked to, what was
/// refused, and a button to sync now.
class AccountSyncPage extends StatelessWidget {
  const AccountSyncPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scope = appSyncOf(context).accountScope;
    return Scaffold(
      body: scope == null
          ? Center(child: Text(l10n.accountSyncIntro))
          : SyncSummaryBuilder(
              scope: scope,
              builder: (context, sync, summary, syncing) => ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.shellNavAccountSync,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(l10n.accountSyncIntro),
                  const SizedBox(height: 16),
                  SyncDetailsCard(
                    summary: summary,
                    syncing: syncing,
                    onSyncNow: syncing || (summary?.localOnly ?? true)
                        ? null
                        : () => unawaited(sync.syncNow(scope)),
                  ),
                  const SizedBox(height: 16),
                  _Conflicts(
                    sync: sync,
                    scope: scope,
                    version: Object.hash(
                      summary?.conflicts ?? 0,
                      summary?.dataRevision ?? 0,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _Refused(
                    sync: sync,
                    scope: scope,
                    version: _refusedVersion(summary),
                  ),
                ],
              ),
            ),
    );
  }
}

/// Loads the refused changes and reloads them when [version] changes.
class _Refused extends StatefulWidget {
  const _Refused({
    required this.sync,
    required this.scope,
    required this.version,
  });

  final AppSync sync;
  final SyncScopeKey scope;
  final Object version;

  @override
  State<_Refused> createState() => _RefusedState();
}

class _RefusedState extends State<_Refused> {
  List<RefusedChange>? _changes;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(_Refused oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.version != widget.version) unawaited(_load());
  }

  Future<void> _load() async {
    final changes = await widget.sync.refusedChanges(widget.scope);
    if (mounted) setState(() => _changes = changes);
  }

  Future<void> _dismiss(Set<Id> ids) async {
    try {
      await widget.sync.dismissRefusals(widget.scope, ids);
    } on ApiNetworkError {
      // The sign-in or profile changed since the request, so nothing was
      // dismissed; the list below shows what is still refused.
    }
    if (!mounted) return;
    await _load();
  }

  @override
  Widget build(BuildContext context) => RefusedChangesCard(
    changes: _changes,
    onDismiss: (ids) => unawaited(_dismiss(ids)),
  );
}

/// Loads the open conflicts, reloads them when [version] changes and opens the
/// dialog that decides one.
class _Conflicts extends StatefulWidget {
  const _Conflicts({
    required this.sync,
    required this.scope,
    required this.version,
  });

  final AppSync sync;
  final SyncScopeKey scope;

  /// Changes whenever the open conflicts may have changed.
  final Object version;

  @override
  State<_Conflicts> createState() => _ConflictsState();
}

class _ConflictsState extends State<_Conflicts> {
  List<OpenConflict>? _conflicts;

  // Conflicts the service accepted a decision for. The local record stays
  // pending until a sync stores the answer, so they are hidden meanwhile and
  // cannot be decided twice.
  final _decided = <Id>{};
  bool _reviewing = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void didUpdateWidget(_Conflicts oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.version != widget.version) unawaited(_load());
  }

  Future<void> _load() async {
    final conflicts = await widget.sync.openConflicts(widget.scope);
    if (mounted) {
      setState(() {
        _conflicts = [
          for (final conflict in conflicts)
            if (!_decided.contains(conflict.id)) conflict,
        ];
      });
    }
  }

  Future<void> _review(OpenConflict conflict) async {
    if (_reviewing) return;
    _reviewing = true;
    if (conflict.entityType == discardReceiptEntityType) {
      await _reviewDiscard(conflict);
      _reviewing = false;
      return;
    }
    final answer = await showDialog<ConflictAnswer>(
      context: context,
      builder: (_) => ConflictResolveDialog(
        conflict: conflict,
        onResolve: (choice, payload) => widget.sync.resolveConflict(
          widget.scope,
          conflict,
          choice,
          payload: payload,
        ),
      ),
    );
    _reviewing = false;
    if (!mounted) return;
    if (answer != null &&
        !answer.resolved &&
        conflict.entityType == 'PilotImportLink') {
      // The link changed while the director looked at it: the review was
      // replaced. Bring the new comparison down and ask again.
      final l10n = AppLocalizations.of(context);
      final messenger = ScaffoldMessenger.of(context);
      await widget.sync.syncNow(widget.scope);
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.pilotLinkReviewChanged)),
      );
      if (!mounted) return;
      unawaited(_load());
    }
    if (answer != null && answer.resolved) {
      _decided.add(conflict.id);
      final problem = answer.refreshProblem;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            problem == null
                ? l10n.syncDecisionSaved
                : l10n.syncDecisionFailed(problem.label.toLowerCase()),
          ),
        ),
      );
    }
    unawaited(_load());
  }

  Future<void> _reviewDiscard(OpenConflict conflict) async {
    final words = AppLocalizations.of(context);
    final payload = conflict.acceptedPayload;
    final rawIds = payload?['pending_score_write_ids'];
    final assignment = payload?['assignment_id'];
    final revision = payload?['expected_score_revision'];
    if (widget.scope is! ContestScopeKey ||
        rawIds is! List ||
        rawIds.isEmpty ||
        rawIds.any((id) => id is! String) ||
        assignment is! String ||
        revision is! int ||
        revision < 1) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(words.discardRecoveryFailed)));
      return;
    }
    final client = apiClientOf(context);
    if (client == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(words.discardRecoveryFailed)));
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(words.discardRecoveryTitle),
        content: Text(words.discardRecoveryMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(words.syncDecideLater),
          ),
          FilledButton(
            key: const ValueKey('confirm-cancel-pending-score'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(words.discardRecoveryConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      final contestId = (widget.scope as ContestScopeKey).contestId;
      final assignmentId = Id.parse(assignment);
      final matrix = await client.matrix(contestId);
      final source = matrix.assignments.firstWhere(
        (row) => row.id == assignmentId,
      );
      await client.discardScore(
        contestId,
        assignmentId,
        MoveAssignmentRequest(
          id: Id.create(),
          group: source.group,
          lane: source.lane,
          reason: discardScoreReason,
          expectedScoreRevision: revision,
          cancelPendingScoreWriteIds: rawIds.cast<String>(),
          recoveryConflictId: conflict.id,
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(words.discardRecoveryQueued)));
      }
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(words.discardRecoveryFailed)));
      }
    }
    unawaited(_load());
  }

  @override
  Widget build(BuildContext context) => ConflictsCard(
    conflicts: _conflicts,
    onReview: (conflict) => unawaited(_review(conflict)),
  );
}

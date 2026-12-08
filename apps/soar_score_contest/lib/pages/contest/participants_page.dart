import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../api_client_provider.dart';
import '../../connectivity_provider.dart';
import '../../services/connectivity/app_connectivity.dart';
import '../../l10n/app_localizations.dart';
import '../../router.dart';
import '../../services/reports/pilot_cards/pilot_invitations.dart';
import '../../widgets/invitations/send_invitations_flow.dart';
import '../../services/contest_participants/participants_controller.dart';
import '../../services/contest_participants/participants_row_styles.dart';
import '../../services/contest_participants/stored_participant.dart';
import '../../services/matrix/matrix_rounds_plan.dart';
import '../../services/participants/directory_pilot_source.dart';
import '../../services/participants/participant_candidate.dart';
import '../../services/participants/participant_option.dart';
import '../../services/participants/participant_row.dart';
import '../../services/participants/pilot_models_backend.dart';
import '../../widgets/contest_participants/participants_banners.dart';
import '../../widgets/contest_participants/participants_dialogs.dart';
import '../../widgets/contest_participants/participants_header.dart';
import '../../widgets/contest_participants/participants_save_bar.dart';
import '../../widgets/contest_participants/participants_toolbar.dart';
import '../../widgets/contest_participants/participant_actions.dart';
import '../../widgets/discard_changes_dialog.dart';
import '../../widgets/page_states/page_states.dart';
import '../../widgets/participants/bulk_edit_bar.dart';
import '../../widgets/participants/cell_focus_registry.dart';
import '../../widgets/participants/directory_source.dart';
import '../../widgets/participants/participant_card.dart';
import '../../widgets/participants/participant_editing.dart';
import '../../widgets/participants/pilot_models_dialog.dart';
import '../../widgets/participants/participants_table.dart';
import '../../widgets/unsaved_changes_guard.dart';
import '../participant_editor_page.dart';
import '../../widgets/sync/reload_on_sync.dart';

/// Who takes part in an existing contest, and their contest-specific data
/// (role, class, team), at `/contest-administration/contests/{id}/participants`
/// (`plan/ui/contest-administration/briefs/participants.md`).
///
/// The list is the wizard's step 4 list working on stored data. Edits wait
/// behind the Save bar and save row by row; adding and removing people act
/// at once. The page serves every stage: before and after the draw, locked,
/// and completed (read-only).
class ContestParticipantsPage extends StatefulWidget {
  const ContestParticipantsPage({
    super.key,
    required this.contestId,
    this.guard,
  });

  final String contestId;

  /// Lets the route's `onExit` ask before leaving with unsaved edits.
  final UnsavedChangesGuard? guard;

  @override
  State<ContestParticipantsPage> createState() =>
      _ContestParticipantsPageState();
}

typedef _InvitationActions = ({
  VoidCallback? send,
  VoidCallback? copy,
  VoidCallback? regenerate,
  String? sendReason,
  String? copyReason,
  String? regenerateReason,
  int count,
});

class _ContestParticipantsPageState extends State<ContestParticipantsPage> {
  ParticipantsController? _controller;
  final CellFocusRegistry _focus = CellFocusRegistry();
  final ScrollController _scroll = ScrollController();
  String? _shownMessage;
  PilotInvitationSession? _invitations;
  AppConnectivity? _monitor;
  DirectoryPilotSource? _directory;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _directory = directorySourceOf(context, _directory);
    // The Invitations menu follows connectivity, so it goes off when the
    // network is lost instead of failing a request.
    final monitor = appConnectivityOf(context);
    if (!identical(monitor, _monitor)) {
      _monitor?.removeListener(_changed);
      _monitor = monitor?..addListener(_changed);
    }
    if (_controller != null) return;
    final client = apiClientOf(context);
    if (client == null) return;
    final Id id;
    try {
      id = Id.parse(widget.contestId);
    } on ArgumentError {
      return;
    }
    _controller = ParticipantsController(client: client, contestId: id)
      ..addListener(_changed);
    widget.guard?.attach(
      _confirmLeave,
      hasChanges: () => _controller?.hasUnsaved ?? false,
    );
    _controller!.load();
    _openInvitations(id);
  }

  /// Reads the contest's invitations in the background: the Invitations menu
  /// stays off until they are known.
  Future<void> _openInvitations(Id id) async {
    final publication = publicationClientOf(context);
    if (publication == null) return;
    final session = await PilotInvitationSession.open(
      source: PilotInvitationSources.current,
      client: publication,
      contestId: id,
    );
    if (!mounted) {
      session.dispose();
      return;
    }
    setState(() => _invitations = session..addListener(_changed));
  }

  /// Reads the invitations again after a sync (the contest may have reached
  /// the server). The menu keeps working from the old ones meanwhile.
  Future<void> _refreshInvitations() async {
    if (_invitationsRefreshing) {
      _invitationsRefreshAgain = true;
      return;
    }
    _invitationsRefreshing = true;
    try {
      do {
        _invitationsRefreshAgain = false;
        await _refreshInvitationsOnce();
      } while (_invitationsRefreshAgain && mounted);
    } finally {
      _invitationsRefreshing = false;
    }
  }

  bool _invitationsRefreshing = false;
  bool _invitationsRefreshAgain = false;

  /// True from the confirmation of an invitation send until it ends: the
  /// session it holds must not be replaced meanwhile.
  bool _sendingInvitations = false;
  bool _invitationsRefreshDeferred = false;

  Future<void> _refreshInvitationsOnce() async {
    final publication = publicationClientOf(context);
    final id = _controller?.contestId;
    if (publication == null || id == null) return;
    final session = await PilotInvitationSession.open(
      source: PilotInvitationSources.current,
      client: publication,
      contestId: id,
    );
    if (!mounted) {
      session.dispose();
      return;
    }
    if (_sendingInvitations) {
      // The open confirmation or send holds the current session. Reading
      // again once it ends brings the page up to date.
      session.dispose();
      _invitationsRefreshDeferred = true;
      return;
    }
    final old = _invitations;
    old?.removeListener(_changed);
    setState(() => _invitations = session..addListener(_changed));
    old?.dispose();
  }

  Future<void> _sendInvitations(List<Id> pilots, InvitationNames names) async {
    final session = _invitations;
    if (session == null) return;
    _sendingInvitations = true;
    try {
      await sendInvitationsGuarded(context, session, pilots, names: names);
    } finally {
      _sendingInvitations = false;
      if (_invitationsRefreshDeferred && mounted) {
        _invitationsRefreshDeferred = false;
        unawaited(_refreshInvitations());
      }
    }
  }

  Future<void> _regenerateInvitation(Id pilot, String name) async {
    final session = _invitations;
    if (session == null) return;
    _sendingInvitations = true;
    try {
      await regenerateInvitationGuarded(context, session, pilot, name: name);
    } finally {
      _sendingInvitations = false;
      if (_invitationsRefreshDeferred && mounted) {
        _invitationsRefreshDeferred = false;
        unawaited(_refreshInvitations());
      }
    }
  }

  /// What the invitation actions offer for [targets] now. A row menu passes
  /// its one row; the selection bar passes every selected row.
  _InvitationActions _invitationMenu(
    List<StoredParticipant> targets, {
    required bool forRow,
    required bool saving,
  }) {
    final l10n = AppLocalizations.of(context);
    final session = _invitations;
    if (session == null || session.phase == InvitationPhase.loadFailed) {
      final reason = l10n.invitationsNotReady;
      return (
        send: null,
        copy: null,
        regenerate: null,
        sendReason: reason,
        copyReason: reason,
        regenerateReason: reason,
        count: 0,
      );
    }
    final teamsOn =
        _controller?.options.contains(ParticipantOption.teams) ?? false;
    bool invitable(StoredParticipant row) => canHaveListInvitation(
      row.participation,
      teamsEnabled: teamsOn,
      // Only a saved membership counts: a team typed in the list is not on
      // the server until Save, and the server refuses a helper without one.
      hasTeam: row.membershipId != null,
    );
    final pilots = [
      for (final row in targets)
        if (invitable(row)) row.participation.id,
    ];
    final names = <String, String>{
      for (final row in targets)
        if (invitable(row))
          row.participation.id.value: [
            row.profile.firstName,
            row.profile.lastName,
          ].where((part) => part.trim().isNotEmpty).join(' '),
    };
    final unavailable = invitationsUnavailableText(
      l10n,
      session.invitations,
      unreachable: invitationsUnreachableText(context, l10n),
    );
    // A regeneration whose answer was lost may have replaced the link this
    // page knows, so that link is neither copied nor sent until a retry
    // settles it.
    final uncertain = pilots.any(session.regenerationUncertain);
    final stale = pilots.any(session.linkStale);
    final sendReason =
        unavailable ??
        (targets.isEmpty
            ? l10n.invitationsSelectPilots
            : pilots.isEmpty
            ? _noInvitableReason(l10n, targets, teamsOn)
            : uncertain
            ? l10n.invitationsLinkUncertain
            : stale
            ? l10n.invitationsLinkStale
            : null);
    // Copy needs exactly one row, and it must be a pilot.
    final oneRow = targets.length == 1 && pilots.length == 1;
    final link = oneRow && !uncertain && !stale
        ? session.invitations.linkOf(pilots.single)
        : null;
    final copyReason = !oneRow
        ? (forRow
              ? _noInvitableReason(l10n, targets, teamsOn)
              : l10n.invitationsSelectOne)
        : uncertain
        ? l10n.invitationsLinkUncertain
        : stale
        ? l10n.invitationsLinkStale
        : link == null
        ? (session.invitations.hasActive(pilots.single)
              ? l10n.invitationsLinkUnavailable
              : l10n.invitationsNoLinkYet)
        : null;
    final canSend = sendReason == null && !session.sending && !saving;
    // Regenerating replaces an active invitation, so it needs one row with
    // one, whether or not its link can be shown (a changed server secret
    // hides it, and regenerating is how it comes back), and it stays open
    // while an earlier regeneration is unsettled so the retry can settle it.
    // Only the app's "links unreproducible" notice is set aside: the other
    // reasons still apply.
    final current = session.invitations;
    final regenerateBlock = !current.synchronized
        ? l10n.pilotCardsReminderUnsynced
        : invitationsUnreachableText(context, l10n) ??
              (current.sendUnavailable == SendUnavailable.linksUnreproducible
                  ? null
                  : sendUnavailableText(l10n, current));
    final regenerateReason = !oneRow
        ? (forRow
              ? _noInvitableReason(l10n, targets, teamsOn)
              : l10n.invitationsSelectOne)
        : regenerateBlock ??
              (uncertain || current.hasActive(pilots.single)
                  ? null
                  : l10n.invitationsNoLinkYet);
    final canRegenerate =
        regenerateReason == null && !session.sending && !saving;
    return (
      send: canSend ? () => _sendInvitations(pilots, names) : null,
      copy: link == null ? null : () => _copyLink(link),
      regenerate: canRegenerate
          ? () => _regenerateInvitation(
              pilots.single,
              names[pilots.single.value]!,
            )
          : null,
      sendReason: sendReason,
      copyReason: copyReason,
      regenerateReason: regenerateReason,
      count: pilots.length,
    );
  }

  /// Why none of [targets] can have an invitation: a helper needs teams on
  /// and a team, anyone else who is not a pilot gets none.
  String _noInvitableReason(
    AppLocalizations l10n,
    List<StoredParticipant> targets,
    bool teamsOn,
  ) {
    final helper = targets.any((row) => row.participation.isHelper);
    if (!helper) return l10n.invitationsOnlyPilots;
    return teamsOn
        ? l10n.invitationsHelperNeedsTeam
        : l10n.invitationsHelperTeamsOff;
  }

  Future<void> _copyLink(String link) async {
    var copied = true;
    try {
      await Clipboard.setData(ClipboardData(text: link))
          .timeout(const Duration(seconds: 3));
    } on Object {
      // A browser can refuse clipboard access, or never answer.
      copied = false;
    }
    // The page may have been left while the clipboard answered.
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          key: const ValueKey('invitations-snackbar'),
          content: Text(
            copied ? l10n.invitationsLinkCopied : l10n.invitationsCopyFailed,
          ),
        ),
      );
  }

  @override
  void dispose() {
    _monitor?.removeListener(_changed);
    _invitations
      ?..removeListener(_changed)
      ..dispose();
    widget.guard?.detach(_confirmLeave);
    _controller?.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _changed() {
    if (!mounted) return;
    setState(() {});
    final message = _controller?.message;
    if (message != null && message != _shownMessage) {
      _shownMessage = message;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            key: const ValueKey('participants-snackbar'),
            content: Text(message),
          ),
        );
      _controller!.clearMessage();
      _shownMessage = null;
    }
    final highlight = _controller?.highlightId;
    if (highlight != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _focus.node(highlight, ParticipantColumn.team).requestFocus();
        }
      });
    }
  }

  Future<bool> _confirmLeave() async {
    final c = _controller;
    if (c == null || !mounted || !c.hasUnsaved) return true;
    final l10n = AppLocalizations.of(context);
    final count = c.changedIds.length;
    final closing = UnsavedChangesGuard.closingApp;
    final discard = await confirmDiscard(
      context,
      title: closing
          ? UnsavedChangesGuard.closeTitle
          : l10n.participantLeaveTitle,
      body: l10n.participantLeaveBody(
        count,
        count == 1 ? '' : 's',
        closing ? l10n.participantLeaveClosing : l10n.participantLeaveLeaving,
      ),
      keepLabel: l10n.participantStay,
      discardLabel: l10n.participantDiscardAndLeave,
    );
    if (discard) c.discardAll();
    return discard;
  }

  // Actions.

  /// Opens the models window for [row]. Each change is saved as it is made;
  /// the list is read again when the window closes, so a model changed
  /// elsewhere shows up.
  Future<void> _editModels(ParticipantRow row) async {
    final c = _controller!;
    final client = apiClientOf(context);
    final participant = row as StoredParticipant;
    if (client == null) return;
    await showPilotModelsDialog(
      context,
      pilotName: participant.name,
      models: participant.models,
      backend: ApiPilotModelsBackend(
        client: client,
        contestId: c.contestId,
        participationId: participant.id,
        profileId: participant.profile.id,
      ),
    );
    await c.reload();
  }

  /// A cell edit. Making a pilot non-flying clears their class, so that
  /// asks first; cancelling puts the row back.
  Future<void> _onEdit(ParticipantRow row) async {
    final c = _controller!;
    final updated = row as StoredParticipant;
    final before = c.rows.where((r) => r.rowId == updated.rowId).firstOrNull;
    c.edit(updated);
    final inDraw = before != null && c.inDraw(before);
    if (before != null &&
        before.isPilot &&
        !updated.isPilot &&
        (before.classification.trim().isNotEmpty || inDraw)) {
      final ok = await confirmNonFlying(
        context,
        name: updated.name,
        roleName: updated.roleName,
        classification: before.classification,
        inDraw: inDraw,
      );
      if (!ok) c.edit(before);
    }
  }

  /// The bulk role change. Making pilots non-flying clears their class and,
  /// for those in the draw, takes them out of it, so that asks first, like a
  /// single edit.
  Future<void> _setRoleForSelected(Role role) async {
    final c = _controller!;
    if (role.type != RoleType.pilot) {
      final affected = [
        for (final row in c.rows)
          if (c.selection.contains(row.rowId) &&
              row.isPilot &&
              !c.hasFlights(row) &&
              (row.classification.trim().isNotEmpty || c.inDraw(row)))
            row,
      ];
      if (affected.isNotEmpty) {
        final ok = await confirmNonFlying(
          context,
          name: ParticipantsController.andList([
            for (final row in affected) row.name,
          ]),
          roleName: role.displayName,
          classification: affected
              .map((row) => row.classification.trim())
              .firstWhere((c) => c.isNotEmpty, orElse: () => ''),
          clearsClass: affected.any((r) => r.classification.trim().isNotEmpty),
          inDraw: affected.any(c.inDraw),
          plural: affected.length > 1,
        );
        if (!ok || !mounted) return;
      }
    }
    c.setRoleForSelected(role);
  }

  /// Copies a pilot the directory found into the director's list, then adds
  /// the copy to the contest like any of their own profiles.
  Future<void> _addFromDirectory(ParticipantCandidate candidate) async {
    final source = _directory;
    if (source == null) return;
    try {
      final profile = await source.copy(candidate);
      if (!mounted) return;
      await _addProfile(profile);
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).directoryCopyFailed(candidate.name),
            ),
          ),
        );
    }
  }

  Future<void> _addProfile(
    ParticipantProfile profile, {
    Role? retryRole,
  }) async {
    final c = _controller!;
    if (!c.canEdit) return;
    final name = '${profile.firstName} ${profile.lastName}';
    final rolesOn = c.options.contains(ParticipantOption.roles);
    Role? role = retryRole;
    if (retryRole == null && (rolesOn || c.drawn)) {
      final choice = await askAddParticipant(
        context,
        name: name,
        roles: rolesOn ? c.roles : null,
        drawn: c.drawn,
      );
      if (choice == null || !mounted) return;
      role = choice.role;
    }
    if (await c.add(profile, role: role)) await _placeNewPilots();
  }

  /// Saves the changed rows, then puts anyone who became a pilot in the
  /// rounds.
  Future<void> _save() async {
    final c = _controller!;
    await c.save();
    if (mounted) await _placeNewPilots();
  }

  /// A pilot who joined a drawn contest is put in the last group of every
  /// round. With no scores yet the director may redraw the matrix with them
  /// instead; declining keeps the matrix and places them anyway.
  Future<void> _placeNewPilots() async {
    final c = _controller!;
    for (final row in c.takePendingPlacements()) {
      if (!mounted) return;
      if (!c.hasScores) {
        final redraw = await askRedrawWith(context, name: row.name);
        if (!mounted) return;
        if (redraw) {
          context.go(
            contestMatrixPath(widget.contestId, intent: MatrixIntent.redraw),
          );
          return;
        }
      }
      await c.placeInRounds(row);
    }
  }

  /// Puts the pilots who are in the contest but in no group into every round,
  /// for a page that was reloaded or a placement that failed.
  Future<void> _placeUnplaced() async {
    final c = _controller!;
    for (final row in [...c.unplaced]) {
      if (!mounted) return;
      await c.placeInRounds(row);
    }
  }

  Future<void> _addNew() async {
    final c = _controller!;
    if (!c.canEdit) return;
    // Profiles saved with "Save and add another" before the dialog closes.
    final others = <ParticipantProfile>[];
    final profile = await showDialog<ParticipantProfile>(
      context: context,
      builder: (dialogContext) {
        final l10n = AppLocalizations.of(dialogContext);
        return Dialog.fullscreen(
          child: Scaffold(
            appBar: AppBar(
              leading: IconButton(
                tooltip: l10n.cancelButton,
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(dialogContext).pop(),
              ),
              title: Text(l10n.contestParticipantsAddConfirm),
            ),
            body: ParticipantEditorPage(
              onDone: (profile) => Navigator.of(dialogContext).pop(profile),
              onCancel: () => Navigator.of(dialogContext).pop(),
              onSavedAnother: others.add,
            ),
          ),
        );
      },
    );
    if (!mounted) return;
    final added = [...others, ?profile];
    if (added.isEmpty) return;
    await c.reload();
    for (final saved in added) {
      if (!mounted) return;
      await _addProfile(saved);
    }
  }

  Future<void> _removeSelected() =>
      _removeParticipants(Set.of(_controller!.selection));

  Future<void> _removeParticipants(Set<String> rowIds) async {
    final c = _controller!;
    if (!c.canEdit ||
        c.saving ||
        c.rows.any((row) => rowIds.contains(row.rowId) && c.hasFlights(row))) {
      return;
    }
    final names = [
      for (final row in c.rows)
        if (rowIds.contains(row.rowId)) row.name,
    ];
    if (names.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    final ok = await confirmRemove(
      context,
      names: names,
      contestName: c.contest?.name ?? l10n.participantThisContest,
      inDraw: [
        for (final row in c.rows)
          if (rowIds.contains(row.rowId) && c.inDraw(row)) row.name,
      ],
    );
    if (ok && mounted) await c.removeParticipants(rowIds);
  }

  void _showRow(StoredParticipant row, ParticipantColumn column) {
    _focus.node(row.rowId, column).requestFocus();
  }

  // Building.

  @override
  Widget build(BuildContext context) => ReloadOnSync.contest(
    contestId: widget.contestId,
    onSynced: () {
      unawaited(_controller?.refreshQuietly());
      _refreshInvitations();
    },
    child: _scaffold(context),
  );

  Widget _scaffold(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final c = _controller;
    return Scaffold(
      body: c == null
          ? PageStateView.unavailable(title: l10n.participantNoApi)
          : _body(context, c),
    );
  }

  Widget _body(BuildContext context, ParticipantsController c) {
    final l10n = AppLocalizations.of(context);
    if (c.data == null) {
      if (c.loadError != null) {
        return loadFailedView(
          c.loadError!,
          title: l10n.participantLoadFailed,
          onRetry: c.load,
        );
      }
      return PageStateView.loading(
        key: const ValueKey('participants-loading'),
        label: l10n.participantLoading,
      );
    }
    final ids = {for (final row in c.rows) row.rowId};
    _focus.retain(ids);
    final visible = c.visibleRows;
    _focus.rowOrder = [for (final row in visible) row.rowId];
    final editing = ParticipantEditing(
      rules: c.rules,
      roles: c.roles,
      focus: _focus,
      selected: c.selection,
      onToggleSelected: (row) => c.toggleSelected(row.rowId),
      onUpdate: _onEdit,
      editModels: _editModels,
      styleOf: c.styleOf,
    );
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 800;
              return SingleChildScrollView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ParticipantsHeader(
                      key: const ValueKey('participants-header'),
                      controller: c,
                      onOpenConfiguration: () => context.go(
                        contestConfigurationPath(widget.contestId),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // One keyed child, so a banner coming or going never moves
                    // the toolbar and list to another position, which would
                    // rebuild them and lose typed text and focus.
                    Column(
                      key: const ValueKey('participant-banners'),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final banner in participantBanners(
                          context: context,
                          controller: c,
                          onAdd: _addNew,
                          onRetryAdd: () {
                            final profile = c.failedAdd;
                            if (profile != null) {
                              _addProfile(profile, retryRole: c.failedAddRole);
                            }
                          },
                          onUnlock: () => context.go(
                            contestWorkspacePath(widget.contestId),
                          ),
                          onOpenMatrix: () =>
                              _goTo(contestMatrixPath(widget.contestId)),
                          onOpenScoring: () =>
                              _goTo(contestScoringPath(widget.contestId)),
                          onRedoDraw: () => _goTo(
                            contestMatrixPath(
                              widget.contestId,
                              intent: MatrixIntent.redraw,
                            ),
                          ),
                          onPlaceUnplaced: _placeUnplaced,
                          onShowClass: (row) =>
                              _showRow(row, ParticipantColumn.classification),
                        )) ...[banner, const SizedBox(height: 12)],
                      ],
                    ),
                    ParticipantsToolbar(
                      key: const ValueKey('participants-toolbar'),
                      controller: c,
                      narrow: narrow,
                      onAddNew: _addNew,
                      onAddProfile: _addProfile,
                      remote: _directory?.search,
                      lookup: _directory?.lookup,
                      offline:
                          _monitor?.internetStatus ==
                          ConnectivityStatus.unavailable,
                      onAddDirectory: (candidate) =>
                          unawaited(_addFromDirectory(candidate)),
                    ),
                    const SizedBox(height: 16),
                    Column(
                      key: const ValueKey('participants-list'),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: _list(c, editing, visible, narrow),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        if (!c.readOnly)
          ParticipantsSaveBar(
            controller: c,
            onSave: _save,
            onShowRow: (row) => _showRow(
              row,
              c.rules.issuesOf(row).isNotEmpty
                  ? ParticipantColumn.classification
                  : ParticipantColumn.team,
            ),
          ),
      ],
    );
  }

  void _goTo(String path) {
    final c = _controller;
    if (c != null && c.hasUnsaved) {
      // The route's guard asks before leaving.
    }
    context.go(path);
  }

  /// The selection bar's invitation actions for every selected row.
  Widget _selectionActions(ParticipantsController c) {
    final targets = [
      for (final row in c.rows)
        if (c.selection.contains(row.rowId)) row,
    ];
    final invitation = _invitationMenu(
      targets,
      forRow: false,
      saving: c.saving,
    );
    return ParticipantActions(
      count: targets.length,
      sendCount: invitation.count,
      onSend: invitation.send,
      onCopy: invitation.copy,
      onRegenerate: invitation.regenerate,
      sendReason: invitation.sendReason,
      copyReason: targets.length == 1 ? invitation.copyReason : null,
      regenerateReason: targets.length == 1
          ? invitation.regenerateReason
          : null,
    );
  }

  /// One row's three-dot menu; it never reads or changes the selection.
  Widget _rowActions(ParticipantsController c, StoredParticipant row) {
    final l10n = AppLocalizations.of(context);
    final invitation = _invitationMenu([row], forRow: true, saving: c.saving);
    final canRemove = c.canEdit && !c.saving && !c.hasFlights(row);
    return ParticipantActions(
      rowId: row.rowId,
      count: 1,
      onSend: invitation.send,
      onCopy: invitation.copy,
      onRegenerate: invitation.regenerate,
      sendReason: invitation.sendReason,
      copyReason: invitation.copyReason,
      regenerateReason: invitation.regenerateReason,
      onRemove: canRemove ? () => _removeParticipants({row.rowId}) : null,
      removeReason: canRemove
          ? null
          : c.hasFlights(row)
          ? l10n.participantRemoveHasFlights
          : l10n.participantRemoveUnavailable,
    );
  }

  List<Widget> _list(
    ParticipantsController c,
    ParticipantEditing editing,
    List<StoredParticipant> visible,
    bool narrow,
  ) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (c.rows.isEmpty) {
      return [
        Container(
          key: const ValueKey('participants-empty'),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
          decoration: BoxDecoration(
            border: Border.all(color: scheme.outline),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(Icons.group_add, size: 48, color: scheme.onSurfaceVariant),
              const SizedBox(height: 12),
              Text(
                l10n.participantsEmptyTitle,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.participantsEmptyText,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ];
    }
    final byId = {for (final row in visible) row.rowId: row};
    return [
      if (c.selection.isNotEmpty) ...[
        BulkEditBar(
          key: const ValueKey('participants-bulk-bar'),
          count: c.selection.length,
          onClear: c.clearSelection,
          showRemove: !c.readOnly,
          actions: [_selectionActions(c)],
          onRemove: c.canEdit && !c.saving && !c.selectionHasFlights
              ? _removeSelected
              : null,
          removeReason: c.selectionHasFlights
              ? l10n.participantBulkSelectionHasFlights
              : null,
          teams: c.options.contains(ParticipantOption.teams) && c.canEdit
              ? c.rules.teams
              : null,
          classes: c.options.contains(ParticipantOption.classes) && c.canEdit
              ? c.rules.classes
              : null,
          roles: c.options.contains(ParticipantOption.roles) && c.canEdit
              ? c.roles
              : null,
          onTeam: c.setTeamForSelected,
          onClass: c.setClassForSelected,
          onRole: _setRoleForSelected,
        ),
        const SizedBox(height: 12),
      ],
      if (visible.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Text(
            l10n.wizardNoMatch(c.query.trim()),
            key: const ValueKey('participants-filter-empty'),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        )
      else if (narrow)
        Semantics(
          key: const ValueKey('participants-cards'),
          container: true,
          label: l10n.participantsTableLabel,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final row in visible) ...[
                ParticipantCard(
                  editing: editing,
                  participant: row,
                  selectable: true,
                  actions: _rowActions(c, row),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        )
      else
        ParticipantsTable(
          key: const ValueKey('participants-table'),
          editing: editing,
          rows: visible,
          selectable: true,
          onToggleAll: () => c.toggleAll(visible.map((r) => r.rowId)),
          actionsOf: (row) => _rowActions(c, byId[row.rowId]!),
        ),
    ];
  }
}

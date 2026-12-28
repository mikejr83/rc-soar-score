import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../../api_client_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../services/matrix/matrix_page_data.dart';
import '../../../services/reports/pilot_cards/pilot_invitations.dart';
import '../../invitations/send_invitations_flow.dart';

/// The invitations of the workspace's contest: who can be invited, who has a
/// link and whether sending is possible. The page owns it, so the invitations
/// card and the next-step card read one state and cannot disagree.
class WorkspaceInvitations extends ChangeNotifier {
  WorkspaceInvitations(this.contestId);

  final Id contestId;

  PilotInvitationSession? _session;
  List<Id> _pilots = const [];

  /// Helpers on a team while teams are on: invited with the pilots, but not
  /// counted in the pilots' QR code coverage and given no cards.
  List<Id> _helpers = const [];
  InvitationNames _names = const {};
  bool _loading = true;
  bool _failed = false;
  bool _disposed = false;

  // Where the last load read from, and whether one is owed because it was
  // asked for, or answered, while a send was using the session.
  ApiClient? _client;
  ApiClient? _publication;
  bool _reloadOwed = false;

  // The newest read while it runs, and whether a send is under way from the
  // first confirmation on.
  Future<void>? _reading;
  bool _busy = false;

  /// Counts the loads started; a result of an earlier one is dropped.
  int _generation = 0;

  PilotInvitationSession? get session => _session;
  List<Id> get pilots => _pilots;
  InvitationNames get names => _names;
  bool get loading => _loading;
  bool get failed => _failed;

  /// True from a press of send until it ends, including while it waits for a
  /// reload, so it cannot be started twice.
  bool get busy => _busy;

  /// The pilots and helpers without a link.
  List<Id> get missing {
    final session = _session;
    return session == null
        ? const <Id>[]
        : [
            for (final id in [..._pilots, ..._helpers])
              if (!session.has(id)) id,
          ];
  }

  /// Who the send button sends to: those without a link, or once everyone has
  /// one, all of them again.
  List<Id> get targets {
    final without = missing;
    return without.isNotEmpty ? without : [..._pilots, ..._helpers];
  }

  /// Why invitations cannot be sent now, in words, or `null` when they can.
  String? unavailableReason(BuildContext context) {
    final session = _session;
    if (session == null) return null;
    final l10n = AppLocalizations.of(context);
    return invitationsUnavailableText(
      l10n,
      session.invitations,
      unreachable: invitationsUnreachableText(context, l10n),
    );
  }

  /// Whether sending is worth suggesting: at least one pilot is known to have
  /// no link, and sending to them is possible now.
  bool suggestsSending(BuildContext context) {
    final session = _session;
    return session != null &&
        !_loading &&
        !_failed &&
        session.phase != InvitationPhase.sentNotLoaded &&
        _pilots.any((id) => !session.has(id)) &&
        unavailableReason(context) == null;
  }

  /// Confirms and sends, for either card. The invitations may be read again
  /// while the dialog is open (a sync, say), so who it is for is read again
  /// once confirmed. With [missingOnly] nothing is ever sent a second time.
  Future<void> send(BuildContext context, {bool missingOnly = false}) async {
    final session = _session;
    if (session == null || _busy) return;
    final l10n = AppLocalizations.of(context);
    _setBusy(true);
    try {
      await sendInvitationsGuarded(
        context,
        session,
        missingOnly ? missing : targets,
        names: _names,
        current: () async {
          // A reload still running may know of links this session does not.
          while (_reading != null) {
            await _reading;
          }
          final live = _session;
          if (_disposed || live == null || !context.mounted) return null;
          return (
            session: live,
            participations: missingOnly ? missing : targets,
            names: _names,
            unavailable: _failed
                ? l10n.invitationsLoadFailed
                : unavailableReason(context),
          );
        },
      );
    } finally {
      _setBusy(false);
    }
  }

  void _setBusy(bool value) {
    _busy = value;
    if (!_disposed) notifyListeners();
  }

  // A send holds the session; the reload it put off runs when it ends.
  void _sessionChanged() {
    notifyListeners();
    if (_reloadOwed && !(_session?.sending ?? false)) {
      _reloadOwed = false;
      unawaited(_read());
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _session?.removeListener(_sessionChanged);
    _session?.dispose();
    super.dispose();
  }

  /// Reads the participants and their invitations, again when called again.
  Future<void> load(BuildContext context) {
    _client = apiClientOf(context);
    _publication = publicationClientOf(context);
    return _read();
  }

  Future<void> _read() {
    late final Future<void> read;
    read = _readNow().whenComplete(() {
      if (identical(_reading, read)) _reading = null;
    });
    return _reading = read;
  }

  Future<void> _readNow() async {
    if (_session?.sending ?? false) {
      _reloadOwed = true;
      return;
    }
    final generation = ++_generation;
    final client = _client;
    final publication = _publication;
    if (client == null || publication == null) {
      _loading = false;
      _failed = true;
      notifyListeners();
      return;
    }
    // A reload with a card already showing keeps it on screen.
    if (_session == null) {
      _loading = true;
      _failed = false;
      notifyListeners();
    }
    try {
      final participations = await client.participations(contestId);
      // A helper can be invited only with teams on and a team of their own.
      final configuration = await MatrixPageData.latestConfiguration(
        client,
        contestId,
      );
      final teamsOn = configuration?.config.coreOptions.teamsEnabled ?? false;
      final onTeam = teamsOn
          ? {
              for (final m in await client.teamMemberships(contestId))
                m.contestParticipationId,
            }
          : const <Id>{};
      bool invitable(ContestParticipation p) => canHaveListInvitation(
        p,
        teamsEnabled: teamsOn,
        hasTeam: onTeam.contains(p.id),
      );
      // The send dialogs name the pilots who need their link passed on, so
      // sending waits until the names are known: a failed lookup shows the
      // card's retry instead.
      final profiles = <String, String>{};
      for (final profile in await client.contestParticipants(contestId)) {
        profiles[profile.id.value] = [
          profile.firstName,
          profile.lastName,
        ].where((part) => part.trim().isNotEmpty).join(' ');
      }
      final session = await PilotInvitationSession.open(
        source: PilotInvitationSources.current,
        client: publication,
        contestId: contestId,
      );
      if (_disposed || generation != _generation) {
        session.dispose();
        return;
      }
      // A send started while this was reading: keep its session.
      if (_session?.sending ?? false) {
        session.dispose();
        _reloadOwed = true;
        return;
      }
      _session?.removeListener(_sessionChanged);
      _session?.dispose();
      _pilots = [
        for (final p in participations)
          if (canHaveInvitation(p)) p.id,
      ];
      _helpers = [
        for (final p in participations)
          if (p.isHelper && invitable(p)) p.id,
      ];
      _names = {
        for (final p in participations)
          if (invitable(p) && profiles[p.participantProfileId.value] != null)
            p.id.value: profiles[p.participantProfileId.value]!,
      };
      _session = session..addListener(_sessionChanged);
      _loading = false;
      _failed = session.phase == InvitationPhase.loadFailed;
      notifyListeners();
    } on Object {
      if (_disposed || generation != _generation) return;
      _loading = false;
      _failed = true;
      notifyListeners();
    }
  }
}

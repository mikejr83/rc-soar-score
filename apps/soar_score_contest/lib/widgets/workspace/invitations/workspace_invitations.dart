import 'package:flutter/widgets.dart';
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

  /// Counts the loads started; a result of an earlier one is dropped.
  int _generation = 0;

  PilotInvitationSession? get session => _session;
  List<Id> get pilots => _pilots;
  InvitationNames get names => _names;
  bool get loading => _loading;
  bool get failed => _failed;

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

  @override
  void dispose() {
    _disposed = true;
    _session?.removeListener(notifyListeners);
    _session?.dispose();
    super.dispose();
  }

  /// Reads the participants and their invitations, again when called again.
  Future<void> load(BuildContext context) async {
    final generation = ++_generation;
    final client = apiClientOf(context);
    final publication = publicationClientOf(context);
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
      _session?.removeListener(notifyListeners);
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
      _session = session..addListener(notifyListeners);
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

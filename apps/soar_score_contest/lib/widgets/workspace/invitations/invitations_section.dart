import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../../api_client_provider.dart';
import '../../../connectivity_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../router.dart';
import '../../../services/matrix/matrix_page_data.dart';
import '../../../services/reports/pilot_cards/pilot_invitations.dart';
import '../../../services/reports/report_kind.dart';
import '../../../services/reports/report_launcher.dart';
import '../../invitations/send_invitations_flow.dart';
import '../../sync/reload_on_sync.dart';

/// The workspace card under the setup checklist that sends pilot invitations:
/// the same send as the pilot cards report, without opening it. Sending
/// creates the links and QR codes of the pilots who have none and emails the
/// pilots with an address; once everyone has one, the same button sends again.
class InvitationsSection extends StatefulWidget {
  const InvitationsSection({super.key, required this.contest});

  final Contest contest;

  @override
  State<InvitationsSection> createState() => _InvitationsSectionState();
}

class _InvitationsSectionState extends State<InvitationsSection> {
  PilotInvitationSession? _session;
  List<Id> _pilots = const [];

  /// Helpers on a team while teams are on: invited with the pilots, but not
  /// counted in the pilots' QR code coverage and given no cards.
  List<Id> _helpers = const [];
  InvitationNames _names = const {};
  bool _loading = true;
  bool _failed = false;
  bool _started = false;

  /// Counts the loads started; a result of an earlier one is dropped.
  int _generation = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _load();
  }

  @override
  void dispose() {
    _session?.removeListener(_changed);
    _session?.dispose();
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  Future<void> _load() async {
    final generation = ++_generation;
    final client = apiClientOf(context);
    final publication = publicationClientOf(context);
    if (client == null || publication == null) {
      setState(() {
        _loading = false;
        _failed = true;
      });
      return;
    }
    // A reload with a card already showing keeps it on screen.
    if (_session == null) {
      setState(() {
        _loading = true;
        _failed = false;
      });
    }
    try {
      final participations = await client.participations(widget.contest.id);
      // A helper can be invited only with teams on and a team of their own.
      final configuration = await MatrixPageData.latestConfiguration(
        client,
        widget.contest.id,
      );
      final teamsOn = configuration?.config.coreOptions.teamsEnabled ?? false;
      final onTeam = teamsOn
          ? {
              for (final m in await client.teamMemberships(widget.contest.id))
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
      for (final profile in await client.contestParticipants(
        widget.contest.id,
      )) {
        profiles[profile.id.value] = [
          profile.firstName,
          profile.lastName,
        ].where((part) => part.trim().isNotEmpty).join(' ');
      }
      final session = await PilotInvitationSession.open(
        source: PilotInvitationSources.current,
        client: publication,
        contestId: widget.contest.id,
      );
      if (!mounted || generation != _generation) {
        session.dispose();
        return;
      }
      _session?.removeListener(_changed);
      _session?.dispose();
      setState(() {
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
        _session = session..addListener(_changed);
        _loading = false;
        _failed = session.phase == InvitationPhase.loadFailed;
      });
    } on Object {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loading = false;
        _failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Connectivity is read again whenever it changes, so the button goes off
    // with the reason instead of failing a request.
    final monitor = appConnectivityOf(context);
    // A sync can change whether invitations may be sent (the contest reaches
    // the server) and who has a link, so the card reads them again.
    return ReloadOnSync(
      scope: ContestScopeKey(widget.contest.id),
      onSynced: () => unawaited(_load()),
      child: monitor == null
          ? Builder(builder: _card)
          : ListenableBuilder(
              listenable: monitor,
              builder: (context, _) => _card(context),
            ),
    );
  }

  Widget _card(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final session = _session;
    final missing = session == null
        ? const <Id>[]
        : [
            for (final id in [..._pilots, ..._helpers])
              if (!session.has(id)) id,
          ];
    final missingPilots = missing.where(_pilots.contains).length;
    final reason = session == null
        ? null
        : invitationsUnavailableText(
            l10n,
            session.invitations,
            unreachable: invitationsUnreachableText(context, l10n),
          );
    final String text;
    if (_loading) {
      text = l10n.invitationsLoading;
    } else if (_failed || session == null) {
      text = l10n.invitationsLoadFailed;
    } else if (_pilots.isEmpty) {
      text = l10n.invitationsNoPilots;
    } else if (missingPilots == 0) {
      text = l10n.invitationsCoverageAll(_pilots.length);
    } else {
      text = l10n.invitationsCoverage(
        _pilots.length - missingPilots,
        _pilots.length,
      );
    }
    // Pilots without a link get one and an email; once everyone has a link the
    // button sends to all of them again.
    final targets = missing.isNotEmpty ? missing : [..._pilots, ..._helpers];
    final canSend =
        session != null &&
        !session.sending &&
        targets.isNotEmpty &&
        reason == null;
    return Card(
      key: const ValueKey('workspace-invitations'),
      margin: EdgeInsets.zero,
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Row(
              spacing: 8,
              children: [
                const Icon(Icons.qr_code_2),
                Text(
                  l10n.invitationsSectionTitle,
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
            Text(text, key: const ValueKey('workspace-invitations-text')),
            if (reason != null && targets.isNotEmpty)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  const Icon(Icons.block, size: 18),
                  Expanded(child: Text(reason)),
                ],
              ),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                if (_failed && !_loading)
                  OutlinedButton(
                    key: const ValueKey('workspace-invitations-retry'),
                    onPressed: _load,
                    child: Text(l10n.pilotCardsRetry),
                  )
                else ...[
                  FilledButton.icon(
                    key: const ValueKey('workspace-invitations-send'),
                    onPressed: canSend
                        ? () async {
                            await sendInvitationsGuarded(
                              context,
                              session,
                              targets,
                              names: _names,
                            );
                          }
                        : null,
                    icon: const Icon(Icons.campaign),
                    label: Text(
                      missing.isEmpty
                          ? l10n.pilotCardsSendAction
                          : l10n.invitationsSendMissing(missing.length),
                    ),
                  ),
                  OutlinedButton(
                    key: const ValueKey('workspace-invitations-cards'),
                    onPressed: () => ReportLaunchers.current.openHere(
                      context,
                      contestReportPath(
                        widget.contest.id.value,
                        ReportKind.cards,
                      ),
                    ),
                    child: Text(l10n.invitationsOpenCards),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

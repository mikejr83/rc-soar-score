import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../../connectivity_provider.dart';
import '../../../l10n/app_localizations.dart';
import '../../../router.dart';
import '../../../services/reports/report_kind.dart';
import '../../../services/reports/report_launcher.dart';
import '../../invitations/send_invitations_flow.dart';
import '../../sync/reload_on_sync.dart';
import 'workspace_invitations.dart';

/// The workspace card under the setup checklist that sends pilot invitations:
/// the same send as the pilot cards report, without opening it. Sending
/// creates the links and QR codes of the pilots who have none and emails the
/// pilots with an address; once everyone has one, the same button sends again.
class InvitationsSection extends StatelessWidget {
  const InvitationsSection({
    super.key,
    required this.contest,
    required this.invitations,
  });

  final Contest contest;
  final WorkspaceInvitations invitations;

  @override
  Widget build(BuildContext context) {
    // Connectivity is read again whenever it changes, so the button goes off
    // with the reason instead of failing a request.
    final monitor = appConnectivityOf(context);
    // A sync can change whether invitations may be sent (the contest reaches
    // the server) and who has a link, so the card reads them again.
    return ReloadOnSync(
      scope: ContestScopeKey(contest.id),
      onSynced: () => unawaited(invitations.load(context)),
      child: ListenableBuilder(
        listenable: Listenable.merge([invitations, monitor]),
        builder: (context, _) => _card(context),
      ),
    );
  }

  Widget _card(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final session = invitations.session;
    final pilots = invitations.pilots;
    final missing = invitations.missing;
    final missingPilots = missing.where(pilots.contains).length;
    final reason = invitations.unavailableReason(context);
    final loading = invitations.loading;
    final failed = invitations.failed;
    final String text;
    if (loading) {
      text = l10n.invitationsLoading;
    } else if (failed || session == null) {
      text = l10n.invitationsLoadFailed;
    } else if (pilots.isEmpty) {
      text = l10n.invitationsNoPilots;
    } else if (missingPilots == 0) {
      text = l10n.invitationsCoverageAll(pilots.length);
    } else {
      text = l10n.invitationsCoverage(
        pilots.length - missingPilots,
        pilots.length,
      );
    }
    final targets = invitations.targets;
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
                if (failed && !loading)
                  OutlinedButton(
                    key: const ValueKey('workspace-invitations-retry'),
                    onPressed: () => invitations.load(context),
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
                              names: invitations.names,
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
                      contestReportPath(contest.id.value, ReportKind.cards),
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

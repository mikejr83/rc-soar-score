import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../data/score_changes.dart';
import '../data/self_score_repository.dart';
import '../data/self_score_scope.dart';
import '../l10n/app_localizations.dart';
import '../models/pilot_overview.dart';
import '../models/pilot_round.dart';
import '../router.dart';
import '../session/guest_session_scope.dart';
import '../widgets/connection_indicator.dart';
import '../widgets/loadable_scaffold.dart';
import '../widgets/pilot_round_card.dart';
import '../widgets/self_score_app_bar.dart';
import '../widgets/status_chip.dart';

/// One round card per round for a pilot, with the pilot's actions. A helper
/// reaches it from the team overview and sees what the pilot would see.
class PilotOverviewPage extends StatelessWidget {
  const PilotOverviewPage({
    required this.contestId,
    required this.pilotId,
    super.key,
  });

  final String contestId;
  final String pilotId;

  Future<void> _confirmRetire(BuildContext context, String name) async {
    final retire = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Retire $name?'),
        content: const Text(
          'Future and unscored rounds count as zero, and score entry will '
          'be locked. The contest director can reinstate the pilot.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Retire pilot'),
          ),
        ],
      ),
    );
    if (retire == true && context.mounted) {
      _notYet(context, 'Retiring a pilot is not connected yet (#146).');
    }
  }

  /// Copies the pilot's own invitation link. The server rebuilds it for the
  /// session, so the link is never kept in the browser. A browser can refuse
  /// the clipboard (no focus, no permission): the link is then shown to copy
  /// by hand.
  Future<void> _copyInvitationLink(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final repository = context.repository;
    final String link;
    try {
      link = await repository.invitationLink();
    } on SelfScoreLoadException {
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.invitationLinkCopyFailed)),
      );
      return;
    }
    try {
      await Clipboard.setData(ClipboardData(text: link));
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.invitationLinkCopied)),
      );
    } on Object {
      if (!navigator.mounted) return;
      await showDialog<void>(
        context: navigator.context,
        builder: (context) => AlertDialog(
          title: Text(l10n.invitationLinkDialogTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.invitationLinkDialogBody),
              const SizedBox(height: 12),
              SelectableText(link),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.invitationLinkDialogClose),
            ),
          ],
        ),
      );
    }
  }

  /// The card of one round. A round with a re-flight names its original
  /// flight, so its pages do not jump to the re-flight the pilot is to score.
  Widget _roundCard(
    BuildContext context,
    PilotRound round,
    PilotOverview data,
  ) {
    final original = round.reFlights.isEmpty ? null : 1;
    String entry(int? flight) =>
        scoreEntryPath(contestId, pilotId, '${round.number}', flight: flight);
    String results(int? flight) =>
        groupResultsPath(contestId, pilotId, '${round.number}', flight: flight);
    return PilotRoundCard(
      round: round,
      nextRound: data.nextRound,
      onEnter: () => context.push(entry(original)),
      // A submitted round opens its score entry page read-only; the form
      // links on to the group results.
      onView: () => context.push(entry(original)),
      // Back from the group results returns here.
      onFlightResults: () => context.push(results(original)),
      onEnterReFlight: (reFlight) => context.push(entry(reFlight.flight)),
      onViewReFlight: (reFlight) => context.push(entry(reFlight.flight)),
      onReFlightResults: (reFlight) => context.push(results(reFlight.flight)),
    );
  }

  void _notYet(BuildContext context, String message) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) {
    final repository = context.repository;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final l10n = AppLocalizations.of(context);
    // A helper acts for the pilot: no retiring, no copying the pilot's own
    // link, and Back goes to the team's pilots.
    final isHelper = context.guestSessions.read()?.role == 'helper';
    // A score accepted while this page sits under the entry form changes what
    // it shows, so the count reloads it.
    return ValueListenableBuilder<int>(
      valueListenable: scoreChanges,
      builder: (context, changes, _) => LoadableScaffold<PilotOverview>(
        load: () => repository.pilotOverview(contestId, pilotId),
        reloadKey: (repository, contestId, pilotId, changes),
        appBar: (context, data) => SelfScoreAppBar(
          title: data == null
              ? 'Pilot overview'
              : data.pilotNumber == null
              ? data.pilotName
              : '${data.pilotName}, pilot ${data.pilotNumber}',
          contextLine: data == null
              ? null
              : [data.contestName, ?data.teamName].join(' · '),
          // Only a pilot on a team has a team overview to go back to.
          onBack: data?.teamName == null && !isHelper
              ? null
              : () => context.go(teamPath(contestId)),
          backLabel: l10n.backToPilots,
          actions: const [ConnectionIndicator()],
          showAccount: false,
          onCopyInvitationLink: isHelper
              ? null
              : () => _copyInvitationLink(context),
        ),
        builder: (context, data) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _AccessChip(access: data.access),
                Text(
                  '${data.rounds.length} rounds',
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              isHelper
                  ? l10n.helperPilotHint(data.pilotName)
                  : 'Find your group and lane for each round. Score a round in '
                        'the order it is listed.',
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
            const SizedBox(height: 12),
            for (final round in data.rounds) ...[
              _roundCard(context, round, data),
              const SizedBox(height: 8),
            ],
            const Divider(height: 32),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
              ),
              onPressed: () => context.push(resultsPath(contestId)),
              icon: const Icon(Icons.leaderboard_outlined, size: 20),
              label: Text(l10n.currentResults),
            ),
            if (!isHelper) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  foregroundColor: theme.colorScheme.error,
                  side: BorderSide(color: theme.colorScheme.error),
                ),
                onPressed: () => _confirmRetire(context, data.pilotName),
                icon: const Icon(Icons.person_off_outlined, size: 20),
                label: Text(l10n.retirePilot),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The contest-level scoring state, from the server's access answer.
class _AccessChip extends StatelessWidget {
  const _AccessChip({required this.access});

  final ScoringAccess access;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (access) {
      ScoringAccess.open => StatusChip(
        label: l10n.scoringOpen,
        icon: Icons.lock_open_outlined,
      ),
      ScoringAccess.notStarted => StatusChip(
        label: l10n.scoringNotStarted,
        icon: Icons.schedule,
        style: StatusChipStyle.quiet,
      ),
      ScoringAccess.closed => StatusChip(
        label: l10n.scoringClosed,
        icon: Icons.lock_outline,
        style: StatusChipStyle.quiet,
      ),
      ScoringAccess.completed => StatusChip(
        label: l10n.scoringCompleted,
        icon: Icons.flag_outlined,
        style: StatusChipStyle.quiet,
      ),
    };
  }
}

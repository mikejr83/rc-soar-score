import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../l10n/re_flight_labels.dart';
import '../models/pilot_round.dart';
import '../services/entered_by_label.dart';
import 'status_chip.dart';
import 'tasks/task_name_button.dart';

/// One round on the pilot overview: the draw, who entered the score, the
/// status, and Enter (next round only) or View (scored rounds).
///
/// A round the pilot was granted or selected for a re-flight of also lists
/// each re-flight with its own card text, group and buttons, and the round
/// score once one counts.
class PilotRoundCard extends StatelessWidget {
  const PilotRoundCard({
    required this.round,
    required this.nextRound,
    required this.onEnter,
    required this.onView,
    required this.onFlightResults,
    this.onEnterReFlight,
    this.onViewReFlight,
    this.onReFlightResults,
    super.key,
  });

  final PilotRound round;

  /// The round the pilot must score before any later one opens.
  final int nextRound;
  final VoidCallback onEnter;
  final VoidCallback onView;

  /// Opens the group results; offered once a score was entered for the round.
  /// On a round with a re-flight it opens the original group's results.
  final VoidCallback onFlightResults;

  /// Open a re-flight's score entry, its entered score and its group's
  /// results.
  final ValueChanged<PilotReFlight>? onEnterReFlight;
  final ValueChanged<PilotReFlight>? onViewReFlight;
  final ValueChanged<PilotReFlight>? onReFlightResults;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    final l10n = AppLocalizations.of(context);
    final status = round.status;
    final hasReFlights = round.reFlights.isNotEmpty;
    // A flight a claimed re-flight replaces is not owed, so it is neither
    // next nor waiting for an earlier round.
    final granted =
        round.replacedByReFlight && status == PilotRoundStatus.upcoming;
    // Another flight of the round is the one to score next.
    final isNext = status == PilotRoundStatus.nextToScore && !granted;
    // Nothing can be entered for a round until its task is set.
    final waitsForTask = isNext && round.taskNotSet;
    final hasTasks = round.task != null || round.taskNotSet;
    final note = granted
        ? null
        : waitsForTask
        ? l10n.taskNotSetBody
        : switch (status) {
            PilotRoundStatus.upcoming =>
              'Score round $nextRound first. Rounds open in order.',
            PilotRoundStatus.locked =>
              round.unavailableReason ?? 'This round is locked.',
            PilotRoundStatus.retired => 'You retired from this round.',
            _ => null,
          };
    // The task name is read outdoors to prepare for a later round, so those
    // cards keep their full contrast.
    final dimmed = note != null && !hasTasks;
    // A score was entered for the group once the round is submitted or waits
    // for review.
    final hasScore =
        status == PilotRoundStatus.submitted ||
        status == PilotRoundStatus.pendingReview;
    final chip = granted
        ? StatusChip(
            label: l10n.reFlightGrantedChip,
            icon: Icons.replay,
            style: StatusChipStyle.tonal,
          )
        : waitsForTask
        ? StatusChip(label: l10n.taskWaitingChip, icon: Icons.hourglass_empty)
        : statusChipOf(status);
    final draw = [
      'Group ${round.group}',
      if (round.lane != null) 'Lane ${round.lane}',
      if (round.enteredBy != null)
        enteredByLabel(l10n, round.enteredBy!, round.enteredAt),
    ].join(' · ');
    // The original group's results, offered on a round with a re-flight even
    // when the pilot has no score of their own to show.
    final showOriginalResults = hasScore || (hasReFlights && !isNext);
    final anyNext = isNext || round.reFlights.any(_isNext);
    return Opacity(
      opacity: dimmed ? 0.8 : 1,
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: anyNext ? scheme.onSurface : scheme.outlineVariant,
            width: anyNext ? 2 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Round ${round.number}',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  chip,
                ],
              ),
              if (round.task case final task?)
                TaskNameButton(task: task)
              else if (round.taskNotSet) ...[
                const SizedBox(height: 6),
                Text(
                  l10n.taskNotSetTitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
              ] else
                const SizedBox(height: 6),
              Text(draw, style: theme.textTheme.bodyMedium),
              if (note != null) ...[
                const SizedBox(height: 6),
                Text(
                  note,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ] else ...[
                const SizedBox(height: 8),
                if (isNext)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: onEnter,
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    label: const Text('Enter'),
                  )
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (!granted)
                        _OutlinedAction(
                          onPressed: onView,
                          icon: Icons.visibility_outlined,
                          label: 'View',
                        ),
                      if (showOriginalResults)
                        _OutlinedAction(
                          onPressed: onFlightResults,
                          icon: Icons.leaderboard_outlined,
                          label: hasReFlights
                              ? l10n.viewResults
                              : l10n.flightResults,
                          semanticLabel: hasReFlights
                              ? l10n.viewResultsSemantics(
                                  'Group ${round.group}',
                                )
                              : null,
                        ),
                    ],
                  ),
              ],
              for (final reFlight in round.reFlights)
                _ReFlightTile(
                  reFlight: reFlight,
                  onEnter: onEnterReFlight,
                  onView: onViewReFlight,
                  onResults: onReFlightResults,
                ),
              if (round.roundScore case final score?) ...[
                const SizedBox(height: 10),
                Semantics(
                  label: round.roundIndicator == null
                      ? null
                      : l10n.indicatorSemantics(round.roundIndicator!, [
                          round.number,
                        ]),
                  child: Text(
                    [
                      if (round.roundScorePreliminary)
                        l10n.reFlightRoundScorePreliminary(score)
                      else
                        l10n.reFlightRoundScore(score),
                      if (round.roundIndicator case final indicator?)
                        indicator.symbol,
                    ].join(' '),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (round.roundIndicator case final indicator?)
                  Text(
                    l10n.indicatorLegend(indicator),
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  static bool _isNext(PilotReFlight reFlight) =>
      reFlight.status == PilotRoundStatus.nextToScore;
}

/// One re-flight of a round: what it is, where it flies, and what the pilot
/// can do with it.
class _ReFlightTile extends StatelessWidget {
  const _ReFlightTile({
    required this.reFlight,
    required this.onEnter,
    required this.onView,
    required this.onResults,
  });

  final PilotReFlight reFlight;
  final ValueChanged<PilotReFlight>? onEnter;
  final ValueChanged<PilotReFlight>? onView;
  final ValueChanged<PilotReFlight>? onResults;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    final l10n = AppLocalizations.of(context);
    final status = reFlight.status;
    final isNext = status == PilotRoundStatus.nextToScore;
    final group = [
      if (reFlight.group != null) l10n.reFlightGroup(reFlight),
      if (reFlight.lane != null) 'Lane ${reFlight.lane}',
      if (reFlight.enteredBy != null)
        enteredByLabel(l10n, reFlight.enteredBy!, reFlight.enteredAt),
    ].join(' · ');
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.only(left: 10),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: scheme.primary, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.reFlightCard(reFlight),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (status != null) ...[
                const SizedBox(width: 8),
                statusChipOf(status),
              ],
            ],
          ),
          if (group.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(group, style: theme.textTheme.bodyMedium),
          ],
          if (!reFlight.hasFlight) ...[
            const SizedBox(height: 4),
            Text(
              l10n.reFlightPendingNote,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ] else ...[
            if (status == PilotRoundStatus.upcoming) ...[
              const SizedBox(height: 4),
              Text(
                'Score the flights before it first. Flights open in order.',
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (isNext)
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: onEnter == null
                        ? null
                        : () => onEnter!(reFlight),
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    label: const Text('Enter'),
                  ),
                if (reFlight.hasScore)
                  _OutlinedAction(
                    onPressed: onView == null ? null : () => onView!(reFlight),
                    icon: Icons.visibility_outlined,
                    label: 'View',
                  ),
                // The group exists once the re-flight has one, so either
                // group's results can be opened before it is flown.
                _OutlinedAction(
                  onPressed: onResults == null
                      ? null
                      : () => onResults!(reFlight),
                  icon: Icons.leaderboard_outlined,
                  label: l10n.viewResults,
                  semanticLabel: l10n.viewResultsSemantics(
                    l10n.reFlightGroup(reFlight),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _OutlinedAction extends StatelessWidget {
  const _OutlinedAction({
    required this.onPressed,
    required this.icon,
    required this.label,
    this.semanticLabel,
  });

  final VoidCallback? onPressed;
  final IconData icon;
  final String label;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      button: true,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          side: BorderSide(color: scheme.onSurface, width: 1.5),
        ),
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(label),
      ),
    );
  }
}

/// The chip that says where a flight stands.
StatusChip statusChipOf(PilotRoundStatus status) => switch (status) {
  PilotRoundStatus.submitted => const StatusChip(
    label: 'Submitted',
    icon: Icons.send_outlined,
  ),
  PilotRoundStatus.pendingReview => const StatusChip(
    label: 'Pending review',
    icon: Icons.rate_review_outlined,
  ),
  PilotRoundStatus.nextToScore => const StatusChip(
    label: 'Next to score',
    icon: Icons.edit_outlined,
    // Outlined, not filled: a filled chip looked like the Enter button.
    style: StatusChipStyle.outlined,
  ),
  PilotRoundStatus.upcoming => const StatusChip(
    label: 'Not open yet',
    icon: Icons.schedule,
    style: StatusChipStyle.quiet,
  ),
  PilotRoundStatus.locked => const StatusChip(
    label: 'Locked',
    icon: Icons.lock_outline,
    style: StatusChipStyle.quiet,
  ),
  PilotRoundStatus.retired => const StatusChip(
    label: 'Retired',
    icon: Icons.flag_outlined,
    style: StatusChipStyle.quiet,
  ),
};

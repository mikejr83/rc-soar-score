import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/team_pilot.dart';
import 'status_chip.dart';

/// One pilot on the team overview: name, flight slot and what is needed.
class TeamPilotTile extends StatelessWidget {
  const TeamPilotTile({
    required this.name,
    required this.pilotNumber,
    required this.flight,
    this.justFlown = false,
    required this.state,
    this.scoreFlight,
    this.onEnterScore,
    this.onTap,
    super.key,
  });

  final String name;
  final int? pilotNumber;

  /// The flight to show under the name; null when retired or none is left.
  final TeamFlight? flight;

  /// Adds the Just flown chip next to the up indicator.
  final bool justFlown;
  final TeamPilotState state;

  /// Opens the pilot overview.
  final VoidCallback? onTap;

  /// The flight a just-flown pilot still needs a score for. Named on the
  /// score prompt because it can differ from [flight].
  final TeamFlight? scoreFlight;

  /// Shown on a just-flown pilot that has no score yet.
  final VoidCallback? onEnterScore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final retired = state == TeamPilotState.retired;
    final muted = scheme.onSurfaceVariant;
    final chips = [
      switch (state) {
        TeamPilotState.upNow => StatusChip(
          label: l10n.teamUpNow,
          icon: Icons.play_circle_outline,
          style: StatusChipStyle.filled,
        ),
        TeamPilotState.upNext => StatusChip(
          label: l10n.teamUpNext,
          icon: Icons.schedule,
        ),
        TeamPilotState.retired => StatusChip(
          label: l10n.teamRetired,
          icon: Icons.person_off_outlined,
          style: StatusChipStyle.quiet,
        ),
        TeamPilotState.scheduled => null,
      },
      if (justFlown && !retired)
        StatusChip(
          label: l10n.teamJustFlown,
          icon: Icons.edit_note,
          style: StatusChipStyle.tonal,
        ),
    ].nonNulls.toList();
    final flightLine = flight == null ? null : teamFlightLabel(l10n, flight!);
    return Opacity(
      opacity: retired ? 0.7 : 1,
      child: Card(
        elevation: retired ? 0 : null,
        color: retired ? scheme.surface : null,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: state == TeamPilotState.upNow
                ? scheme.onSurface
                : scheme.outlineVariant,
            width: state == TeamPilotState.upNow ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: retired ? muted : null,
                            ),
                          ),
                          if (pilotNumber != null)
                            Text(
                              l10n.teamPilotNumber(pilotNumber!),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: muted,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Wrap(spacing: 6, runSpacing: 4, children: chips),
                    if (onTap != null) Icon(Icons.chevron_right, color: muted),
                  ],
                ),
                const SizedBox(height: 6),
                if (retired)
                  Text(
                    l10n.teamRetiredNote,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  )
                else if (flightLine != null)
                  Text(flightLine, style: theme.textTheme.bodyMedium),
                if (onEnterScore != null && scoreFlight != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    l10n.teamNoScoreYetFor(teamFlightLabel(l10n, scoreFlight!)),
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      side: BorderSide(color: scheme.onSurface, width: 1.5),
                    ),
                    onPressed: onEnterScore,
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    label: Text(
                      l10n.teamEnterScoreFor(
                        teamFlightLabel(l10n, scoreFlight!),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A flight as "Round 3 · Group A · Lane 2" (no lane part when it has none).
String teamFlightLabel(AppLocalizations l10n, TeamFlight flight) =>
    flight.lane == null
    ? l10n.teamFlightSlotNoLane(flight.round, flight.group)
    : l10n.teamFlightSlot(flight.round, flight.group, flight.lane!);

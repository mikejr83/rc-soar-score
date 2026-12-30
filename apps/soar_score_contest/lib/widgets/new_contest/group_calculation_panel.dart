import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../services/new_contest/draw_settings.dart';
import '../tasks/task_note.dart';

/// The live pilots-per-group calculation for step 6 (a polite live region),
/// with each constraint marked OK, a warning or Blocked by icon and text.
class GroupCalculationPanel extends StatelessWidget {
  const GroupCalculationPanel({
    super.key,
    required this.plan,
    required this.teamsOn,
    this.disciplineName = '',
  });

  final GroupPlan plan;
  final bool teamsOn;

  /// Whose rules a too small group is measured against.
  final String disciplineName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    final groups = plan.groups;
    final recommended = plan.recommendedSize ?? 0;

    // When no number of groups works, saying which is too many or too few
    // would send the director back and forth between the two.
    final impossible = plan.protectionImpossible;
    final constraints = <(IconData, Color, String, String)>[
      if (!impossible)
        plan.bigEnough
            ? (
                Icons.check_circle,
                scheme.secondary,
                'OK:',
                l10n.wizardPilotsPerGroupOk,
              )
            : (
                Icons.error,
                scheme.error,
                'Blocked:',
                plan.groupsValid
                    ? l10n.wizardPilotsPerGroupBlocked(groups, plan.maxGroups)
                    : l10n.wizardPilotsPerGroupEnter1,
              ),
      if (impossible)
        (
          Icons.error,
          scheme.error,
          'Blocked:',
          '${l10n.wizardProtectionImpossible}.',
        )
      else if (plan.teamProtection)
        (
          plan.protectionMet ? Icons.check_circle : Icons.error,
          plan.protectionMet ? scheme.secondary : scheme.error,
          plan.protectionMet ? 'OK:' : 'Blocked:',
          l10n.wizardPilotsPerGroupProtection(plan.minGroups, plan.largestTeam),
        )
      else if (teamsOn)
        (Icons.info, muted, '', l10n.wizardPilotsPerGroupProtectionOff),
      if (plan.smallGroupCause case final cause?)
        (
          Icons.warning_amber,
          TaskNote.warningColor(context),
          '${l10n.wizardSmallGroups(plan.smallGroups, recommended)}.',
          switch (cause) {
            SmallGroupCause.tooManyGroups => l10n.wizardSmallGroupsTooMany(
              disciplineName,
              recommended,
              plan.recommendedGroups,
            ),
            SmallGroupCause.teamProtection => l10n.wizardSmallGroupsProtection(
              plan.minGroups,
              disciplineName,
              recommended,
            ),
            SmallGroupCause.tooFewPilots => l10n.wizardSmallGroupsPilots(
              disciplineName,
              recommended,
              plan.scoring,
            ),
          },
        ),
    ];

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        key: const ValueKey('group-calculation'),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.wizardPilotsPerGroupTitle,
              style: theme.textTheme.labelSmall?.copyWith(
                color: muted,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              plan.groupsValid ? '${plan.perGroupText} pilots' : '—',
              key: const ValueKey('pilots-per-group'),
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              plan.groupsValid
                  ? l10n.wizardPilotsPerGroupCount(
                      plan.scoring,
                      groups,
                      groups == 1 ? '' : 's',
                      plan.smallestGroup,
                      plan.largestGroup,
                    )
                  : l10n.wizardPilotsPerGroupCountNoGroups(plan.scoring),
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
            if (plan.groupsValid) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final (index, size) in plan.sizes.indexed)
                    Container(
                      constraints: const BoxConstraints(minWidth: 56),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.surfaceContainerLow,
                        border: Border.all(
                          color: size < 2
                              ? scheme.error
                              : size < recommended
                              ? TaskNote.warningColor(context)
                              : scheme.outlineVariant,
                          width: size < 2 || size < recommended ? 2 : 1,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'G${index + 1}',
                            style: theme.textTheme.labelMedium,
                          ),
                          Text(
                            '$size',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Divider(height: 1, color: scheme.outlineVariant),
            const SizedBox(height: 10),
            for (final (icon, color, state, text) in constraints)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, size: 20, color: color),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            if (state.isNotEmpty)
                              TextSpan(
                                text: '$state ',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            TextSpan(text: text),
                          ],
                        ),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

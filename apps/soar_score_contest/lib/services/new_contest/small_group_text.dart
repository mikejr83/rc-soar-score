import '../../l10n/app_localizations.dart';
import 'draw_settings.dart';

/// What to say about groups with fewer pilots than the discipline's rules
/// ask for: how many there are, and why, with what would fix it. `null` when
/// every group is big enough. It never blocks a draw.
({String title, String body})? smallGroupText(
  AppLocalizations l10n,
  GroupPlan plan,
  String disciplineName,
) {
  final cause = plan.smallGroupCause;
  final size = plan.recommendedSize;
  if (cause == null || size == null) {
    return null;
  }
  return (
    title: l10n.wizardSmallGroups(plan.smallGroups, size),
    body: switch (cause) {
      SmallGroupCause.tooManyGroups => l10n.wizardSmallGroupsTooMany(
        disciplineName,
        size,
        plan.recommendedGroups,
      ),
      SmallGroupCause.teamProtection => l10n.wizardSmallGroupsProtection(
        plan.minGroups,
        disciplineName,
        size,
      ),
      SmallGroupCause.tooFewPilots => l10n.wizardSmallGroupsPilots(
        disciplineName,
        size,
        plan.scoring,
      ),
    },
  );
}

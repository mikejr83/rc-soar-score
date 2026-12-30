import '../../l10n/app_localizations.dart';
import 'wizard_discipline.dart';

/// What a discipline's card and the summary say, translated where the
/// discipline's text is.
extension WizardDisciplineText on WizardDiscipline {
  String taskText(AppLocalizations l10n) => switch (this) {
    WizardDiscipline.f3k => l10n.wizardF3kTask,
    _ => task ?? '',
  };

  String? timeText(AppLocalizations l10n) => switch (this) {
    WizardDiscipline.f3k => l10n.wizardF3kTime,
    _ => time,
  };

  List<String> rulesText(AppLocalizations l10n) => switch (this) {
    WizardDiscipline.f3k => [
      l10n.wizardF3kRuleTasks,
      l10n.wizardF3kRuleGroups,
      l10n.wizardF3kRuleTimes,
    ],
    _ => rules,
  };
}

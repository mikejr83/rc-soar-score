import '../../l10n/app_localizations.dart';
import 'wizard_discipline.dart';

/// The steps of the New Contest wizard, in order.
///
/// Every discipline has the same steps, except that [tasks] exists only for
/// one whose rounds are flown for different tasks. Steps are therefore known
/// by name, and their number depends on the discipline ([of]).
enum WizardStep {
  details,
  discipline,
  participantOptions,
  participants,
  scoring,
  drawOptions,
  tasks,
  summary;

  /// The steps shown for [discipline], in order.
  static List<WizardStep> of(WizardDiscipline? discipline) => [
    for (final step in values)
      if (step != tasks || (discipline?.usesTasks ?? false)) step,
  ];

  String title(AppLocalizations l10n) => switch (this) {
    details => l10n.wizardStepDetailsCopySource,
    discipline => l10n.wizardStepDiscipline,
    participantOptions => l10n.wizardStepParticipantOptions,
    participants => l10n.wizardStepParticipants,
    scoring => l10n.wizardStepScoringPublication,
    drawOptions => l10n.wizardStepDrawOptions,
    tasks => l10n.wizardStepTasks,
    summary => l10n.wizardStepSummaryCreate,
  };

  /// What the step is for, shown under its title.
  String intro(AppLocalizations l10n) => switch (this) {
    details => l10n.wizardIntroDetailsCopySource,
    discipline => l10n.wizardIntroDiscipline,
    participantOptions => l10n.wizardIntroParticipantOptions,
    participants => l10n.wizardIntroParticipants,
    scoring => l10n.wizardIntroScoringPublication,
    drawOptions => l10n.wizardIntroDrawOptions,
    tasks => l10n.wizardIntroTasks,
    summary => l10n.wizardIntroSummaryCreate,
  };
}

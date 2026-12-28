import '../../l10n/app_localizations.dart';

/// The state of one wizard step, shown by shape, icon and text (never color
/// alone).
enum WizardStepStatus {
  complete,
  current,
  currentNeedsAttention,
  needsAttention,
  visited,
  notStarted;

  String label(AppLocalizations l10n) => switch (this) {
    WizardStepStatus.complete => l10n.wizardStepComplete,
    WizardStepStatus.current => l10n.wizardStepCurrent,
    WizardStepStatus.currentNeedsAttention =>
      l10n.wizardStepCurrentNeedsAttention,
    WizardStepStatus.needsAttention => l10n.wizardStepNeedsAttention,
    WizardStepStatus.visited => l10n.wizardStepVisited,
    WizardStepStatus.notStarted => l10n.wizardStepNotStarted,
  };

  bool get isCurrent => this == current || this == currentNeedsAttention;

  bool get hasError => this == needsAttention || this == currentNeedsAttention;

  /// Steps not reached yet cannot be jumped to.
  bool get locked => this == notStarted;
}

/// One entry of the wizard's step navigation.
class WizardStepEntry {
  const WizardStepEntry({
    required this.number,
    required this.title,
    required this.status,
    this.statusText,
    this.locked = false,
    this.finished = false,
  });

  final int number;
  final String title;
  final WizardStepStatus status;

  /// Words that say more than the state's own, such as `Applied`. They are
  /// also spoken.
  final String? statusText;

  /// Closes a step that was reached before.
  final bool locked;

  /// Counts the step as complete although it is the current one: the last
  /// step of a wizard that is done.
  final bool finished;

  bool get isLocked => locked || status.locked;

  bool get isComplete => finished || status == WizardStepStatus.complete;

  String statusLabel(AppLocalizations l10n) => statusText ?? status.label(l10n);

  String semanticLabel(AppLocalizations l10n, int total) {
    final label = l10n.wizardStepOf(number, total, title);
    return statusText == null ? label : '$label, $statusText';
  }
}

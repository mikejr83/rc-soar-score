import 'package:flutter/foundation.dart';

/// Where the open GliderScore import is, for the shell header beside it.
enum ImportWizardPhase {
  /// Nothing has been written.
  preparing,
  writing,
  finished,
}

/// Tells the shell header what the open import wizard is doing: the header is
/// built by the shell, outside the wizard's page. Like `New Contest`'s draft
/// status, it is only shown on the wizard's own routes.
class ImportWizardStatus extends ChangeNotifier {
  ImportWizardPhase _phase = ImportWizardPhase.preparing;
  ImportWizardPhase get phase => _phase;

  DateTime? _finishedAt;

  /// When the import finished; set with [ImportWizardPhase.finished].
  DateTime? get finishedAt => _finishedAt;

  /// The status of the wizard this window shows: one at a time.
  static final ImportWizardStatus current = ImportWizardStatus();

  void set(ImportWizardPhase phase, {DateTime? finishedAt}) {
    if (phase == _phase && finishedAt == _finishedAt) return;
    _phase = phase;
    _finishedAt = finishedAt;
    notifyListeners();
  }
}

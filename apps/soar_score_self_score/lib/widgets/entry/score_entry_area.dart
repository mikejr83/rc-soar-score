import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/entry_context.dart';
import '../../models/score_submission.dart';
import '../../session/score_draft_store.dart';
import 'attempts_entry_area.dart';
import 'duration_entry_area.dart';
import 'no_task_entry_area.dart';
import 'typing_bars.dart';

export '../../models/score_submission.dart' show ScoreDetails;

/// What an entry area asks of the form around it.
abstract interface class ScoreEntryHost {
  /// Whether the pilot can type; false while a score is sent or stored.
  bool get isEditable;

  /// Whether the server has the score.
  bool get isSubmitted;

  /// Whether the server refused [field] in the last send.
  bool isRefused(String field);

  /// Makes [change], shows it and keeps the draft on this phone.
  void edit(VoidCallback change);

  /// Takes the refusal of [field] away, for use inside [edit]: the pilot has
  /// acted on it. [withMessage] is for a refusal whose instruction is the
  /// form's message. Other refusals stay.
  void clearRefusal(String field, {bool withMessage = false});

  /// Shows a change that is not one of the score, such as another field being
  /// typed in.
  void refresh();

  /// Leaves the field being typed in and goes to the summary.
  void showSummary();
}

/// The fields a flight is scored with, and the rules that follow from them.
///
/// The score entry form is a frame around an entry area: see `ScoreEntryForm`.
abstract class ScoreEntryArea {
  ScoreEntryArea(this.data, this.host);

  /// The area for the fields the server asks for in [data].
  factory ScoreEntryArea.of(EntryContext data, ScoreEntryHost host) =>
      data.task != null
      ? AttemptsEntryArea(data, host)
      : data.taskNotSet
      ? NoTaskEntryArea(data, host)
      : DurationEntryArea(data, host);

  /// What the page loaded last.
  EntryContext data;
  final ScoreEntryHost host;

  /// Fills the fields with what was typed before.
  void restore(ScoreDraft draft);

  /// Fills the read-only fields with the score the server holds.
  void showStored(Map<String, Object?> components);

  /// What is typed, to keep on this phone.
  ScoreDraft draft({PendingSubmission? pending});

  /// Whether the typed values make a score the server can take.
  bool get isComplete;

  /// Whether the flight can be scored at all now.
  bool get takesScore => true;

  /// Whether Submit can be pressed. An area that says what is wrong in
  /// [refuseSubmit] keeps it on.
  bool get canSubmit => isComplete;

  /// The task the values are typed for, null without one.
  String? get taskCode => null;

  /// Whether [buildSummary] shows the server's scores itself.
  bool get showsStoredScores => false;

  /// Why the typed values cannot be sent, in words for the pilot, once Submit
  /// is pressed; null when they can. Marks the fields at fault and goes to the
  /// first.
  String? refuseSubmit(AppLocalizations l10n) => null;

  /// What to confirm before a score of zero is sent, or null when nothing is
  /// to be confirmed.
  String? zeroQuestion(AppLocalizations l10n) => null;

  /// Goes to the first field.
  void focusFirst() {}

  /// Brings the field being typed in, and the one after it, into view.
  void reveal() {}

  /// What to keep in reach while a field is typed in; null when none is.
  TypingAid? typingAid(BuildContext context) => null;

  /// The typed values as the API takes them.
  Map<String, Object?> get components;

  /// What to tell the pilot when the server finds [fields] wrong, or null for
  /// the general message.
  String? refusalText(Set<String> fields, AppLocalizations words) => null;

  List<Widget> buildFields(BuildContext context);

  /// The typed values, for the summary card. [stored] is what the server kept,
  /// once it has the score.
  List<Widget> buildSummary(BuildContext context, {ScoreDetails? stored});

  void dispose();
}

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/entry_context.dart';
import '../../session/score_draft_store.dart';
import 'duration_entry_area.dart';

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
}

/// The fields a flight is scored with, and the rules that follow from them.
///
/// The score entry form is a frame around an entry area: see `ScoreEntryForm`.
abstract class ScoreEntryArea {
  ScoreEntryArea(this.data, this.host);

  /// The area for the fields the server asks for in [data].
  factory ScoreEntryArea.of(EntryContext data, ScoreEntryHost host) =
      DurationEntryArea;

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

  /// The typed values as the API takes them.
  Map<String, Object?> get components;

  /// What to tell the pilot when the server finds [fields] wrong, or null for
  /// the general message.
  String? refusalText(Set<String> fields, AppLocalizations words) => null;

  List<Widget> buildFields(BuildContext context);

  /// The typed values, for the summary card.
  List<Widget> buildSummary(BuildContext context);

  void dispose();
}

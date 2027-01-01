import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/entry_context.dart';
import 'duration_review_area.dart';

/// What a review area asks of the form around it.
abstract interface class ReviewHost {
  /// Whether the pilot can change values now.
  bool get isEditable;

  /// Whether a request is being sent, waits to be sent or was just sent.
  bool get isWaiting;

  /// Whether the server refused [field] in the last send.
  bool isRefused(String field);

  /// Makes [change], shows it and takes the last refusal's message away.
  void edit(VoidCallback change);

  /// Takes the refusal of [field] away, for use inside [edit].
  void clearRefusal(String field);
}

/// The values of a score under review, and the rules that follow from them.
///
/// The review form is a frame around a review area: see `ReviewForm`.
abstract class ReviewArea {
  ReviewArea(this.data, this.host, {required this.entered});

  /// The area for the fields the server asks for in [data].
  factory ReviewArea.of(
    EntryContext data,
    ReviewHost host, {
    required Map<String, Object?> entered,
  }) = DurationReviewArea;

  /// What the page loaded last.
  EntryContext data;
  final ReviewHost host;

  /// The components of the score as entered.
  final Map<String, Object?> entered;

  /// Fills the fields with [components].
  void load(Map<String, Object?> components);

  /// Whether the values make a score the server can take.
  bool get isComplete;

  /// Whether a value differs from the score as entered.
  bool get hasChange;

  /// The values as the API takes them.
  Map<String, Object?> get components;

  /// What to tell the pilot when the server finds [fields] wrong, or null for
  /// the general message.
  String? refusalText(Set<String> fields, AppLocalizations words) => null;

  /// [showMarkers] marks each value that differs from the score as entered.
  /// The marks are for the typed values, or for the components in [shown] when
  /// the form is read-only.
  List<Widget> buildFields(
    BuildContext context, {
    required Map<String, Object?>? shown,
    required bool showMarkers,
  });

  void dispose();
}

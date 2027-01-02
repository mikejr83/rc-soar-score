import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/entry_context.dart';
import '../entry/typing_bars.dart';
import '../form_host.dart';
import 'attempts_review_area.dart';
import 'duration_review_area.dart';

/// What a review area asks of the form around it. Its [edit] takes the last
/// refusal's message away too.
abstract interface class ReviewHost implements FormHost {
  /// Whether a request is being sent, waits to be sent or was just sent.
  bool get isWaiting;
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
  }) => data.task != null
      ? AttemptsReviewArea(data, host, entered: entered)
      : DurationReviewArea(data, host, entered: entered);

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

  /// What to say under Send while nothing has changed.
  String noChangeHint(AppLocalizations l10n) => l10n.reviewNoChangeHint;

  /// Brings the field being typed in, and the one after it, into view.
  void reveal() {}

  /// What to keep in reach while a field is typed in; null when none is.
  TypingAid? typingAid(BuildContext context) => null;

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

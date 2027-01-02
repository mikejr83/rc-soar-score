import 'package:flutter/foundation.dart';

/// What the fields of a score ask of the form around them, whether the form
/// enters a score or asks for a review of one.
abstract interface class FormHost {
  /// Whether the pilot can type now.
  bool get isEditable;

  /// Whether the server refused [field] in the last send.
  bool isRefused(String field);

  /// Makes [change] and shows it.
  void edit(VoidCallback change);

  /// Takes the refusal of [field] away, for use inside [edit]: the pilot has
  /// acted on it.
  void clearRefusal(String field);

  /// Shows a change that is not one of the score, such as another field being
  /// typed in.
  void refresh();

  /// Leaves the field being typed in and goes to what follows the fields.
  void showSummary();
}

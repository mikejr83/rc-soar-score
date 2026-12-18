import 'package:json_annotation/json_annotation.dart';

/// Who made a score review request.
///
/// Serializes as the exact text in `plan/data-model/entities/review_request.md`.
enum ReviewRequesterKind {
  /// A signed-in account.
  @JsonValue('Account')
  account,

  /// A pilot using a guest invitation link.
  @JsonValue('GuestPilot')
  guestPilot,

  /// A helper using a guest invitation link.
  @JsonValue('GuestHelper')
  guestHelper,
}

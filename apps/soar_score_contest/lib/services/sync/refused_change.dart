import 'package:equatable/equatable.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'reason_text.dart';

/// A change the service refused, with what it said.
class RefusedChange extends Equatable {
  const RefusedChange({
    this.mutationId,
    required this.entityType,
    required this.entityId,
    required this.madeAt,
    this.reasonCode,
    this.message,
    this.acknowledgedAt,
    this.moot = false,
  });

  /// The refused mutation, used to dismiss it.
  final Id? mutationId;

  /// The kind of data, for example `OfficialScore`.
  final String entityType;
  final Id entityId;

  /// When the change was made on this device.
  final DateTime madeAt;

  /// The service's reason code, for example `locked`.
  final String? reasonCode;

  /// The service's explanation, when it gave one.
  final String? message;

  /// When the director dismissed it; null while it is not dismissed.
  final DateTime? acknowledgedAt;

  /// True when a later accepted change to the same entity replaced it.
  final bool moot;

  /// Whether it is still to be looked at: neither dismissed nor moot.
  bool get isOpen => acknowledgedAt == null && !moot;

  /// Whether the director can do something about it; a final refusal is
  /// shown but not counted (#499).
  bool get actionable => SyncReasonCode.isActionableCode(reasonCode);

  /// The reason in words: the service's message, else the code spelled out.
  String get reason {
    final text = message;
    if (text != null && text.trim().isNotEmpty) return text;
    return reasonText(reasonCode);
  }

  @override
  List<Object?> get props => [
    mutationId,
    acknowledgedAt,
    moot,
    entityType,
    entityId,
    madeAt,
    reasonCode,
    message,
  ];
}

import 'package:equatable/equatable.dart';

/// One problem found while validating a component set.
class ScoringIssue extends Equatable {
  /// Builds one validation problem; [fieldId] is null for a multi-field rule.
  const ScoringIssue({required this.code, required this.message, this.fieldId});

  /// Machine-readable code, for example `required` or `out_of_range`.
  final String code;

  /// Human-readable explanation shown to contest staff.
  final String message;

  /// The offending field, or null for a rule spanning several fields.
  final String? fieldId;

  /// The values that participate in value equality.
  @override
  List<Object?> get props => [code, message, fieldId];
}

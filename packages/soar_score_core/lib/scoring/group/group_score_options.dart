import 'package:equatable/equatable.dart';

import '../../enums/group_score_mode.dart';
import '../../enums/rounding_mode.dart';

/// Contest options that shape the group score.
class GroupScoreOptions extends Equatable {
  /// Builds group score options; [decimalPlaces] must be 0 to 3.
  GroupScoreOptions({
    this.mode = GroupScoreMode.normalized,
    this.roundingMode = RoundingMode.round,
    this.decimalPlaces = 1,
  }) {
    if (decimalPlaces < 0 || decimalPlaces > 3) {
      throw ArgumentError.value(
        decimalPlaces,
        'decimalPlaces',
        'must be 0 to 3',
      );
    }
  }

  /// How the group score is computed for the discipline.
  final GroupScoreMode mode;

  /// How the final group score is rounded.
  final RoundingMode roundingMode;

  /// Decimal places kept on the final group score.
  final int decimalPlaces;

  /// The values that participate in value equality.
  @override
  List<Object?> get props => [mode, roundingMode, decimalPlaces];
}

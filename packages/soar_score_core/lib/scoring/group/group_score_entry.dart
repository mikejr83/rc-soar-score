import 'package:equatable/equatable.dart';

/// A pilot's raw and group score for one group.
class GroupScoreEntry extends Equatable {
  /// Builds one pilot's group score row.
  const GroupScoreEntry({
    required this.pilotId,
    required this.rawScore,
    required this.groupScore,
  });

  /// The id of the pilot.
  final String pilotId;

  /// The unrounded raw score.
  final double rawScore;

  /// The group score after the single final rounding or truncation.
  final double groupScore;

  /// The values that participate in value equality.
  @override
  List<Object?> get props => [pilotId, rawScore, groupScore];
}

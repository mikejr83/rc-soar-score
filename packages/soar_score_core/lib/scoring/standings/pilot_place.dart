import 'package:equatable/equatable.dart';

/// A pilot's overall place.
class PilotPlace extends Equatable {
  /// Builds one pilot's overall place.
  const PilotPlace({
    required this.pilotId,
    required this.place,
    required this.isTied,
  });

  /// The id of the pilot.
  final String pilotId;

  /// Pilots with equal keys share a place, and the next place is skipped
  /// (1, 1, 3).
  final int place;

  /// True when another pilot shares this place after every tie-breaker.
  final bool isTied;

  /// The values that participate in value equality.
  @override
  List<Object?> get props => [pilotId, place, isTied];
}

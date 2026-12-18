import 'package:equatable/equatable.dart';

/// A team and the pilots on it.
class TeamEntry extends Equatable {
  /// Builds a team and the pilots on it; [pilotIds] are kept as given.
  TeamEntry({required this.teamId, required List<String> pilotIds})
    : pilotIds = List.unmodifiable(pilotIds);

  /// The id of the team.
  final String teamId;

  /// The ids of the pilots on the team.
  final List<String> pilotIds;

  /// The values that participate in value equality.
  @override
  List<Object?> get props => [teamId, pilotIds];
}

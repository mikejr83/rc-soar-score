import '../models/matrix/matrix_assignment.dart';
import '../models/matrix/re_flight.dart';
import '../models/matrix/re_flight_participant.dart';
import '../models/matrix/round_group.dart';
import '../models/scores/score_placeholder.dart';

/// A re-flight whose group was finalized, with everything that must be stored
/// with it in the same transaction: its participants, the `Reflight`
/// assignments and their empty score placeholders, and, for a group of its
/// own, the round group.
class FinalizedReFlight {
  FinalizedReFlight({
    required this.reFlight,
    required Iterable<ReFlightParticipant> participants,
    required Iterable<MatrixAssignment> assignments,
    required Iterable<ScorePlaceholder> placeholders,
    this.group,
  }) : participants = List.unmodifiable(participants),
       assignments = List.unmodifiable(assignments),
       placeholders = List.unmodifiable(placeholders);

  /// The re-flight, `ReadyToFly`.
  final ReFlight reFlight;

  /// One participant per pilot who flies, each pointing at its assignment.
  final List<ReFlightParticipant> participants;

  /// One `Reflight` assignment per participant.
  final List<MatrixAssignment> assignments;

  /// One empty placeholder per assignment.
  final List<ScorePlaceholder> placeholders;

  /// The round group created for the re-flight; null for a `MoveToGroup`
  /// re-flight, which flies in an existing group.
  final RoundGroup? group;
}

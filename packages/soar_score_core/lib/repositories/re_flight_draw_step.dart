import '../models/matrix/matrix_assignment.dart';
import '../models/matrix/re_flight.dart';
import '../models/matrix/re_flight_participant.dart';
import '../models/matrix/round_group.dart';
import '../models/scores/score_placeholder.dart';

/// One step of a random draw, with everything that must be stored with it in
/// the same transaction: the proposal, a pilot drawn, a response recorded, a
/// change of size, or the finalization of the group.
///
/// Only the finalization carries [assignments], [placeholders] and [group].
class ReFlightDrawStep {
  ReFlightDrawStep({
    required this.reFlight,
    Iterable<ReFlightParticipant> participants = const [],
    Iterable<MatrixAssignment> assignments = const [],
    Iterable<ScorePlaceholder> placeholders = const [],
    this.group,
  }) : participants = List.unmodifiable(participants),
       assignments = List.unmodifiable(assignments),
       placeholders = List.unmodifiable(placeholders);

  /// The re-flight to insert, or to update when it is already stored (read at
  /// its stored revision).
  final ReFlight reFlight;

  /// The participants to insert or update (read at their stored revision).
  final List<ReFlightParticipant> participants;

  final List<MatrixAssignment> assignments;
  final List<ScorePlaceholder> placeholders;

  /// The round group created when the group is finalized.
  final RoundGroup? group;
}

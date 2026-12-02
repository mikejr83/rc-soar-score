import '../enums/re_flight_participant_role.dart';
import '../models/id.dart';
import '../models/matrix/matrix_assignment.dart';
import '../models/matrix/re_flight.dart';
import '../models/matrix/re_flight_participant.dart';
import '../repositories/repository.dart';

/// Who claimed which re-flight of a contest, and which re-flights were
/// cancelled.
///
/// The claimant of a re-flight is the pilot it was awarded to (an `Awarded`
/// participant): their re-flight result replaces the flight it re-flies.
/// Everyone else in the group only flies it again. A cancelled re-flight is
/// ignored everywhere, as if it had never been made.
class ReflightClaims {
  ReflightClaims({
    Set<(Id, Id)> claimants = const {},
    Set<Id> cancelled = const {},
  }) : _claimants = Set.unmodifiable(claimants),
       _cancelled = Set.unmodifiable(cancelled);

  /// No re-flights.
  static final none = ReflightClaims();

  /// Reads the re-flights of [contestId] and their participants.
  static Future<ReflightClaims> load(
    Repository repository,
    Id contestId,
  ) async {
    final reFlights = await repository.reFlightRepository.listForContest(
      contestId,
    );
    if (reFlights.isEmpty) return none;
    // One read for every re-flight's participants, grouped here.
    return of(
      reFlights,
      await repository.reFlightParticipantRepository.listForContest(contestId),
    );
  }

  /// The claims of [reFlights] and their [participants], already read.
  static ReflightClaims of(
    Iterable<ReFlight> reFlights,
    Iterable<ReFlightParticipant> participants,
  ) {
    final claimants = <(Id, Id)>{};
    final cancelled = <Id>{
      for (final reFlight in reFlights)
        if (reFlight.isCancelled) reFlight.id,
    };
    for (final participant in participants) {
      if (participant.role == ReFlightParticipantRole.awarded &&
          !cancelled.contains(participant.reFlightId)) {
        claimants.add((
          participant.reFlightId,
          participant.contestParticipationId,
        ));
      }
    }
    return ReflightClaims(claimants: claimants, cancelled: cancelled);
  }

  final Set<(Id, Id)> _claimants;
  final Set<Id> _cancelled;

  /// The participations awarded [reFlightId] (its claimants); none for a
  /// cancelled re-flight.
  Set<Id> claimantsOf(Id reFlightId) => {
    for (final (id, participation) in _claimants)
      if (id == reFlightId) participation,
  };

  /// Whether [assignment] belongs to a cancelled re-flight and so does not
  /// exist for scoring or progress.
  bool isCancelled(MatrixAssignment assignment) =>
      assignment.reFlightId != null &&
      _cancelled.contains(assignment.reFlightId);

  /// Whether [assignment] is a re-flight its pilot was awarded.
  bool isClaimed(MatrixAssignment assignment) =>
      assignment.reFlightId != null &&
      _claimants.contains((
        assignment.reFlightId!,
        assignment.contestParticipationId,
      ));

  /// The assignments of a round that stand, without the cancelled
  /// re-flights' rows.
  List<MatrixAssignment> standing(Iterable<MatrixAssignment> live) => [
    for (final assignment in live)
      if (!isCancelled(assignment)) assignment,
  ];

  /// The flights a claimant is excused from scoring: the flight each claimed
  /// re-flight of [live] re-flies. It stays on the matrix and keeps any score
  /// it has, but it does not keep its group or the round open without one.
  Set<Id> excusedSources(Iterable<MatrixAssignment> live) => {
    for (final assignment in live)
      if (!isCancelled(assignment) &&
          isClaimed(assignment) &&
          assignment.sourceAssignmentId != null)
        assignment.sourceAssignmentId!,
  };
}

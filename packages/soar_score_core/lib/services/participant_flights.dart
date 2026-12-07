import '../enums/assignment_type.dart';
import '../enums/re_flight_participant_role.dart';
import '../enums/re_flight_status.dart';
import '../models/id.dart';
import '../models/matrix/matrix_assignment.dart';
import '../models/matrix/re_flight.dart';
import '../models/matrix/round.dart';
import '../models/scores/score_placeholder.dart';
import '../repositories/repository.dart';
import 'invitations/participant_access.dart';

/// One flight of a participant's own, for the self-scoring views and the
/// submission order: the original flight of a round or a re-flight of it.
class ParticipantFlight {
  const ParticipantFlight({
    required this.round,
    required this.assignment,
    required this.placeholder,
    this.reFlight,
    this.role,
    this.reFlownByClaim = false,
  });

  /// The round the flight is credited to, the one it is listed under.
  final Round round;
  final MatrixAssignment assignment;
  final ScorePlaceholder? placeholder;

  /// The re-flight the flight belongs to; null for an original flight.
  final ReFlight? reFlight;

  /// What the pilot is in [reFlight]: `Awarded` is the claimant.
  final ReFlightParticipantRole? role;

  /// The pilot claimed a re-flight of this flight, so it does not have to be
  /// scored for the round to move on. It keeps any score it has.
  final bool reFlownByClaim;

  /// The flight's order within its round: the original is 1.
  int get sequence => assignment.flightSequence;

  bool get isReFlight => assignment.assignmentType == AssignmentType.reflight;

  /// The pilot was awarded this re-flight.
  bool get isClaimant => isReFlight && role == ReFlightParticipantRole.awarded;

  /// A score was stored for the flight, by the pilot or the director.
  bool get hasScore => placeholder != null && placeholder!.scoreRevision > 0;

  /// The pilot may enter a score for the flight: it is not replaced by a
  /// claimed re-flight. One decision for the views' Enter action and the
  /// submission guard, so a direct request cannot get past a disabled action.
  bool get canBeSubmitted => !reFlownByClaim;

  /// The pilot still has to score the flight before later ones open: it has
  /// a slot without a score, and no claimed re-flight replaces it.
  bool get owesScore => placeholder != null && !hasScore && !reFlownByClaim;
}

/// A re-flight the pilot was awarded that has no group yet (a draw still
/// being arranged), so there is no flight to score.
class PendingParticipantReFlight {
  const PendingParticipantReFlight({
    required this.round,
    required this.reFlight,
  });

  final Round round;
  final ReFlight reFlight;
}

/// Everything a participant flies in the current rounds, re-flights
/// included, in the order they are flown.
///
/// A cancelled re-flight is ignored, like everywhere else. The pilot is told
/// of a re-flight they were awarded as soon as it exists, and of one they
/// were drawn or grouped into once their group is finalized (before that
/// they have no flight).
class ParticipantFlights {
  ParticipantFlights({
    required List<ParticipantFlight> flights,
    required List<PendingParticipantReFlight> pending,
  }) : flights = List.unmodifiable(flights),
       pending = List.unmodifiable(pending);

  /// By round, then flight sequence.
  final List<ParticipantFlight> flights;

  /// Awarded re-flights whose group is not final yet.
  final List<PendingParticipantReFlight> pending;

  /// The flights credited to round [ordinal], in flight order.
  List<ParticipantFlight> inRound(int ordinal) => [
    for (final flight in flights)
      if (flight.round.ordinal == ordinal) flight,
  ];

  /// The flight a request for round [ordinal] means: the one with
  /// [sequence], else the first flight the pilot still owes, else the
  /// original. Null when the pilot has no such flight.
  ParticipantFlight? find(int ordinal, {int? sequence}) {
    final inRound = this.inRound(ordinal);
    if (inRound.isEmpty) return null;
    if (sequence != null) {
      return inRound.where((f) => f.sequence == sequence).firstOrNull;
    }
    return inRound.where((f) => f.owesScore).firstOrNull ?? inRound.first;
  }

  /// Reads the flights of [access]'s pilot in [rounds], the current rounds
  /// of the contest.
  static Future<ParticipantFlights> load(
    Repository repository,
    ParticipantAccess access, {
    required List<Round> rounds,
  }) async {
    final participation = access.participation;
    final scheduled = {for (final round in rounds) round.id};
    final byId = {for (final round in rounds) round.id: round};
    final assignments = [
      for (final assignment
          in await repository.matrixAssignmentRepository.listForParticipation(
            participation.id,
          ))
        if (!assignment.isSuperseded &&
            scheduled.contains(assignment.scheduledRoundId))
          assignment,
    ];
    final participants = await repository.reFlightParticipantRepository
        .listForParticipation(participation.id);
    final reFlights = <Id, ReFlight>{};
    if (participants.isNotEmpty ||
        assignments.any((assignment) => assignment.reFlightId != null)) {
      for (final reFlight in await repository.reFlightRepository.listForContest(
        access.contestId,
      )) {
        reFlights[reFlight.id] = reFlight;
      }
    }
    final roles = {
      for (final participant in participants)
        participant.reFlightId: participant.role,
    };
    bool standing(MatrixAssignment assignment) {
      final id = assignment.reFlightId;
      if (id == null) return true;
      final reFlight = reFlights[id];
      return reFlight != null && !reFlight.isCancelled;
    }

    final live = assignments.where(standing).toList();
    // The flights a claimed re-flight replaces.
    final reFlown = {
      for (final assignment in live)
        if (assignment.reFlightId != null &&
            roles[assignment.reFlightId] == ReFlightParticipantRole.awarded &&
            assignment.sourceAssignmentId != null)
          assignment.sourceAssignmentId!,
    };
    final placeholders = {
      for (final placeholder
          in await repository.scorePlaceholderRepository.listForParticipation(
            participation.id,
          ))
        placeholder.assignmentId: placeholder,
    };

    final flights = <ParticipantFlight>[];
    for (final assignment in live) {
      final round = byId[assignment.creditedRoundId];
      if (round == null) continue;
      flights.add(
        ParticipantFlight(
          round: round,
          assignment: assignment,
          placeholder: placeholders[assignment.id],
          reFlight: reFlights[assignment.reFlightId],
          role: roles[assignment.reFlightId],
          reFlownByClaim: reFlown.contains(assignment.id),
        ),
      );
    }
    flights.sort((a, b) {
      final byRound = a.round.ordinal.compareTo(b.round.ordinal);
      return byRound != 0 ? byRound : a.sequence.compareTo(b.sequence);
    });

    final flying = {for (final flight in flights) flight.reFlight?.id};
    final pending = <PendingParticipantReFlight>[];
    for (final participant in participants) {
      final reFlight = reFlights[participant.reFlightId];
      if (reFlight == null ||
          reFlight.isCancelled ||
          participant.role != ReFlightParticipantRole.awarded ||
          flying.contains(reFlight.id) ||
          reFlight.status == ReFlightStatus.readyToFly ||
          reFlight.status == ReFlightStatus.finalized) {
        continue;
      }
      final round = byId[reFlight.creditedRoundId];
      if (round != null) {
        pending.add(
          PendingParticipantReFlight(round: round, reFlight: reFlight),
        );
      }
    }
    return ParticipantFlights(flights: flights, pending: pending);
  }
}

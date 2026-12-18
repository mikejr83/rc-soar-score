import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

/// How the participant views show re-flights (#1086): the card of a granted
/// re-flight and the footer indicator of a round score.

ParticipantReFlightType _typeOf(ReFlightType type) => switch (type) {
  ReFlightType.moveToGroup => ParticipantReFlightType.moveToGroup,
  ReFlightType.randomDraw => ParticipantReFlightType.randomDraw,
  ReFlightType.reflyEntireGroup => ParticipantReFlightType.reflyEntireGroup,
};

/// The claimant is the pilot awarded the re-flight; every other pilot of its
/// group was selected for it.
ParticipantReFlightRole participantReFlightRole(
  ReFlightParticipantRole? role,
) => role == ReFlightParticipantRole.awarded
    ? ParticipantReFlightRole.claimant
    : ParticipantReFlightRole.selected;

/// The re-flight card data for [reFlight].
///
/// [group] and the flight fields are null while a draw has no group yet.
ParticipantReFlightDto participantReFlightDto(
  ReFlight reFlight, {
  required ReFlightParticipantRole? role,
  required String sourceGroup,
  String? group,
  MatrixAssignment? assignment,
  ParticipantScoreState? state,
  bool isNextToScore = false,
  String? enteredBy,
  DateTime? enteredAt,
  int scoreRevision = 0,
}) => ParticipantReFlightDto(
  type: _typeOf(reFlight.type),
  role: participantReFlightRole(role),
  sourceGroup: sourceGroup,
  number: reFlight.sequence,
  group: group,
  flightSequence: assignment?.flightSequence,
  lane: assignment?.lane,
  assignmentId: assignment?.id,
  state: state,
  isNextToScore: isNextToScore,
  enteredBy: enteredBy,
  enteredAt: enteredAt,
  scoreRevision: scoreRevision,
);

/// The indicator of the flight that counts for each pilot's round, by round
/// number and pilot (participation) id. A round without a re-flight, and a
/// claimant-less round whose original flight counts, have none.
///
/// `†` is a claimant's re-flight result; `‡` is a pilot who did not claim the
/// re-flight and whose round score is the re-flight because it was higher.
Map<(int, String), ParticipantRoundIndicator> roundIndicators(
  PreliminaryCalculation calculation,
) {
  final recalculation = calculation.recalculation;
  if (recalculation == null) return const {};
  final slots = {
    for (final slot in calculation.input.scored)
      (
        slot.round.ordinal,
        slot.assignment.contestParticipationId.value,
        slot.assignment.flightSequence,
      ): slot,
  };
  final indicators = <(int, String), ParticipantRoundIndicator>{};
  for (final flight in recalculation.flights) {
    if (!flight.selected) continue;
    final slot = slots[(flight.round, flight.pilotId, flight.flightSequence)];
    if (slot == null) continue;
    if (slot.claimed) {
      indicators[(flight.round, flight.pilotId)] =
          ParticipantRoundIndicator.claimed;
    } else if (slot.assignment.assignmentType == AssignmentType.reflight &&
        flight.selection == FlightSelectionReason.higherScore) {
      indicators[(flight.round, flight.pilotId)] =
          ParticipantRoundIndicator.improved;
    }
  }
  return indicators;
}

/// The normalized score of the flight that counts for [pilotId]'s round
/// [round], or null while none does.
double? roundScoreOf(
  PreliminaryCalculation calculation,
  int round,
  String pilotId,
) {
  for (final flight
      in calculation.recalculation?.flights ?? const <RecalcFlightView>[]) {
    if (flight.round == round && flight.pilotId == pilotId && flight.selected) {
      return flight.group.groupScore;
    }
  }
  return null;
}

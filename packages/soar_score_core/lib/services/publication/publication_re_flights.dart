import '../../enums/re_flight_participant_role.dart';
import '../../enums/re_flight_status.dart';
import '../../enums/re_flight_type.dart';
import '../../models/id.dart';
import '../../models/matrix/matrix_assignment.dart';
import '../../models/matrix/re_flight.dart';
import '../../models/matrix/re_flight_participant.dart';
import '../../models/matrix/round.dart';
import '../../repositories/repository.dart';
import '../../scoring/recalculation/round_flight_selection.dart';
import '../matrix/re_flight_placement.dart';
import '../reflight_claims.dart';

/// What the public projection says about a contest's re-flights (#1085).
///
/// One read of the contest's re-flights and claims, then pure lookups. The
/// published keys are additive: a site that does not know them still reads
/// the earlier projection.
class PublicationReFlights {
  PublicationReFlights._(this.claims, this._all, this._awarded);

  /// Reads the re-flights of [contestId] and who claimed them.
  static Future<PublicationReFlights> load(
    Repository repository,
    Id contestId,
  ) async {
    final all = await repository.reFlightRepository.listForContest(contestId);
    final participants = all.isEmpty
        ? const <ReFlightParticipant>[]
        : await repository.reFlightParticipantRepository.listForContest(
            contestId,
          );
    final awarded = <Id, Set<Id>>{};
    for (final participant in participants) {
      if (participant.role == ReFlightParticipantRole.awarded) {
        awarded
            .putIfAbsent(participant.reFlightId, () => {})
            .add(participant.contestParticipationId);
      }
    }
    return PublicationReFlights._(
      ReflightClaims.of(all, participants),
      all,
      awarded,
    );
  }

  /// Who claimed which re-flight, and which were cancelled.
  final ReflightClaims claims;
  final List<ReFlight> _all;

  /// Who was awarded each re-flight, cancelled ones included: a cancelled
  /// re-flight keeps its participant rows, and the public detail names them.
  final Map<Id, Set<Id>> _awarded;

  late final Map<Id, ReFlight> _byId = {for (final r in _all) r.id: r};

  /// The re-flight number a published assignment or score carries (#457):
  /// the sequence of a re-flight that re-flies a group (a whole group again
  /// or a drawn group) whose group the director has finalized. A forming or
  /// cancelled re-flight carries none, and a pilot moved into another group
  /// flies as part of it, so a move carries none either.
  int? number(Id? reFlightId) {
    final reFlight = _byId[reFlightId];
    if (reFlight == null || reFlight.type == ReFlightType.moveToGroup) {
      return null;
    }
    return switch (reFlight.status) {
      ReFlightStatus.readyToFly ||
      ReFlightStatus.finalized => reFlight.sequence,
      _ => null,
    };
  }

  /// What the flight is: `original`, `re_flight`, or `move_to_group` (the
  /// claimant of a move flies in a later group of the round).
  String kindOf(MatrixAssignment assignment) {
    final reFlight = _byId[assignment.reFlightId];
    if (reFlight == null) return 'original';
    return reFlight.type == ReFlightType.moveToGroup
        ? 'move_to_group'
        : 're_flight';
  }

  /// The group numbers of [round] in the order they are listed, a re-flight
  /// group where it is flown ([ReFlightPlacement]). Only re-flights whose
  /// group is final have a group number to place.
  List<int> groupOrder(Round round) => ReFlightPlacement.groupOrder(
    round,
    _all.where(
      (r) =>
          r.status == ReFlightStatus.readyToFly ||
          r.status == ReFlightStatus.finalized,
    ),
  );

  /// The re-flights of the round [scheduledRoundId] for the round's
  /// `re_flights` list, by sequence: every one the public may know of,
  /// whatever its state.
  ///
  /// `status` is `pending` (being formed: no group yet), `ready` (the group
  /// is final, the flights are still to fly or be scored), `finalized` or
  /// `cancelled`. A forming or cancelled re-flight has no `group`: that
  /// number is not final, or is gone. `claimants` are the pilots awarded the
  /// re-flight, by [keyOf].
  List<Map<String, Object?>> listing(
    Id scheduledRoundId,
    Map<Id, String> keyOf,
  ) {
    final rows =
        _all.where((r) => r.scheduledRoundId == scheduledRoundId).toList()
          ..sort((a, b) {
            final bySequence = a.sequence.compareTo(b.sequence);
            return bySequence != 0
                ? bySequence
                : a.sourceGroup.compareTo(b.sourceGroup);
          });
    return [
      for (final reFlight in rows)
        {
          'sequence': reFlight.sequence,
          'type': switch (reFlight.type) {
            ReFlightType.reflyEntireGroup => 'refly_entire_group',
            ReFlightType.randomDraw => 'random_draw',
            ReFlightType.moveToGroup => 'move_to_group',
          },
          'source_group': reFlight.sourceGroup,
          'group': switch (reFlight.status) {
            ReFlightStatus.readyToFly ||
            ReFlightStatus.finalized => reFlight.flownGroup,
            _ => null,
          },
          'status': switch (reFlight.status) {
            ReFlightStatus.proposed ||
            ReFlightStatus.drawPending ||
            ReFlightStatus.awaitingResponses => 'pending',
            ReFlightStatus.readyToFly => 'ready',
            ReFlightStatus.finalized => 'finalized',
            ReFlightStatus.cancelled => 'cancelled',
          },
          'claimants': [
            for (final id in _awarded[reFlight.id] ?? const <Id>{})
              if (keyOf[id] != null) keyOf[id],
          ]..sort(),
        },
    ];
  }
}

/// The published name of a selection [reason].
String selectionName(FlightSelectionReason reason) => switch (reason) {
  FlightSelectionReason.only => 'only',
  FlightSelectionReason.claimedReflight => 'claimed_re_flight',
  FlightSelectionReason.higherScore => 'higher_score',
  FlightSelectionReason.replacedByClaim => 'replaced_by_claim',
  FlightSelectionReason.awaitingClaim => 'awaiting_claim',
  FlightSelectionReason.lowerScore => 'lower_score',
};

/// Whether [reason] is one of the reasons a flight counts.
bool selectionCounts(FlightSelectionReason reason) =>
    reason == FlightSelectionReason.only ||
    reason == FlightSelectionReason.claimedReflight ||
    reason == FlightSelectionReason.higherScore;

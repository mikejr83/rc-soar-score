import '../../enums/re_flight_status.dart';
import '../../enums/re_flight_type.dart';
import '../../models/id.dart';
import '../../models/matrix/matrix_assignment.dart';
import '../../models/matrix/re_flight.dart';
import '../../repositories/repository.dart';
import '../../scoring/recalculation/round_flight_selection.dart';
import '../reflight_claims.dart';

/// What the public projection says about a contest's re-flights (#1085).
///
/// One read of the contest's re-flights and claims, then pure lookups. The
/// published keys are additive: a site that does not know them still reads
/// the earlier projection.
class PublicationReFlights {
  PublicationReFlights._(this.claims, this._all);

  /// Reads the re-flights of [contestId] and who claimed them.
  static Future<PublicationReFlights> load(
    Repository repository,
    Id contestId,
  ) async => PublicationReFlights._(
    await ReflightClaims.load(repository, contestId),
    await repository.reFlightRepository.listForContest(contestId),
  );

  /// Who claimed which re-flight, and which were cancelled.
  final ReflightClaims claims;
  final List<ReFlight> _all;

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
            for (final id in claims.claimantsOf(reFlight.id))
              if (keyOf[id] != null) keyOf[id],
          ]..sort(),
        },
    ];
  }
}

/// The published name of a selection [reason].
String selectionName(F5jSelectionReason reason) => switch (reason) {
  F5jSelectionReason.only => 'only',
  F5jSelectionReason.claimedReflight => 'claimed_re_flight',
  F5jSelectionReason.higherScore => 'higher_score',
  F5jSelectionReason.replacedByClaim => 'replaced_by_claim',
  F5jSelectionReason.awaitingClaim => 'awaiting_claim',
  F5jSelectionReason.lowerScore => 'lower_score',
};

/// Whether [reason] is one of the reasons a flight counts.
bool selectionCounts(F5jSelectionReason reason) =>
    reason == F5jSelectionReason.only ||
    reason == F5jSelectionReason.claimedReflight ||
    reason == F5jSelectionReason.higherScore;

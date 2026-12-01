import '../../enums/re_flight_status.dart';
import '../../models/matrix/re_flight.dart';
import '../../models/matrix/round.dart';

/// Where the groups of a round are listed, regular groups and re-flight
/// groups together.
///
/// A re-flight group is numbered after the round's regular groups (see
/// `plan/data-model/entities/re_flight.md`), but it is listed right after its
/// source group, after the earlier re-flights of that group. A re-flight of a
/// re-flight keeps the source group of the re-flight it follows and takes the
/// next number, so it lands right after its predecessor. A cancelled
/// re-flight is not listed.
abstract final class ReFlightPlacement {
  /// The group numbers of [round] in listing order, given the round's
  /// [reFlights] (re-flights of other rounds are ignored).
  static List<int> groupOrder(Round round, Iterable<ReFlight> reFlights) {
    final flown =
        reFlights
            .where(
              (r) =>
                  r.scheduledRoundId == round.id &&
                  r.status != ReFlightStatus.cancelled,
            )
            .toList()
          ..sort((a, b) {
            final byGroup = a.sourceGroup.compareTo(b.sourceGroup);
            return byGroup != 0 ? byGroup : a.sequence.compareTo(b.sequence);
          });
    return [
      for (var group = 1; group <= round.groupCount; group++) ...[
        group,
        // A re-flight that moves a pilot into an existing group adds no group.
        for (final reFlight in flown)
          if (reFlight.sourceGroup == group &&
              reFlight.flownGroup > round.groupCount)
            reFlight.flownGroup,
      ],
    ];
  }
}

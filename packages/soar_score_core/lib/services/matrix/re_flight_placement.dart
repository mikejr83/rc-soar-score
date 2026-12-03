import '../../enums/re_flight_status.dart';
import '../../enums/re_flight_type.dart';
import '../../models/id.dart';
import '../../models/matrix/re_flight.dart';
import '../../models/matrix/round.dart';

/// Where the groups of a round are listed, regular groups and re-flight
/// groups together (`plan/business-requirements/flight-group-management/
/// reflights.md`).
///
/// A re-flight group is numbered after the round's regular groups (see
/// `plan/data-model/entities/re_flight.md`), but it is listed where it is
/// flown:
/// - a re-flight of a re-flight right after the one it follows, whatever its
///   type;
/// - a re-flown group right after its source group, after that group's
///   earlier re-flights;
/// - a randomly drawn group last in the round.
///
/// A move into an existing group adds no group, and a cancelled re-flight is
/// not listed.
abstract final class ReFlightPlacement {
  /// The group numbers of [round] in listing order, given the round's
  /// [reFlights] (re-flights of other rounds are ignored).
  static List<int> groupOrder(Round round, Iterable<ReFlight> reFlights) {
    // A re-flight is numbered after the ones it can follow, so taking them by
    // number places every predecessor first.
    final listed =
        reFlights
            .where(
              (r) =>
                  r.scheduledRoundId == round.id &&
                  r.status != ReFlightStatus.cancelled,
            )
            .toList()
          ..sort((a, b) => a.flownGroup.compareTo(b.flownGroup));
    final order = [
      for (var group = 1; group <= round.groupCount; group++) group,
    ];
    // The group each placed re-flight flies in, and the source group whose
    // run of re-flights each added group belongs to (none for a drawn group).
    final flownBy = <Id, int>{};
    final runOf = <int, int>{};
    for (final reFlight in listed) {
      final added = reFlight.flownGroup > round.groupCount;
      flownBy[reFlight.id] = reFlight.flownGroup;
      if (!added) continue;
      final previous = flownBy[reFlight.previousReflightId];
      if (previous != null) {
        order.insert(order.indexOf(previous) + 1, reFlight.flownGroup);
        final run = runOf[previous];
        if (run != null) runOf[reFlight.flownGroup] = run;
      } else if (reFlight.type == ReFlightType.randomDraw) {
        order.add(reFlight.flownGroup);
      } else {
        var at = order.indexOf(reFlight.sourceGroup) + 1;
        while (at < order.length && runOf[order[at]] == reFlight.sourceGroup) {
          at++;
        }
        order.insert(at, reFlight.flownGroup);
        runOf[reFlight.flownGroup] = reFlight.sourceGroup;
      }
    }
    return order;
  }
}

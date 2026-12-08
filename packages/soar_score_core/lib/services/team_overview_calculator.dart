import '../enums/assignment_type.dart';
import '../models/id.dart';
import '../models/matrix/matrix_assignment.dart';
import '../models/matrix/round.dart';
import '../models/matrix/round_group.dart';
import 'reflight_claims.dart';

/// Where a pilot of the helper's team stands in the running order. Just
/// flown is separate ([TeamOverviewPilotResult.justFlown]): a pilot can be
/// both, with a score owed for the latest group and a flight Up now.
enum TeamPilotIndicator {
  /// In the group directly after the latest scored group.
  upNow,

  /// In a later group, the next one after Up now (or the first, when no group
  /// is Up now).
  upNext,

  /// No indicator: retired, nothing left to score, or further away.
  none,
}

/// One drawn flight of the current matrix, for the team overview.
///
/// Every pilot's flights are passed, not only the team's, because a group
/// "has a score" when any pilot in it has one. Re-flight flights are left
/// out by the caller: the rule does not consider re-flight groups.
class TeamOverviewSlot {
  const TeamOverviewSlot({
    required this.round,
    required this.group,
    required this.pilotId,
    required this.hasScore,
    this.lane,
  });

  final int round;
  final int group;
  final Id pilotId;
  final int? lane;

  /// An accepted score exists for the flight, from the pilot or a director.
  final bool hasScore;
}

/// A pilot of the helper's team.
class TeamOverviewPilotInput {
  const TeamOverviewPilotInput({required this.pilotId, this.retiredAtRound});

  final Id pilotId;

  /// The first round the pilot does not fly, null when not retired.
  final int? retiredAtRound;

  bool get isRetired => retiredAtRound != null;
}

/// The next flight a pilot has to score: the round, group and lane.
class TeamOverviewTarget {
  const TeamOverviewTarget({
    required this.round,
    required this.group,
    this.lane,
  });

  final int round;
  final int group;
  final int? lane;
}

/// One pilot of the team with the calculated indicator.
class TeamOverviewPilotResult {
  const TeamOverviewPilotResult({
    required this.pilotId,
    required this.indicator,
    required this.isRetired,
    required this.justFlown,
    this.next,
    this.upSlot,
  });

  final Id pilotId;
  final TeamPilotIndicator indicator;
  final bool isRetired;

  /// In the latest scored group, with no score of their own yet: the helper
  /// should be prompted to enter it.
  final bool justFlown;

  /// The first flight the pilot still has to score; null when retired or
  /// when nothing is left. For a just-flown pilot it is the flight that needs
  /// a score.
  final TeamOverviewTarget? next;

  /// The flight that makes the pilot Up now or Up next; null for none.
  final TeamOverviewTarget? upSlot;
}

/// What [calculateTeamOverview] returns.
class TeamOverviewResult {
  const TeamOverviewResult({
    required this.pilots,
    required this.noFurtherFlightDrawn,
  });

  /// The team's pilots in the order given.
  final List<TeamOverviewPilotResult> pilots;

  /// The walk reached the end of the drawn rounds without finding a team
  /// pilot to fly. The client must not guess one.
  final bool noFurtherFlightDrawn;
}

/// Up now, Up next and Just flown for a team (participant-team-overview.md).
///
/// Pure, so every helper on the team gets the same answer from the same
/// scores.
///
/// 1. The latest scored group is the highest group with a score in the
///    highest round with a score. A correction in an earlier round does not
///    move it.
/// 2. The walk goes forward through the drawn groups in matrix order (round,
///    then group), starting after the latest scored group, or at the first
///    drawn group when nothing is scored.
/// 3. The first group with a team pilot who still has to fly is Up now when
///    it is the group directly after the latest scored group, else Up next.
///    With Up now, the next later group with such a pilot is Up next.
/// 4. A retired pilot (from that round on) or a pilot whose flight already has
///    a score is skipped.
/// 5. A team pilot in the latest scored group without a score is Just flown.
///
/// [groups] are the matrix's groups as (round, group), including any group
/// with no live assignment (emptied by moves): an empty group still counts in
/// the order, so a team pilot after it is Up next, not Up now. Groups that
/// hold a slot are added to [groups], so it may be left out of a test.
TeamOverviewResult calculateTeamOverview({
  required List<TeamOverviewSlot> slots,
  required List<TeamOverviewPilotInput> team,
  Iterable<(int, int)> groups = const [],
}) {
  final teamIds = {for (final pilot in team) pilot.pilotId};
  final retiredAt = {
    for (final pilot in team) pilot.pilotId: pilot.retiredAtRound,
  };
  bool retiredFor(Id pilotId, int round) {
    final from = retiredAt[pilotId];
    return from != null && round >= from;
  }

  // The drawn groups in matrix order.
  final groupKeys =
      {...groups, for (final slot in slots) (slot.round, slot.group)}.toList()
        ..sort((a, b) {
          final byRound = a.$1.compareTo(b.$1);
          return byRound != 0 ? byRound : a.$2.compareTo(b.$2);
        });

  (int, int)? latestScored;
  for (final slot in slots) {
    if (!slot.hasScore) continue;
    final key = (slot.round, slot.group);
    if (latestScored == null ||
        key.$1 > latestScored.$1 ||
        (key.$1 == latestScored.$1 && key.$2 > latestScored.$2)) {
      latestScored = key;
    }
  }

  final firstAfter = latestScored == null
      ? 0
      : groupKeys.indexOf(latestScored) + 1;
  final walk = groupKeys.sublist(firstAfter);

  // Team pilots with a flight still to fly, by group.
  Set<Id> flying((int, int) key) => {
    for (final slot in slots)
      if (slot.round == key.$1 &&
          slot.group == key.$2 &&
          teamIds.contains(slot.pilotId) &&
          !slot.hasScore &&
          !retiredFor(slot.pilotId, slot.round))
        slot.pilotId,
  };

  final upNow = <Id>{};
  final upNext = <Id>{};
  final upGroup = <Id, (int, int)>{};
  var foundIndex = -1;
  for (var i = 0; i < walk.length; i++) {
    if (flying(walk[i]).isNotEmpty) {
      foundIndex = i;
      break;
    }
  }
  void mark(Set<Id> into, (int, int) key) {
    for (final pilot in flying(key)) {
      into.add(pilot);
      upGroup.putIfAbsent(pilot, () => key);
    }
  }

  if (foundIndex >= 0) {
    if (foundIndex == 0) {
      mark(upNow, walk[0]);
      for (var i = 1; i < walk.length; i++) {
        if (flying(walk[i]).isNotEmpty) {
          mark(upNext, walk[i]);
          break;
        }
      }
    } else {
      mark(upNext, walk[foundIndex]);
    }
  }

  final justFlown = latestScored == null ? const <Id>{} : flying(latestScored);

  TeamOverviewTarget? nextOf(Id pilotId) {
    TeamOverviewSlot? best;
    for (final slot in slots) {
      if (slot.pilotId != pilotId ||
          slot.hasScore ||
          retiredFor(pilotId, slot.round)) {
        continue;
      }
      if (best == null ||
          slot.round < best.round ||
          (slot.round == best.round && slot.group < best.group)) {
        best = slot;
      }
    }
    return best == null
        ? null
        : TeamOverviewTarget(
            round: best.round,
            group: best.group,
            lane: best.lane,
          );
  }

  TeamOverviewTarget? targetIn(Id pilotId, (int, int) key) {
    for (final slot in slots) {
      if (slot.pilotId == pilotId &&
          slot.round == key.$1 &&
          slot.group == key.$2) {
        return TeamOverviewTarget(
          round: slot.round,
          group: slot.group,
          lane: slot.lane,
        );
      }
    }
    return null;
  }

  return TeamOverviewResult(
    noFurtherFlightDrawn: foundIndex < 0,
    pilots: [
      for (final pilot in team)
        TeamOverviewPilotResult(
          pilotId: pilot.pilotId,
          isRetired: pilot.isRetired,
          next: nextOf(pilot.pilotId),
          justFlown: justFlown.contains(pilot.pilotId),
          upSlot: switch (upGroup[pilot.pilotId]) {
            final key? => targetIn(pilot.pilotId, key),
            null => null,
          },
          indicator: upNow.contains(pilot.pilotId)
              ? TeamPilotIndicator.upNow
              : upNext.contains(pilot.pilotId)
              ? TeamPilotIndicator.upNext
              : TeamPilotIndicator.none,
        ),
    ],
  );
}

/// The flights of one round for [calculateTeamOverview], from its live
/// assignments (round ordinal [round]).
///
/// Re-flight rows are left out, since the rule does not consider re-flight
/// groups. A flight a claimed re-flight replaces is excused from scoring: it
/// is left out unless it has a score, so it is never owed, and the claimant's
/// re-flight is not in the walk. A cancelled re-flight excuses nothing.
List<TeamOverviewSlot> teamOverviewSlots({
  required int round,
  required Iterable<MatrixAssignment> live,
  required ReflightClaims claims,
  required bool Function(MatrixAssignment) hasScore,
}) {
  final standing = claims.standing(live);
  final excused = claims.excusedSources(standing);
  return [
    for (final assignment in standing)
      if (assignment.assignmentType != AssignmentType.reflight &&
          (hasScore(assignment) || !excused.contains(assignment.id)))
        TeamOverviewSlot(
          round: round,
          group: assignment.group,
          lane: assignment.lane,
          pilotId: assignment.contestParticipationId,
          hasScore: hasScore(assignment),
        ),
  ];
}

/// The regular groups of [rounds] as (round, group), empty ones included.
///
/// A re-flight group is stored after the regular groups of its round
/// (`groupNumber` above `groupCount`); the rule ignores them, so they are
/// left out, or an empty one would sit in the walk between rounds.
List<(int, int)> teamOverviewGroups(
  Iterable<Round> rounds,
  Iterable<RoundGroup> groups,
) {
  final byId = {for (final round in rounds) round.id: round};
  return [
    for (final group in groups)
      if (byId[group.roundId] case final round?
          when group.groupNumber <= round.groupCount)
        (round.ordinal, group.groupNumber),
  ];
}

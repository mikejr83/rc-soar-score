import 'round_task.dart';

/// Where a team pilot stands in the running order.
enum TeamPilotState { upNow, upNext, retired, scheduled }

/// A flight named by round, group letter and lane.
class TeamFlight {
  const TeamFlight({
    required this.round,
    required this.group,
    this.lane,
    this.task,
    this.taskNotSet = false,
  });

  final int round;
  final String group;

  /// Null when the group has no lanes.
  final int? lane;

  /// The round's task; null when it has none.
  final RoundTask? task;

  /// The round still needs a task.
  final bool taskNotSet;
}

/// One pilot on the team overview.
class TeamPilot {
  const TeamPilot({
    required this.id,
    required this.name,
    required this.number,
    required this.state,
    this.flight,
    this.justFlown = false,
    this.scoreFlight,
  });

  final String id;
  final String name;

  /// Null when the contest gives pilots no number.
  final int? number;
  final TeamPilotState state;

  /// The flight that makes the pilot up now or up next, else the next flight
  /// still to score. Null when retired or nothing is left.
  final TeamFlight? flight;

  /// In the latest scored group with no score of their own yet. Independent
  /// of [state]: a pilot can be up next and just flown.
  final bool justFlown;

  /// For a just-flown pilot with no score: the flight that needs one. It can
  /// differ from [flight] when the pilot is also up now or up next.
  final TeamFlight? scoreFlight;
}

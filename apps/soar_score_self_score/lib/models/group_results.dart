import 'group_result_row.dart';
import 'officialization_policy.dart';
import 'round_task.dart';

/// The preliminary results of the group a pilot flew in for one round.
class GroupResults {
  const GroupResults({
    required this.contestName,
    required this.round,
    required this.group,
    required this.latestRound,
    required this.rows,
    this.policy,
    this.preliminary = true,
    this.flight = 1,
    this.reFlightNumber,
    this.sourceGroup,
    this.task,
    this.timeDecimals,
    this.scoreDecimals,
  });

  final String contestName;
  final int round;
  final String group;

  /// The round the overall results link points to.
  final int latestRound;
  final List<GroupResultRow> rows;

  /// When the contest makes scores official; null when unknown.
  final OfficializationPolicy? policy;

  /// False once every score in the results is official.
  final bool preliminary;

  /// The flight of the pilot (1 for the original) whose group this is.
  final int flight;

  /// Set when the group is a group of its own of a draw or whole-group
  /// re-flight: it is headed "Group {sourceGroup} Re-Flight {number}".
  final int? reFlightNumber;
  final String? sourceGroup;

  /// The round's task; null when it has none.
  final RoundTask? task;

  /// For a round with a task: the decimals the contest gives times and raw
  /// scores, and round scores. Null when not known.
  final int? timeDecimals;
  final int? scoreDecimals;

  /// True when the group is headed with its re-flight number.
  bool get isReFlightGroup => reFlightNumber != null && sourceGroup != null;

  /// Whether a flight here has a landing the rules gave no bonus (F3L, F5L),
  /// so the table shows the column for it.
  bool get hasNoLandingBonus => rows.any((row) => row.noLandingBonus);

  /// True when a round score in the group is an indicator's.
  bool get hasIndicators => rows.any((row) => row.indicator != null);

  /// True when a flight in the group is held by an open review.
  bool get hasReviewHold => rows.any((row) => row.reviewPending);
}

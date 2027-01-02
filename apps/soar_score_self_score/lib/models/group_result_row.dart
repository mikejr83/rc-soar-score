import 'pilot_round.dart';
import 'round_task.dart';

/// How a pilot's flight shows in the group results.
enum GroupRowKind {
  /// A scored flight.
  scored,

  /// A flight scored as zero, with [GroupResultRow.zeroReason].
  zero,

  /// No score has been entered yet.
  noScore,

  /// The pilot retired before this round, so no flight is expected.
  retired,
}

/// One pilot's flight in a group, as the group results page shows it. Each
/// component that makes up the score is its own field so the page can give it
/// its own column.
class GroupResultRow {
  const GroupResultRow({
    required this.name,
    this.pilotNumber,
    required this.kind,
    this.time,
    this.height,
    this.landing,
    this.noLandingBonus = false,
    this.rawScore,
    this.rawValue,
    this.score,
    this.scoreValue,
    this.zeroReason,
    this.isYou = false,
    this.reviewPending = false,
    this.counts = true,
    this.indicator,
    this.reFlightGranted = false,
    this.attempts,
  });

  final String name;
  final int? pilotNumber;
  final GroupRowKind kind;

  /// Formatted time such as `6:30.4`; null when there is none.
  final String? time;

  /// Launch height in whole metres; null when there is none.
  final int? height;

  /// The points the landing table awarded; null when there is none.
  final int? landing;

  /// The rules gave the landing no bonus (F3L and F5L).
  final bool noLandingBonus;

  /// The flight score before normalising, formatted; null when there is none.
  final String? rawScore;

  /// The calculated flight score, formatted; null when there is none.
  final String? score;

  /// The numbers behind [rawScore] and [score], for a page that shows them
  /// with the contest's own decimals.
  final num? rawValue;
  final num? scoreValue;
  final String? zeroReason;

  final bool isYou;

  /// A review is open on the flight; the original entry is still shown. It
  /// holds for any kind, so a zero keeps its reason while under review.
  final bool reviewPending;

  /// False when the pilot's round score is another flight of the round: the
  /// row is struck through and greyed.
  final bool counts;

  /// The footer indicator of the pilot's round score.
  final RoundIndicator? indicator;

  /// The pilot claimed a re-flight of this flight: the row reads "Re-Flight
  /// granted to pilot" in place of the score pieces.
  final bool reFlightGranted;

  /// The flown attempts of a score with a task, empty for a zero with none;
  /// null without a score and for other disciplines.
  final List<AttemptResult>? attempts;
}

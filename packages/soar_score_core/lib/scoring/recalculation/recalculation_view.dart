import '../../enums/flight_outcome.dart';
import '../group/group_score_entry.dart';
import '../standings/pilot_ranking.dart';
import '../standings/team_place.dart';
import '../task/flight_attempt.dart';
import '../totals/contest_total.dart';
import 'round_flight_selection.dart';

/// A reason a flight scored zero, shared across disciplines.
abstract interface class RecalcZeroReason {
  /// The `zero_reason_code` of the profile's score fields.
  String get code;
}

/// The read-only view of one discipline's calculated flight result, shared
/// across disciplines.
abstract interface class RecalcFlightResult {
  /// `zero` for a forced zero or a blank score, otherwise `scored`.
  FlightOutcome get outcome;

  /// The unrounded raw score of the flight.
  double get rawScore;

  /// The landing bonus awarded.
  double get landingBonus;

  /// Whole points deducted by a flight penalty.
  double get flightPenalty;

  /// Why the flight scored zero; empty for an ordinary zero.
  List<RecalcZeroReason> get zeroReasons;

  /// A zero that may never be dropped from the contest total.
  bool get nonDroppable;
}

/// A flight result made of several attempts.
abstract interface class AttemptedFlightResult implements RecalcFlightResult {
  /// The attempts flown, in entry order.
  List<FlightAttempt> get attempts;
}

/// The read-only view of one recomputed flight, shared across disciplines.
///
/// The per-discipline result types carry the discipline's own flight result,
/// group score and selection reason; this exposes only what a consumer that
/// does not care about the discipline needs.
abstract interface class RecalcFlightView {
  /// The round ordinal.
  int get round;

  /// The id of the pilot.
  String get pilotId;

  /// The flight's order within the round: the original is 1, a re-flight
  /// takes the next number.
  int get flightSequence;

  /// `zero` for a forced zero or a blank score, otherwise `scored`.
  FlightOutcome get outcome;

  /// The unrounded raw score of the flight.
  double get rawScore;

  /// The landing bonus awarded.
  double get landingBonus;

  /// Whole points deducted by a flight penalty.
  double get flightPenalty;

  /// The group score after the single final rounding or truncation.
  double get groupScore;

  /// Whether the flight counts for the pilot's round score and totals.
  bool get selected;

  /// The calculated result of the flight in its own discipline.
  RecalcFlightResult get flight;

  /// The score in the flight's own group.
  GroupScoreEntry get group;

  /// Why the flight does or does not count for the pilot's round.
  FlightSelectionReason get selection;
}

/// The read-only view of the standings as of one completed round, shared
/// across disciplines.
abstract interface class RecalcStandingView {
  /// The round through which the standing is computed.
  int get asOfRound;

  /// Every pilot's contest total as of the round.
  List<ContestTotal> get totals;

  /// The pilot places from the totals.
  PilotRanking get ranking;

  /// The team places, when the contest uses teams.
  List<TeamPlace> get teams;
}

/// The read-only view of a recalculation from one round onward, shared across
/// disciplines.
abstract interface class RecalculationView {
  /// The calculation logic version these results were computed with.
  String get calculationVersion;

  /// The first round that was recomputed; 1 means everything.
  int get fromRound;

  /// Flights of every round from [fromRound] on, by round, group and pilot.
  List<RecalcFlightView> get flights;

  /// One standing per completed round from [fromRound] on.
  List<RecalcStandingView> get standings;
}

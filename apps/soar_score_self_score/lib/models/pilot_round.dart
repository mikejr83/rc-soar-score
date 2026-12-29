import 'round_task.dart';

/// Where a round stands for one pilot on the pilot overview.
///
/// [locked] means the server has closed the round (scoring closed, or the
/// round is locked). [upcoming] is a round that has not opened yet because an
/// earlier round is unscored; it is not a lock.
enum PilotRoundStatus {
  submitted,
  pendingReview,
  nextToScore,
  upcoming,
  locked,
  retired,
}

/// The kind of re-flight a pilot was granted (`reflights.md`).
enum ReFlightKind {
  /// The claimant flies in a later group of the same round.
  moveToGroup,

  /// A group made of the claimants and pilots drawn at random.
  randomDraw,

  /// The whole group flies again.
  reflyEntireGroup,
}

/// What the pilot is in a re-flight.
enum ReFlightRole {
  /// Awarded the re-flight: its score replaces the flight it re-flies.
  claimant,

  /// Flies the re-flight group without having claimed it.
  selected,
}

/// The footer indicator of a round score that involved a re-flight, as on the
/// public site.
enum RoundIndicator {
  /// `†`: the pilot's re-flight result as its claimant.
  claimed('†'),

  /// `‡`: a non-claimant whose round score improved because the re-flight
  /// counted.
  improved('‡');

  const RoundIndicator(this.symbol);

  final String symbol;
}

/// A re-flight of a round the pilot was granted or selected for. Its flight
/// is scored like the original: [status] says where it stands.
class PilotReFlight {
  const PilotReFlight({
    required this.kind,
    required this.role,
    required this.sourceGroup,
    required this.number,
    this.group,
    this.flight,
    this.lane,
    this.status,
    this.enteredBy,
    this.enteredAt,
  });

  final ReFlightKind kind;
  final ReFlightRole role;

  /// The letter of the group that was re-flown.
  final String sourceGroup;

  /// The re-flight's number among the re-flights of its source group.
  final int number;

  /// The letter of the group the pilot flies it in; null while a draw is
  /// still being arranged.
  final String? group;

  /// The flight's order within the round (the original is 1); null while the
  /// re-flight has no group yet.
  final int? flight;
  final int? lane;

  /// Null while there is no flight to score.
  final PilotRoundStatus? status;
  final String? enteredBy;

  /// When the score was entered; null before one exists.
  final DateTime? enteredAt;

  /// A flight the pilot can open: it has a group and a flight number.
  bool get hasFlight => group != null && flight != null;

  /// A group of its own, headed "Group B Re-Flight 1"; a move flies in an
  /// ordinary group.
  bool get hasGroupOfItsOwn => kind != ReFlightKind.moveToGroup;

  /// A score was entered for the re-flight's flight.
  bool get hasScore =>
      status == PilotRoundStatus.submitted ||
      status == PilotRoundStatus.pendingReview;
}

/// One row of the pilot overview: the draw for a round and its score state.
class PilotRound {
  const PilotRound({
    required this.number,
    required this.group,
    this.lane,
    required this.status,
    this.task,
    this.taskNotSet = false,
    this.enteredBy,
    this.enteredAt,
    this.unavailableReason,
    this.replacedByReFlight = false,
    this.reFlights = const [],
    this.roundScore,
    this.roundIndicator,
    this.roundScorePreliminary = false,
  });

  final int number;
  final String group;
  final int? lane;
  final PilotRoundStatus status;

  /// The round's task; null when it has none.
  final RoundTask? task;

  /// The round still needs a task before it can take scores.
  final bool taskNotSet;

  /// Who entered the score: `You` or a name. Null before a score exists.
  final String? enteredBy;

  /// When the score was entered; null before one exists.
  final DateTime? enteredAt;

  /// Why a [PilotRoundStatus.locked] round cannot be scored, in the server's
  /// words, when it says. Null otherwise.
  final String? unavailableReason;

  /// The pilot claimed a re-flight of this flight, so it does not have to be
  /// scored.
  final bool replacedByReFlight;

  /// The re-flights of the round the pilot was granted or selected for.
  final List<PilotReFlight> reFlights;

  /// The pilot's round score when a re-flight is involved, formatted.
  final String? roundScore;
  final RoundIndicator? roundIndicator;

  /// The round score rests on scores nobody made official yet.
  final bool roundScorePreliminary;
}

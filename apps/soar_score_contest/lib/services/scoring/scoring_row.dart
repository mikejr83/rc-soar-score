import 'package:soar_score_core/soar_score_core.dart';

import '../matrix/matrix_pilot.dart';
import '../matrix/team_marker.dart';
import 're_flight_link.dart';
import 're_flight_row.dart';

/// How far one pilot's flight in a group has come.
enum RowStatus {
  /// No score yet.
  notEntered,

  /// A participant submission is waiting; no official score.
  submitted,

  /// An official score is saved.
  official,

  /// The score, group, round or contest is locked.
  locked,

  /// The pilot retired before this round and has no score here.
  retired,
}

/// One pilot's slot in a group: who flies, and what is saved for them.
class ScoringRow {
  const ScoringRow({
    required this.assignment,
    required this.pilot,
    required this.slot,
    this.team,
    this.result,
    this.reFlight,
    this.link,
    this.locked = false,
    this.retired = false,
  });

  final MatrixAssignment assignment;
  final MatrixPilot pilot;

  /// The placeholder and official score, or null before the slot exists.
  final ScoreSlot? slot;
  final TeamMarker? team;

  /// The calculated flight, once the round's results were computed.
  final FlightResult? result;

  /// What the round's re-flights say about this row; `null` when the pilot
  /// has none in this round.
  final ReFlightRowFacts? reFlight;

  /// The re-flight this flight takes part in, as the matrix has it; `null`
  /// for a flight no re-flight touches.
  final ReFlightLink? link;

  /// True when a lock above the score applies (group, round).
  final bool locked;

  /// True when the pilot retired at or before this row's round.
  final bool retired;

  Id get id => assignment.id;
  int? get lane => assignment.lane;

  /// The saved components, empty when nothing is saved.
  Map<String, Object?> get savedComponents =>
      slot?.officialScore?.components ?? const {};

  /// The score revision a save is based on; 0 when nothing is entered.
  int get baseRevision => slot?.placeholder.scoreRevision ?? 0;

  /// The pilot's preliminary values while a submission waits, else empty.
  Map<String, Object?> get pendingComponents => hasPendingSubmission
      ? slot?.pendingAttempt?.rawComponents ?? const {}
      : const {};

  /// What the entry form starts with: the official score, else the pilot's
  /// waiting submission so the director can check it and save it.
  Map<String, Object?> get formComponents =>
      savedComponents.isNotEmpty ? savedComponents : pendingComponents;

  /// Whether a pilot or helper submission waits for the director: the slot is
  /// `Submitted` or `InReview`. An official score ends the wait.
  bool get hasPendingSubmission => switch (slot?.placeholder.state) {
    ScorePlaceholderState.submitted || ScorePlaceholderState.inReview => true,
    _ => false,
  };

  /// The authority the values on this row were first entered under: the
  /// waiting submission's, else the adopted attempt of the official score,
  /// or null when nothing is entered. A waiting submission the row cannot
  /// see the attempt of counts as a participant's, which is how it got here.
  Authority? get sourceAuthority {
    if (hasPendingSubmission) {
      return slot?.pendingAttempt?.authority ?? Authority.participant;
    }
    return slot?.officialAttemptAuthority;
  }

  /// Whether a pilot or helper entered the values, whether or not the
  /// director has made them official since. The Indicators column says so.
  bool get isPilotEntry =>
      sourceAuthority == Authority.participant ||
      sourceAuthority == Authority.helper;

  /// Whether a review request waits for the director: the slot is `InReview`.
  /// The Indicators column shows it, and its chip opens the decision (#1173).
  bool get hasOpenReview =>
      slot?.placeholder.state == ScorePlaceholderState.inReview;

  /// Whether the director's Mark official waits to be sent to the service:
  /// the adoption is queued on this device and the service has not decided.
  bool get isAdoptionPending => slot?.pendingPromotion != null;

  bool get isLocked => locked || (slot?.placeholder.isLocked ?? false);

  /// Whether the slot counts as scored the way the server's round progress
  /// does: past NotEntered, so a pending participant submission counts too.
  bool get countsAsScored =>
      slot != null &&
      slot!.placeholder.state != ScorePlaceholderState.notEntered;

  /// A retired pilot's flight nobody can enter: not counted as missing.
  /// Follows the server's count, so a pending submission still counts.
  bool get isMissed => retired && !countsAsScored;

  /// Whether the pilot was granted a re-flight of this flight, so it is no
  /// longer theirs to score.
  bool get isClaimedOriginal => link?.role == ReFlightRole.claimedOriginal;

  /// A claimed original without a score: nothing waits for it, as the
  /// server's round progress has it.
  bool get isExcused => isClaimedOriginal && !countsAsScored;

  /// Whether the flight belongs in the counts of a group or round.
  bool get isCounted => !isMissed && !isExcused;

  RowStatus get status {
    if (isMissed) return RowStatus.retired;
    if (isLocked) return RowStatus.locked;
    switch (slot?.placeholder.state) {
      case ScorePlaceholderState.official:
        return RowStatus.official;
      case ScorePlaceholderState.submitted:
      case ScorePlaceholderState.inReview:
        return RowStatus.submitted;
      case ScorePlaceholderState.notEntered:
      case null:
        return RowStatus.notEntered;
    }
  }

  /// Whether a score is entered for this flight, official or still waiting
  /// for the director: the server's round progress rule. Not a retired
  /// pilot's missing flight.
  bool get isEntered => countsAsScored;

  /// Whether an official score version exists, whether or not a lock
  /// presents the row as locked. A pending submission is not official.
  bool get isOfficial => slot?.officialScore != null;

  /// Whether the contest accepted this row's score on its own and no director
  /// has decided it since: the score is official, its origin is automatic, and
  /// review is not closed for it. The director can confirm it.
  bool get isAutomaticUnconfirmed {
    final official = slot?.officialScore;
    return official != null &&
        official.selectionOrigin == SelectionOrigin.automatic &&
        !slot!.placeholder.isReviewClosed(official);
  }

  /// This row with a new saved [slot], after a save.
  ScoringRow withSlot(ScoreSlot slot) => ScoringRow(
    assignment: assignment,
    pilot: pilot,
    slot: slot,
    team: team,
    result: result,
    link: link,
    locked: locked,
    retired: retired,
  );
}

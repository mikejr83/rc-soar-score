import 'round_task.dart';

/// One score the pilot sends for a round.
class ScoreSubmission {
  const ScoreSubmission({
    required this.contestId,
    required this.pilotId,
    required this.round,
    required this.matrixRevision,
    required this.clientMutationId,
    required this.components,
    this.flight = 1,
    this.taskCode,
  });

  final String contestId;
  final String pilotId;
  final int round;

  /// The draw revision the entry form was loaded with. The server refuses the
  /// score when the draw changed since.
  final int matrixRevision;

  /// Names this attempt. Sending the same id again never creates a second
  /// score, so a retry after a timeout is safe.
  final String clientMutationId;

  /// The discipline's score components, such as `time_flown` and `landing`.
  final Map<String, Object?> components;

  /// The flight of the round the score is for: 1 for the original, higher for
  /// a re-flight.
  final int flight;

  /// The task the times were entered for; null for a round without one. A
  /// score waiting to be sent keeps it.
  final String? taskCode;
}

/// What the server stored for a flight, in its own numbers, for the
/// read-only card. Every number is the server's calculation.
class ScoreDetails {
  const ScoreDetails({
    this.official = false,
    this.rawScore,
    this.roundScore,
    this.rawValue,
    this.roundValue,
    this.cumulativePenalty,
    this.enteredBy,
    this.enteredAt,
    this.attempts,
  });

  /// True once the contest director has made the score official. Until then
  /// it is the server's calculation and can still change.
  final bool official;
  final String? rawScore;
  final String? roundScore;

  /// The same scores as numbers, for a form that shows them with the decimals
  /// the contest is set to.
  final num? rawValue;
  final num? roundValue;
  final String? cumulativePenalty;
  final String? enteredBy;

  /// When the score was entered; null when the server did not say.
  final DateTime? enteredAt;

  /// The flown attempts of a score with a task; null otherwise.
  final List<AttemptResult>? attempts;
}

/// What the server answered to a [ScoreSubmission].
sealed class SubmitResult {
  const SubmitResult();
}

/// The score is stored. [flightScore] is the server's own calculation.
class ScoreAccepted extends SubmitResult {
  const ScoreAccepted({this.flightScore, this.nextRound, this.details});

  final String? flightScore;
  final ScoreDetails? details;
  final int? nextRound;
}

/// The flight already had a score, from an earlier send or someone else. The
/// stored one stands; [flightScore] is its calculated value.
class ScoreAlreadySubmitted extends SubmitResult {
  const ScoreAlreadySubmitted({this.flightScore, this.details});

  final String? flightScore;
  final ScoreDetails? details;
}

/// The server refused the score. Nothing was stored. [code] is one of
/// `ParticipantErrorCodes`; [fields] names the form fields at fault.
class ScoreRejected extends SubmitResult {
  const ScoreRejected({
    required this.code,
    required this.message,
    this.fields = const [],
    this.currentTask,
  });

  final String code;
  final String message;
  final List<String> fields;

  /// With `task_changed`: the task the round has now.
  final RoundTask? currentTask;
}

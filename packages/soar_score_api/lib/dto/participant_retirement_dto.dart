import 'package:json_annotation/json_annotation.dart';

import 'participant_submit_dto.dart';

part 'participant_retirement_dto.g.dart';

/// Body of `POST /api/v1/self-scoring/retirement`.
///
/// The client names no round: the server computes it (rule R, the round
/// after the pilot's last entry, round 1 when there is none) inside the
/// contest score gate. Repeating the request, with the same or another id,
/// answers the stored retirement and changes nothing.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class RetireParticipantRequest {
  const RetireParticipantRequest({required this.clientMutationId});

  factory RetireParticipantRequest.fromJson(Map<String, dynamic> json) =>
      _$RetireParticipantRequestFromJson(json);

  final String clientMutationId;

  Map<String, dynamic> toJson() => _$RetireParticipantRequestToJson(this);
}

/// Error codes of the retirement routes, beside the shared ones of
/// `ParticipantErrorCodes`. Wire values of `ApiErrorDto.code`.
abstract final class ParticipantRetirementCodes {
  /// The contest is complete or locked, or the director has not opened
  /// participant scoring: the shared `ParticipantErrorCodes.scoringClosed`.
  static const scoringClosed = ParticipantErrorCodes.scoringClosed;

  /// The contest is not taking scores (not drawn yet).
  static const scoringNotAvailable = 'scoring_not_available';

  /// Every round has an entry, so there is no round left to retire from.
  static const noRoundsLeft = 'no_rounds_left';
}

/// The retirement of the pilot of the session: the answer to
/// `GET /api/v1/self-scoring/retirement` (what retiring would do, nothing is
/// written) and to `POST` (what it did).
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
class ParticipantRetirementDto {
  const ParticipantRetirementDto({
    required this.retirementRound,
    required this.retired,
    required this.changed,
    required this.roundCount,
    this.lastEntryRound,
    this.unavailable,
    this.recalculationWarning,
  });

  factory ParticipantRetirementDto.fromJson(Map<String, dynamic> json) =>
      _$ParticipantRetirementDtoFromJson(json);

  /// The round the retirement starts at: the stored one when [retired], else
  /// the one retiring now would store. Rounds before it keep every entry;
  /// rounds from it on are retired and count as 0.
  final int retirementRound;

  /// The pilot is retired (before this request for a preview).
  final bool retired;

  /// This request retired the pilot. False for a preview and for a repeat.
  final bool changed;

  /// The round of the pilot's last official or waiting entry; null when the
  /// pilot has none.
  final int? lastEntryRound;

  /// The number of rounds in the contest.
  final int roundCount;

  /// Why the pilot cannot retire now, a [ParticipantRetirementCodes] value;
  /// null when they can (or already are retired). Only a preview carries it;
  /// the `POST` refuses with the code as a 409 instead.
  final String? unavailable;

  /// Set when the retirement is stored but the results recalculation after it
  /// failed, so the results read as stale until the next one succeeds.
  final String? recalculationWarning;

  Map<String, dynamic> toJson() => _$ParticipantRetirementDtoToJson(this);
}

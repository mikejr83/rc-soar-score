import 'package:json_annotation/json_annotation.dart';
import 'package:soar_score_core/soar_score_core.dart';

part 'submission_review_dto.g.dart';

/// One pilot submission that is still waiting for the director (#1128).
///
/// [actorName] is who entered it (the pilot for their own entry, a helper
/// later); [subjectName] is the pilot it is for. [enteredAt] is server time.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
@IdConverter()
@UtcTimestampConverter()
class WaitingSubmissionDto {
  const WaitingSubmissionDto({
    required this.attemptId,
    required this.assignmentId,
    required this.roundId,
    required this.round,
    required this.group,
    required this.subjectParticipationId,
    required this.subjectName,
    required this.state,
    required this.authority,
    required this.actorId,
    required this.enteredAt,
    required this.components,
    this.actorParticipationId,
    this.actorName,
    this.sourceDevice,
    this.invitationId,
  });

  factory WaitingSubmissionDto.from(WaitingSubmission s) =>
      WaitingSubmissionDto(
        attemptId: s.attemptId,
        assignmentId: s.assignmentId,
        roundId: s.roundId,
        round: s.round,
        group: s.group,
        subjectParticipationId: s.subjectParticipationId,
        subjectName: s.subjectName,
        state: s.state,
        authority: s.authority,
        actorId: s.actorId,
        actorParticipationId: s.actorParticipationId,
        actorName: s.actorName,
        enteredAt: s.enteredAt,
        components: s.components,
        sourceDevice: s.sourceDevice,
        invitationId: s.invitationId,
      );

  factory WaitingSubmissionDto.fromJson(Map<String, dynamic> json) =>
      _$WaitingSubmissionDtoFromJson(json);

  final Id attemptId;
  final Id assignmentId;
  final Id roundId;
  final int round;
  final int group;
  final Id subjectParticipationId;
  final String subjectName;
  final ScorePlaceholderState state;
  final Authority authority;
  final Id actorId;
  final Id? actorParticipationId;
  final String? actorName;
  final DateTime enteredAt;
  final Map<String, Object?> components;
  final String? sourceDevice;

  /// The opaque id of the invitation the entry came through, or `null` for an
  /// entry made without one. Never a credential.
  final Id? invitationId;

  Map<String, dynamic> toJson() => _$WaitingSubmissionDtoToJson(this);
}

/// Answer of `GET /api/v1/contests/{id}/submissions/waiting`.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
  explicitToJson: true,
)
@IdConverter()
class WaitingSubmissionsDto {
  const WaitingSubmissionsDto({
    required this.contestId,
    required this.submissions,
  });

  factory WaitingSubmissionsDto.fromJson(Map<String, dynamic> json) =>
      _$WaitingSubmissionsDtoFromJson(json);

  final Id contestId;
  final List<WaitingSubmissionDto> submissions;

  Map<String, dynamic> toJson() => _$WaitingSubmissionsDtoToJson(this);
}

/// One side of a kept submission record: the value, who made it, and when.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
)
@IdConverter()
@UtcTimestampConverter()
class SubmissionConflictSideDto {
  const SubmissionConflictSideDto({
    this.authority,
    this.actorId,
    this.actorParticipationId,
    this.actorName,
    this.at,
    this.sourceDevice,
    this.components,
    this.scoreRevision,
  });

  factory SubmissionConflictSideDto.from(SubmissionConflictSide s) =>
      SubmissionConflictSideDto(
        authority: s.authority,
        actorId: s.actorId,
        actorParticipationId: s.actorParticipationId,
        actorName: s.actorName,
        at: s.at,
        sourceDevice: s.sourceDevice,
        components: s.components,
        scoreRevision: s.scoreRevision,
      );

  factory SubmissionConflictSideDto.fromJson(Map<String, dynamic> json) =>
      _$SubmissionConflictSideDtoFromJson(json);

  final Authority? authority;
  final Id? actorId;
  final Id? actorParticipationId;
  final String? actorName;
  final DateTime? at;
  final String? sourceDevice;
  final Map<String, Object?>? components;
  final int? scoreRevision;

  Map<String, dynamic> toJson() => _$SubmissionConflictSideDtoToJson(this);
}

/// A participant's submission that lost to the director's official score and
/// was kept (a silent conflict record), with both values.
///
/// [acknowledgedAt] is null while it waits for the director's review.
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
  explicitToJson: true,
)
@IdConverter()
@UtcTimestampConverter()
class SubmissionConflictDto {
  const SubmissionConflictDto({
    required this.id,
    required this.reasonCode,
    required this.createdAt,
    required this.accepted,
    required this.competing,
    this.assignmentId,
    this.roundId,
    this.round,
    this.group,
    this.participationId,
    this.pilotName,
    this.acknowledgedAt,
    this.acknowledgedBy,
  });

  factory SubmissionConflictDto.from(SubmissionConflict c) =>
      SubmissionConflictDto(
        id: c.record.id,
        reasonCode: c.record.reasonCode,
        createdAt: c.record.createdAt,
        accepted: SubmissionConflictSideDto.from(c.accepted),
        competing: SubmissionConflictSideDto.from(c.competing),
        assignmentId: c.assignmentId,
        roundId: c.roundId,
        round: c.round,
        group: c.group,
        participationId: c.participationId,
        pilotName: c.pilotName,
        acknowledgedAt: c.record.acknowledgedAt,
        acknowledgedBy: c.record.acknowledgedBy,
      );

  factory SubmissionConflictDto.fromJson(Map<String, dynamic> json) =>
      _$SubmissionConflictDtoFromJson(json);

  final Id id;
  final String reasonCode;
  final DateTime createdAt;

  /// The director's value, which stands.
  final SubmissionConflictSideDto accepted;

  /// The participant's value, kept and never applied.
  final SubmissionConflictSideDto competing;
  final Id? assignmentId;
  final Id? roundId;
  final int? round;
  final int? group;
  final Id? participationId;
  final String? pilotName;
  final DateTime? acknowledgedAt;
  final Id? acknowledgedBy;

  Map<String, dynamic> toJson() => _$SubmissionConflictDtoToJson(this);
}

/// Answer of `GET /api/v1/contests/{id}/submissions/conflicts` and
/// `POST .../conflicts/{conflictId}/acknowledge` (one [SubmissionConflictDto]).
@JsonSerializable(
  checked: true,
  fieldRename: FieldRename.snake,
  includeIfNull: true,
  explicitToJson: true,
)
@IdConverter()
class SubmissionConflictsDto {
  const SubmissionConflictsDto({
    required this.contestId,
    required this.conflicts,
  });

  factory SubmissionConflictsDto.fromJson(Map<String, dynamic> json) =>
      _$SubmissionConflictsDtoFromJson(json);

  final Id contestId;
  final List<SubmissionConflictDto> conflicts;

  Map<String, dynamic> toJson() => _$SubmissionConflictsDtoToJson(this);
}

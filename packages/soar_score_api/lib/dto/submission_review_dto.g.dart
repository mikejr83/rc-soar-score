// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'submission_review_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WaitingSubmissionDto _$WaitingSubmissionDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'WaitingSubmissionDto',
  json,
  ($checkedConvert) {
    final val = WaitingSubmissionDto(
      attemptId: $checkedConvert(
        'attempt_id',
        (v) => const IdConverter().fromJson(v as String),
      ),
      assignmentId: $checkedConvert(
        'assignment_id',
        (v) => const IdConverter().fromJson(v as String),
      ),
      roundId: $checkedConvert(
        'round_id',
        (v) => const IdConverter().fromJson(v as String),
      ),
      round: $checkedConvert('round', (v) => (v as num).toInt()),
      group: $checkedConvert('group', (v) => (v as num).toInt()),
      subjectParticipationId: $checkedConvert(
        'subject_participation_id',
        (v) => const IdConverter().fromJson(v as String),
      ),
      subjectName: $checkedConvert('subject_name', (v) => v as String),
      state: $checkedConvert(
        'state',
        (v) => $enumDecode(_$ScorePlaceholderStateEnumMap, v),
      ),
      authority: $checkedConvert(
        'authority',
        (v) => $enumDecode(_$AuthorityEnumMap, v),
      ),
      actorId: $checkedConvert(
        'actor_id',
        (v) => const IdConverter().fromJson(v as String),
      ),
      enteredAt: $checkedConvert(
        'entered_at',
        (v) => const UtcTimestampConverter().fromJson(v as String),
      ),
      components: $checkedConvert(
        'components',
        (v) => v as Map<String, dynamic>,
      ),
      actorParticipationId: $checkedConvert(
        'actor_participation_id',
        (v) => _$JsonConverterFromJson<String, Id>(
          v,
          const IdConverter().fromJson,
        ),
      ),
      actorName: $checkedConvert('actor_name', (v) => v as String?),
      sourceDevice: $checkedConvert('source_device', (v) => v as String?),
      invitationId: $checkedConvert(
        'invitation_id',
        (v) => _$JsonConverterFromJson<String, Id>(
          v,
          const IdConverter().fromJson,
        ),
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'attemptId': 'attempt_id',
    'assignmentId': 'assignment_id',
    'roundId': 'round_id',
    'subjectParticipationId': 'subject_participation_id',
    'subjectName': 'subject_name',
    'actorId': 'actor_id',
    'enteredAt': 'entered_at',
    'actorParticipationId': 'actor_participation_id',
    'actorName': 'actor_name',
    'sourceDevice': 'source_device',
    'invitationId': 'invitation_id',
  },
);

Map<String, dynamic> _$WaitingSubmissionDtoToJson(
  WaitingSubmissionDto instance,
) => <String, dynamic>{
  'attempt_id': const IdConverter().toJson(instance.attemptId),
  'assignment_id': const IdConverter().toJson(instance.assignmentId),
  'round_id': const IdConverter().toJson(instance.roundId),
  'round': instance.round,
  'group': instance.group,
  'subject_participation_id': const IdConverter().toJson(
    instance.subjectParticipationId,
  ),
  'subject_name': instance.subjectName,
  'state': _$ScorePlaceholderStateEnumMap[instance.state]!,
  'authority': _$AuthorityEnumMap[instance.authority]!,
  'actor_id': const IdConverter().toJson(instance.actorId),
  'actor_participation_id': _$JsonConverterToJson<String, Id>(
    instance.actorParticipationId,
    const IdConverter().toJson,
  ),
  'actor_name': instance.actorName,
  'entered_at': const UtcTimestampConverter().toJson(instance.enteredAt),
  'components': instance.components,
  'source_device': instance.sourceDevice,
  'invitation_id': _$JsonConverterToJson<String, Id>(
    instance.invitationId,
    const IdConverter().toJson,
  ),
};

const _$ScorePlaceholderStateEnumMap = {
  ScorePlaceholderState.notEntered: 'NotEntered',
  ScorePlaceholderState.submitted: 'Submitted',
  ScorePlaceholderState.inReview: 'InReview',
  ScorePlaceholderState.official: 'Official',
};

const _$AuthorityEnumMap = {
  Authority.director: 'Director',
  Authority.participant: 'Participant',
  Authority.helper: 'Helper',
  Authority.system: 'System',
  Authority.administrator: 'Administrator',
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);

WaitingSubmissionsDto _$WaitingSubmissionsDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('WaitingSubmissionsDto', json, ($checkedConvert) {
  final val = WaitingSubmissionsDto(
    contestId: $checkedConvert(
      'contest_id',
      (v) => const IdConverter().fromJson(v as String),
    ),
    submissions: $checkedConvert(
      'submissions',
      (v) => (v as List<dynamic>)
          .map((e) => WaitingSubmissionDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
}, fieldKeyMap: const {'contestId': 'contest_id'});

Map<String, dynamic> _$WaitingSubmissionsDtoToJson(
  WaitingSubmissionsDto instance,
) => <String, dynamic>{
  'contest_id': const IdConverter().toJson(instance.contestId),
  'submissions': instance.submissions.map((e) => e.toJson()).toList(),
};

SubmissionConflictSideDto _$SubmissionConflictSideDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'SubmissionConflictSideDto',
  json,
  ($checkedConvert) {
    final val = SubmissionConflictSideDto(
      authority: $checkedConvert(
        'authority',
        (v) => $enumDecodeNullable(_$AuthorityEnumMap, v),
      ),
      actorId: $checkedConvert(
        'actor_id',
        (v) => _$JsonConverterFromJson<String, Id>(
          v,
          const IdConverter().fromJson,
        ),
      ),
      actorParticipationId: $checkedConvert(
        'actor_participation_id',
        (v) => _$JsonConverterFromJson<String, Id>(
          v,
          const IdConverter().fromJson,
        ),
      ),
      actorName: $checkedConvert('actor_name', (v) => v as String?),
      at: $checkedConvert(
        'at',
        (v) => _$JsonConverterFromJson<String, DateTime>(
          v,
          const UtcTimestampConverter().fromJson,
        ),
      ),
      sourceDevice: $checkedConvert('source_device', (v) => v as String?),
      components: $checkedConvert(
        'components',
        (v) => v as Map<String, dynamic>?,
      ),
      scoreRevision: $checkedConvert(
        'score_revision',
        (v) => (v as num?)?.toInt(),
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'actorId': 'actor_id',
    'actorParticipationId': 'actor_participation_id',
    'actorName': 'actor_name',
    'sourceDevice': 'source_device',
    'scoreRevision': 'score_revision',
  },
);

Map<String, dynamic> _$SubmissionConflictSideDtoToJson(
  SubmissionConflictSideDto instance,
) => <String, dynamic>{
  'authority': _$AuthorityEnumMap[instance.authority],
  'actor_id': _$JsonConverterToJson<String, Id>(
    instance.actorId,
    const IdConverter().toJson,
  ),
  'actor_participation_id': _$JsonConverterToJson<String, Id>(
    instance.actorParticipationId,
    const IdConverter().toJson,
  ),
  'actor_name': instance.actorName,
  'at': _$JsonConverterToJson<String, DateTime>(
    instance.at,
    const UtcTimestampConverter().toJson,
  ),
  'source_device': instance.sourceDevice,
  'components': instance.components,
  'score_revision': instance.scoreRevision,
};

SubmissionConflictDto _$SubmissionConflictDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'SubmissionConflictDto',
  json,
  ($checkedConvert) {
    final val = SubmissionConflictDto(
      id: $checkedConvert(
        'id',
        (v) => const IdConverter().fromJson(v as String),
      ),
      reasonCode: $checkedConvert('reason_code', (v) => v as String),
      createdAt: $checkedConvert(
        'created_at',
        (v) => const UtcTimestampConverter().fromJson(v as String),
      ),
      accepted: $checkedConvert(
        'accepted',
        (v) => SubmissionConflictSideDto.fromJson(v as Map<String, dynamic>),
      ),
      competing: $checkedConvert(
        'competing',
        (v) => SubmissionConflictSideDto.fromJson(v as Map<String, dynamic>),
      ),
      assignmentId: $checkedConvert(
        'assignment_id',
        (v) => _$JsonConverterFromJson<String, Id>(
          v,
          const IdConverter().fromJson,
        ),
      ),
      roundId: $checkedConvert(
        'round_id',
        (v) => _$JsonConverterFromJson<String, Id>(
          v,
          const IdConverter().fromJson,
        ),
      ),
      round: $checkedConvert('round', (v) => (v as num?)?.toInt()),
      group: $checkedConvert('group', (v) => (v as num?)?.toInt()),
      participationId: $checkedConvert(
        'participation_id',
        (v) => _$JsonConverterFromJson<String, Id>(
          v,
          const IdConverter().fromJson,
        ),
      ),
      pilotName: $checkedConvert('pilot_name', (v) => v as String?),
      acknowledgedAt: $checkedConvert(
        'acknowledged_at',
        (v) => _$JsonConverterFromJson<String, DateTime>(
          v,
          const UtcTimestampConverter().fromJson,
        ),
      ),
      acknowledgedBy: $checkedConvert(
        'acknowledged_by',
        (v) => _$JsonConverterFromJson<String, Id>(
          v,
          const IdConverter().fromJson,
        ),
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'reasonCode': 'reason_code',
    'createdAt': 'created_at',
    'assignmentId': 'assignment_id',
    'roundId': 'round_id',
    'participationId': 'participation_id',
    'pilotName': 'pilot_name',
    'acknowledgedAt': 'acknowledged_at',
    'acknowledgedBy': 'acknowledged_by',
  },
);

Map<String, dynamic> _$SubmissionConflictDtoToJson(
  SubmissionConflictDto instance,
) => <String, dynamic>{
  'id': const IdConverter().toJson(instance.id),
  'reason_code': instance.reasonCode,
  'created_at': const UtcTimestampConverter().toJson(instance.createdAt),
  'accepted': instance.accepted.toJson(),
  'competing': instance.competing.toJson(),
  'assignment_id': _$JsonConverterToJson<String, Id>(
    instance.assignmentId,
    const IdConverter().toJson,
  ),
  'round_id': _$JsonConverterToJson<String, Id>(
    instance.roundId,
    const IdConverter().toJson,
  ),
  'round': instance.round,
  'group': instance.group,
  'participation_id': _$JsonConverterToJson<String, Id>(
    instance.participationId,
    const IdConverter().toJson,
  ),
  'pilot_name': instance.pilotName,
  'acknowledged_at': _$JsonConverterToJson<String, DateTime>(
    instance.acknowledgedAt,
    const UtcTimestampConverter().toJson,
  ),
  'acknowledged_by': _$JsonConverterToJson<String, Id>(
    instance.acknowledgedBy,
    const IdConverter().toJson,
  ),
};

SubmissionConflictsDto _$SubmissionConflictsDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SubmissionConflictsDto', json, ($checkedConvert) {
  final val = SubmissionConflictsDto(
    contestId: $checkedConvert(
      'contest_id',
      (v) => const IdConverter().fromJson(v as String),
    ),
    conflicts: $checkedConvert(
      'conflicts',
      (v) => (v as List<dynamic>)
          .map((e) => SubmissionConflictDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
}, fieldKeyMap: const {'contestId': 'contest_id'});

Map<String, dynamic> _$SubmissionConflictsDtoToJson(
  SubmissionConflictsDto instance,
) => <String, dynamic>{
  'contest_id': const IdConverter().toJson(instance.contestId),
  'conflicts': instance.conflicts.map((e) => e.toJson()).toList(),
};

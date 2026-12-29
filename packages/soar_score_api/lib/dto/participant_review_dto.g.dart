// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'participant_review_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RequestParticipantReviewRequest _$RequestParticipantReviewRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'RequestParticipantReviewRequest',
  json,
  ($checkedConvert) {
    final val = RequestParticipantReviewRequest(
      clientMutationId: $checkedConvert(
        'client_mutation_id',
        (v) => v as String,
      ),
      baseScoreRevision: $checkedConvert(
        'base_score_revision',
        (v) => (v as num).toInt(),
      ),
      components: $checkedConvert(
        'components',
        (v) => v as Map<String, dynamic>,
      ),
      message: $checkedConvert('message', (v) => v as String?),
      flight: $checkedConvert('flight', (v) => (v as num?)?.toInt()),
    );
    return val;
  },
  fieldKeyMap: const {
    'clientMutationId': 'client_mutation_id',
    'baseScoreRevision': 'base_score_revision',
  },
);

Map<String, dynamic> _$RequestParticipantReviewRequestToJson(
  RequestParticipantReviewRequest instance,
) => <String, dynamic>{
  'client_mutation_id': instance.clientMutationId,
  'base_score_revision': instance.baseScoreRevision,
  'components': instance.components,
  'message': instance.message,
  'flight': instance.flight,
};

ParticipantReviewRequestDto _$ParticipantReviewRequestDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'ParticipantReviewRequestDto',
  json,
  ($checkedConvert) {
    final val = ParticipantReviewRequestDto(
      id: $checkedConvert('id', (v) => v as String),
      status: $checkedConvert(
        'status',
        (v) => $enumDecode(_$ParticipantReviewStatusEnumMap, v),
      ),
      components: $checkedConvert(
        'components',
        (v) => v as Map<String, dynamic>,
      ),
      baseScoreRevision: $checkedConvert(
        'base_score_revision',
        (v) => (v as num).toInt(),
      ),
      requestedBy: $checkedConvert('requested_by', (v) => v as String),
      requestedAt: $checkedConvert(
        'requested_at',
        (v) => DateTime.parse(v as String),
      ),
      message: $checkedConvert('message', (v) => v as String?),
      decidedAt: $checkedConvert(
        'decided_at',
        (v) => v == null ? null : DateTime.parse(v as String),
      ),
      decisionMessage: $checkedConvert('decision_message', (v) => v as String?),
    );
    return val;
  },
  fieldKeyMap: const {
    'baseScoreRevision': 'base_score_revision',
    'requestedBy': 'requested_by',
    'requestedAt': 'requested_at',
    'decidedAt': 'decided_at',
    'decisionMessage': 'decision_message',
  },
);

Map<String, dynamic> _$ParticipantReviewRequestDtoToJson(
  ParticipantReviewRequestDto instance,
) => <String, dynamic>{
  'id': instance.id,
  'status': _$ParticipantReviewStatusEnumMap[instance.status]!,
  'components': instance.components,
  'message': instance.message,
  'base_score_revision': instance.baseScoreRevision,
  'requested_by': instance.requestedBy,
  'requested_at': instance.requestedAt.toIso8601String(),
  'decided_at': instance.decidedAt?.toIso8601String(),
  'decision_message': instance.decisionMessage,
};

const _$ParticipantReviewStatusEnumMap = {
  ParticipantReviewStatus.submitted: 'submitted',
  ParticipantReviewStatus.underReview: 'under_review',
  ParticipantReviewStatus.approved: 'approved',
  ParticipantReviewStatus.rejected: 'rejected',
  ParticipantReviewStatus.superseded: 'superseded',
};

RequestParticipantReviewResponse _$RequestParticipantReviewResponseFromJson(
  Map<String, dynamic> json,
) =>
    $checkedCreate('RequestParticipantReviewResponse', json, ($checkedConvert) {
      final val = RequestParticipantReviewResponse(
        review: $checkedConvert(
          'review',
          (v) =>
              ParticipantReviewRequestDto.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$RequestParticipantReviewResponseToJson(
  RequestParticipantReviewResponse instance,
) => <String, dynamic>{'review': instance.review};

ParticipantReviewDto _$ParticipantReviewDtoFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'ParticipantReviewDto',
  json,
  ($checkedConvert) {
    final val = ParticipantReviewDto(
      round: $checkedConvert('round', (v) => (v as num).toInt()),
      scoreRevision: $checkedConvert(
        'score_revision',
        (v) => (v as num).toInt(),
      ),
      components: $checkedConvert(
        'components',
        (v) => v as Map<String, dynamic>,
      ),
      available: $checkedConvert('available', (v) => v as bool),
      unavailableCode: $checkedConvert('unavailable_code', (v) => v as String?),
      locked: $checkedConvert('locked', (v) => v as bool? ?? false),
      review: $checkedConvert(
        'review',
        (v) => v == null
            ? null
            : ParticipantReviewRequestDto.fromJson(v as Map<String, dynamic>),
      ),
      task: $checkedConvert(
        'task',
        (v) => v == null
            ? null
            : ParticipantTaskDto.fromJson(v as Map<String, dynamic>),
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'scoreRevision': 'score_revision',
    'unavailableCode': 'unavailable_code',
  },
);

Map<String, dynamic> _$ParticipantReviewDtoToJson(
  ParticipantReviewDto instance,
) => <String, dynamic>{
  'round': instance.round,
  'score_revision': instance.scoreRevision,
  'components': instance.components,
  'available': instance.available,
  'unavailable_code': instance.unavailableCode,
  'locked': instance.locked,
  'review': instance.review,
  'task': ?instance.task,
};

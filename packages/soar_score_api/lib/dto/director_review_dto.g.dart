// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'director_review_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DirectorReviewDto _$DirectorReviewDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate(
      'DirectorReviewDto',
      json,
      ($checkedConvert) {
        final val = DirectorReviewDto(
          id: $checkedConvert(
            'id',
            (v) => const IdConverter().fromJson(v as String),
          ),
          assignmentId: $checkedConvert(
            'assignment_id',
            (v) => const IdConverter().fromJson(v as String),
          ),
          round: $checkedConvert('round', (v) => (v as num).toInt()),
          group: $checkedConvert('group', (v) => (v as num).toInt()),
          flight: $checkedConvert('flight', (v) => (v as num).toInt()),
          requestedBy: $checkedConvert('requested_by', (v) => v as String),
          requestedAt: $checkedConvert(
            'requested_at',
            (v) => const UtcTimestampConverter().fromJson(v as String),
          ),
          proposedComponents: $checkedConvert(
            'proposed_components',
            (v) => v as Map<String, dynamic>,
          ),
          currentComponents: $checkedConvert(
            'current_components',
            (v) => v as Map<String, dynamic>,
          ),
          scoreRevision: $checkedConvert(
            'score_revision',
            (v) => (v as num).toInt(),
          ),
          baseScoreRevision: $checkedConvert(
            'base_score_revision',
            (v) => (v as num).toInt(),
          ),
          stale: $checkedConvert('stale', (v) => v as bool),
          locked: $checkedConvert('locked', (v) => v as bool? ?? false),
          pilotNumber: $checkedConvert(
            'pilot_number',
            (v) => (v as num?)?.toInt(),
          ),
          message: $checkedConvert('message', (v) => v as String?),
        );
        return val;
      },
      fieldKeyMap: const {
        'assignmentId': 'assignment_id',
        'requestedBy': 'requested_by',
        'requestedAt': 'requested_at',
        'proposedComponents': 'proposed_components',
        'currentComponents': 'current_components',
        'scoreRevision': 'score_revision',
        'baseScoreRevision': 'base_score_revision',
        'pilotNumber': 'pilot_number',
      },
    );

Map<String, dynamic> _$DirectorReviewDtoToJson(
  DirectorReviewDto instance,
) => <String, dynamic>{
  'id': const IdConverter().toJson(instance.id),
  'assignment_id': const IdConverter().toJson(instance.assignmentId),
  'round': instance.round,
  'group': instance.group,
  'flight': instance.flight,
  'pilot_number': instance.pilotNumber,
  'requested_by': instance.requestedBy,
  'requested_at': const UtcTimestampConverter().toJson(instance.requestedAt),
  'message': instance.message,
  'proposed_components': instance.proposedComponents,
  'current_components': instance.currentComponents,
  'score_revision': instance.scoreRevision,
  'base_score_revision': instance.baseScoreRevision,
  'stale': instance.stale,
  'locked': instance.locked,
};

DirectorReviewsDto _$DirectorReviewsDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DirectorReviewsDto', json, ($checkedConvert) {
      final val = DirectorReviewsDto(
        contestId: $checkedConvert(
          'contest_id',
          (v) => const IdConverter().fromJson(v as String),
        ),
        reviews: $checkedConvert(
          'reviews',
          (v) => (v as List<dynamic>)
              .map((e) => DirectorReviewDto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    }, fieldKeyMap: const {'contestId': 'contest_id'});

Map<String, dynamic> _$DirectorReviewsDtoToJson(DirectorReviewsDto instance) =>
    <String, dynamic>{
      'contest_id': const IdConverter().toJson(instance.contestId),
      'reviews': instance.reviews,
    };

DecideReviewRequest _$DecideReviewRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DecideReviewRequest', json, ($checkedConvert) {
      final val = DecideReviewRequest(
        decision: $checkedConvert(
          'decision',
          (v) => $enumDecode(_$ReviewDecisionOutcomeEnumMap, v),
        ),
        message: $checkedConvert('message', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$DecideReviewRequestToJson(
  DecideReviewRequest instance,
) => <String, dynamic>{
  'decision': _$ReviewDecisionOutcomeEnumMap[instance.decision]!,
  'message': instance.message,
};

const _$ReviewDecisionOutcomeEnumMap = {
  ReviewDecisionOutcome.approve: 'approve',
  ReviewDecisionOutcome.reject: 'reject',
  ReviewDecisionOutcome.supersede: 'supersede',
};

DecideReviewResponse _$DecideReviewResponseFromJson(
  Map<String, dynamic> json,
) => $checkedCreate(
  'DecideReviewResponse',
  json,
  ($checkedConvert) {
    final val = DecideReviewResponse(
      id: $checkedConvert(
        'id',
        (v) => const IdConverter().fromJson(v as String),
      ),
      state: $checkedConvert(
        'state',
        (v) => $enumDecode(_$ReviewRequestStateEnumMap, v),
      ),
      scoreRevision: $checkedConvert(
        'score_revision',
        (v) => (v as num).toInt(),
      ),
      replayed: $checkedConvert('replayed', (v) => v as bool),
      decidedAt: $checkedConvert(
        'decided_at',
        (v) => _$JsonConverterFromJson<String, DateTime>(
          v,
          const UtcTimestampConverter().fromJson,
        ),
      ),
      decisionMessage: $checkedConvert('decision_message', (v) => v as String?),
      officialScoreId: $checkedConvert(
        'official_score_id',
        (v) => _$JsonConverterFromJson<String, Id>(
          v,
          const IdConverter().fromJson,
        ),
      ),
      publicUpdateWarning: $checkedConvert(
        'public_update_warning',
        (v) => v as String?,
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'scoreRevision': 'score_revision',
    'decidedAt': 'decided_at',
    'decisionMessage': 'decision_message',
    'officialScoreId': 'official_score_id',
    'publicUpdateWarning': 'public_update_warning',
  },
);

Map<String, dynamic> _$DecideReviewResponseToJson(
  DecideReviewResponse instance,
) => <String, dynamic>{
  'id': const IdConverter().toJson(instance.id),
  'state': _$ReviewRequestStateEnumMap[instance.state]!,
  'decided_at': _$JsonConverterToJson<String, DateTime>(
    instance.decidedAt,
    const UtcTimestampConverter().toJson,
  ),
  'decision_message': instance.decisionMessage,
  'score_revision': instance.scoreRevision,
  'official_score_id': _$JsonConverterToJson<String, Id>(
    instance.officialScoreId,
    const IdConverter().toJson,
  ),
  'replayed': instance.replayed,
  'public_update_warning': instance.publicUpdateWarning,
};

const _$ReviewRequestStateEnumMap = {
  ReviewRequestState.submitted: 'Submitted',
  ReviewRequestState.underReview: 'UnderReview',
  ReviewRequestState.approved: 'Approved',
  ReviewRequestState.rejected: 'Rejected',
  ReviewRequestState.superseded: 'Superseded',
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);

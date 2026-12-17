// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lock_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LockRequest _$LockRequestFromJson(Map<String, dynamic> json) => $checkedCreate(
  'LockRequest',
  json,
  ($checkedConvert) {
    final val = LockRequest(
      action: $checkedConvert('action', (v) => v as String),
      scope: $checkedConvert('scope', (v) => v as String),
      roundId: $checkedConvert('round_id', (v) => v as String?),
      group: $checkedConvert('group', (v) => (v as num?)?.toInt()),
      assignmentId: $checkedConvert('assignment_id', (v) => v as String?),
      reason: $checkedConvert('reason', (v) => v as String?),
      expectedRevision: $checkedConvert(
        'expected_revision',
        (v) => (v as num?)?.toInt(),
      ),
      expectedCoverage: $checkedConvert(
        'expected_coverage',
        (v) => v as String?,
      ),
      dryRun: $checkedConvert('dry_run', (v) => v as bool? ?? false),
    );
    return val;
  },
  fieldKeyMap: const {
    'roundId': 'round_id',
    'assignmentId': 'assignment_id',
    'expectedRevision': 'expected_revision',
    'expectedCoverage': 'expected_coverage',
    'dryRun': 'dry_run',
  },
);

Map<String, dynamic> _$LockRequestToJson(LockRequest instance) =>
    <String, dynamic>{
      'action': instance.action,
      'scope': instance.scope,
      'round_id': ?instance.roundId,
      'group': ?instance.group,
      'assignment_id': ?instance.assignmentId,
      'reason': ?instance.reason,
      'expected_revision': ?instance.expectedRevision,
      'expected_coverage': ?instance.expectedCoverage,
      'dry_run': instance.dryRun,
    };

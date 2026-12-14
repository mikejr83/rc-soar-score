import 'dart:convert';

import '../enums/audit_action.dart';
import '../enums/audit_outcome.dart';
import '../enums/authority.dart';
import '../enums/review_request_state.dart';
import '../models/id.dart';
import '../models/scores/review_request.dart';
import '../models/scores/score_placeholder.dart';
import '../models/sync/audit_event.dart';
import '../repositories/mutation_metadata.dart';
import '../repositories/repository.dart';

/// Closes every open review of [placeholder] as `Superseded`, with one audit
/// event each, and returns them for the caller to store in the same
/// transaction as the change that replaced the score they were made on.
///
/// [code] names why (it is the decision message and the audit event's `code`);
/// [detail] adds to the audit event's reason JSON.
Future<({List<ReviewRequest> superseded, List<AuditEvent> audits})>
supersedeOpenReviews(
  Repository repository,
  ScorePlaceholder placeholder, {
  required Id actorId,
  required MutationMetadata metadata,
  required DateTime now,
  required Id Function() newId,
  required String code,
  Map<String, Object?> detail = const {},
}) async {
  final superseded = <ReviewRequest>[];
  final audits = <AuditEvent>[];
  for (final review
      in await repository.reviewRequestRepository.listForScorePlaceholder(
        placeholder.id,
      )) {
    if (!review.isOpen) continue;
    superseded.add(
      ReviewRequest(
        id: review.id,
        contestId: review.contestId,
        scorePlaceholderId: review.scorePlaceholderId,
        proposedComponents: review.proposedComponents,
        participantMessage: review.participantMessage,
        requesterId: review.requesterId,
        requesterKind: review.requesterKind,
        invitationId: review.invitationId,
        clientMutationId: review.clientMutationId,
        baseScoreRevision: review.baseScoreRevision,
        requestedAt: review.requestedAt,
        state: ReviewRequestState.superseded,
        decisionActorId: actorId,
        decisionTime: now,
        decisionMessage: code,
        revision: review.revision,
      ),
    );
    audits.add(
      AuditEvent(
        id: newId(),
        entityType: review.entityType,
        entityId: review.id,
        contestId: placeholder.contestId,
        action: AuditAction.scoreReview,
        actorId: actorId,
        authority: Authority.director,
        installationId: metadata.sourceInstallationId,
        device: metadata.sourceDevice,
        baseRevision: review.revision,
        resultingRevision: review.revision + 1,
        serverTimestamp: now,
        clientTimestamp: metadata.clientTime,
        reason: jsonEncode({'v': 1, 'code': code, ...detail}),
        outcome: AuditOutcome.success,
      ),
    );
  }
  return (superseded: superseded, audits: audits);
}

/// Whether the stored review row [a] and the review row [b] are the same
/// supersession: both `Superseded`, for the same reason.
///
/// Who decided and when differ by clock (a director's installation and the
/// service each close a review the same move or correction replaced), and are
/// not part of the transition. Whichever the service stored stands.
bool isSameReviewSupersession(Map<String, Object?> a, Map<String, Object?> b) =>
    a['state'] == 'Superseded' &&
    b['state'] == 'Superseded' &&
    a['decision_message'] != null &&
    a['decision_message'] == b['decision_message'];

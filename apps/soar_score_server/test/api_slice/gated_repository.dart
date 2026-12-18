import 'dart:async';

import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';

/// The operations of [GatedRepository] that a test can fail or pause with
/// [GatedRepository.failOnce] and [GatedRepository.pauseOnce].
abstract final class GatedOperation {
  /// The write of a publication (projection, identity, audit; one transaction).
  static const publish = 'publish';

  /// The write of an official score with its attempt and slot (a director's
  /// entry or the approval of a review), before it is stored.
  static const recordEntry = 'recordEntry';

  /// The write of an official score that adopts a submission (promotion, the
  /// automatic acceptance pass, a rejection that makes it official).
  static const recordPromotion = 'recordPromotion';

  /// A write of a score slot.
  static const saveSlot = 'saveSlot';

  /// The lookups of the standing official score of one or more slots.
  static const currentOfficial = 'currentOfficial';

  /// The listing of the slots of a contest.
  static const listSlots = 'listSlots';

  /// The write of a contest's calculated results (flights and standings),
  /// after the calculation read its inputs.
  static const storeResults = 'storeResults';
}

/// A pause set by [GatedRepository.pauseOnce]: the code under test stops at
/// the operation until [release]; [reached] completes when it is there.
class OperationPause {
  final _reached = Completer<void>();
  final _release = Completer<void>();

  /// Completes when the operation has been reached and is held.
  Future<void> get reached => _reached.future;

  /// Lets the held operation go on.
  void release() {
    if (!_release.isCompleted) _release.complete();
  }
}

/// A [Repository] whose invitation redemptions and link claims can be paused
/// by a test, to place two requests exactly where a race would.
///
/// Everything else is the real database. [afterRedeem] runs after a
/// conditional redemption has been written; [beforeRedeem] runs before one is
/// written (with the account whose link it needs, if any); [beforeClaim] runs before a
/// guest claim is written and [afterClaim] after it was; [beforeRelease]
/// runs before a link is ended and its invitations released.
class GatedRepository extends Repository {
  GatedRepository(super.db);

  Future<void> Function(core.Id newRedeemer, bool applied)? afterRedeem;
  Future<void> Function(core.Id newRedeemer, bool needsLink)? beforeRedeem;
  Future<void> Function()? beforeClaim;
  Future<void> Function()? afterClaim;
  Future<void> Function()? beforeRelease;

  /// Runs before a regeneration's conditional replacement is written.
  Future<void> Function()? beforeReplace;

  final _once = <String, Future<void> Function()>{};

  /// Makes the next [operation] (a [GatedOperation]) throw [error] instead
  /// of running, once: the request that reaches it fails, the next one does
  /// not.
  void failOnce(String operation, [Object? error]) {
    _once[operation] = () async =>
        throw error ?? StateError('injected failure at $operation');
  }

  /// Holds the next [operation] (a [GatedOperation]) until the returned
  /// pause is released, once, so a test can run another request in between.
  OperationPause pauseOnce(String operation) {
    final pause = OperationPause();
    _once[operation] = () async {
      pause._reached.complete();
      await pause._release.future;
    };
    return pause;
  }

  /// Runs the one-shot hook of [operation], if a test set one.
  Future<void> hit(String operation) async {
    final hook = _once.remove(operation);
    if (hook != null) await hook();
  }

  late final _official = _GatedOfficialScores(
    super.officialScoreRepository,
    this,
  );
  late final _slots = _GatedSlots(super.scorePlaceholderRepository, this);
  late final _publisher = _GatedPublisher(super.publicationPublisher, this);
  late final _results = _GatedResults(super.resultsRepository, this);

  @override
  core.OfficialScoreRepository get officialScoreRepository => _official;

  @override
  core.ScorePlaceholderRepository get scorePlaceholderRepository => _slots;

  @override
  core.PublicationPublisher get publicationPublisher => _publisher;

  @override
  core.ResultsRepository get resultsRepository => _results;

  late final _invitations = _GatedInvitations(super.invitationRepository, this);
  late final _links = _GatedLinks(super.participantAccountLinkRepository, this);

  @override
  core.InvitationRepository get invitationRepository => _invitations;

  @override
  core.ParticipantAccountLinkRepository get participantAccountLinkRepository =>
      _links;
}

class _GatedInvitations implements core.InvitationRepository {
  _GatedInvitations(this._real, this._gate);

  final core.InvitationRepository _real;
  final GatedRepository _gate;

  @override
  Future<bool> redeem(
    core.Id invitationId, {
    required core.Id? expectedRedeemer,
    required core.Id newRedeemer,
    required DateTime usedAt,
    ({core.Id profileId, core.Id accountId})? requireConfirmedLinkOf,
  }) async {
    await _gate.beforeRedeem?.call(newRedeemer, requireConfirmedLinkOf != null);
    final applied = await _real.redeem(
      invitationId,
      expectedRedeemer: expectedRedeemer,
      newRedeemer: newRedeemer,
      usedAt: usedAt,
      requireConfirmedLinkOf: requireConfirmedLinkOf,
    );
    await _gate.afterRedeem?.call(newRedeemer, applied);
    return applied;
  }

  @override
  Future<core.Invitation?> findById(core.Id id) => _real.findById(id);

  @override
  Future<core.Id?> findIdByDeliveryMessageId(String messageId) =>
      _real.findIdByDeliveryMessageId(messageId);

  @override
  Future<List<core.Id>> listIdsWithSendingEmail() =>
      _real.listIdsWithSendingEmail();

  @override
  Future<List<Map<String, Object?>>?> updateDeliveryOutcomes(
    core.Id invitationId,
    List<Map<String, Object?>>? Function(List<Map<String, Object?>> current)
    change, {
    core.AuditEvent? audit,
  }) => _real.updateDeliveryOutcomes(invitationId, change, audit: audit);

  @override
  Future<core.Invitation?> findByClientMutationId({
    required core.Id contestId,
    required String clientMutationId,
  }) => _real.findByClientMutationId(
    contestId: contestId,
    clientMutationId: clientMutationId,
  );

  @override
  Future<core.Invitation?> findByProtectedCredential(String credential) =>
      _real.findByProtectedCredential(credential);

  @override
  Future<List<core.Invitation>> listForParticipation(
    core.Id contestParticipationId,
  ) => _real.listForParticipation(contestParticipationId);

  @override
  Future<List<core.Invitation>> listForParticipations(
    Iterable<core.Id> contestParticipationIds,
  ) => _real.listForParticipations(contestParticipationIds);

  @override
  Future<core.Invitation?> findActiveForParticipation(
    core.Id contestParticipationId,
  ) => _real.findActiveForParticipation(contestParticipationId);

  @override
  Future<List<core.Invitation>> listForContest(core.Id contestId) =>
      _real.listForContest(contestId);

  @override
  Future<Map<core.Id, DateTime>> latestIssuedAtForContests(
    Iterable<core.Id> contestIds,
  ) => _real.latestIssuedAtForContests(contestIds);

  @override
  Future<core.Invitation> save(core.Invitation invitation) =>
      _real.save(invitation);

  @override
  Future<void> saveIssued(
    List<core.Invitation> invitations,
    List<core.AuditEvent> audits,
  ) => _real.saveIssued(invitations, audits);

  @override
  Future<bool> replaceActive(
    core.Id replacedId, {
    required DateTime endedAt,
    required core.Invitation replacement,
    required core.AuditEvent audit,
  }) async {
    await _gate.beforeReplace?.call();
    return _real.replaceActive(
      replacedId,
      endedAt: endedAt,
      replacement: replacement,
      audit: audit,
    );
  }
}

class _GatedLinks implements core.ParticipantAccountLinkRepository {
  _GatedLinks(this._real, this._gate);

  final core.ParticipantAccountLinkRepository _real;
  final GatedRepository _gate;

  Future<T> _claiming<T>(Future<T> Function() claim) async {
    await _gate.beforeClaim?.call();
    final result = await claim();
    await _gate.afterClaim?.call();
    return result;
  }

  @override
  Future<bool> claimGuests(
    core.ParticipantAccountLink link, {
    required Iterable<core.Id> guestAccountIds,
  }) => _claiming(
    () => _real.claimGuests(link, guestAccountIds: guestAccountIds),
  );

  @override
  Future<core.ParticipantAccountLink> saveClaimingGuests(
    core.ParticipantAccountLink link, {
    required Iterable<core.Id> guestAccountIds,
    core.Id? requireActiveInvitation,
  }) => _claiming(
    () => _real.saveClaimingGuests(
      link,
      guestAccountIds: guestAccountIds,
      requireActiveInvitation: requireActiveInvitation,
    ),
  );

  @override
  Future<core.ParticipantAccountLink?> findById(core.Id id) =>
      _real.findById(id);

  @override
  Future<core.ParticipantAccountLink?> find({
    required core.Id participantProfileId,
    required core.Id accountId,
  }) => _real.find(
    participantProfileId: participantProfileId,
    accountId: accountId,
  );

  @override
  Future<core.ParticipantAccountLink?> findConfirmedForProfile(
    core.Id participantProfileId,
  ) => _real.findConfirmedForProfile(participantProfileId);

  @override
  Future<List<core.ParticipantAccountLink>> listForProfile(
    core.Id participantProfileId,
  ) => _real.listForProfile(participantProfileId);

  @override
  Future<List<core.ParticipantAccountLink>> listForAccount(core.Id accountId) =>
      _real.listForAccount(accountId);

  @override
  Future<List<core.ParticipantAccountLink>> listForProfiles(
    Iterable<core.Id> participantProfileIds,
  ) => _real.listForProfiles(participantProfileIds);

  @override
  Future<core.ParticipantAccountLink> saveReleasingInvitations(
    core.ParticipantAccountLink link, {
    required Future<Map<core.Id, core.Id?>> Function() releases,
  }) async {
    await _gate.beforeRelease?.call();
    return _real.saveReleasingInvitations(link, releases: releases);
  }

  @override
  Future<core.ParticipantAccountLink> save(core.ParticipantAccountLink link) =>
      _real.save(link);
}

class _GatedPublisher implements core.PublicationPublisher {
  _GatedPublisher(this._real, this._gate);

  final core.PublicationPublisher _real;
  final GatedRepository _gate;

  @override
  Future<core.PublicationIdentity> publish({
    required core.PublicationIdentity identity,
    required Iterable<core.PublicationParticipant> participants,
    required core.PublicationProjection projection,
    required core.AuditEvent attempt,
  }) async {
    await _gate.hit(GatedOperation.publish);
    return _real.publish(
      identity: identity,
      participants: participants,
      projection: projection,
      attempt: attempt,
    );
  }
}

class _GatedResults implements core.ResultsRepository {
  _GatedResults(this._real, this._gate);

  final core.ResultsRepository _real;
  final GatedRepository _gate;

  @override
  Future<void> replaceResultsForContest(
    core.Id contestId,
    Iterable<core.FlightResult> flights,
    Iterable<core.ParticipationStanding> standings,
    Iterable<core.TeamStanding> teams,
  ) async {
    await _gate.hit(GatedOperation.storeResults);
    return _real.replaceResultsForContest(contestId, flights, standings, teams);
  }
}

class _GatedSlots implements core.ScorePlaceholderRepository {
  _GatedSlots(this._real, this._gate);

  final core.ScorePlaceholderRepository _real;
  final GatedRepository _gate;

  @override
  Future<core.ScorePlaceholder?> findById(core.Id id) => _real.findById(id);

  @override
  Future<core.ScorePlaceholder?> findForAssignment(core.Id assignmentId) =>
      _real.findForAssignment(assignmentId);

  @override
  Future<core.ScorePlaceholder?> findForAssignmentForUpdate(
    core.Id assignmentId,
  ) => _real.findForAssignmentForUpdate(assignmentId);

  @override
  Future<List<core.ScorePlaceholder>> listForContest(core.Id contestId) async {
    await _gate.hit(GatedOperation.listSlots);
    return _real.listForContest(contestId);
  }

  @override
  Future<List<core.ScorePlaceholder>> listForParticipation(
    core.Id contestParticipationId,
  ) => _real.listForParticipation(contestParticipationId);

  @override
  Future<List<core.ScorePlaceholder>> listForAssignments(
    Iterable<core.Id> assignmentIds,
  ) => _real.listForAssignments(assignmentIds);

  @override
  Future<core.ScorePlaceholder> save(
    core.ScorePlaceholder placeholder, {
    required core.MutationMetadata metadata,
  }) async {
    await _gate.hit(GatedOperation.saveSlot);
    return _real.save(placeholder, metadata: metadata);
  }

  @override
  Future<bool> delete(core.Id id, {required core.MutationMetadata metadata}) =>
      _real.delete(id, metadata: metadata);
}

class _GatedOfficialScores implements core.OfficialScoreRepository {
  _GatedOfficialScores(this._real, this._gate);

  final core.OfficialScoreRepository _real;
  final GatedRepository _gate;

  @override
  Future<core.OfficialScore?> findById(core.Id id) => _real.findById(id);

  @override
  Future<T> withContestGate<T>(core.Id contestId, Future<T> Function() body) =>
      _real.withContestGate(contestId, body);

  @override
  Future<List<core.OfficialScore>> listForPlaceholder(
    core.Id scorePlaceholderId,
  ) => _real.listForPlaceholder(scorePlaceholderId);

  @override
  Future<core.OfficialScore?> currentForPlaceholder(
    core.Id scorePlaceholderId,
  ) async {
    await _gate.hit(GatedOperation.currentOfficial);
    return _real.currentForPlaceholder(scorePlaceholderId);
  }

  @override
  Future<Map<core.Id, core.OfficialScore>> currentForPlaceholders(
    Iterable<core.Id> scorePlaceholderIds,
  ) async {
    await _gate.hit(GatedOperation.currentOfficial);
    return _real.currentForPlaceholders(scorePlaceholderIds);
  }

  @override
  Future<Map<core.Id, DateTime>> latestSetAtForContests(
    Iterable<core.Id> contestIds,
  ) => _real.latestSetAtForContests(contestIds);

  @override
  Future<core.OfficialScore> append(
    core.OfficialScore score, {
    required core.MutationMetadata metadata,
  }) => _real.append(score, metadata: metadata);

  @override
  Future<core.OfficialScore> recordOfficial(
    core.OfficialScore score,
    core.ScorePlaceholder placeholder, {
    required core.MutationMetadata metadata,
  }) => _real.recordOfficial(score, placeholder, metadata: metadata);

  @override
  Future<core.PromotedScore> recordPromotion(
    core.PromotedScore promotion, {
    required core.MutationMetadata metadata,
  }) async {
    await _gate.hit(GatedOperation.recordPromotion);
    return _real.recordPromotion(promotion, metadata: metadata);
  }

  @override
  Future<core.RecordedScore> recordEntry(
    core.RecordedScore entry, {
    required core.MutationMetadata metadata,
  }) async {
    await _gate.hit(GatedOperation.recordEntry);
    return _real.recordEntry(entry, metadata: metadata);
  }

  @override
  Future<List<core.RecordedScore>> recordEntries(
    List<core.RecordedScore> entries, {
    required core.MutationMetadata metadata,
  }) => _real.recordEntries(entries, metadata: metadata);
}

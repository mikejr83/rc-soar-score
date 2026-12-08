import 'package:equatable/equatable.dart';

import '../enums/authority.dart';
import '../enums/score_placeholder_state.dart';
import '../errors/backend_only_error.dart';
import '../models/id.dart';
import '../models/participants/contest_participation.dart';
import '../models/scores/score_attempt.dart';
import '../models/sync/conflict_record.dart';
import '../models/sync/mutation_record.dart';
import '../repositories/repository.dart';
import '../repositories/sync_acceptor_store.dart';
import '../repositories/sync_scope_key.dart';

/// A pilot's submission that is still waiting for the director: a preliminary
/// attempt on a `Submitted` or `InReview` slot.
///
/// The director's view of who entered a score and when (#792). It is a read
/// model; nothing here changes the slot.
class WaitingSubmission extends Equatable {
  const WaitingSubmission({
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

  final Id attemptId;
  final Id assignmentId;
  final Id roundId;

  /// The round's ordinal.
  final int round;
  final int group;

  /// The pilot the score is for.
  final Id subjectParticipationId;
  final String subjectName;

  /// `Submitted` or `InReview`.
  final ScorePlaceholderState state;

  /// The authority the entry was made under: the pilot (`Participant`) or a
  /// helper.
  final Authority authority;

  /// The account that entered it, and the participation behind it when the
  /// invitation it came through names one. For a pilot's own entry this is
  /// the pilot.
  final Id actorId;
  final Id? actorParticipationId;
  final String? actorName;

  /// Server time at which the entry was accepted.
  final DateTime enteredAt;
  final Map<String, Object?> components;
  final String? sourceDevice;
  final Id? invitationId;

  @override
  List<Object?> get props => [
    attemptId,
    assignmentId,
    roundId,
    round,
    group,
    subjectParticipationId,
    subjectName,
    state,
    authority,
    actorId,
    actorParticipationId,
    actorName,
    enteredAt,
    components,
    sourceDevice,
    invitationId,
  ];
}

/// One side of a silent conflict record: a value, who made it and when.
class SubmissionConflictSide extends Equatable {
  const SubmissionConflictSide({
    this.authority,
    this.actorId,
    this.actorParticipationId,
    this.actorName,
    this.at,
    this.sourceDevice,
    this.components,
    this.scoreRevision,
    required this.payload,
  });

  final Authority? authority;
  final Id? actorId;
  final Id? actorParticipationId;
  final String? actorName;

  /// When the service accepted that value.
  final DateTime? at;
  final String? sourceDevice;

  /// The score components when the entity or the attempt behind it holds
  /// them; null otherwise.
  final Map<String, Object?>? components;
  final int? scoreRevision;

  /// The entity state as stored with the record.
  final Map<String, Object?> payload;

  @override
  List<Object?> get props => [
    authority,
    actorId,
    actorParticipationId,
    actorName,
    at,
    sourceDevice,
    components,
    scoreRevision,
    payload,
  ];
}

/// A silent conflict record for the director: a participant's submission lost
/// to the director's official score and was kept (`director_over_participant`).
class SubmissionConflict extends Equatable {
  const SubmissionConflict({
    required this.record,
    required this.accepted,
    required this.competing,
    this.assignmentId,
    this.roundId,
    this.round,
    this.group,
    this.participationId,
    this.pilotName,
  });

  final ConflictRecord record;

  /// The director's value, which stands.
  final SubmissionConflictSide accepted;

  /// The participant's value, kept and never applied.
  final SubmissionConflictSide competing;

  final Id? assignmentId;
  final Id? roundId;
  final int? round;
  final int? group;
  final Id? participationId;
  final String? pilotName;

  @override
  List<Object?> get props => [
    record,
    accepted,
    competing,
    assignmentId,
    roundId,
    round,
    group,
    participationId,
    pilotName,
  ];
}

/// Reads waiting submissions and silent conflict records for the director.
class SubmissionReview {
  SubmissionReview(this._repository);

  final Repository _repository;

  /// Every waiting submission of the current matrix, oldest first.
  Future<List<WaitingSubmission>> waiting(Id contestId) async {
    final contest = await _repository.contestRepository.findById(contestId);
    if (contest == null) return const [];
    final names = await _Names.load(_repository, contestId);
    final placeholders = {
      for (final placeholder
          in await _repository.scorePlaceholderRepository.listForContest(
            contestId,
          ))
        if (placeholder.state == ScorePlaceholderState.submitted ||
            placeholder.state == ScorePlaceholderState.inReview)
          placeholder.assignmentId: placeholder,
    };
    if (placeholders.isEmpty) return const [];
    // The current attempt is the placeholder's own pointer, never inferred
    // from attempt id order; a missing pointer or attempt leaves the
    // placeholder unresolved and it is not listed.
    final currentIds = <Id>{
      for (final p in placeholders.values) ?p.currentAttemptId,
    };
    final attempts = currentIds.isEmpty
        ? const <Id, ScoreAttempt>{}
        : await _repository.scoreAttemptRepository.findByIds(currentIds);
    final rounds =
        (await _repository.roundRepository.listForContest(contestId))
            .where((round) => round.isCurrent)
            .toList()
          ..sort((a, b) => a.ordinal.compareTo(b.ordinal));
    final result = <WaitingSubmission>[];
    for (final round in rounds) {
      final live = await _repository.matrixAssignmentRepository
          .listLiveForRound(round.id);
      for (final assignment in live) {
        final placeholder = placeholders[assignment.id];
        final pointer = placeholder?.currentAttemptId;
        final attempt = pointer == null ? null : attempts[pointer];
        if (placeholder == null || attempt == null) continue;
        // Defensive read validation, the same invariant as `_resolveSource`:
        // only a complete, same-contest source is listed: the attempt and
        // placeholder belong to this contest and to each other, and the
        // assignment and participation are the contest's own.
        if (placeholder.contestId != contestId ||
            assignment.contestId != contestId ||
            assignment.contestParticipationId !=
                placeholder.contestParticipationId ||
            attempt.contestId != contestId ||
            attempt.scorePlaceholderId != placeholder.id ||
            !names.has(placeholder.contestParticipationId)) {
          continue;
        }
        final actor = names.attribute(
          authority: attempt.authority,
          invitationId: attempt.invitationId,
          accountId: attempt.actorId,
          subject: placeholder.contestParticipationId,
        );
        result.add(
          WaitingSubmission(
            attemptId: attempt.id,
            assignmentId: assignment.id,
            roundId: round.id,
            round: round.ordinal,
            group: assignment.group,
            subjectParticipationId: placeholder.contestParticipationId,
            subjectName: names.nameOf(placeholder.contestParticipationId),
            state: placeholder.state,
            authority: attempt.authority,
            actorId: attempt.actorId,
            actorParticipationId: actor,
            actorName: names.nameOfOrNull(actor),
            enteredAt: attempt.acceptedAt,
            components: attempt.rawComponents,
            sourceDevice: attempt.sourceDevice,
            invitationId: attempt.invitationId,
          ),
        );
      }
    }
    result.sort((a, b) {
      final byTime = a.enteredAt.compareTo(b.enteredAt);
      return byTime != 0
          ? byTime
          : a.attemptId.value.compareTo(b.attemptId.value);
    });
    return result;
  }

  /// The silent conflict records of [contestId], oldest first, with both
  /// values resolved. Acknowledged records are included; the caller filters.
  Future<List<SubmissionConflict>> conflicts(
    SyncAcceptorTransaction tx,
    Id contestId, {
    required String reasonCode,
  }) async {
    final scope = ContestScopeKey(contestId);
    final records = await tx.silentConflicts(scope, reasonCode: reasonCode);
    if (records.isEmpty) return const [];
    final names = await _Names.load(_repository, contestId);
    final rounds = {
      for (final round in await _repository.roundRepository.listForContest(
        contestId,
      ))
        round.id: round,
    };
    final result = <SubmissionConflict>[];
    for (final record in records) {
      // The two mutations can belong to different entities of the same
      // type (an official score of the director and the one it replaced), so
      // each is looked up under its own payload's id, then the record's.
      final accepted = record.acceptedPayload ?? const <String, Object?>{};
      final competing = record.competingPayload ?? const <String, Object?>{};
      Future<MutationRecord?> mutation(
        Id? id,
        Map<String, Object?> payload,
      ) async {
        if (id == null) return null;
        for (final entityId in {_id(payload['id']), record.entityId}) {
          if (entityId == null) continue;
          final decided = await tx.decidedMutationsFor(
            scope,
            record.entityType,
            entityId,
          );
          for (final m in decided) {
            if (m.id == id) return m;
          }
        }
        return null;
      }

      final acceptedMutation = await mutation(
        record.acceptedMutationId,
        accepted,
      );
      final competingMutation = await mutation(
        record.competingMutationId,
        competing,
      );
      final acceptedSource = await _resolveSource(
        tx,
        contestId,
        names,
        accepted,
      );
      final competingSource = await _resolveSource(
        tx,
        contestId,
        names,
        competing,
      );
      // The competing payload is the participant's, so its source takes
      // precedence when both resolve; an unresolved side never hides the
      // other, so the order of the sides does not matter.
      final placeholder =
          competingSource.placeholder ?? acceptedSource.placeholder;
      final participationId = _id(placeholder?['contest_participation_id']);
      final assignmentId = _id(placeholder?['assignment_id']);
      final found = assignmentId == null
          ? null
          : await _repository.matrixAssignmentRepository.findById(assignmentId);
      final assignment = found?.contestId == contestId ? found : null;
      final round = assignment == null
          ? null
          : rounds[assignment.scheduledRoundId];
      result.add(
        SubmissionConflict(
          record: record,
          accepted: _side(
            names,
            acceptedMutation,
            accepted,
            acceptedSource,
            participationId,
          ),
          competing: _side(
            names,
            competingMutation,
            competing,
            competingSource,
            participationId,
          ),
          assignmentId: assignmentId,
          roundId: assignment?.scheduledRoundId,
          round: round?.ordinal,
          group: assignment?.group,
          participationId: participationId,
          pilotName: participationId == null
              ? null
              : names.nameOfOrNull(participationId),
        ),
      );
    }
    return result;
  }

  /// Resolves the one source a payload stands on, inside [contestId]. A
  /// conflict side may expose values, revision, attribution or conflict
  /// metadata only from a complete, same-contest source graph; anything
  /// else gives [_Source.none].
  ///
  /// In order: the attempt named by `score_attempt_id`/`current_attempt_id`
  /// (its placeholder must resolve too, and agree with any placeholder the
  /// payload also names); the stored placeholder named by
  /// `score_placeholder_id`; a placeholder-shaped payload whose own assignment
  /// and participation resolve. A named source that does not resolve is never
  /// replaced by another one.
  Future<_Source> _resolveSource(
    SyncAcceptorTransaction tx,
    Id contestId,
    _Names names,
    Map<String, Object?> payload,
  ) async {
    final ownContest = contestId.value;
    final claimed = payload['contest_id'];
    if (claimed != null && claimed != ownContest) return _Source.none;

    Future<Map<String, Object?>?> placeholder(Id id) async {
      final found = await tx.findEntity('ScorePlaceholder', id);
      if (found == null ||
          found['contest_id'] != ownContest ||
          !await _relationsInContest(contestId, names, found)) {
        return null;
      }
      return found;
    }

    // A source that is named but is not an identifier is an unresolved
    // source, not an absent one, so another reference cannot stand in.
    for (final key in const [
      'score_placeholder_id',
      'score_attempt_id',
      'current_attempt_id',
    ]) {
      if (payload[key] != null && _id(payload[key]) == null) {
        return _Source.none;
      }
    }
    final namedPlaceholder = _id(payload['score_placeholder_id']);
    final attemptId =
        _id(payload['score_attempt_id']) ?? _id(payload['current_attempt_id']);
    if (attemptId != null) {
      final attempt = await tx.findEntity('ScoreAttempt', attemptId);
      if (attempt == null || attempt['contest_id'] != ownContest) {
        return _Source.none;
      }
      final ofAttempt = _id(attempt['score_placeholder_id']);
      if (ofAttempt == null ||
          (namedPlaceholder != null && namedPlaceholder != ofAttempt)) {
        return _Source.none;
      }
      final resolved = await placeholder(ofAttempt);
      return resolved == null
          ? _Source.none
          : _Source(placeholder: resolved, attempt: attempt);
    }
    if (namedPlaceholder != null) {
      final resolved = await placeholder(namedPlaceholder);
      return resolved == null ? _Source.none : _Source(placeholder: resolved);
    }
    if (payload.containsKey('assignment_id') &&
        payload.containsKey('contest_participation_id') &&
        claimed == ownContest &&
        await _relationsInContest(contestId, names, payload)) {
      return _Source(placeholder: payload);
    }
    return _Source.none;
  }

  /// Whether the placeholder's assignment and participation both exist in
  /// [contestId] and name the same participation.
  Future<bool> _relationsInContest(
    Id contestId,
    _Names names,
    Map<String, Object?> placeholder,
  ) async {
    final assignmentId = _id(placeholder['assignment_id']);
    final participationId = _id(placeholder['contest_participation_id']);
    if (assignmentId == null ||
        participationId == null ||
        !names.has(participationId)) {
      return false;
    }
    final assignment = await _repository.matrixAssignmentRepository.findById(
      assignmentId,
    );
    return assignment != null &&
        assignment.contestId == contestId &&
        assignment.contestParticipationId == participationId;
  }

  SubmissionConflictSide _side(
    _Names names,
    MutationRecord? mutation,
    Map<String, Object?> payload,
    _Source source,
    Id? subject,
  ) {
    // Nothing from a payload is shown unless its source resolved.
    final trusted = source.placeholder != null;
    // The attempt behind the value says which invitation the entry came
    // through; that is the attribution. The account is only a fallback for
    // an entry with no invitation, and only when it names one participation.
    final attempt = source.attempt;
    Map<String, Object?>? components;
    if (trusted) {
      final direct = payload['components'];
      final raw = attempt?['raw_components'];
      if (direct is Map) {
        components = Map<String, Object?>.from(direct);
      } else if (raw is Map) {
        components = Map<String, Object?>.from(raw);
      }
    }
    final actor = mutation?.actorId;
    final authority = mutation?.authority;
    final rawInvitation = attempt?['invitation_id'];
    final invitation = _id(rawInvitation);
    // The same attribution rule as the waiting list, against this side's own
    // placeholder.
    final participation = trusted
        ? names.attribute(
            authority: authority,
            invitationId: invitation,
            invitationMalformed: rawInvitation != null && invitation == null,
            accountId: actor,
            subject: _id(source.placeholder?['contest_participation_id']),
          )
        : null;
    final revision = payload['score_revision'];
    return SubmissionConflictSide(
      authority: authority,
      actorId: actor,
      actorParticipationId: participation,
      actorName: participation == null
          ? null
          : names.nameOfOrNull(participation),
      at: mutation?.serverAcceptanceTime ?? mutation?.clientTime,
      sourceDevice: mutation?.sourceDevice,
      components: components,
      scoreRevision: trusted && revision is int ? revision : null,
      payload: payload,
    );
  }

  static bool _isParticipantEntry(Authority? authority) =>
      authority == Authority.participant || authority == Authority.helper;

  /// Reads an identifier out of stored (untrusted) data: a value that is
  /// missing or not an identifier is unresolved, never an error.
  static Id? _id(Object? value) {
    if (value is! String) return null;
    try {
      return Id.parse(value);
    } on ArgumentError {
      return null;
    }
  }
}

/// The verified, same-contest source of a conflict side: the placeholder
/// (its assignment and participation both in the contest) and, when the
/// payload named one, the attempt that belongs to it.
class _Source {
  const _Source({this.placeholder, this.attempt});

  static const none = _Source();

  final Map<String, Object?>? placeholder;
  final Map<String, Object?>? attempt;
}

/// Names of the contest's participations and the accounts and invitations
/// that stand for them.
class _Names {
  _Names._(this._names, this._byInvitation, this._byAccount);

  final Map<Id, String> _names;
  final Map<Id, Id> _byInvitation;
  final Map<Id, Set<Id>> _byAccount;

  static Future<_Names> load(Repository repository, Id contestId) async {
    final participations = await repository.contestParticipationRepository
        .listForContest(contestId);
    final profiles = await repository.participantProfileRepository.findByIds({
      for (final p in participations) p.participantProfileId,
    });
    final names = <Id, String>{
      for (final ContestParticipation p in participations)
        p.id: _name(profiles[p.participantProfileId]),
    };
    final byInvitation = <Id, Id>{};
    final byAccount = <Id, Set<Id>>{};
    try {
      for (final invitation
          in await repository.invitationRepository.listForContest(contestId)) {
        // An invitation naming no participation of this contest is unresolved.
        if (!names.containsKey(invitation.contestParticipationId)) continue;
        byInvitation[invitation.id] = invitation.contestParticipationId;
        final account = invitation.redeemedByAccountId;
        if (account != null) {
          byAccount
              .putIfAbsent(account, () => {})
              .add(invitation.contestParticipationId);
        }
      }
    } on BackendOnlyError {
      // An installation holds no invitations; a pilot's entry is the pilot's.
    }
    return _Names._(names, byInvitation, byAccount);
  }

  static String _name(dynamic profile) {
    if (profile == null) return '';
    final text = '${profile.firstName} ${profile.lastName}'.trim();
    return text;
  }

  bool has(Id participationId) => _names.containsKey(participationId);

  String nameOf(Id participationId) => _names[participationId] ?? '';

  String? nameOfOrNull(Id? participationId) =>
      participationId == null ? null : _names[participationId];

  /// The participation an entry stands for, or null when it cannot be said.
  ///
  /// Only an entry made as a participant or helper stands for a
  /// participation; a director who also flies or redeemed a link is not the
  /// pilot on the director's own score. The entry's invitation says which; the
  /// account is only a fallback for an entry with no invitation, and only when
  /// it holds exactly one. An invitation that is malformed, unknown or not one
  /// of the contest's never falls back to the account. A participant enters
  /// for themselves, so an invitation of someone else than the [subject] is
  /// contradictory and names nobody. A helper may enter for another pilot
  /// (#147), so the helper's own participation is kept and the subject may
  /// differ.
  Id? attribute({
    required Authority? authority,
    required Id? invitationId,
    bool invitationMalformed = false,
    required Id? accountId,
    required Id? subject,
  }) {
    if (!SubmissionReview._isParticipantEntry(authority)) return null;
    final Id? who;
    if (invitationMalformed) {
      who = null;
    } else if (invitationId != null) {
      who = participationOfInvitation(invitationId);
    } else {
      who =
          (accountId == null ? null : participationOfAccount(accountId)) ??
          (authority == Authority.participant ? subject : null);
    }
    if (who != null &&
        authority == Authority.participant &&
        subject != null &&
        who != subject) {
      return null;
    }
    return who;
  }

  /// The participation of an invitation, or null when it is not one of the
  /// contest's.
  Id? participationOfInvitation(Id invitationId) => _byInvitation[invitationId];

  /// The participation the account redeemed, only when it redeemed exactly
  /// one; an account that holds several does not say which an entry was for.
  Id? participationOfAccount(Id accountId) {
    final held = _byAccount[accountId];
    return held != null && held.length == 1 ? held.single : null;
  }
}

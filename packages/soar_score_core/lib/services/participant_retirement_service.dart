import '../enums/admin_lock.dart';
import '../enums/authority.dart';
import '../enums/lifecycle_state.dart';
import '../enums/scoring_access.dart';
import '../enums/score_placeholder_state.dart';
import '../errors/contest_state_error.dart';
import '../errors/entity_not_found_error.dart';
import '../models/contest/contest.dart';
import '../models/id.dart';
import '../models/participants/contest_participation.dart';
import '../repositories/mutation_metadata.dart';
import '../repositories/repository.dart';
import 'invitations/participant_access.dart';
import 'participant_flights.dart';
import 'pilot_retirement_audit.dart';
import 'pilot_retirement_rule.dart';

/// What retiring would do for a pilot, or what it did.
class ParticipantRetirement {
  const ParticipantRetirement({
    required this.retirementRound,
    required this.alreadyRetired,
    required this.lastEntryRound,
    required this.roundCount,
    this.unavailable,
    this.changed = false,
  });

  /// The round the retirement starts at: the stored one when the pilot is
  /// already retired, else rule R.
  final int retirementRound;

  /// The pilot was retired before this request.
  final bool alreadyRetired;

  /// The round of the pilot's last entry; null when there is none.
  final int? lastEntryRound;

  /// The number of rounds in the contest.
  final int roundCount;

  /// Why the pilot cannot retire now (a [ContestStateError] code), else null.
  final String? unavailable;

  /// This request made the retirement (false for a repeat).
  final bool changed;
}

/// A pilot's, or a pilot's helper's, own retirement from the self-scoring
/// routes.
///
/// The retirement round is computed here by [PilotRetirementRule] inside the
/// contest score gate, so an entry cannot slip in between the read and the
/// write. The same participation row the director edits is changed, so a
/// director's edit made from an older copy is refused by the stale-revision
/// rule and the director retries. The audit event reuses `StateTransition`
/// and names the actor in its text ([PilotRetirementAudit]).
///
/// Only contests on the server can be reached this way (the routes need an
/// invitation), which is what limits self-retirement to synced contests.
class ParticipantRetirementService {
  ParticipantRetirementService(
    this.repository, {
    DateTime Function()? clock,
    Id Function()? newId,
  }) : _clock = clock ?? DateTime.now,
       _newId = newId ?? Id.create;

  final Repository repository;
  final DateTime Function() _clock;
  final Id Function() _newId;

  /// What retiring would do now, writing nothing. Reports why it is not
  /// possible in [ParticipantRetirement.unavailable] instead of throwing.
  Future<ParticipantRetirement> preview(ParticipantAccess access) async {
    final state = await _read(access);
    return state.describe(_refusal(state, access));
  }

  /// Retires the pilot of [access] from the round after their last entry.
  ///
  /// A pilot who is already retired is answered with the stored round and
  /// nothing is written, so a repeat of the request, or a second request with
  /// another id, is harmless. Throws a [ContestStateError] when scoring is
  /// not open for the pilot (`scoring_closed`,
  /// `scoring_not_available`) or no round is left (`no_rounds_left`).
  Future<ParticipantRetirement> retire(
    ParticipantAccess access, {
    required String clientMutationId,
    String? sourceDevice,
    PilotRetirementActor by = PilotRetirementActor.pilot,
  }) => repository.officialScoreRepository.withContestGate(
    access.contestId,
    () async {
      final state = await _read(access);
      final refusal = _refusal(state, access);
      if (state.participation.isRetired) return state.describe(null);
      if (refusal != null) throw _error(refusal);
      final now = _clock();
      final updated = state.participation.withRetiredAtRound(state.rule);
      final audit = PilotRetirementAudit.event(
        id: _newId(),
        before: state.participation,
        after: updated,
        metadata: _metadata(access, clientMutationId, sourceDevice, now, by),
        at: now,
        by: by,
      );
      await repository.contestParticipationRepository.save(
        updated,
        metadata: _metadata(access, clientMutationId, sourceDevice, now, by),
        audit: audit,
      );
      return state.describe(null, changed: true);
    },
  );

  MutationMetadata _metadata(
    ParticipantAccess access,
    String clientMutationId,
    String? sourceDevice,
    DateTime now,
    PilotRetirementActor by,
  ) => MutationMetadata(
    clientMutationId: clientMutationId,
    authority: by == PilotRetirementActor.helper
        ? Authority.helper
        : Authority.participant,
    clientTime: now,
    actorId: access.guestAccountId,
    sourceDevice: sourceDevice,
  );

  Future<_State> _read(ParticipantAccess access) async {
    final participation = await repository.contestParticipationRepository
        .findById(access.participationId);
    final contest = await repository.contestRepository.findById(
      access.contestId,
    );
    if (participation == null ||
        contest == null ||
        participation.contestId != access.contestId) {
      throw EntityNotFoundError(
        entityType: 'ContestParticipation',
        entityId: access.participationId,
      );
    }
    final rounds = (await repository.roundRepository.listForContest(
      access.contestId,
    )).where((r) => r.isCurrent).toList();
    final flights = await ParticipantFlights.load(
      repository,
      ParticipantAccess(
        guestAccountId: access.guestAccountId,
        invitation: access.invitation,
        participation: participation,
        contest: contest,
        readOnly: access.readOnly,
      ),
      rounds: rounds,
    );
    final entries = [
      for (final flight in flights.flights)
        if (flight.hasScore ||
            (flight.placeholder != null &&
                flight.placeholder!.state != ScorePlaceholderState.notEntered))
          flight.round.ordinal,
    ];
    return _State(
      participation: participation,
      contest: contest,
      roundCount: rounds.length,
      lastEntryRound: PilotRetirementRule.lastEntryRound(entries),
      rule: PilotRetirementRule.roundAfterLastEntry(entries),
    );
  }

  /// The code of the reason the pilot cannot retire now, else null.
  String? _refusal(_State state, ParticipantAccess access) {
    final contest = state.contest;
    // The same three reasons the session layer refuses a write for.
    if (access.readOnly ||
        contest.lifecycleState == LifecycleState.completed ||
        contest.adminLock == AdminLock.locked ||
        contest.scoringAccess != ScoringAccess.open) {
      return 'scoring_closed';
    }
    if (contest.lifecycleState != LifecycleState.ready &&
        contest.lifecycleState != LifecycleState.running) {
      return 'scoring_not_available';
    }
    if (state.rule > state.roundCount) return 'no_rounds_left';
    return null;
  }

  ContestStateError _error(String code) =>
      ContestStateError(code, switch (code) {
        'scoring_closed' => 'the contest is closed to participant changes',
        'no_rounds_left' =>
          'every round has an entry, so there is no round left to retire from',
        _ => 'the contest is not taking scores',
      });
}

class _State {
  const _State({
    required this.participation,
    required this.contest,
    required this.roundCount,
    required this.lastEntryRound,
    required this.rule,
  });

  final ContestParticipation participation;
  final Contest contest;
  final int roundCount;
  final int? lastEntryRound;
  final int rule;

  ParticipantRetirement describe(String? unavailable, {bool changed = false}) =>
      ParticipantRetirement(
        retirementRound: participation.retiredAtRound ?? rule,
        alreadyRetired: participation.isRetired && !changed,
        lastEntryRound: lastEntryRound,
        roundCount: roundCount,
        unavailable: participation.isRetired ? null : unavailable,
        changed: changed,
      );
}

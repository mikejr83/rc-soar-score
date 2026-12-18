import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:logging/logging.dart';

import '../../enums/audit_action.dart';
import '../../enums/audit_outcome.dart';
import '../../enums/authority.dart';
import '../../enums/lifecycle_state.dart';
import '../../enums/public_update_mode.dart';
import '../../errors/contest_state_error.dart';
import '../../models/contest/core_options.dart';
import '../../models/contest/contest.dart';
import '../../models/id.dart';
import '../../models/publication/publication_identity.dart';
import '../../models/publication/publication_projection.dart';
import '../../models/sync/audit_event.dart';
import '../../repositories/contest_busy_error.dart';
import '../../repositories/publication_pending_repository.dart';
import '../../repositories/recorded_score.dart';
import '../../repositories/repository.dart';
import '../recalculation/recalculation_service.dart';
import '../scores_service.dart';
import 'publication_projection_builder.dart';
import 'publication_service.dart';
import 'publication_view.dart';

final _logger = Logger('PublicUpdate');

/// Whether replacing the stored contest row [before] with [after] changed
/// what the public site shows: the contest details, how much of the results
/// are hidden, or the move to Completed. Scoring access, the administration
/// lock and the other lifecycle steps are not shown, so they do not count.
bool publicContestChanged(
  Map<String, Object?> before,
  Map<String, Object?> after,
) {
  final then = Contest.fromJson(before);
  final now = Contest.fromJson(after);
  if (now.lifecycleState == LifecycleState.completed &&
      then.lifecycleState != LifecycleState.completed) {
    return true;
  }
  final was = PublicUpdateService.publicDetailsOf(then);
  final is_ = PublicUpdateService.publicDetailsOf(now);
  return was.entries.any((e) => is_[e.key] != e.value);
}

/// Decides whether a score entry reaches the public projection, by the
/// contest's `public_update_mode`:
///
/// - Automatic: every entry publishes;
/// - RoundCompletion (the default): an entry publishes once its round has
///   every score entered, so a later correction in a complete round
///   publishes again;
/// - Manual: never; only the director publishes.
///
/// It never creates a publication: a contest that was never published, or is
/// delisted, is left alone. A failed publish is audited and thrown for the
/// caller to log; the score entry it follows is already stored.
class PublicUpdateService {
  /// The notice a response carries when the public update after a write
  /// failed: the write stands, the public results are behind, and the update
  /// stays pending (#1187).
  static const pendingWarning =
      'The public results could not be updated and are behind. The update '
      'stays pending and is retried.';

  PublicUpdateService(
    this.repository, {
    PublicationService? publication,
    ScoresService? scores,
    this.recalculation,
    DateTime Function()? clock,
    Id Function()? newId,
  }) : _publication = publication ?? PublicationService(repository),
       _scores = scores ?? ScoresService(repository),
       _clock = clock ?? DateTime.now,
       _newId = newId ?? Id.create;

  final Repository repository;

  /// Recalculates a contest's standings before [recoverAll] publishes it: a
  /// crash between a score's commit and its recalculation leaves them stale,
  /// and a stale projection is refused. Null leaves them as they are.
  final RecalculationService? recalculation;
  final PublicationService _publication;
  final ScoresService _scores;
  final DateTime Function() _clock;
  final Id Function() _newId;

  /// Publishes after the score of [assignmentId] was entered, if the update
  /// mode calls for it: the entry's commit marked its round, so this is
  /// [recoverPending] (it also publishes what an earlier failed publish left,
  /// and a retried entry whose publish already happened publishes nothing).
  /// [entryMutationId] names the request in the audit of a failure.
  ///
  /// Returns the publish, or null when the mode, the contest's publication
  /// state or an incomplete round says not to.
  Future<PublishResult?> afterScoreEntry(
    Id contestId, {
    required Id assignmentId,
    required String entryMutationId,
  }) => recoverPending(contestId, retryKey: entryMutationId);

  /// Publishes what the contest's pending marker says is behind: the rounds
  /// whose official scores changed since the public projection last showed
  /// them (the score write sets the marker, a successful publish clears it).
  ///
  /// This is the retry path of every automatic update (#1187): it needs no
  /// round or score of its own, so a request that repeats, any later write
  /// and the startup pass ([recoverAll]) all reach it. By the update mode:
  /// Automatic publishes any pending round; RoundCompletion publishes the
  /// pending rounds that are complete, already public or in a completed
  /// contest, and the projection keeps every other round private (its scores
  /// and the cumulative standings from it on), so a complete round never
  /// waits for an incomplete one and an incomplete one is never shown. A
  /// withheld round stays marked until a publish shows it. Manual never (the
  /// director's publish clears the marker).
  ///
  /// The marker, the eligibility check, the projection and the clearing run
  /// under the contest's score gate, so no score is written between them and
  /// two recoveries run one after the other: the second finds nothing left.
  /// The publish key follows the marked versions it shows.
  ///
  /// Returns the publish, or null when nothing is pending or the mode, the
  /// contest's publication state or an incomplete round say not to. [retryKey]
  /// names the request, for the audit of a failure. A failed publish is
  /// audited and thrown for the caller to log; the marker stays.
  Future<PublishResult?> recoverPending(
    Id contestId, {
    String retryKey = 'recovery',
  }) async {
    // A refusal is audited by the publication service inside the gate's
    // transaction: carry it out and rethrow it after the commit, so the audit
    // is kept.
    final _Recovered outcome;
    try {
      outcome = await repository.officialScoreRepository.withContestGate(
        contestId,
        () async {
          try {
            return _Recovered(await _recoverUnderGate(contestId));
          } on ContestStateError catch (error, stackTrace) {
            return _Recovered(null, refusal: error, stackTrace: stackTrace);
          }
        },
      );
    } on ContestBusyError {
      // The gate was busy: nothing ran; the marker stays for the next try.
      rethrow;
    } on Object {
      // Any other failure rolled the gate's transaction back: audit it after.
      final identity = await repository.publicationIdentityRepository
          .findForContest(contestId);
      if (identity != null) {
        await _auditFailure(contestId, identity.id, retryKey);
      }
      rethrow;
    }
    final refusal = outcome.refusal;
    if (refusal != null) {
      Error.throwWithStackTrace(refusal, outcome.stackTrace!);
    }
    return outcome.result;
  }

  Future<PublishResult?> _recoverUnderGate(Id contestId) async {
    final pending = await repository.publicationPendingRepository
        .listForContest(contestId);
    if (pending.isEmpty) return null;
    final identity = await repository.publicationIdentityRepository
        .findForContest(contestId);
    if (identity == null) return null;
    final mode = await _modeOf(contestId);
    if (mode == null || mode == PublicUpdateMode.manual) return null;
    final latest = await repository.publicationProjectionRepository
        .latestForPublication(identity.id);
    // Rounds the projection would keep private (RoundCompletion: neither
    // complete nor public yet). A pending round among them stays marked and
    // does not by itself make a publish due; one that is shown does.
    final held = await _heldBackRounds(contestId, latest, mode);
    final shown = await _shownPending(contestId, pending, held);
    if (shown.isEmpty) return null;
    final state = sha1
        .convert(
          utf8.encode(
            ([
              for (final entry in shown)
                '${entry.roundId.value}:${entry.version}',
            ]..sort()).join(','),
          ),
        )
        .toString()
        .substring(0, 16);
    final result = await _publication.publishAutomatically(
      contestId,
      clientMutationId: 'auto-pending-${contestId.value}-$state',
      holdBack: (latest) => _heldBackRounds(contestId, latest, mode),
      // A marker left behind by a publish that did store its revision (the
      // clearing failed) finds the same public content: clear it, store
      // nothing (#1193).
      skipIfUnchanged: true,
    );
    // A repeat of a publish whose clearing failed finds its projection and
    // stores nothing, so clear here too (a no-op after a stored publish).
    if (result != null && !result.created) {
      await repository.publicationPendingRepository.clear(contestId, shown);
    }
    return result;
  }

  /// The entries of [pending] whose round a publish under [held] shows. A
  /// round that no longer exists counts as shown, so it is cleared.
  Future<List<PendingPublication>> _shownPending(
    Id contestId,
    List<PendingPublication> pending,
    Set<int> held,
  ) async {
    if (held.isEmpty) return pending;
    final scores = await _scores.list(contestId);
    final ordinalOf = {
      for (final round in scores.rounds) round.roundId: round.ordinal,
    };
    return [
      for (final entry in pending)
        if (!held.contains(ordinalOf[entry.roundId])) entry,
    ];
  }

  /// Recovers every contest that has a pending marker, for the server's
  /// start (a request that died after its commit marked its rounds and never
  /// published). A failure is logged and does not stop the others.
  Future<int> recoverAll() async {
    var published = 0;
    for (final contestId
        in await repository.publicationPendingRepository
            .contestsWithPending()) {
      try {
        await recalculation?.recalculateAfterEntry(
          contestId,
          cause: 'startup recovery of a public update',
        );
        if (await recoverPending(contestId, retryKey: 'startup') != null) {
          published++;
        }
      } on Object catch (error, stackTrace) {
        _logger.warning(
          'Recovering the public update of $contestId failed',
          error,
          stackTrace,
        );
      }
    }
    return published;
  }

  /// The rounds a RoundCompletion publish keeps private: those not complete
  /// and not public yet, so a publish for one round's change does not reveal
  /// scores of a round still being flown. A round that is already public stays
  /// public, and a completed contest shows everything.
  Future<Set<int>> _heldBackRounds(
    Id contestId,
    PublicationProjection? latest,
    PublicUpdateMode mode,
  ) async {
    if (mode != PublicUpdateMode.roundCompletion ||
        await _isCompleted(contestId)) {
      return const {};
    }
    final public = <int>{
      for (final score in latest?.scores ?? const <Object?>[])
        if (score is Map && score['round'] is int) score['round'] as int,
    };
    final scores = await _scores.list(contestId);
    return {
      for (final round in scores.rounds)
        if (!round.isComplete && !public.contains(round.ordinal)) round.ordinal,
    };
  }

  Future<bool> _isCompleted(Id contestId) async =>
      (await repository.contestRepository.findById(contestId))
          ?.lifecycleState ==
      LifecycleState.completed;

  /// Publishes after the contest was completed, so the public projection
  /// carries the Completed status. [revision] is the completed contest's
  /// revision, so a retried request publishes once.
  ///
  /// Whatever the update mode except Manual publishes: completing is the end
  /// of the last round. Returns null when the mode or the contest's
  /// publication state says not to.
  Future<PublishResult?> afterCompletion(
    Id contestId, {
    required int revision,
  }) async {
    final identity = await repository.publicationIdentityRepository
        .findForContest(contestId);
    if (identity == null) return null;
    final mode = await _modeOf(contestId);
    if (mode == null || mode == PublicUpdateMode.manual) return null;
    try {
      return await _publication.publishAutomatically(
        contestId,
        clientMutationId: 'auto-complete-$revision',
      );
    } on ContestStateError {
      rethrow;
    } on Object {
      await _auditFailure(contestId, identity.id, 'complete-$revision');
      rethrow;
    }
  }

  /// Entity types whose change alters what the public site shows.
  static const _publicTypes = {
    'Contest',
    'ContestParticipation',
    'Team',
    'TeamMembership',
    'Round',
    'RoundGroup',
    'ReFlight',
    'ReFlightParticipant',
    'ScorePlaceholder',
    'ContestConfigurationRevision',
    'MatrixRevision',
    'MatrixAssignment',
    'ScoreAttempt',
    'OfficialScore',
    promotionReceiptEntityType,
    discardReceiptEntityType,
  };

  /// Entity types that carry a score change (a native score write queues
  /// the attempt, the official score and the placeholder together; Mark
  /// official arrives as a promotion), which the RoundCompletion mode holds
  /// back until the affected round is complete.
  static const _scoreTypes = {
    'ScoreAttempt',
    'OfficialScore',
    'ScorePlaceholder',
    promotionReceiptEntityType,
    discardReceiptEntityType,
  };

  /// Publishes after a sync exchange accepted changes of [entityTypes], so a
  /// change made in the app reaches the public site without a manual publish:
  /// a configuration change such as dropped rounds, a roster or matrix edit,
  /// completing the contest, or scores.
  ///
  /// By the update mode: Automatic publishes for any such change;
  /// RoundCompletion for any change that is not only score changes, and for
  /// score changes once a round they touch is complete (the same rule as a
  /// score entry through the API); Manual never. [assignmentIds] are the
  /// matrix assignments the accepted score changes belong to.
  /// [publicContestChanged] says an accepted `Contest` write of the exchange
  /// changed what the public site shows (see [publicContestChanged]: details,
  /// results visibility, or becoming Completed), decided inside that write.
  /// Any other `Contest` write (scoring access, the lock, a score's lifecycle
  /// step) is not public and is ignored before the update mode is looked at.
  /// Null is for a retried exchange (every result a replay): it has no write
  /// of its own to judge, so the contest counts when it differs from the
  /// projection that is public now.
  ///
  /// Changes that are only score changes publish through [recoverPending]
  /// (#1193): the acceptor marked their rounds when it stored them, so a
  /// failed publish is retried by a replay of the exchange, the next entry or
  /// the startup pass, and a round the mode withholds stays marked. The
  /// update mode's round rule is [recoverPending]'s then, not [assignmentIds].
  ///
  /// It never creates a publication. [exchangeMutationId] (the last accepted
  /// mutation of the exchange) makes a retried exchange publish once.
  ///
  /// Returns the publish, or null when the mode, the entity types or the
  /// contest's publication state say not to. A failed publish is audited and
  /// thrown for the caller to log; the accepted changes are already stored.
  Future<PublishResult?> afterSync(
    Id contestId, {
    required Set<String> entityTypes,
    Set<Id> assignmentIds = const {},
    bool? publicContestChanged = false,
    List<Map<String, Object?>> replayedContests = const [],
    required String exchangeMutationId,
  }) async {
    // A Contest write counts only when it changed what the public site
    // shows; scoring access, the lock and a score's lifecycle step do not.
    final changed = entityTypes.intersection(_publicTypes);
    if (changed.isEmpty) return null;
    final identity = await repository.publicationIdentityRepository
        .findForContest(contestId);
    if (identity == null) return null;
    // A retry has no before and after of its own: the contest counts when it
    // differs from the projection that is public now.
    final contestPublic =
        publicContestChanged ??
        await _contestDiffersFromProjection(identity, replayedContests);
    if (!contestPublic) changed.remove('Contest');
    if (changed.isEmpty) return null;
    final mode = await _modeOf(contestId);
    if (mode == null || mode == PublicUpdateMode.manual) return null;
    // Score changes alone are what the pending marker tracks (the acceptor
    // marked their rounds in the transaction that stored them): recover
    // through the same path as a score entry, so a failed publish is retried
    // by a replay of the exchange, the next entry or the startup pass, and
    // an incomplete round stays withheld (#1193).
    if (changed.difference(_scoreTypes).isEmpty) {
      return recoverPending(contestId, retryKey: 'sync-$exchangeMutationId');
    }
    // An exact retry of an exchange sees every mutation as a replay, so its
    // types also hold ones the first pass did not count as fresh (a
    // configuration or roster change accepted earlier, beside a fresh
    // score). The score part is decided the way the first pass did, and what
    // is left publishes only when it changes the public projection, so the
    // retry never stores a duplicate revision under another key.
    PublishResult? scorePublish;
    if (publicContestChanged == null) {
      if (changed.intersection(_scoreTypes).isNotEmpty) {
        scorePublish = await recoverPending(
          contestId,
          retryKey: 'sync-$exchangeMutationId',
        );
        changed.removeAll(_scoreTypes);
      }
      if (changed.isEmpty) return scorePublish;
    }
    if (mode == PublicUpdateMode.roundCompletion &&
        !await _worthPublishing(contestId, changed, assignmentIds)) {
      return null;
    }
    try {
      // A manual publish can win the revision race while this one builds
      // (it may even have built from the configuration this exchange just
      // replaced), so a stale publication revision rebuilds from the
      // current data and tries again, under the same exchange key.
      for (var attempt = 1; ; attempt++) {
        try {
          return await _publication.publishAutomatically(
                contestId,
                clientMutationId: 'auto-sync-$exchangeMutationId',
                holdBack: (latest) => _heldBackRounds(contestId, latest, mode),
                skipIfUnchanged: publicContestChanged == null,
                compareContestIdentity: changed.contains('Contest'),
              ) ??
              scorePublish;
        } on ContestStateError {
          rethrow;
        } on Object {
          // A lost revision race, or a failure that may pass: once more.
          if (attempt >= _syncPublishAttempts) rethrow;
        }
      }
    } on ContestStateError {
      rethrow;
    } on Object {
      await _auditFailure(contestId, identity.id, 'sync-$exchangeMutationId');
      rethrow;
    }
  }

  /// The most times a synced change tries to publish when the publication
  /// revision moves underneath it or the attempt fails.
  static const _syncPublishAttempts = 2;

  /// RoundCompletion's rule for a synced batch of [changed] types, which
  /// holds a `Contest` only when it changed what the public site shows.
  Future<bool> _worthPublishing(
    Id contestId,
    Set<String> changed,
    Set<Id> assignmentIds,
  ) async {
    // Removing an already visible score must reach the public projection
    // even though it makes its round incomplete.
    if (changed.contains(discardReceiptEntityType)) return true;
    if (changed.difference(_scoreTypes).isNotEmpty) return true;
    final contest = await repository.contestRepository.findById(contestId);
    if (contest?.lifecycleState == LifecycleState.completed) return true;
    final roundIds = <Id>{};
    for (final id in assignmentIds) {
      final assignment = await repository.matrixAssignmentRepository.findById(
        id,
      );
      if (assignment != null) roundIds.add(assignment.scheduledRoundId);
    }
    if (roundIds.isEmpty) return false;
    final scores = await _scores.list(contestId);
    return scores.rounds.any(
      (round) => roundIds.contains(round.roundId) && round.isComplete,
    );
  }

  /// Whether the contest differs from the projection that is public now in
  /// what the public site shows: its details, how much of the results are
  /// hidden, or becoming Completed. Used by a retried exchange, which cannot
  /// compare the write it replays.
  ///
  /// The replayed `Contest` writes in [replayed] are what is judged when the
  /// retry knows them (a hosted edit staged since is not theirs); with none,
  /// the live contest.
  Future<bool> _contestDiffersFromProjection(
    PublicationIdentity identity,
    List<Map<String, Object?>> replayed,
  ) async {
    final contestId = identity.contestId;
    if (contestId == null) return false;
    final currentId = identity.currentProjectionId;
    if (currentId == null) return false;
    final contests = replayed.isEmpty
        ? [await repository.contestRepository.findById(contestId)]
        : [for (final json in replayed) Contest.fromJson(json)];
    for (final contest in contests) {
      if (contest != null &&
          await _contestDiffers(identity, contest, currentId)) {
        return true;
      }
    }
    return false;
  }

  Future<bool> _contestDiffers(
    PublicationIdentity identity,
    Contest contest,
    Id currentId,
  ) async {
    final published = await repository.publicationProjectionRepository.findById(
      currentId,
    );
    if (published == null) return false;
    final now = publicDetailsOf(contest);
    final shown = {
      ...PublicationProjectionBuilder.detailFields(contest)
          .map((key, _) => MapEntry(key, published.contestIdentity[key])),
      'results_hidden_through_round': identity.resultsHiddenThroughRound,
      'results_hidden_at': identity.resultsHiddenAt?.toUtc().toIso8601String(),
    };
    if (now.entries.any((e) => shown[e.key] != e.value)) return true;
    return contest.lifecycleState == LifecycleState.completed &&
        published.contestIdentity['lifecycle_state'] != 'Completed';
  }

  /// The contest fields the public site shows: its details (name, dates,
  /// venue) and how much of the results are hidden. Scoring never changes
  /// them, only the lifecycle state, which is not part of this.
  static Map<String, Object?> publicDetailsOf(Contest contest) => {
    ...PublicationProjectionBuilder.detailFields(contest),
    'results_hidden_through_round': contest.resultsHiddenThroughRound,
    'results_hidden_at': contest.resultsHiddenAt?.toUtc().toIso8601String(),
  };

  Future<PublicUpdateMode?> _modeOf(Id contestId) async {
    final revision = await repository.contestConfigurationRevisionRepository
        .latestForContest(contestId);
    if (revision == null) return null;
    return CoreOptions.fromMap(revision.config.core).publicUpdateMode;
  }

  /// An error that is not a refusal (the database, say) leaves no audit
  /// event of its own, so record it here. Best effort: a failing audit must
  /// not hide the original error.
  Future<void> _auditFailure(
    Id contestId,
    Id publicationId,
    String entryMutationId,
  ) async {
    try {
      await repository.auditEventRepository.append(
        AuditEvent(
          id: _newId(),
          entityType: 'PublicationIdentity',
          entityId: publicationId,
          publicationId: publicationId,
          action: AuditAction.publicationAttempt,
          authority: Authority.system,
          serverTimestamp: _clock(),
          reason: 'publish_failed',
          outcome: AuditOutcome.rejected,
        ),
      );
    } on Object catch (error, stackTrace) {
      _logger.warning(
        'Could not audit a failed automatic publish for $contestId',
        error,
        stackTrace,
      );
    }
  }
}

/// What a recovery under the score gate returns: the publish, or the refusal
/// to rethrow once the gate committed.
class _Recovered {
  const _Recovered(this.result, {this.refusal, this.stackTrace});

  final PublishResult? result;
  final ContestStateError? refusal;
  final StackTrace? stackTrace;
}

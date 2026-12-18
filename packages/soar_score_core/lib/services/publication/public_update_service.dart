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
import '../../models/publication/publication_projection.dart';
import '../../models/sync/audit_event.dart';
import '../../repositories/contest_busy_error.dart';
import '../../repositories/publication_pending_repository.dart';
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
    final identityChange = shown
        .where((e) => e.roundId == contestId && e.identityPending)
        .firstOrNull;
    final result = await _publication.publishAutomatically(
      contestId,
      clientMutationId: 'auto-pending-${contestId.value}-$state',
      holdBack: (latest) => _heldBackRounds(contestId, latest, mode),
      // A marker left behind by a publish that did store its revision (the
      // clearing failed) finds the same public content: clear it, store
      // nothing (#1193).
      skipIfUnchanged: true,
      // A pending change to the contest identity (details, visibility) shows
      // there, so it must count as a change; other pending changes never
      // publish a staged contest edit (#1206).
      compareContestIdentity: identityChange != null,
      // The accepted values of that change, not the live contest, which may
      // carry a hosted edit staged since (#1206).
      identityContest: identityChange?.identitySnapshot != null
          ? await _acceptedIdentity(
              contestId,
              identityChange!.identitySnapshot!,
            )
          : identityChange == null
          ? await _publishedIdentity(contestId, latest)
          : null,
    );
    // A repeat of a publish whose clearing failed finds its projection and
    // stores nothing, so clear here too (a no-op after a stored publish).
    if (result != null && !result.created) {
      await repository.publicationPendingRepository.clear(contestId, shown);
    }
    return result;
  }

  /// The live contest with the accepted descriptive fields of a pending
  /// identity change (name, dates, venue) put on it from [snapshot]: the
  /// lifecycle state and results visibility stay live, since a hosted Hide or
  /// Show Results or the first score moving the contest to Running is newer
  /// than the snapshot (#1206).
  Future<Contest> _acceptedIdentity(
    Id contestId,
    Map<String, Object?> snapshot,
  ) async {
    final live = await repository.contestRepository.findById(contestId);
    if (live == null) return Contest.fromJson(snapshot);
    return Contest.fromJson({
      ...live.toJson(),
      for (final key in _descriptiveKeys) key: snapshot[key],
    });
  }

  static const _descriptiveKeys = [
    'name',
    'start_date_time',
    'end_date_time',
    'timezone',
    'host',
    'city',
    'state',
    'country',
  ];

  /// The contest as the public site shows it now: the live row with the
  /// published details put back, for a recovery of a change that is not to
  /// the contest details, so a hosted edit staged since stays private
  /// (#1206). Results visibility stays live: a hosted Hide or Show Results is
  /// an immediate director action that the next publish carries. Null when
  /// nothing is published yet.
  Future<Contest?> _publishedIdentity(
    Id contestId,
    PublicationProjection? latest,
  ) async {
    if (latest == null) return null;
    final live = await repository.contestRepository.findById(contestId);
    if (live == null) return null;
    final shown = latest.contestIdentity;
    return Contest.fromJson({
      ...live.toJson(),
      'name': shown['name'],
      'start_date_time': shown['start'],
      'end_date_time': shown['end'],
      'timezone': shown['timezone'],
      'host': shown['host'],
      'city': shown['city'],
      'state': shown['state'],
      'country': shown['country'],
    });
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

  /// Entity types whose accepted sync change alters what the public site
  /// shows, other than a score (scores mark their round) and `Contest` (it
  /// marks only a write that changed what is public). The sync acceptor marks
  /// the contest pending in the transaction that stores such a change (#1206).
  static const contestLevelTypes = {
    'ContestParticipation',
    'Team',
    'TeamMembership',
    'Round',
    'RoundGroup',
    'ReFlight',
    'ReFlightParticipant',
    'ContestConfigurationRevision',
    'MatrixRevision',
    'MatrixAssignment',
  };

  /// Publishes after a sync exchange stored changes, as the contest's update
  /// mode calls for. The exchange's own writes marked what is public and
  /// behind when they were stored (a score marks its round, any other
  /// public change marks the contest), so this is [recoverPending]: it
  /// reads only the marker, never the exchange's payloads or the live
  /// contest, so a replay of an old exchange publishes exactly what is
  /// still pending (nothing, when an earlier attempt published it) and
  /// never a later, unpublished edit (#1206).
  ///
  /// Never creates a publication. [exchangeMutationId] names the exchange in
  /// the audit of a failure. Returns the publish, or null when nothing is
  /// pending or the mode or the contest's publication state say not to. A
  /// failed publish is audited and thrown for the caller to log; the marker
  /// stays, so a replay, the next entry or the startup pass retries it.
  Future<PublishResult?> afterSync(
    Id contestId, {
    required String exchangeMutationId,
  }) => recoverPending(contestId, retryKey: 'sync-$exchangeMutationId');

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

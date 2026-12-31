import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:go_router/go_router.dart';
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/api_client_provider.dart';
import 'package:soar_score_contest/app_sync_provider.dart';
import 'package:soar_score_contest/l10n/app_localization_delegates.dart';
import 'package:soar_score_contest/l10n/app_localizations.dart';
import 'package:soar_score_contest/pages/contest/re_flight_draw_page.dart';
import 'package:soar_score_contest/pages/contest/re_flight_page.dart';
import 'package:soar_score_contest/pages/contest/scoring_page.dart';
import 'package:soar_score_contest/router.dart';
import 'package:soar_score_contest/services/sync/app_sync.dart';
import 'package:soar_score_contest/widgets/contest_scope.dart';
import 'package:soar_score_contest/widgets/unsaved_changes_guard.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'matrix_test_support.dart';

final Id _landingTableId = Id.parse('019c0000-0000-7000-8000-0000000000f1');
final Id _setBy = Id.parse('019c0000-0000-7000-8000-0000000000b1');

Id _sid(String kind, int n) =>
    Id.parse('019c0000-0000-7000-8000-$kind${n.toString().padLeft(8, '0')}');

/// The assignment id of [pilot] (1 to 4) in [round] of the drawn matrix.
Id scoringParticipationId(int pilot) => _sid('0001', pilot);

Id scoringAssignmentId(int round, int pilot) =>
    _sid('0004', round * 100 + pilot);

/// A fake server for the scoring page: the matrix server's reads, the score
/// slots, a landing table and the score entry.
///
/// [entryStatus] other than 200 answers every entry with that status and
/// [entryCode]. [offlineOnEntry] makes entries fail like a lost connection.
class ScoringServer {
  /// Answers the landing-table list empty, as a contest without a table.
  final bool noLandingTable;

  ScoringServer({
    Contest? contest,
    CurrentMatrix? matrix,
    Map<String, Object?> discipline = const {},
    Map<String, Object?> core = const {},
    this.noLandingTable = false,
    Id? disciplineProfileId,
  }) : matrixServer = MatrixServer(
         contest: contest ?? matrixContest(state: LifecycleState.running),
         configuration: _configuration(
           discipline,
           core,
           disciplineProfileId: disciplineProfileId,
         ),
         matrix: matrix ?? drawnMatrix(),
       ),
       _score = {};

  static ContestConfigurationRevision _configuration(
    Map<String, Object?> discipline,
    Map<String, Object?> core, {
    Id? disciplineProfileId,
  }) {
    final base = matrixConfiguration();
    return ContestConfigurationRevision(
      id: base.id,
      contestId: base.contestId,
      revisionNumber: base.revisionNumber,
      disciplineProfileId: disciplineProfileId ?? base.disciplineProfileId,
      config: ContestConfig(core: core, discipline: discipline),
      landingTableId: _landingTableId,
      createdBy: base.createdBy,
      createdAt: base.createdAt,
    );
  }

  final MatrixServer matrixServer;
  final Map<Id, OfficialScore> _score;

  /// What the submission review routes answer (#1129). Left empty, the
  /// routes answer 409 `backend_only` like an installation's own service.
  bool submissionReview = false;

  /// With [submissionReview], whether conflict records are kept; an
  /// installation reads waiting submissions but answers `backend_only` here.
  bool conflictsKept = true;
  final waitingSubmissions = <WaitingSubmissionDto>[];
  final submissionConflicts = <SubmissionConflictDto>[];
  final acknowledgedConflicts = <Id>[];

  /// Answers the acknowledge route with this status and a refusal.
  int acknowledgeStatus = 200;

  /// How many acknowledge requests arrived, and a gate that holds them.
  int acknowledgeRequests = 0;

  /// Holds the next conflicts read after it was computed, so an answer can
  /// arrive late.
  Completer<void>? holdConflictsAnswer;

  /// Completes once a held conflicts answer is captured and waiting.
  final conflictsAnswerHeld = Completer<void>();
  Completer<void>? holdAcknowledge;

  /// Holds the next waiting-submissions read, and completes
  /// [waitingAnswerHeld] once it is captured.
  Completer<void>? holdWaitingAnswer;
  final waitingAnswerHeld = Completer<void>();

  /// Fail the waiting-submissions or the conflicts read on its own.
  bool failWaitingRead = false;
  bool failConflictsRead = false;

  /// What the review routes answer (#1173). Left null, they answer 409
  /// `backend_only` like an installation's own service.
  List<DirectorReviewDto>? openReviews;

  /// The decision bodies received, by review id.
  final reviewDecisions = <Map<String, dynamic>>[];

  /// Answers a decision with this status and [reviewDecisionCode].
  int reviewDecisionStatus = 201;

  /// When set, a decision waits for this before it is answered.
  Completer<void>? holdReviewDecision;

  /// When set, the next review list read waits for this before it is answered.
  Completer<void>? holdReviewList;

  /// Sent as `public_update_warning` with a successful decision.
  String? reviewPublicUpdateWarning;

  /// The `public_update_warning` the group promotion answers with.
  String? groupPromotePublicUpdateWarning;

  /// The `public_update_warning` a single Mark official answers with.
  String? singlePromotePublicUpdateWarning;

  /// Holds the next promote request (single or group) until completed; the
  /// ones after it are not held.
  Completer<void>? holdNextPromote;
  String reviewDecisionCode = 'internal_error';

  /// Slots whose score is locked on its own.
  final Set<Id> lockedScores = {};

  /// The bodies of the lock requests received (dry runs too).
  final lockRequests = <Map<String, dynamic>>[];

  /// Answers a lock request with this status and [lockCode].
  int lockStatus = 200;
  String lockCode = 'contest_locked';

  /// Holds the next lock request that is not a dry run until completed.
  Completer<void>? holdLock;

  /// Refuses the next lock request that is not a dry run as
  /// `lock_coverage_changed`.
  bool lockCoverageChangesOnce = false;

  /// Answers group and round lock requests as `changed: false`, as when
  /// another session already put the target in the requested state.
  bool lockUnchanged = false;

  /// The `coverage` of the dry runs and the last one a real request named.
  String lockCoverage = 'c1';

  /// Makes the next unlock that is not a dry run answer `follow_up_failed`.
  bool lockFollowUpFailsOnce = false;

  /// The bodies of the whole-group re-fly requests received.
  final reFlyRequests = <Map<String, dynamic>>[];

  /// Answers a re-fly request with this status and the server's refusal.
  int reFlyStatus = 201;

  /// When set, a re-fly request waits for this before it is answered.
  Completer<void>? holdReFly;

  /// What `GET /re-flights/draw-context` answers: pilots 1 and 2 fly group
  /// A of round 1 and pilots 3 and 4 group B.
  ReFlightDrawContextView drawContext = ReFlightDrawContextView(
    recommendedSize: 2,
    maximumSize: 4,
    pilots: [
      for (var n = 1; n <= 4; n++)
        ReFlightDrawPilotView(
          participationId: scoringParticipationId(n),
          group: n <= 2 ? 1 : 2,
        ),
    ],
  );

  /// The bodies of the draws received.
  final drawRequests = <Map<String, dynamic>>[];

  /// Answers a draw with this status and the server's refusal.
  int drawStatus = 201;

  /// Stores the next drawn group but loses the answer.
  bool loseDrawResponse = false;

  /// The ids of the re-flights asked to be cancelled.
  final cancelRequests = <String>[];

  /// Answers a cancel request with this status and the server's refusal.
  int cancelStatus = 200;

  /// Whether reading the contest's re-flights fails as without a connection.
  bool reFlightsUnreadable = false;

  /// As [loseDrawResponse], for the next move and the next whole group.
  bool loseMoveResponse = false;
  bool loseReFlyResponse = false;

  /// As the server answers a repeated re-flight id: the stored one for the
  /// same request, and a refusal for a changed one. Null for a new id.
  http.Response? _repeated(
    Map<String, dynamic> body,
    List<Map<String, dynamic>> requests,
  ) {
    final stored = matrixServer.reFlights
        .where((r) => r.id.value == body['id'])
        .firstOrNull;
    if (stored == null) return null;
    if (jsonEncode(body) == jsonEncode(requests.first)) {
      return _json(stored.toJson(), 201);
    }
    return _json({
      'error': {
        'code': 'already_created',
        'message': 'an earlier request created this re-flight',
      },
    }, 409);
  }

  /// When set, a draw waits for this before it is answered.
  Completer<void>? holdDraw;

  /// What `GET /re-flights/move-targets` answers.
  List<ReFlightMoveTargetView> moveTargets = const [
    ReFlightMoveTargetView(
      group: 2,
      fit: ReFlightMoveFit.open,
      pilots: 2,
      capacity: 3,
    ),
  ];

  /// The bodies of the move requests received.
  final moveRequests = <Map<String, dynamic>>[];

  /// Answers a move request with this status and the server's refusal.
  int moveStatus = 201;

  /// When set, a move request waits for this before it is answered.
  Completer<void>? holdMove;

  /// Adds a ready re-flight that moves [pilot] of round [round] into
  /// [group]: its record and the pilot's flight there.
  ReFlight seedMove(int round, int pilot, int group, {Id? id, int? lane}) {
    final matrix = matrixServer.matrix!;
    final source = matrix.assignments.firstWhere(
      (a) => a.id == scoringAssignmentId(round, pilot),
    );
    final reFlight = ReFlight(
      id: id ?? Id.create(),
      contestId: source.contestId,
      creditedRoundId: source.creditedRoundId,
      sourceRoundId: source.scheduledRoundId,
      sourceGroup: source.group,
      type: ReFlightType.moveToGroup,
      sequence: 1,
      status: ReFlightStatus.readyToFly,
      reason: 'Re-flight granted',
      scheduledRoundId: source.scheduledRoundId,
      flownGroup: group,
      configRevisionId: _setBy,
      createdBy: _setBy,
      createdAt: DateTime.utc(2026, 10, 17, 16),
      groupFinalizedBy: _setBy,
      groupFinalizedAt: DateTime.utc(2026, 10, 17, 16),
    );
    matrixServer.reFlights.add(reFlight);
    matrixServer.claimants[reFlight.id] = {source.contestParticipationId};
    matrixServer.matrix = CurrentMatrix(
      revision: matrix.revision,
      rounds: matrix.rounds,
      groups: matrix.groups,
      assignments: [
        ...matrix.assignments,
        MatrixAssignment(
          id: Id.create(),
          contestId: source.contestId,
          matrixRevisionId: source.matrixRevisionId,
          contestParticipationId: source.contestParticipationId,
          scheduledRoundId: source.scheduledRoundId,
          creditedRoundId: source.creditedRoundId,
          group: group,
          lane: lane,
          flightSequence: source.flightSequence + 1,
          assignmentType: AssignmentType.reflight,
          sourceAssignmentId: source.id,
          reFlightId: reFlight.id,
          actorId: _setBy,
          reason: reFlight.reason,
          createdAt: DateTime.utc(2026, 10, 17, 16),
        ),
      ],
    );
    return reFlight;
  }

  /// Adds a ready re-flight of [group] of round [round] to the contest: its
  /// record, its group and one flight for every pilot of the group, of whom
  /// [claimants] (participations) were granted it.
  ReFlight seedReFlight(
    int round,
    int group, {
    Id? id,
    Set<Id>? claimants,
    ReFlightStatus status = ReFlightStatus.readyToFly,
    String reason = 'Re-fly whole group',
  }) {
    final matrix = matrixServer.matrix!;
    final target = matrix.rounds.firstWhere((r) => r.ordinal == round);
    final earlier = matrixServer.reFlights.where(
      (r) => r.scheduledRoundId == target.id,
    );
    final flown = target.groupCount + earlier.length + 1;
    final cancelled = status == ReFlightStatus.cancelled;
    final reFlight = ReFlight(
      id: id ?? Id.create(),
      contestId: target.contestId,
      creditedRoundId: target.id,
      sourceRoundId: target.id,
      sourceGroup: group,
      type: ReFlightType.reflyEntireGroup,
      sequence: earlier.where((r) => r.sourceGroup == group).length + 1,
      status: status,
      reason: reason,
      scheduledRoundId: target.id,
      flownGroup: flown,
      configRevisionId: _setBy,
      createdBy: _setBy,
      createdAt: DateTime.utc(2026, 10, 17, 16),
      groupFinalizedBy: _setBy,
      groupFinalizedAt: DateTime.utc(2026, 10, 17, 16),
      finalizedBy: status == ReFlightStatus.finalized ? _setBy : null,
      finalizedAt: status == ReFlightStatus.finalized
          ? DateTime.utc(2026, 10, 17, 17)
          : null,
      cancelledBy: cancelled ? _setBy : null,
      cancelledAt: cancelled ? DateTime.utc(2026, 10, 17, 17) : null,
      cancelReason: cancelled ? 'Withdrawn' : null,
    );
    matrixServer.reFlights.add(reFlight);
    if (claimants != null) matrixServer.claimants[reFlight.id] = claimants;
    final sources = [
      for (final a in matrix.assignments)
        if (a.scheduledRoundId == target.id &&
            a.group == group &&
            (claimants == null || a.supersededByAssignmentId == null))
          a,
    ];
    matrixServer.matrix = CurrentMatrix(
      revision: matrix.revision,
      rounds: matrix.rounds,
      groups: [
        ...matrix.groups,
        RoundGroup(
          id: Id.create(),
          contestId: target.contestId,
          roundId: target.id,
          groupNumber: flown,
        ),
      ],
      assignments: [
        ...matrix.assignments,
        for (final source in sources)
          MatrixAssignment(
            id: Id.create(),
            contestId: source.contestId,
            matrixRevisionId: source.matrixRevisionId,
            contestParticipationId: source.contestParticipationId,
            scheduledRoundId: target.id,
            creditedRoundId: target.id,
            group: flown,
            lane: source.lane,
            flightSequence: source.flightSequence + 1,
            assignmentType: AssignmentType.reflight,
            sourceAssignmentId: source.id,
            reFlightId: reFlight.id,
            actorId: _setBy,
            reason: reason,
            createdAt: DateTime.utc(2026, 10, 17, 16),
          ),
      ],
    );
    return reFlight;
  }

  /// The calculated results served for a round, by ordinal; a round without
  /// an entry answers "not calculated" as before.
  final Map<int, RoundResults> roundResults = {};

  /// When set, every read answers with this status instead of the data.
  int? readFailure;

  /// How many of the next reads fail with 503 before reads work again.
  int failNextReads = 0;

  int entryStatus = 200;
  bool queueDiscard = false;
  bool discardHasPendingWrite = false;
  final discardRequests = <Map<String, dynamic>>[];

  /// Answers a bulk request with this status instead of the entries, like
  /// a server without the bulk route (404).
  int bulkStatus = 200;

  /// The recalculation warning a bulk answer carries.
  String? bulkWarning;
  String entryCode = 'rejected';
  bool offlineOnEntry = false;

  /// Answers the entry for [assignmentId] with [status] and [code] instead
  /// of the defaults, for a row-specific failure while the rest succeeds.
  final Map<Id, (int, String)> entryFailures = {};

  /// The bodies of the entries received, in order (a bulk request adds one
  /// per entry).
  final List<Map<String, dynamic>> entries = [];

  /// How many score-entry requests arrived: a bulk request counts once.
  int entryRequests = 0;

  /// When set, a bulk request waits for this before it is answered.
  Completer<void>? holdBulk;

  /// Stores one entry like the server does and answers it: the status and
  /// the body of the single-entry route, or, for a [bulk] entry, the
  /// per-entry outcome (`result` or `error`).
  (int, Map<String, Object?>) _enter(
    Id assignmentId,
    Map<String, dynamic> body, {
    bool bulk = false,
  }) {
    entries.add(body);
    final failure = entryFailures[assignmentId];
    final status = failure?.$1 ?? entryStatus;
    final code = failure?.$2 ?? entryCode;
    if (status != 200) {
      final message = 'The entry was $code.';
      return (
        status,
        bulk
            ? {
                'error': {'status': status, 'code': code, 'message': message},
              }
            : {
                'error': {'code': code, 'message': message},
              },
      );
    }
    final revision = (_score[assignmentId]?.scoreRevision ?? 0) + 1;
    final components = Map<String, Object?>.from(
      body['components'] as Map<String, dynamic>,
    );
    final official = _official(assignmentId, components, revision);
    _score[assignmentId] = official;
    _authority[assignmentId] = Authority.director;
    _record(
      assignmentId,
      components,
      revision,
      body['reason'] as String? ?? 'Entered by the director',
    );
    // The first score moves a Ready contest to Running, as the server does.
    if (matrixServer.contest.lifecycleState == LifecycleState.ready) {
      matrixServer.contest = matrixServer.contest.copyWithState(
        lifecycleState: LifecycleState.running,
        updatedAt: DateTime.utc(2026, 10, 17, 15),
      );
    }
    final result = ScoreEntryResult(
      officialScore: official,
      placeholder: _placeholder(assignmentId),
      contest: matrixServer.contest,
      calculated: const CalculatedFlight(
        outcome: FlightOutcome.scored,
        rawScore: 0,
      ),
    ).toJson();
    return (200, bulk ? {'result': result} : result);
  }

  /// The history of each slot, oldest first.
  final Map<Id, List<ScoreHistoryEntry>> _history = {};

  /// The authority the attempt behind each official score was entered under,
  /// as the server reports it on the slot. Missing means a director's entry.
  final Map<Id, Authority> _authority = {};

  /// Makes every history read fail with this status when not 200.
  int historyStatus = 200;

  /// Pre-fills an official score for one slot.
  ///
  /// [authority] is who entered the values: a director unless a pilot's
  /// submission was adopted.
  void seedScore(
    Id assignmentId,
    Map<String, Object?> components, {
    Authority authority = Authority.director,
  }) {
    _score[assignmentId] = _official(assignmentId, components, 1);
    _authority[assignmentId] = authority;
    _record(assignmentId, components, 1, 'seeded');
  }

  /// Pre-fills the next revision of a slot, with its reason.
  void seedCorrection(
    Id assignmentId,
    Map<String, Object?> components,
    String reason,
  ) {
    final revision = (_score[assignmentId]?.scoreRevision ?? 0) + 1;
    _score[assignmentId] = _official(assignmentId, components, revision);
    _record(assignmentId, components, revision, reason);
  }

  /// When set, a promotion request waits for this before it is answered.
  Completer<void>? holdPromote;

  /// When set, a whole group promotion request is answered with this error
  /// status and none of its rows are decided.
  int? groupPromoteFailure;

  /// When set, the next read of the scores is answered with what the server
  /// knew then, but only after this completes. It is used once.
  Completer<void>? holdNextScoresRead;

  /// When set, the next read of a round's results waits for this before it is
  /// answered. It is used once.
  Completer<void>? holdNextResultsRead;

  /// When true, the held read is answered with a 503 once released.
  bool failHeldScoresRead = false;

  /// Slots whose official score the contest accepted automatically, and the
  /// revision the director confirmed for each (review closed).
  final Set<Id> _automatic = {};
  final Map<Id, int> _confirmed = {};

  /// Pre-fills an official score the contest accepted on its own: origin
  /// automatic, no official actor, review still open.
  void seedAutomaticScore(Id assignmentId, Map<String, Object?> components) {
    _automatic.add(assignmentId);
    _authority[assignmentId] = Authority.participant;
    _score[assignmentId] = _official(
      assignmentId,
      components,
      1,
      automatic: true,
    );
    (_history[assignmentId] ??= []).add(
      ScoreHistoryEntry(
        attemptId: _automaticAttempt,
        outcome: ScoreHistoryOutcome.current,
        scoreRevision: 1,
        components: components,
        reason: 'automatic_acceptance',
        actorId: null,
        authority: Authority.participant,
        selectionOrigin: SelectionOrigin.automatic,
        at: DateTime.utc(2026, 10, 17, 15),
      ),
    );
  }

  /// Pre-fills the history of a pilot's submission that a director made
  /// official: one entry, the submission itself. The submission took the slot
  /// to revision 1, so the official revision is 2, as in the real service.
  void seedAdoptedSubmission(Id assignmentId, Map<String, Object?> components) {
    (_history[assignmentId] ??= []).add(
      ScoreHistoryEntry(
        attemptId: _automaticAttempt,
        outcome: ScoreHistoryOutcome.current,
        scoreRevision: 2,
        components: components,
        reason: 'Made official by the director',
        actorId: Id.parse('01900000-0000-7000-8000-0000000000dd'),
        authority: Authority.participant,
        selectionOrigin: SelectionOrigin.manual,
        at: DateTime.utc(2026, 10, 17, 15),
      ),
    );
  }

  /// Another director confirms the automatic score of [assignmentId].
  void confirmAsDirector(Id assignmentId) {
    final score = _score[assignmentId]!;
    _confirm(assignmentId, score.scoreAttemptId.value, score.scoreRevision);
  }

  Id get _automaticAttempt => _sid('000a', 77);

  /// Per slot, a status and code the promotion routes answer instead of
  /// adopting the submission (for example 503 or 409 `locked`).
  final Map<Id, (int, String)> promoteFailures = {};

  /// Slots another operator makes official at the moment their promotion is
  /// processed: the request was built from a waiting submission, and the
  /// promotion is refused as changed because the slot is official by then.
  final Set<Id> officialDuringPromote = {};

  /// Slots whose promotion is queued for the service instead of adopted, as
  /// on a syncing installation; the slot then lists the pending intent.
  final Set<Id> queuePromotions = {};
  final Map<Id, Map<String, Object?>> _queued = {};

  /// The service decides the queued adoption of [assignmentId] as accepted:
  /// the submission becomes the official score and the intent is gone.
  void settleQueued(Id assignmentId) {
    final pending = _pendingAttempt(assignmentId)!;
    _queued.remove(assignmentId);
    queuePromotions.remove(assignmentId);
    seedScore(
      assignmentId,
      pending.rawComponents,
      authority: pending.authority,
    );
  }

  /// While true, reading the score list fails (a server error).
  bool failScoreReads = false;

  /// Promotion requests that arrived: a group request counts once.
  int promoteRequests = 0;

  /// Items of the group promotion requests, in order.
  final List<Map<String, dynamic>> promotedItems = [];

  /// The bodies of single-row promotion requests, as sent.
  final List<Map<String, dynamic>> promotedBodies = [];

  /// Stores the adoption of the waiting submission like the server does:
  /// the submission and score revision must be the ones now on the slot.
  (int, Map<String, Object?>) _promote(
    Id assignmentId,
    String sourceAttemptId,
    int expectedRevision,
  ) {
    promotedItems.add({
      'assignment_id': assignmentId.value,
      'source_attempt_id': sourceAttemptId,
      'expected_score_revision': expectedRevision,
    });
    if (officialDuringPromote.remove(assignmentId)) {
      final pending = _pendingAttempt(assignmentId)!;
      seedScore(
        assignmentId,
        pending.rawComponents,
        authority: pending.authority,
      );
    }
    final failure = promoteFailures[assignmentId];
    if (failure != null) {
      return (
        failure.$1,
        {
          'error': {
            'status': failure.$1,
            'code': failure.$2,
            'message': 'The adoption was ${failure.$2}.',
          },
        },
      );
    }
    final pending = _pendingAttempt(assignmentId);
    final revision = _score[assignmentId]?.scoreRevision ?? 0;
    if (_automatic.contains(assignmentId)) {
      if (queuePromotions.contains(assignmentId)) {
        return (
          202,
          {
            'queued': _queued[assignmentId] ??= {
              'operation_id': Id.create().value,
              'contest_id': matrixServer.contest.id.value,
              'assignment_id': assignmentId.value,
              'source_attempt_id': sourceAttemptId,
              'expected_score_revision': expectedRevision,
              'queued_at': '2026-11-17T10:00:00Z',
            },
          },
        );
      }
      return _confirm(assignmentId, sourceAttemptId, expectedRevision);
    }
    if (queuePromotions.contains(assignmentId) && pending != null) {
      return (
        202,
        {
          'queued': _queued[assignmentId] ??= {
            'operation_id': Id.create().value,
            'contest_id': matrixServer.contest.id.value,
            'assignment_id': assignmentId.value,
            'source_attempt_id': sourceAttemptId,
            'expected_score_revision': expectedRevision,
            'queued_at': '2026-11-17T10:00:00Z',
          },
        },
      );
    }
    if (pending == null ||
        pending.id.value != sourceAttemptId ||
        revision != expectedRevision) {
      return (
        409,
        {
          'error': {
            'status': 409,
            'code': 'stale_revision',
            'message': 'The slot changed.',
          },
        },
      );
    }
    final components = Map<String, Object?>.from(pending.rawComponents);
    _score[assignmentId] = _official(assignmentId, components, revision + 1);
    _authority[assignmentId] = pending.authority;
    _record(assignmentId, components, revision + 1, 'director_accepted');
    final result = ScoreEntryResult(
      officialScore: _score[assignmentId]!,
      placeholder: _placeholder(assignmentId),
      contest: matrixServer.contest,
      calculated: const CalculatedFlight(
        outcome: FlightOutcome.scored,
        rawScore: 0,
      ),
    ).toJson();
    return (200, {...result, 'replayed': false});
  }

  /// Confirming an automatic score: the director's decision closes review,
  /// with no second official version; repeating it is a replay.
  (int, Map<String, Object?>) _confirm(
    Id assignmentId,
    String sourceAttemptId,
    int expectedRevision,
  ) {
    final score = _score[assignmentId]!;
    if (sourceAttemptId != score.scoreAttemptId.value ||
        expectedRevision != score.scoreRevision) {
      return (
        409,
        {
          'error': {
            'status': 409,
            'code': 'stale_revision',
            'message': 'The slot changed.',
          },
        },
      );
    }
    final replayed = _confirmed[assignmentId] == score.scoreRevision;
    _confirmed[assignmentId] = score.scoreRevision;
    confirmedAssignments.add(assignmentId);
    final entries = _history[assignmentId]!;
    _history[assignmentId] = [
      for (final e in entries)
        e.outcome == ScoreHistoryOutcome.current
            ? ScoreHistoryEntry(
                attemptId: e.attemptId,
                outcome: e.outcome,
                scoreRevision: e.scoreRevision,
                components: e.components,
                reason: e.reason,
                actorId: e.actorId,
                authority: e.authority,
                selectionOrigin: e.selectionOrigin,
                at: e.at,
                reviewClosed: true,
              )
            : e,
    ];
    final result = ScoreEntryResult(
      officialScore: score,
      placeholder: _placeholder(assignmentId),
      contest: matrixServer.contest,
      calculated: const CalculatedFlight(
        outcome: FlightOutcome.scored,
        rawScore: 0,
      ),
    ).toJson();
    return (replayed ? 200 : 201, {...result, 'replayed': replayed});
  }

  /// Slots the director confirmed, in order.
  final List<Id> confirmedAssignments = [];

  final Set<Id> _submitted = {};
  final Set<Id> _inReview = {};

  /// Slots whose open review sits on top of an official score, which stays
  /// current while the review is open.
  final Set<Id> _reviewOverScore = {};

  /// Opens a review on the official score of [assignmentId].
  void seedReviewOverScore(Id assignmentId) {
    _inReview.add(assignmentId);
    _reviewOverScore.add(assignmentId);
  }

  /// What a sync pulls after the hosted service approved the review of
  /// [assignmentId]: the proposed [components] become the official score and
  /// the review closes.
  void pullApprovedReview(Id assignmentId, Map<String, dynamic> components) {
    _inReview.remove(assignmentId);
    _reviewOverScore.remove(assignmentId);
    _submitted.remove(assignmentId);
    seedCorrection(assignmentId, components, 'review approved');
  }

  /// The newest waiting submission of the slot, as the service lists it.
  ScoreAttempt? _pendingAttempt(Id assignmentId) {
    // Kept even after an official score, so a test can prove the row's own
    // gate hides stale values (the service itself drops it).
    if (!_submitted.contains(assignmentId)) return null;
    final entry = (_history[assignmentId] ?? const []).lastWhere(
      (e) => e.outcome == ScoreHistoryOutcome.pending,
    );
    return ScoreAttempt(
      id: entry.attemptId,
      contestId: contestId,
      scorePlaceholderId: _placeholderId(assignmentId),
      configRevisionId: _sid('000d', 1),
      matrixRevisionId: _sid('000e', 1),
      rawComponents: entry.components,
      actorId: _setBy,
      authority: Authority.participant,
      clientMutationId: 'seeded-pending',
      baseScoreRevision: 0,
      acceptedAt: DateTime.utc(2026, 10, 17, 15),
    );
  }

  /// A participant's submission waiting for the director: the slot is
  /// Submitted, with no official score.
  void seedPendingSubmission(
    Id assignmentId,
    Map<String, Object?> components, {
    bool inReview = false,
  }) {
    _submitted.add(assignmentId);
    if (inReview) _inReview.add(assignmentId);
    (_history[assignmentId] ??= []).add(
      ScoreHistoryEntry(
        attemptId: _sid('000c', 100 + (_history[assignmentId]?.length ?? 0)),
        outcome: ScoreHistoryOutcome.pending,
        components: components,
        actorId: _setBy,
        authority: Authority.participant,
      ),
    );
  }

  /// Adds a participant's submission that never became official.
  void seedLostSubmission(Id assignmentId, Map<String, Object?> components) {
    (_history[assignmentId] ??= []).add(
      ScoreHistoryEntry(
        attemptId: _sid('000c', (_history[assignmentId]?.length ?? 0) + 50),
        outcome: ScoreHistoryOutcome.notAdopted,
        components: components,
        actorId: _setBy,
        authority: Authority.participant,
      ),
    );
  }

  void _record(
    Id assignmentId,
    Map<String, Object?> components,
    int revision,
    String reason,
  ) {
    final entries = _history[assignmentId] ??= [];
    final shown = [
      for (final e in entries)
        if (e.outcome == ScoreHistoryOutcome.current)
          ScoreHistoryEntry(
            attemptId: e.attemptId,
            outcome: ScoreHistoryOutcome.superseded,
            scoreRevision: e.scoreRevision,
            components: e.components,
            reason: e.reason,
            actorId: e.actorId,
            authority: e.authority,
            at: e.at,
          )
        else
          e,
    ];
    shown.add(
      ScoreHistoryEntry(
        attemptId: _sid(
          '000c',
          revision + assignmentId.value.hashCode.abs() % 9999,
        ),
        outcome: ScoreHistoryOutcome.current,
        scoreRevision: revision,
        components: components,
        reason: reason,
        actorId: _setBy,
        authority: Authority.director,
        at: DateTime.utc(2026, 10, 17, 14 + revision),
      ),
    );
    _history[assignmentId] = shown;
  }

  OfficialScore _official(
    Id assignmentId,
    Map<String, Object?> components,
    int revision, {
    bool automatic = false,
  }) {
    // A later revision by the director replaces the automatic one.
    if (!automatic) _automatic.remove(assignmentId);
    return OfficialScore(
      id: _sid('0009', assignmentId.value.hashCode.abs() % 99999999),
      contestId: contestId,
      scorePlaceholderId: _placeholderId(assignmentId),
      scoreAttemptId: automatic ? _automaticAttempt : _sid('000a', 1),
      scoreRevision: revision,
      components: components,
      setAt: DateTime.utc(2026, 10, 17, 15),
      setBy: automatic ? null : _setBy,
      reason: automatic ? 'automatic_acceptance' : 'seeded',
      selectionOrigin: automatic
          ? SelectionOrigin.automatic
          : SelectionOrigin.manual,
    );
  }

  Id _placeholderId(Id assignmentId) =>
      _sid('0008', assignmentId.value.hashCode.abs() % 99999999);

  ScorePlaceholder _placeholder(Id assignmentId) {
    final matrix = matrixServer.matrix!;
    final assignment = matrix.assignments.firstWhere(
      (a) => a.id == assignmentId,
    );
    final score = _score[assignmentId];
    return ScorePlaceholder(
      id: _placeholderId(assignmentId),
      contestId: contestId,
      contestParticipationId: assignment.contestParticipationId,
      assignmentId: assignmentId,
      state:
          _inReview.contains(assignmentId) &&
              (score == null || _reviewOverScore.contains(assignmentId))
          ? ScorePlaceholderState.inReview
          : score != null
          ? ScorePlaceholderState.official
          : _submitted.contains(assignmentId)
          ? ScorePlaceholderState.submitted
          : ScorePlaceholderState.notEntered,
      scoreRevision: score?.scoreRevision ?? 0,
      currentAttemptId: score?.scoreAttemptId,
      reviewClosedScoreRevision: _confirmed[assignmentId],
      lockedBy: lockedScores.contains(assignmentId) ? _setBy : null,
      lockedAt: lockedScores.contains(assignmentId)
          ? DateTime.utc(2026, 10, 17, 15)
          : null,
    );
  }

  http.Response _json(Object body, [int status = 200]) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  Future<http.Response> handle(http.Request request) async {
    final path = request.url.path;
    var failure = readFailure;
    if (failure == null && failNextReads > 0 && request.method == 'GET') {
      failNextReads--;
      failure = 503;
    }
    if (failure != null && request.method == 'GET') {
      return _json({
        'code': failure == 403 ? 'forbidden' : 'unavailable',
        'message': 'Not available.',
      }, failure);
    }
    if (path.contains('/submissions/')) {
      if (!submissionReview ||
          (!conflictsKept && !path.endsWith('/submissions/waiting'))) {
        return _json({
          'error': {'code': 'backend_only', 'message': 'Hosted service only.'},
        }, 409);
      }
      if (request.method == 'GET' && path.endsWith('/submissions/waiting')) {
        final late = holdWaitingAnswer;
        holdWaitingAnswer = null;
        if (late != null) {
          if (!waitingAnswerHeld.isCompleted) waitingAnswerHeld.complete();
          await late.future;
        }
        if (failWaitingRead) {
          return _json({
            'code': 'unavailable',
            'message': 'Not available.',
          }, 503);
        }
        return _json(
          WaitingSubmissionsDto(
            contestId: matrixServer.contest.id,
            submissions: waitingSubmissions,
          ).toJson(),
        );
      }
      if (request.method == 'GET' && path.endsWith('/submissions/conflicts')) {
        if (failConflictsRead) {
          return _json({
            'code': 'unavailable',
            'message': 'Not available.',
          }, 503);
        }
        final late = holdConflictsAnswer;
        holdConflictsAnswer = null;
        final answer = SubmissionConflictsDto(
          contestId: matrixServer.contest.id,
          conflicts: [...submissionConflicts],
        ).toJson();
        if (late != null) {
          if (!conflictsAnswerHeld.isCompleted) conflictsAnswerHeld.complete();
          await late.future;
          return _json(answer);
        }
        return _json(
          SubmissionConflictsDto(
            contestId: matrixServer.contest.id,
            conflicts: [
              for (final c in submissionConflicts)
                if (!acknowledgedConflicts.contains(c.id)) c,
            ],
          ).toJson(),
        );
      }
      if (request.method == 'POST' && path.endsWith('/acknowledge')) {
        acknowledgeRequests++;
        await holdAcknowledge?.future;
        if (acknowledgeStatus != 200) {
          return _json({
            'error': {'code': 'internal_error', 'message': 'Try again.'},
          }, acknowledgeStatus);
        }
        final id = Id.parse(path.split('/')[path.split('/').length - 2]);
        acknowledgedConflicts.add(id);
        return _json(
          submissionConflicts.firstWhere((c) => c.id == id).toJson(),
        );
      }
    }
    if (path.contains('/reviews')) {
      final reviews = openReviews;
      if (reviews == null) {
        return _json({
          'error': {'code': 'backend_only', 'message': 'Hosted service only.'},
        }, 409);
      }
      if (request.method == 'GET') {
        final hold = holdReviewList;
        holdReviewList = null;
        if (hold != null) await hold.future;
        return _json(
          DirectorReviewsDto(
            contestId: matrixServer.contest.id,
            reviews: reviews,
          ).toJson(),
        );
      }
      if (request.method == 'POST' && path.endsWith('/decision')) {
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        reviewDecisions.add({'path': path, ...body});
        await holdReviewDecision?.future;
        if (reviewDecisionStatus >= 400) {
          return _json({
            'error': {'code': reviewDecisionCode, 'message': 'Refused.'},
          }, reviewDecisionStatus);
        }
        final id = Id.parse(path.split('/')[path.split('/').length - 2]);
        final review = reviews.firstWhere((r) => r.id == id);
        reviews.removeWhere((r) => r.id == id);
        final outcome = body['decision'];
        _inReview.remove(review.assignmentId);
        _reviewOverScore.remove(review.assignmentId);
        if (outcome == 'approve') {
          _submitted.remove(review.assignmentId);
          seedCorrection(
            review.assignmentId,
            review.proposedComponents,
            'review approved',
          );
        }
        return _json(
          DecideReviewResponse(
            id: id,
            state: switch (outcome) {
              'approve' => ReviewRequestState.approved,
              'reject' => ReviewRequestState.rejected,
              _ => ReviewRequestState.superseded,
            },
            scoreRevision: review.scoreRevision + 1,
            replayed: false,
            publicUpdateWarning: reviewPublicUpdateWarning,
          ).toJson(),
          201,
        );
      }
    }
    if (request.method == 'GET' && path.endsWith('/landing-tables')) {
      if (noLandingTable) return _json({'landing_tables': []});
      return _json({
        'landing_tables': [
          {
            'table': LandingTable(
              id: _landingTableId,
              name: 'F5J standard',
              inputUnit: LandingInputUnit.meters,
              createdAt: DateTime.utc(2026),
            ).toJson(),
            'results': [
              for (final (i, (key, label, points)) in [
                ('within_1m', 'Within 1 m', 50),
                ('within_5m', 'Within 5 m', 30),
                ('within_10m', 'Within 10 m', 10),
              ].indexed)
                LandingResult(
                  id: _sid('000b', i + 1),
                  landingTableId: _landingTableId,
                  entryKey: key,
                  displayValue: label,
                  pointValue: points,
                  ordinalPosition: i,
                ).toJson(),
            ],
            'in_use': true,
          },
        ],
      });
    }
    if (request.method == 'GET' && path.endsWith('/scores/history')) {
      if (historyStatus != 200) {
        return _json({
          'error': {'code': 'rejected', 'message': 'No history for you.'},
        }, historyStatus);
      }
      final assignmentId = Id.parse(
        path.split('/')[path.split('/').length - 3],
      );
      return _json(
        ScoreHistory(
          assignmentId: assignmentId,
          entries: _history[assignmentId] ?? const [],
        ).toJson(),
      );
    }
    if (request.method == 'GET' && path.endsWith('/scores')) {
      if (failScoreReads) {
        return _json({
          'error': {'code': 'server_error', 'message': 'Failed.'},
        }, 500);
      }
      final matrix = matrixServer.matrix!;
      final answer = _json({
        'scores': [
          for (final assignment in matrix.assignments)
            {
              'placeholder': _placeholder(assignment.id).toJson(),
              'official_score': _score[assignment.id]?.toJson(),
              'pending_attempt': _pendingAttempt(assignment.id)?.toJson(),
              'pending_promotion': _queued[assignment.id],
              'official_attempt_authority': _score[assignment.id] == null
                  ? null
                  : _authorityText(
                      _authority[assignment.id] ?? Authority.director,
                    ),
            },
        ],
        'rounds': const <Object>[],
      });
      // The answer above is what the server knew when the read arrived; a
      // held read delivers it late, after later reads were answered.
      final hold = holdNextScoresRead;
      if (hold != null) {
        holdNextScoresRead = null;
        await hold.future;
        if (failHeldScoresRead) {
          failHeldScoresRead = false;
          return _json({
            'error': {'code': 'server_error', 'message': 'Failed.'},
          }, 503);
        }
      }
      return answer;
    }
    if (request.method == 'GET' && path.contains('/results/rounds/')) {
      final hold = holdNextResultsRead;
      holdNextResultsRead = null;
      await hold?.future;
      final served = roundResults[int.tryParse(path.split('/').last)];
      if (served != null) return _json(served.toJson());
      return _json({
        'error': {'code': 'not_calculated', 'message': 'none'},
      }, 400);
    }
    if (request.method == 'GET' &&
        path.endsWith('/pending-score-writes') &&
        discardHasPendingWrite) {
      return _json({
        'score_revision': 1,
        'pending_score_write_ids': ['attempt:pending'],
      });
    }
    if (request.method == 'POST' && path.endsWith('/moves') && queueDiscard) {
      discardRequests.add(jsonDecode(request.body) as Map<String, dynamic>);
      if (discardHasPendingWrite && discardRequests.length == 1) {
        return _json({
          'error': {
            'code': 'score_write_in_progress',
            'message': 'Score write pending.',
          },
        }, 409);
      }
      return _json({'queued': true}, 202);
    }
    if (request.method == 'POST' && path.endsWith('/scores/official')) {
      promoteRequests++;
      await holdPromote?.future;
      final next = holdNextPromote;
      holdNextPromote = null;
      await next?.future;
      if (offlineOnEntry) {
        throw http.ClientException('offline', request.url);
      }
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      if (path.contains('/groups/')) {
        final whole = groupPromoteFailure;
        if (whole != null) {
          return _json({
            'error': {'code': 'contest_busy', 'message': 'Busy.'},
          }, whole);
        }
        return _json({
          'outcomes': [
            for (final raw in body['items'] as List<dynamic>)
              () {
                final item = raw as Map<String, dynamic>;
                final id = Id.parse(item['assignment_id'] as String);
                final (status, answer) = _promote(
                  id,
                  item['source_attempt_id'] as String,
                  item['expected_score_revision'] as int,
                );
                return {
                  'assignment_id': id.value,
                  if (status == 200 || status == 201)
                    'result': answer
                  else if (status == 202)
                    'queued': answer['queued']
                  else
                    'error': (answer['error']! as Map<String, Object?>),
                };
              }(),
          ],
          'not_requested': <String>[],
          'recalculation_warning': null,
          'public_update_warning': groupPromotePublicUpdateWarning,
        });
      }
      promotedBodies.add(body);
      final segments = path.split('/');
      final (status, answer) = _promote(
        Id.parse(segments[segments.length - 3]),
        body['source_attempt_id'] as String,
        body['expected_score_revision'] as int,
      );
      if (status == 200 || status == 201 || status == 202) {
        return _json({
          ...answer,
          if (status != 202)
            'public_update_warning': singlePromotePublicUpdateWarning,
        }, status);
      }
      final error = (answer['error']! as Map<String, Object?>);
      return _json({
        'error': {'code': error['code'], 'message': error['message']},
      }, status);
    }
    if (request.method == 'POST' && path.endsWith('/locks')) {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      lockRequests.add(body);
      // A stale revision is only ever refused to the request that names it.
      final staleOnly = lockCode == 'stale_revision' && body['dry_run'] == true;
      if (lockStatus != 200 && !staleOnly) {
        return _json({
          'error': {'code': lockCode, 'message': 'Refused.'},
        }, lockStatus);
      }
      final lock = body['action'] == 'lock';
      final dry = body['dry_run'] == true;
      if (!dry && holdLock != null) await holdLock!.future;
      if (!dry && lockCoverageChangesOnce) {
        lockCoverageChangesOnce = false;
        lockCoverage = 'c2';
        return _json({
          'error': {'code': 'lock_coverage_changed', 'message': 'Changed.'},
        }, 409);
      }
      final scope = body['scope'] as String;
      final assignmentId = scope == 'score'
          ? Id.parse(body['assignment_id'] as String)
          : null;
      final changed = assignmentId == null
          ? !lockUnchanged
          : lockedScores.contains(assignmentId) != lock;
      if (assignmentId != null && changed && !dry) {
        lock
            ? lockedScores.add(assignmentId)
            : lockedScores.remove(assignmentId);
      }
      final warn = !lock && !dry && lockFollowUpFailsOnce;
      if (warn) lockFollowUpFailsOnce = false;
      return _json({
        'action': body['action'],
        'scope': scope,
        'round': 1,
        'group': body['group'] ?? (scope == 'score' ? 1 : null),
        'assignment_id': assignmentId?.value,
        'changed': changed,
        'groups': scope == 'round' ? 2 : 1,
        'scores': scope == 'score' ? 1 : (scope == 'group' ? 2 : 4),
        'target_id': _sid('0009', 1).value,
        'revision': 3,
        if (scope != 'score') 'coverage': lockCoverage,
        'dry_run': dry,
        if (warn) 'warning': 'follow_up_failed',
      });
    }
    if (request.method == 'POST' && path.endsWith('/scores/bulk')) {
      entryRequests++;
      await holdBulk?.future;
      if (offlineOnEntry) {
        throw http.ClientException('offline', request.url);
      }
      if (bulkStatus != 200) {
        return _json({
          'error': {'code': 'not_found', 'message': 'No such route.'},
        }, bulkStatus);
      }
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      return _json({
        'results': [
          for (final raw in body['entries'] as List<dynamic>)
            _enter(
              Id.parse(
                (raw as Map<String, dynamic>)['assignment_id'] as String,
              ),
              raw,
              bulk: true,
            ).$2,
        ],
        'recalculation_warning': bulkWarning,
      });
    }
    if (request.method == 'POST' && path.endsWith('/scores')) {
      entryRequests++;
      if (offlineOnEntry) {
        throw http.ClientException('offline', request.url);
      }
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final segments = path.split('/');
      final assignmentId = Id.parse(segments[segments.length - 2]);
      final (status, answer) = _enter(assignmentId, body);
      return _json(answer, status);
    }
    if (reFlightsUnreadable &&
        request.method == 'GET' &&
        path.endsWith('/re-flights')) {
      throw http.ClientException('offline', request.url);
    }
    final cancel = RegExp(r'/re-flights/([^/]+)/cancel$').firstMatch(path);
    if (request.method == 'POST' && cancel != null) {
      cancelRequests.add(cancel.group(1)!);
      if (offlineOnEntry) {
        throw http.ClientException('offline', request.url);
      }
      if (cancelStatus != 200) {
        return _json({
          'error': {'code': 'has_scores', 'message': 'a flight has a score'},
        }, cancelStatus);
      }
      final at = matrixServer.reFlights.indexWhere(
        (r) => r.id.value == cancel.group(1),
      );
      final cancelled = ReFlight.fromJson({
        ...matrixServer.reFlights[at].toJson(),
        'status': 'Cancelled',
        'cancelled_by': _setBy.value,
        'cancelled_at': '2026-10-17T17:00:00.000Z',
        'cancel_reason': 'Re-flight cancelled',
      });
      matrixServer.reFlights[at] = cancelled;
      return _json(cancelled.toJson());
    }
    if (request.method == 'GET' && path.endsWith('/re-flights/draw-context')) {
      return _json(drawContext.toJson());
    }
    if (request.method == 'POST' && path.endsWith('/re-flights/draw')) {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      drawRequests.add(body);
      await holdDraw?.future;
      if (offlineOnEntry) {
        throw http.ClientException('offline', request.url);
      }
      final repeated = _repeated(body, drawRequests);
      if (repeated != null) return repeated;
      if (drawStatus != 201) {
        return _json({
          'error': {
            'code': 'draw_changed',
            'message': 'the pilots who can be drawn changed',
          },
        }, drawStatus);
      }
      final round = matrixServer.matrix!.rounds.firstWhere(
        (r) => r.id.value == body['round_id'],
      );
      final reFlight = seedReFlight(
        round.ordinal,
        1,
        id: Id.parse(body['id'] as String),
        reason: body['reason'] as String,
      );
      if (loseDrawResponse) {
        loseDrawResponse = false;
        throw http.ClientException('connection lost', request.url);
      }
      return _json(reFlight.toJson(), 201);
    }
    if (request.method == 'GET' && path.endsWith('/re-flights/move-targets')) {
      return _json({
        'targets': [for (final target in moveTargets) target.toJson()],
      });
    }
    if (request.method == 'POST' && path.endsWith('/re-flights/move')) {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      moveRequests.add(body);
      await holdMove?.future;
      if (offlineOnEntry) {
        throw http.ClientException('offline', request.url);
      }
      final repeated = _repeated(body, moveRequests);
      if (repeated != null) return repeated;
      if (moveStatus != 201) {
        return _json({
          'error': {
            'code': 'group_already_flown',
            'message': 'group 2 has flown',
          },
        }, moveStatus);
      }
      final source = matrixServer.matrix!.assignments.firstWhere(
        (a) => a.id.value == body['source_assignment_id'],
      );
      final round = matrixServer.matrix!.rounds.firstWhere(
        (r) => r.id == source.scheduledRoundId,
      );
      final pilot = [
        1,
        2,
        3,
        4,
      ].firstWhere((n) => scoringAssignmentId(round.ordinal, n) == source.id);
      final reFlight = seedMove(
        round.ordinal,
        pilot,
        body['target_group'] as int,
        id: Id.parse(body['id'] as String),
        lane: body['lane'] as int?,
      );
      if (loseMoveResponse) {
        loseMoveResponse = false;
        throw http.ClientException('connection lost', request.url);
      }
      return _json(reFlight.toJson(), 201);
    }
    if (request.method == 'POST' && path.endsWith('/re-flights/group')) {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      reFlyRequests.add(body);
      await holdReFly?.future;
      if (offlineOnEntry) {
        throw http.ClientException('offline', request.url);
      }
      final repeated = _repeated(body, reFlyRequests);
      if (repeated != null) return repeated;
      if (reFlyStatus != 201) {
        return _json({
          'error': {
            'code': 'group_locked',
            'message': 'group 1 is locked; unlock it first',
          },
        }, reFlyStatus);
      }
      final round = matrixServer.matrix!.rounds.firstWhere(
        (r) => r.id.value == body['round_id'],
      );
      final reFlight = seedReFlight(
        round.ordinal,
        body['group'] as int,
        id: Id.parse(body['id'] as String),
        reason: body['reason'] as String,
      );
      if (loseReFlyResponse) {
        loseReFlyResponse = false;
        throw http.ClientException('connection lost', request.url);
      }
      return _json(reFlight.toJson(), 201);
    }
    return matrixServer.handle(request);
  }
}

/// Pumps [ContestScoringPage] against [server] in a window of [size].
Future<void> pumpScoringPage(
  WidgetTester tester,
  ScoringServer server, {
  Size size = const Size(1280, 1100),
  int? round,
  int? group,
  ContestScope? shell,
  AppSync? sync,

  /// The width the shell's rail and its divider take from the page (the real
  /// rail is 72 px plus a 1 px divider); 0 shows the page alone.
  double railWidth = 0,

  /// The text size choice as a multiplier (Extra large is 1.5).
  double textScale = 1,

  /// Observers on the router's navigator, to count route pops.
  List<NavigatorObserver> observers = const [],

  /// The hosted service, when the app has one apart from [server] (native:
  /// the embedded server is [server]); publication-style calls go there.
  ScoringServer? hostedServer,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final reFlightGuard = UnsavedChangesGuard();
  final scoringGuard = UnsavedChangesGuard();
  final drawGuard = UnsavedChangesGuard();
  final router = GoRouter(
    observers: observers,
    initialLocation: contestScoringPath(
      matrixContestId,
      round: round,
      group: group,
    ),
    routes: [
      GoRoute(
        path: contestScoringPath(matrixContestId),
        builder: (context, state) {
          final page = Scaffold(
            body: ContestScoringPage(
              contestId: matrixContestId,
              round: int.tryParse(state.uri.queryParameters['round'] ?? ''),
              group: int.tryParse(state.uri.queryParameters['group'] ?? ''),
              guard: scoringGuard,
            ),
          );
          final framed = railWidth == 0
              ? page
              : Row(
                  children: [
                    SizedBox(width: railWidth - 1),
                    const VerticalDivider(width: 1, thickness: 1),
                    Expanded(child: page),
                  ],
                );
          return shell == null
              ? framed
              : ContestScope(
                  contest: shell.contest,
                  reload: shell.reload,
                  child: framed,
                );
        },
        onExit: (context, state) => scoringGuard.confirmLeave(),
      ),
      GoRoute(
        path: '${contestScoringPath(matrixContestId)}/re-flight',
        builder: (context, state) => Scaffold(
          body: ContestReFlightPage(
            contestId: matrixContestId,
            round: int.tryParse(state.uri.queryParameters['round'] ?? ''),
            group: int.tryParse(state.uri.queryParameters['group'] ?? ''),
            guard: reFlightGuard,
          ),
        ),
        onExit: (context, state) => reFlightGuard.confirmLeave(),
      ),
      GoRoute(
        path: '${contestScoringPath(matrixContestId)}/re-flight/draw',
        builder: (context, state) => Scaffold(
          body: ContestReFlightDrawPage(
            contestId: matrixContestId,
            round: int.tryParse(state.uri.queryParameters['round'] ?? ''),
            group: int.tryParse(state.uri.queryParameters['group'] ?? ''),
            pilot: state.uri.queryParameters['pilot'],
            guard: drawGuard,
            newSeed: () => 7,
          ),
        ),
        onExit: (context, state) => drawGuard.confirmLeave(),
      ),
      GoRoute(
        path: contestMatrixPath(matrixContestId),
        builder: (context, state) => const Text('Matrix stub'),
      ),
    ],
  );
  addTearDown(router.dispose);
  final local = ApiClientInherited(
    client: ApiClient(
      baseUrl: Uri.parse('http://localhost'),
      httpClient: MockClient(server.handle),
    ),
    child: MaterialApp.router(
      routerConfig: router,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      localizationsDelegates: appLocalizationDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    ),
  );
  final app = hostedServer == null
      ? local
      : PublicationClientInherited(
          client: ApiClient(
            baseUrl: Uri.parse('http://hosted.localhost'),
            httpClient: MockClient(hostedServer.handle),
          ),
          child: local,
        );
  await tester.pumpWidget(
    sync == null ? app : AppSyncInherited(sync: sync, child: app),
  );
  await tester.pumpAndSettle();
}

/// The text an [Authority] serializes as (`plan/data-model/enumerations.md`).
String _authorityText(Authority authority) =>
    '${authority.name[0].toUpperCase()}${authority.name.substring(1)}';

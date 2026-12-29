import 'dart:math';

import 'package:soar_score_api/soar_score_api.dart' show ParticipantErrorCodes;
import 'package:soar_score_core/soar_score_core.dart' show f3kTaskForCode;

import '../models/entry_context.dart';
import '../models/group_result_row.dart';
import '../models/group_results.dart';
import '../models/pilot_overview.dart';
import '../models/pilot_round.dart';
import '../models/round_task.dart';
import '../models/score_review.dart';
import '../models/score_submission.dart';
import '../models/team_overview.dart';
import '../models/team_pilot.dart';
import '../services/score_format.dart';
import 'sample_data.dart';
import 'sample_self_score_repository.dart';
import 'self_score_repository.dart';

/// The F3K sample contest of the self-scoring design brief
/// (`plan/ui/participant-scoring/briefs/self-scoring-f3k.md`), for building
/// the F3K screens before the server sends tasks. Everything that is not
/// about a round's task comes from [SampleSelfScoreRepository].
///
/// Rounds 1 to 8 fly tasks A10, D, H, G, K, none yet, C3 and E10. Rounds
/// before [nextRound] are scored.
class F3kSampleSelfScoreRepository extends SampleSelfScoreRepository {
  F3kSampleSelfScoreRepository({
    this.nextRound = 4,
    this.changesTaskOnSubmit = false,
  }) : super(landingTable: const []);

  /// The round the pilot scores next; any of the eight, so that every task's
  /// entry form can be opened.
  final int nextRound;

  /// The director changes round 4 from Task G to Task I while its first score
  /// is being sent, which is refused with `task_changed`.
  final bool changesTaskOnSubmit;

  bool _taskChanged = false;

  static const _codes = ['A10', 'D', 'H', 'G', 'K', null, 'C3', 'E10'];
  static const _groups = ['A', 'C', 'A', 'B', 'D', 'A', 'C', 'B'];
  static const _lanes = [3, 1, 2, 1, 4, 1, 2, 3];

  /// Jane Smith's times for each round, as typed.
  static const _times = <int, List<double>>{
    1: [252.3],
    2: [190, 160.5],
    3: [63, 239, 182, 90],
    4: [119.8, 118.2, 117, 115.6, 109.3],
    5: [61, 88.5, 0, 140, 185],
    7: [45, 50, 35],
    8: [45, 50, 47],
  };

  RoundTask? _task(int round) {
    final code = round == 4 && _taskChanged ? 'I' : _codes[round - 1];
    if (code == null) return null;
    final task = f3kTaskForCode(code)!;
    return RoundTask(
      code: task.code,
      name: task.definition.name,
      workingTimeSeconds: task.definition.workingTimeSeconds,
      attemptCount: task.attemptCount,
      attemptMaxSeconds: task.attemptMaxSeconds,
      selection: task.selection,
    );
  }

  static Map<String, Object?> _components(List<double> times) => {
    for (var i = 0; i < times.length; i++)
      RoundTask.attemptKey(i + 1): times[i],
  };

  /// Times entered from attempt 1 with none left out, by attempt number.
  static Map<int, double> _numbered(List<double> times) => {
    for (var i = 0; i < times.length; i++) i + 1: times[i],
  };

  /// Each attempt as it counts, under its own number: an attempt keeps its
  /// maximum when an earlier one is absent. Task H matches its maximums to
  /// the attempts from longest to shortest.
  static List<AttemptResult> _attempts(RoundTask task, Map<int, double> times) {
    final maxima = task.attemptMaxSeconds;
    final longestFirst = times.keys.toList();
    if (task.letter == 'H') {
      longestFirst.sort((a, b) => times[b]!.compareTo(times[a]!));
    }
    int position(int number) =>
        task.letter == 'H' ? longestFirst.indexOf(number) : number - 1;
    return [
      for (final MapEntry(key: number, value: time) in times.entries)
        AttemptResult(
          number: number,
          enteredSeconds: time,
          countedSeconds: maxima == null
              ? time
              : min(time, maxima[position(number)]),
        ),
    ];
  }

  /// The counted seconds, limited to the working time less one second for
  /// each attempt that scored.
  static double _rawScore(RoundTask task, List<AttemptResult> attempts) {
    final sum = attempts.fold<double>(0, (s, a) => s + a.countedSeconds);
    final working = task.workingTimeSeconds;
    final scored = attempts.where((a) => a.countedSeconds > 0).length;
    final limited = working == null
        ? sum
        : min(sum, (working - scored).toDouble());
    return (limited * 10).round() / 10;
  }

  ScoreDetails _details(RoundTask task, Map<int, double> times) {
    final attempts = _attempts(task, times);
    return ScoreDetails(
      rawScore: ScoreFormat.score(_rawScore(task, attempts)),
      enteredBy: SampleData.pilotName,
      attempts: attempts,
    );
  }

  PilotRoundStatus _status(int round) {
    if (round > nextRound) return PilotRoundStatus.upcoming;
    if (round == nextRound) return PilotRoundStatus.nextToScore;
    return round == 3
        ? PilotRoundStatus.pendingReview
        : PilotRoundStatus.submitted;
  }

  bool _isScored(int round) => round < nextRound && _times.containsKey(round);

  void _requireRound(int round) {
    if (round < 1 || round > _codes.length) {
      throw const SelfScoreLoadException('This round could not be found.');
    }
  }

  @override
  Future<PilotOverview> pilotOverview(String contestId, String pilotId) async {
    final sample = await super.pilotOverview(contestId, pilotId);
    return PilotOverview(
      contestName: sample.contestName,
      teamName: sample.teamName,
      pilotName: sample.pilotName,
      pilotNumber: sample.pilotNumber,
      rounds: [
        for (var round = 1; round <= _codes.length; round++)
          PilotRound(
            number: round,
            group: _groups[round - 1],
            lane: _lanes[round - 1],
            status: _status(round),
            task: _task(round),
            taskNotSet: _codes[round - 1] == null,
            enteredBy: _isScored(round) ? 'you' : null,
          ),
      ],
    );
  }

  @override
  Future<EntryContext> entryContext(
    String contestId,
    String pilotId,
    int round, {
    int? flight,
  }) async {
    // For the check that the contest exists.
    await super.pilotOverview(contestId, pilotId);
    _requireRound(round);
    final task = _task(round);
    final times = _isScored(round) ? _times[round] : null;
    return EntryContext(
      pilotName: SampleData.pilotNameOf(pilotId),
      pilotNumber: int.tryParse(pilotId) ?? 0,
      round: round,
      roundCount: _codes.length,
      lastOpenRound: max(round, nextRound),
      group: _groups[round - 1],
      lane: _lanes[round - 1],
      task: task,
      taskNotSet: task == null,
      fieldKeys: [
        for (var i = 1; i <= (task?.attemptCount ?? 0); i++)
          RoundTask.attemptKey(i),
      ],
      timeDecimals: 1,
      // Task C has no working time: an attempt ends with its landing window.
      maxAttemptSeconds: task == null
          ? null
          : (task.workingTimeSeconds ?? 213).toDouble(),
      landingTable: const [],
      allowsMotorRestart: false,
      alreadySubmitted: times != null,
      submittedScore: times == null
          ? null
          : SubmittedScore(
              components: _components(times),
              details: _details(task!, _numbered(times)),
            ),
    );
  }

  @override
  Future<SubmitResult> submitScore(ScoreSubmission submission) async {
    await super.pilotOverview(submission.contestId, submission.pilotId);
    _requireRound(submission.round);
    var task = _task(submission.round);
    if (task == null) {
      return const ScoreRejected(
        code: ParticipantErrorCodes.taskNotSet,
        message: '',
      );
    }
    final changesNow =
        changesTaskOnSubmit && submission.round == 4 && !_taskChanged;
    if (changesNow) {
      _taskChanged = true;
      task = _task(submission.round)!;
    }
    final sentFor = submission.taskCode;
    if (changesNow || (sentFor != null && sentFor != task.code)) {
      return ScoreRejected(
        code: ParticipantErrorCodes.taskChanged,
        message: '',
        currentTask: task,
      );
    }
    final times = {
      for (var i = 1; i <= task.attemptCount; i++)
        if (submission.components[RoundTask.attemptKey(i)] case final num time)
          i: time.toDouble(),
    };
    return ScoreAccepted(flightScore: '1000', details: _details(task, times));
  }

  @override
  Future<ScoreReview> scoreReview(
    String contestId,
    String pilotId,
    int round, {
    int flight = 1,
  }) async {
    await super.pilotOverview(contestId, pilotId);
    _requireRound(round);
    final scored = _isScored(round);
    final components = scored
        ? _components(_times[round]!)
        : const <String, Object?>{};
    return ScoreReview(
      scoreRevision: scored ? 1 : 0,
      components: components,
      available: scored,
      unavailable: scored ? null : ReviewUnavailable.noScore,
      task: _task(round),
      request: scored && round == 3
          ? ScoreReviewRequest(
              id: 'sample-f3k-review',
              status: ReviewStatus.open,
              components: _components(const [63, 239, 182, 110]),
              requestedBy: 'pilot',
            )
          : null,
    );
  }

  /// Round 4 shows the brief's six pilots whether or not Jane has scored it;
  /// other rounds show only Jane's score.
  @override
  Future<GroupResults> groupResults(
    String contestId,
    String pilotId,
    int round, {
    int? flight,
  }) async {
    final sample = await super.pilotOverview(contestId, pilotId);
    _requireRound(round);
    final task = _task(round);
    final showsBrief = round == 4 && !_taskChanged;
    return GroupResults(
      contestName: sample.contestName,
      round: round,
      group: _groups[round - 1],
      latestRound: max(1, nextRound - 1),
      task: task,
      rows: showsBrief
          ? _briefGroup(task!)
          : [
              _isScored(round)
                  ? _row(task!, 'Jane Smith', 12, _times[round]!, '1000')
                  : const GroupResultRow(
                      name: 'Jane Smith',
                      pilotNumber: 12,
                      kind: GroupRowKind.noScore,
                      isYou: true,
                    ),
            ],
    );
  }

  List<GroupResultRow> _briefGroup(RoundTask task) => [
    _row(task, 'Tom Reid', 7, const [120, 119.9, 119.8, 119.6, 119.2], '1000'),
    _row(task, 'Li Wei', 15, const [121.4, 120.6, 119.2, 118, 117.5], '999.5'),
    _row(task, 'Jane Smith', 12, _times[4]!, '974.6'),
    _row(
      task,
      'Sam Park',
      21,
      const [116.2, 101.7, 95.4, 88, 0],
      '674.5',
      reviewPending: true,
    ),
    const GroupResultRow(
      name: 'Ana Lopez',
      pilotNumber: 3,
      kind: GroupRowKind.zero,
      rawScore: '0',
      score: '0',
      attempts: [],
    ),
    const GroupResultRow(
      name: 'Kate Brooks',
      pilotNumber: 9,
      kind: GroupRowKind.noScore,
    ),
  ];

  GroupResultRow _row(
    RoundTask task,
    String name,
    int number,
    List<double> times,
    String score, {
    bool reviewPending = false,
  }) {
    final attempts = _attempts(task, _numbered(times));
    return GroupResultRow(
      name: name,
      pilotNumber: number,
      kind: GroupRowKind.scored,
      rawScore: ScoreFormat.score(_rawScore(task, attempts)),
      score: score,
      isYou: name == SampleData.pilotName,
      reviewPending: reviewPending,
      attempts: attempts,
    );
  }

  @override
  Future<TeamOverview> teamOverview(String contestId) async {
    final sample = await super.teamOverview(contestId);
    TeamFlight flight(int round, String group, int lane) => TeamFlight(
      round: round,
      group: group,
      lane: lane,
      task: _task(round),
      taskNotSet: _codes[round - 1] == null,
    );
    final flights = {
      '12': flight(4, 'B', 1),
      '7': flight(4, 'C', 3),
      '3': flight(3, 'A', 2),
      '15': flight(5, 'D', 4),
      '9': flight(6, 'A', 2),
    };
    return TeamOverview(
      contestName: sample.contestName,
      teamName: sample.teamName,
      standings: sample.standings,
      pilots: [
        for (final pilot in sample.pilots)
          TeamPilot(
            id: pilot.id,
            name: pilot.name,
            number: pilot.number,
            state: pilot.state,
            flight: flights[pilot.id],
            justFlown: pilot.justFlown,
            scoreFlight: pilot.justFlown ? flights[pilot.id] : null,
          ),
      ],
    );
  }
}

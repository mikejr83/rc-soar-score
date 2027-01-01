import 'package:soar_score_api/soar_score_api.dart';
import 'package:equatable/equatable.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../configuration/configuration_problem.dart';
import '../configuration/discipline_label.dart';
import '../configuration/discipline_settings.dart';
import '../configuration/draw_readiness.dart';
import '../configuration/house_rules.dart';
import '../matrix/config_drift.dart';
import '../matrix/matrix_page_data.dart';
import '../matrix/round_progress_view.dart';
import 'activity/activity_facts.dart';
import 'current_group_facts.dart';
import 'latest_score.dart';
import 'open_review_fact.dart';
import 'participant_number_range.dart';
import 'publication_facts.dart';
import 'round_task_facts.dart';
import 'transition_facts.dart';
import 'workspace_fact_source.dart';
import 'workspace_round_fact.dart';

/// Everything the workspace's next-step card reads about one contest, reduced
/// to plain values so the resolver (#343) stays a pure function.
///
/// Built from data the matrix page already loads plus the scores and
/// publication reads; the rules (draw readiness, configuration drift, round
/// progress) are the existing ones, not copies.
class WorkspaceFacts extends Equatable {
  const WorkspaceFacts._({
    required this.contest,
    required this.configuration,
    required this.options,
    required this.configurationProblem,
    required this.scoringPilots,
    required this.teamCount,
    required this.onlyPilotName,
    required this.disciplineLabel,
    required this.usesLandingTable,
    required this.landingTableName,
    required this.roundTasks,
    required this.houseRuleCount,
    required this.participantNumbers,
    required this.matrix,
    required this.roundCount,
    required this.groupCount,
    required this.groupSizeMin,
    required this.groupSizeMax,
    required this.rounds,
    required this.latestScore,
    required this.currentGroup,
    required this.frontierGroup,
    required this.scoreCount,
    required this.configDrift,
    required this.drawReadiness,
    required this.publication,
    required this.transitions,
    required this.activity,
    required this.openReviews,
    required this.unavailable,
    required this.isOffline,
  });

  /// Reduces [data] (the matrix page's data for [data.contest]), the optional
  /// [scores], the [publication] and the audit [transitions] to facts.
  ///
  /// [scores] is `null` when that read failed, in which case [unavailable]
  /// should list [WorkspaceFactSource.scores]. The same holds for
  /// [landingTables] and [WorkspaceFactSource.landingTables].
  factory WorkspaceFacts.derive({
    required MatrixPageData data,
    ContestScores? scores,
    ReFlightList reFlights = const ReFlightList(reFlights: []),
    List<LandingTableView>? landingTables,
    PublicationFacts publication = PublicationFacts.unknown,
    TransitionFacts transitions = TransitionFacts.unknown,
    ActivityFacts activity = ActivityFacts.none,
    List<DirectorReviewDto> reviews = const [],
    Set<WorkspaceFactSource> unavailable = const {},
    bool isOffline = false,
  }) {
    final matrix = data.matrix;
    final options = data.options;
    final profile = _systemProfile(data.configuration);
    final problem = ConfigurationProblem.of(
      configuration: data.configuration,
      options: options,
    );
    final activeRounds = [
      for (final round in matrix.rounds)
        if (round.supersededByRoundId == null) round,
    ]..sort((a, b) => a.ordinal.compareTo(b.ordinal));
    final liveRounds = [
      for (final round in activeRounds)
        if (round.status != RoundStatus.cancelled) round,
    ];
    final roundById = {for (final round in activeRounds) round.id: round};
    final assignments = [
      for (final assignment in matrix.assignments)
        if (!assignment.isSuperseded &&
            roundById[assignment.scheduledRoundId] != null &&
            roundById[assignment.scheduledRoundId]!.status !=
                RoundStatus.cancelled)
          assignment,
    ];

    final claims = (
      cancelled: {
        for (final reFlight in reFlights.reFlights)
          if (reFlight.status == ReFlightStatus.cancelled) reFlight.id,
      },
      // The flights granted away: nothing waits for them without a score.
      excused: {
        for (final a in assignments)
          if (reFlights.claimants[a.reFlightId]?.contains(
                a.contestParticipationId,
              ) ??
              false)
            ?a.sourceAssignmentId,
      },
    );
    assignments.removeWhere((a) => claims.cancelled.contains(a.reFlightId));

    final sizes = <(Id, int), int>{};
    for (final assignment in assignments) {
      final key = (assignment.scheduledRoundId, assignment.group);
      sizes[key] = (sizes[key] ?? 0) + 1;
    }

    final rounds = <WorkspaceRoundFact>[];
    if (scores != null) {
      final progress = {for (final item in scores.rounds) item.roundId: item};
      for (final round in liveRounds) {
        final item = progress[round.id];
        final scored = item?.scored ?? 0;
        final total = item?.total ?? 0;
        rounds.add(
          WorkspaceRoundFact(
            ordinal: round.ordinal,
            groupCount: round.groupCount,
            scored: scored,
            total: total,
            state: RoundProgressView.of(
              round.status,
              scored: scored,
              total: total,
            ).state,
          ),
        );
      }
    }

    final latest = scores == null
        ? null
        : _latestScore(scores, assignments, roundById);

    // The frontier is the latest round, by ordinal, that has a score. A
    // correction to an earlier round makes the latest score by time sit
    // behind it, so the group the progress card shows is found separately.
    final frontier = rounds
        .where((round) => round.scored > 0)
        .fold<int?>(
          null,
          (most, round) =>
              most == null || round.ordinal > most ? round.ordinal : most,
        );
    final frontierScore = scores == null || frontier == null
        ? null
        : _latestScore(
            scores,
            assignments,
            roundById,
            onlyRoundOrdinal: frontier,
          );
    final assignmentIds = {for (final a in assignments) a.id};
    final placeholders = {
      for (final slot in scores?.slots ?? const <ScoreSlot>[])
        slot.placeholder.assignmentId: slot.placeholder,
    };
    final participations = {for (final p in data.participations) p.id: p};
    return WorkspaceFacts._(
      contest: data.contest,
      configuration: data.configuration,
      options: options,
      configurationProblem: problem,
      scoringPilots: data.scoringPilots,
      teamCount: data.teams.length,
      onlyPilotName: data.scoringPilots == 1 ? _onlyPilotName(data) : null,
      disciplineLabel: profile == null
          ? null
          : DisciplineLabel.of(profile.profile),
      usesLandingTable: profile?.usesLandingTable ?? true,
      roundTasks: RoundTaskFacts.of(data),
      landingTableName: _landingTableName(
        data.configuration?.landingTableId,
        landingTables,
      ),
      houseRuleCount: HouseRules.ofRevision(data.configuration, profile),
      participantNumbers: ParticipantNumberRange.of(data.participations),
      matrix: matrix,
      roundCount: liveRounds.length,
      groupCount: liveRounds.fold(
        0,
        (most, round) => round.groupCount > most ? round.groupCount : most,
      ),
      groupSizeMin: sizes.isEmpty
          ? 0
          : sizes.values.reduce((a, b) => a < b ? a : b),
      groupSizeMax: sizes.isEmpty
          ? 0
          : sizes.values.reduce((a, b) => a > b ? a : b),
      rounds: List.unmodifiable(rounds),
      latestScore: latest?.$1,
      currentGroup: latest == null
          ? null
          : _currentGroup(
              latest,
              assignments,
              roundById,
              sizes,
              placeholders,
              participations,
              claims.excused,
            ),
      frontierGroup: frontierScore == null
          ? null
          : _currentGroup(
              frontierScore,
              assignments,
              roundById,
              sizes,
              placeholders,
              participations,
              claims.excused,
            ),
      scoreCount: scores == null
          ? 0
          : scores.slots
                .where(
                  (slot) =>
                      _isEntered(slot) &&
                      assignmentIds.contains(slot.placeholder.assignmentId),
                )
                .length,
      configDrift: matrix.revision == null
          ? const []
          : ConfigDrift.differences(
              revision: matrix.revision!,
              options: options,
            ),
      drawReadiness: DrawReadiness.evaluate(
        contest: data.contest,
        configurationProblem: problem,
        scoringPilots: data.scoringPilots,
        matrixDrawn: !matrix.isEmpty,
      ),
      publication: publication,
      transitions: transitions,
      activity: activity,
      openReviews: OpenReviewFact.listOf(
        reviews,
        assignments: matrix.assignments,
        pilots: data.pilots,
      ),
      unavailable: Set.unmodifiable(unavailable),
      isOffline: isOffline,
    );
  }

  /// These facts with [isOffline] replaced, so the connectivity monitor's
  /// changes reach the cards without loading anything again.
  WorkspaceFacts withOffline(bool isOffline) => this.isOffline == isOffline
      ? this
      : WorkspaceFacts._(
          contest: contest,
          configuration: configuration,
          options: options,
          configurationProblem: configurationProblem,
          scoringPilots: scoringPilots,
          teamCount: teamCount,
          onlyPilotName: onlyPilotName,
          disciplineLabel: disciplineLabel,
          usesLandingTable: usesLandingTable,
          landingTableName: landingTableName,
          roundTasks: roundTasks,
          houseRuleCount: houseRuleCount,
          participantNumbers: participantNumbers,
          matrix: matrix,
          roundCount: roundCount,
          groupCount: groupCount,
          groupSizeMin: groupSizeMin,
          groupSizeMax: groupSizeMax,
          rounds: rounds,
          latestScore: latestScore,
          currentGroup: currentGroup,
          frontierGroup: frontierGroup,
          scoreCount: scoreCount,
          configDrift: configDrift,
          drawReadiness: drawReadiness,
          publication: publication,
          transitions: transitions,
          activity: activity,
          openReviews: openReviews,
          unavailable: unavailable,
          isOffline: isOffline,
        );

  /// The bundled profile the configuration is for; `null` without a
  /// configuration or for a profile that is not a system one.
  static DisciplineProfileWithRules? _systemProfile(
    ContestConfigurationRevision? configuration,
  ) {
    if (configuration == null) {
      return null;
    }
    for (final profile in SystemDisciplineProfiles.all) {
      if (profile.profile.id == configuration.disciplineProfileId) {
        return profile;
      }
    }
    return null;
  }

  static String? _landingTableName(
    Id? id,
    List<LandingTableView>? landingTables,
  ) {
    if (id == null || landingTables == null) {
      return null;
    }
    for (final view in landingTables) {
      if (view.table.id == id) {
        return view.table.name;
      }
    }
    return null;
  }

  static String? _onlyPilotName(MatrixPageData data) {
    for (final participation in data.participations) {
      if (participation.roleType == RoleType.pilot &&
          participation.retiredAtRound == null) {
        return data.pilots[participation.id]?.name;
      }
    }
    return null;
  }

  /// Whether the slot has a score entered, official or waiting for the
  /// director, the way the server's round progress counts it. A waiting slot
  /// counts here even when its submission is not loaded; [_enteredAt] and the
  /// Score check need the values, so they leave such a slot out. `pendingAttempt`
  /// is always loaded for a Submitted or InReview slot, so this is transient.
  static bool _isEntered(ScoreSlot slot) =>
      slot.officialScore != null ||
      slot.placeholder.state != ScorePlaceholderState.notEntered;

  /// When the slot's score was accepted: the official version's `setAt`, else
  /// the waiting submission's acceptance time. Null when nothing is entered
  /// or a waiting slot has no attempt.
  static DateTime? _enteredAt(ScoreSlot slot) =>
      slot.officialScore?.setAt ?? slot.pendingAttempt?.acceptedAt;

  /// The entered score with the latest acceptance time, with the assignment
  /// it belongs to. Waiting submissions count, so the current group, the
  /// frontier and the counts all follow the same entered rule. Scores of
  /// superseded or cancelled-round assignments are ignored.
  static (LatestScore, MatrixAssignment)? _latestScore(
    ContestScores scores,
    List<MatrixAssignment> assignments,
    Map<Id, Round> roundById, {
    int? onlyRoundOrdinal,
  }) {
    final byId = {
      for (final assignment in assignments) assignment.id: assignment,
    };
    DateTime? best;
    MatrixAssignment? bestAssignment;
    for (final slot in scores.slots) {
      final at = _enteredAt(slot);
      final assignment = byId[slot.placeholder.assignmentId];
      if (at == null || assignment == null) {
        continue;
      }
      if (onlyRoundOrdinal != null &&
          roundById[assignment.scheduledRoundId]!.ordinal != onlyRoundOrdinal) {
        continue;
      }
      if (best == null || at.isAfter(best)) {
        best = at;
        bestAssignment = assignment;
      }
    }
    if (best == null || bestAssignment == null) {
      return null;
    }
    final round = roundById[bestAssignment.scheduledRoundId]!;
    return (
      LatestScore(
        roundOrdinal: round.ordinal,
        groupNumber: bestAssignment.group,
        setAt: best,
      ),
      bestAssignment,
    );
  }

  static CurrentGroupFacts _currentGroup(
    (LatestScore, MatrixAssignment) latest,
    List<MatrixAssignment> assignments,
    Map<Id, Round> roundById,
    Map<(Id, int), int> sizes,
    Map<Id, ScorePlaceholder> placeholders,
    Map<Id, ContestParticipation> participations,
    Set<Id> excused,
  ) {
    final (score, assignment) = latest;
    final roundId = assignment.scheduledRoundId;
    final progress = RoundProgress.count(
      roundById[roundId]!,
      assignments.where(
        (other) =>
            other.scheduledRoundId == roundId &&
            other.group == score.groupNumber,
      ),
      placeholders: placeholders,
      participations: participations,
      excused: excused,
    );
    final laterGroups = [
      for (final key in sizes.keys)
        if (key.$1 == roundId && key.$2 > score.groupNumber) key.$2,
    ]..sort();
    int? nextRound;
    int? nextGroup;
    if (laterGroups.isNotEmpty) {
      nextRound = score.roundOrdinal;
      nextGroup = laterGroups.first;
    } else {
      final later = [
        for (final round in roundById.values)
          if (round.ordinal > score.roundOrdinal &&
              round.status != RoundStatus.cancelled)
            round.ordinal,
      ]..sort();
      if (later.isNotEmpty) {
        nextRound = later.first;
        nextGroup = 1;
      }
    }
    return CurrentGroupFacts(
      roundOrdinal: score.roundOrdinal,
      groupNumber: score.groupNumber,
      scored: progress.scored,
      total: progress.total,
      nextRoundOrdinal: nextRound,
      nextGroupNumber: nextGroup,
    );
  }

  final Contest contest;

  /// The latest saved configuration, or `null` when none is saved.
  final ContestConfigurationRevision? configuration;

  /// The contest options, or `null` when none are saved or they are invalid.
  final CoreOptions? options;

  /// What is wrong with the configuration, or `null` when it is usable.
  final String? configurationProblem;

  /// Pilots who fly: not non-fliers, not retired.
  final int scoringPilots;
  final int teamCount;

  /// The pilot's name when [scoringPilots] is 1.
  final String? onlyPilotName;

  /// The discipline's name as the wizard shows it (`F5J`); `null` without a
  /// configuration or for a profile that is not a system one.
  final String? disciplineLabel;

  /// Whether the discipline is scored with a landing table.
  final bool usesLandingTable;

  /// The saved configuration's landing table; `null` without a configuration
  /// or table, or when the landing tables could not be read.
  final String? landingTableName;

  /// How far the round tasks are chosen; `null` when the discipline has none.
  final RoundTaskFacts? roundTasks;

  /// Discipline options that differ from the profile's official values.
  final int houseRuleCount;

  /// The participant numbers handed out; `null` before the first draw.
  final ParticipantNumberRange? participantNumbers;

  /// The current matrix; empty before the first draw.
  final CurrentMatrix matrix;
  final int roundCount;
  final int groupCount;
  final int groupSizeMin;
  final int groupSizeMax;

  /// Each uncancelled round's progress; empty when scores are unavailable.
  final List<WorkspaceRoundFact> rounds;
  final LatestScore? latestScore;
  final CurrentGroupFacts? currentGroup;

  /// The group of the latest score within the latest round that has a score
  /// (the progress card's "current group"). It differs from [currentGroup]
  /// when an earlier round's score was corrected most recently.
  final CurrentGroupFacts? frontierGroup;

  /// How many slots of the current matrix have a score entered, official or
  /// waiting for the director, the way the server's round progress counts it.
  final int scoreCount;

  /// Settings that differ from those the matrix was drawn with.
  final List<String> configDrift;
  final DrawReadiness drawReadiness;
  final PublicationFacts publication;

  /// Completion and lock facts from the audit trail; see [completedAt].
  final TransitionFacts transitions;

  /// The newest audit events as lines for the recent-activity card.
  final ActivityFacts activity;

  /// The open score review requests, in round, group, pilot order; empty
  /// when none are open or when the read failed (see [unavailable]).
  final List<OpenReviewFact> openReviews;

  /// Secondary reads that failed.
  final Set<WorkspaceFactSource> unavailable;
  final bool isOffline;

  bool get hasMatrix => !matrix.isEmpty;

  /// Whether a read the next-step card depends on failed. The landing-table
  /// read feeds only the setup checklist, so it does not count here.
  bool get nextStepFactsUnavailable =>
      unavailable.contains(WorkspaceFactSource.scores) ||
      unavailable.contains(WorkspaceFactSource.publication);

  /// Whether a round still needs a task, or none is chosen yet.
  bool get needsTasks => roundTasks?.complete == false;

  /// The uncancelled rounds with at least one score.
  int get flownRounds => rounds.where((round) => round.scored > 0).length;

  DrawMode? get drawMode => options?.drawMode;
  int? get intendedTotalRounds => options?.intendedTotalRounds;

  /// From the audit trail (#345); `null` when it holds no such event or could
  /// not be read.
  DateTime? get completedAt => transitions.completedAt;
  DateTime? get lockedAt => transitions.lockedAt;
  String? get lockedBy => transitions.lockedBy;

  @override
  List<Object?> get props => [
    contest,
    configuration,
    configurationProblem,
    scoringPilots,
    teamCount,
    onlyPilotName,
    disciplineLabel,
    usesLandingTable,
    landingTableName,
    roundTasks,
    houseRuleCount,
    participantNumbers,
    matrix,
    roundCount,
    groupCount,
    groupSizeMin,
    groupSizeMax,
    rounds,
    latestScore,
    currentGroup,
    frontierGroup,
    scoreCount,
    configDrift,
    publication,
    transitions,
    activity,
    openReviews,
    unavailable,
    isOffline,
  ];
}

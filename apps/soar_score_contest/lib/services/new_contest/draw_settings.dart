import 'dart:math';

import 'package:soar_score_core/soar_score_core.dart';

import 'contest_draft.dart';
import '../participants/participant_option.dart';
import '../tasks/round_task_rules.dart';
import 'participant_rules.dart';

/// The step 6 values. Numbers are kept as typed.
///
/// Draw mode, team protection, lane mode and the seeded rounds are saved in
/// the contest configuration. Groups per round, back-to-back flights and
/// the planned rounds are set when the matrix is drawn, so they are kept as
/// a suggestion for the draw (see `contest-options.md`).
class DrawSettings {
  const DrawSettings({
    this.drawMode = DrawMode.standardManOnMan,
    this.groups,
    this.groupsBeforeProtection,
    this.rounds,
    this.laneMode = LaneMode.none,
    this.teamProtection = false,
    this.allowBackToBack = true,
    this.seededRounds = '1',
  });

  final DrawMode drawMode;

  /// Groups per round as typed; `null` uses [GroupPlan.suggestedGroups].
  final String? groups;

  /// The typed number of groups that turning team protection on raised, to go
  /// back to when it is turned off; `null` when nothing was raised, or the
  /// director has typed another number since.
  final String? groupsBeforeProtection;

  /// The number of rounds as typed; `null` uses
  /// [DraftDraw.roundsText], which follows the dropped rounds.
  final String? rounds;

  final LaneMode laneMode;
  final bool teamProtection;
  final bool allowBackToBack;

  /// Man-on-man rounds before seeding starts (seeded mode only).
  final String seededRounds;

  bool get seeded => drawMode == DrawMode.seededManOnMan;

  static const Object _keep = Object();

  /// The preliminary rounds when the director has not typed a number and no
  /// round is dropped.
  static const String defaultRounds = '8';

  /// The most rounds a contest with a task for every round can plan. Far more
  /// than anyone flies; it keeps a slip of the keyboard from listing
  /// thousands of rounds.
  static const int maxTaskRounds = f3kMaximumRounds;

  DrawSettings copyWith({
    DrawMode? drawMode,
    Object? groups = _keep,
    Object? groupsBeforeProtection = _keep,
    String? rounds,
    LaneMode? laneMode,
    bool? teamProtection,
    bool? allowBackToBack,
    String? seededRounds,
  }) => DrawSettings(
    drawMode: drawMode ?? this.drawMode,
    groups: identical(groups, _keep) ? this.groups : groups as String?,
    groupsBeforeProtection: identical(groupsBeforeProtection, _keep)
        ? this.groupsBeforeProtection
        : groupsBeforeProtection as String?,
    rounds: rounds ?? this.rounds,
    laneMode: laneMode ?? this.laneMode,
    teamProtection: teamProtection ?? this.teamProtection,
    allowBackToBack: allowBackToBack ?? this.allowBackToBack,
    seededRounds: seededRounds ?? this.seededRounds,
  );

  /// These settings with [groups] typed by the director.
  DrawSettings withGroups(String groups) =>
      copyWith(groups: groups, groupsBeforeProtection: null);

  /// These settings with team protection on. A typed number of groups is
  /// raised to [largestTeam], the fewest it needs; a suggested one follows
  /// by itself (see [GroupPlan.suggestedGroups]).
  DrawSettings withTeamProtection(int largestTeam) {
    final typed = int.tryParse(groups?.trim() ?? '');
    return typed != null && typed < largestTeam
        ? copyWith(
            teamProtection: true,
            groups: '$largestTeam',
            groupsBeforeProtection: groups,
          )
        : copyWith(teamProtection: true);
  }

  /// These settings with team protection off, and the number of groups it
  /// raised back to what it was.
  DrawSettings withoutTeamProtection() => copyWith(
    teamProtection: false,
    groups: groupsBeforeProtection ?? groups,
    groupsBeforeProtection: null,
  );
}

/// Why a group has fewer pilots than the discipline's rules ask for.
enum SmallGroupCause {
  /// There are not enough pilots for one full group.
  tooFewPilots,

  /// Team protection needs more groups than the pilots can fill.
  teamProtection,

  /// Fewer groups would fix it.
  tooManyGroups,
}

/// The live group calculation for step 6 and the summary.
class GroupPlan {
  const GroupPlan({
    required this.scoring,
    required this.groups,
    required this.teamProtection,
    required this.largestTeam,
    required this.recommendedSize,
  });

  /// The plan for [draft] with its current draw settings.
  factory GroupPlan.of(ContestDraft draft) {
    final settings = draft.drawSettings;
    final scoring = draft.scoringCount;
    final teamProtection =
        draft.has(ParticipantOption.teams) && settings.teamProtection;
    final largest = draft.largestTeamPilots;
    final typed = settings.groups;
    return GroupPlan(
      scoring: scoring,
      // Typed text that isn't a number counts as no groups (invalid).
      groups: typed == null
          ? suggestedGroups(scoring, teamProtection ? largest : 1)
          : int.tryParse(typed.trim()) ?? 0,
      teamProtection: teamProtection,
      largestTeam: largest,
      recommendedSize: draft.discipline?.usesTasks ?? false
          ? f3kMinimumGroupSize
          : null,
    );
  }

  /// A starting value: 2 groups, at least [minimum], and never so many that
  /// a group has fewer than 2 pilots.
  static int suggestedGroups(int scoring, int minimum) {
    final most = scoring ~/ 2 < 1 ? 1 : scoring ~/ 2;
    final suggestion = minimum < 2 ? 2 : minimum;
    return suggestion.clamp(1, most < minimum ? minimum : most);
  }

  final int scoring;

  /// Groups per round (may be invalid, for example 0).
  final int groups;

  final bool teamProtection;

  /// Scoring pilots in the largest team.
  final int largestTeam;

  /// The fewest pilots the discipline's rules ask for in a group; `null` when
  /// they ask for nothing beyond the 2 the app needs. Fewer only warns.
  final int? recommendedSize;

  /// How many groups have fewer than [recommendedSize] pilots.
  int get smallGroups {
    final size = recommendedSize;
    if (size == null || !ok || smallestGroup >= size) {
      return 0;
    }
    return largestGroup >= size ? groups - scoring % groups : groups;
  }

  /// The most groups that still give each of them [recommendedSize] pilots;
  /// 0 when there are too few pilots for even one.
  int get recommendedGroups => scoring ~/ (recommendedSize ?? 1);

  /// Why some groups are smaller than recommended; `null` when none is.
  SmallGroupCause? get smallGroupCause => smallGroups == 0
      ? null
      : recommendedGroups < 1
      ? SmallGroupCause.tooFewPilots
      : recommendedGroups < minGroups
      ? SmallGroupCause.teamProtection
      : SmallGroupCause.tooManyGroups;

  /// The fewest groups allowed: team protection needs one per pilot of the
  /// largest team.
  int get minGroups => teamProtection && largestTeam > 1 ? largestTeam : 1;

  /// The most groups that still leave every group 2 scoring pilots.
  int get maxGroups => scoring ~/ 2 < 1 ? 1 : scoring ~/ 2;

  int get smallestGroup => groups < 1 ? 0 : scoring ~/ groups;
  int get largestGroup => groups < 1 ? 0 : (scoring / groups).ceil();

  /// The size of each group (at most 12 shown).
  List<int> get sizes => [
    for (var i = 0; i < groups && i < 12; i++)
      scoring ~/ groups + (i < scoring % groups ? 1 : 0),
  ];

  /// Whether no number of groups works: the largest team needs more groups
  /// than the pilots can fill.
  bool get protectionImpossible => teamProtection && minGroups > maxGroups;

  bool get groupsValid => groups >= 1;
  bool get bigEnough => groupsValid && smallestGroup >= 2;
  bool get protectionMet => !teamProtection || groups >= minGroups;

  /// Whether the group settings allow continuing.
  bool get ok => bigEnough && protectionMet;

  /// Whether avoiding back-to-back flights can't work: with fewer than 3
  /// groups a pilot in the last group also flies in the next round's first.
  bool get tooSmallForBackToBack => groups < 3;

  String get perGroupText => smallestGroup == largestGroup
      ? '$smallestGroup'
      : '$smallestGroup–$largestGroup';
}

/// The draw settings in a draft and the team sizes they depend on.
extension DraftDraw on ContestDraft {
  /// The preliminary rounds in effect: the typed number, else the round
  /// after which the last round is dropped (the second drop when two rounds
  /// are dropped), else [DrawSettings.defaultRounds]. An F3K contest is never
  /// suggested fewer rounds than a preliminary contest needs.
  String get roundsText {
    final typed = draw.rounds;
    if (typed != null) {
      return typed;
    }
    final settings = scoringSettings;
    final drops = settings.dropAfterRounds;
    if (drops == null || drops.isEmpty) {
      return DrawSettings.defaultRounds;
    }
    final fewest = discipline?.usesTasks ?? false ? f3kMinimumRounds : 1;
    return '${max(drops.last, fewest)}';
  }

  /// Scoring pilots in the largest team (non-pilots don't count).
  int get largestTeamPilots {
    final counts = <String, int>{};
    for (final participant in participants) {
      final team = participant.team.trim().toLowerCase();
      if (team.isNotEmpty && isScoring(participant)) {
        counts[team] = (counts[team] ?? 0) + 1;
      }
    }
    return counts.values.fold(0, (most, n) => n > most ? n : most);
  }
}

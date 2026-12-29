import '../models/contest/contest_configuration_revision.dart';
import '../models/id.dart';
import '../models/matrix/matrix_assignment.dart';
import '../models/matrix/round.dart';
import '../models/participants/contest_participation.dart';
import '../models/scores/official_score.dart';
import '../models/scores/score_attempt.dart';
import '../models/scores/score_placeholder.dart';
import '../repositories/repository.dart';
import '../scoring/profile/scoring_profile.dart';
import '../scoring/recalculation/contest_input.dart';
import '../scoring/standings/team_entry.dart';
import 'landing_bonus.dart';
import 'reflight_claims.dart';
import 'round_task.dart';

/// One scored flight of the current matrix, with the rows it came from.
///
/// A flight is scored by its official score, or, only when the input is
/// built with participant attempts, by the pilot's newest submitted attempt
/// (a preliminary score).
class ScoredSlot {
  const ScoredSlot({
    required this.round,
    required this.assignment,
    required this.placeholder,
    this.officialScore,
    this.attempt,
    this.claimed = false,
  }) : assert(
         (officialScore == null) != (attempt == null),
         'a scored flight has an official score or a preliminary attempt',
       );

  final Round round;
  final MatrixAssignment assignment;
  final ScorePlaceholder placeholder;

  /// Null when the flight is scored by [attempt] only.
  final OfficialScore? officialScore;

  /// The attempt a preliminary score comes from; null for an official one.
  final ScoreAttempt? attempt;

  /// The pilot was awarded this re-flight (the claimant).
  final bool claimed;

  /// True when no official score exists and the flight counts on a pilot's
  /// submitted attempt.
  bool get isPreliminary => officialScore == null;

  Map<String, Object?> get components =>
      officialScore?.components ?? attempt!.rawComponents;

  int get group => assignment.group;
}

/// The engine input for a contest, built from the stored
/// official scores, with what the results need to flag themselves
/// preliminary.
///
/// Only flights credited to the round they were scheduled in are counted;
/// a make-up flight credited to another round waits for its own handling.
///
/// Every scored flight is passed on, a re-flight and the flight it re-flies
/// alike, each in its own group. The engine normalizes each group separately
/// and then chooses the one flight that counts for the pilot's round (see
/// `selectRoundFlight`); this class does not pick between flights.
class ContestResultsInput {
  ContestResultsInput._({
    required this.input,
    required this.scored,
    required this.completedRounds,
    required Set<int> incompleteRounds,
    required Set<(int, int)> incompleteGroups,
  }) : incompleteRounds = Set.unmodifiable(incompleteRounds),
       incompleteGroups = Set.unmodifiable(incompleteGroups);

  /// Reads the contest's current matrix and scores.
  ///
  /// [profile] names the contest's tasks. Where it has tasks, a round without
  /// one counts no flight and stays incomplete, so that one such round does
  /// not stop the results of the others.
  ///
  /// With [includePreliminaryAttempts] a flight without an official score is
  /// counted from its newest submitted attempt and flagged preliminary
  /// ([ScoredSlot.isPreliminary]). Nothing built that way may be stored: it
  /// exists for the pilot's own views, while official results read official
  /// scores only.
  static Future<ContestResultsInput> build(
    Repository repository, {
    required Id contestId,
    required ContestConfigurationRevision revision,
    required ScoringProfile profile,
    required List<Round> rounds,
    required List<ContestParticipation> participations,
    required bool teamsEnabled,
    bool includePreliminaryAttempts = false,
  }) async {
    final byId = {for (final p in participations) p.id: p};
    final placeholders = {
      for (final placeholder
          in await repository.scorePlaceholderRepository.listForContest(
            contestId,
          ))
        placeholder.assignmentId: placeholder,
    };

    // Every placeholder's current score, in one read.
    final officials = await repository.officialScoreRepository
        .currentForPlaceholders([
          for (final placeholder in placeholders.values) placeholder.id,
        ]);
    final landing = LandingBonusResolver(repository, revision);
    final claims = await ReflightClaims.load(repository, contestId);

    // Newest submitted attempt of each placeholder that has no official
    // score, in one read.
    var attempts = const <Id, ScoreAttempt>{};
    if (includePreliminaryAttempts) {
      attempts = await repository.scoreAttemptRepository.latestForPlaceholders([
        for (final placeholder in placeholders.values)
          if (placeholder.scoreRevision != 0) placeholder.id,
      ]);
    }
    Future<({OfficialScore? official, ScoreAttempt? attempt})?> scoreOf(
      ScorePlaceholder placeholder,
    ) async {
      final official = officials[placeholder.id];
      if (official != null) return (official: official, attempt: null);
      final attempt = attempts[placeholder.id];
      return attempt == null ? null : (official: null, attempt: attempt);
    }

    final scored = <ScoredSlot>[];
    final roundInputs = <RoundInput>[];
    final incompleteRounds = <int>{};
    final incompleteGroups = <(int, int)>{};
    var completedRounds = 0;
    for (final round in rounds) {
      final groups = <int, List<FlightEntry>>{};
      final pendingClaims = <String, int>{};
      final task = roundTaskOf(profile, revision, round.ordinal);
      // A score cannot be calculated without the task it was flown for.
      final noTask = profile.tasks.isNotEmpty && task == null;
      final live = claims.standing(
        await repository.matrixAssignmentRepository.listLiveForRound(round.id),
      );
      // The flights a claimant is awarded a re-flight for do not hold the
      // round open without a score; they count when they have one.
      final excused = claims.excusedSources(live);
      for (final assignment in live) {
        if (assignment.creditedRoundId != assignment.scheduledRoundId) continue;
        final participation = byId[assignment.contestParticipationId];
        if (participation == null || !participation.isPilot) continue;
        final retired = participation.hasRetiredBy(round.ordinal);
        final placeholder = placeholders[assignment.id];
        final score = placeholder == null || noTask
            ? null
            : await scoreOf(placeholder);
        if (score == null) {
          if (!retired && !excused.contains(assignment.id)) {
            incompleteRounds.add(round.ordinal);
            incompleteGroups.add((round.ordinal, assignment.group));
          }
          // An awarded re-flight without a score: the pilot's round score
          // waits for it (the earlier flights stay in their groups).
          if (!retired && claims.isClaimed(assignment)) {
            final key = participation.id.value;
            final seen = pendingClaims[key] ?? 0;
            if (assignment.flightSequence > seen) {
              pendingClaims[key] = assignment.flightSequence;
            }
          }
          continue;
        }
        scored.add(
          ScoredSlot(
            round: round,
            assignment: assignment,
            placeholder: placeholder!,
            officialScore: score.official,
            attempt: score.attempt,
            claimed: claims.isClaimed(assignment),
          ),
        );
        final components = scored.last.components;
        groups
            .putIfAbsent(assignment.group, () => [])
            .add(
              FlightEntry(
                pilotId: participation.id.value,
                components: components,
                landingBonus: await landing.bonusOf(components),
                cumulativePenalty:
                    (components['cumulative_penalty'] as int? ?? 0).toDouble(),
                retired: retired,
                flightSequence: assignment.flightSequence,
                claimed: claims.isClaimed(assignment),
              ),
            );
      }
      if (groups.isEmpty) continue;
      completedRounds = round.ordinal;
      final numbers = groups.keys.toList()..sort();
      roundInputs.add(
        RoundInput(
          round: round.ordinal,
          groups: [for (final number in numbers) groups[number]!],
          pendingClaims: pendingClaims,
          task: task,
        ),
      );
    }

    final pilots = participations.where((p) => p.isPilot).toList();
    final teams = <TeamEntry>[];
    if (teamsEnabled) {
      final members = <Id, List<String>>{};
      for (final membership
          in await repository.teamMembershipRepository.listForContest(
            contestId,
          )) {
        final pilot = byId[membership.contestParticipationId];
        if (pilot == null || !pilot.isPilot) continue;
        members.putIfAbsent(membership.teamId, () => []).add(pilot.id.value);
      }
      for (final entry in members.entries) {
        teams.add(TeamEntry(teamId: entry.key.value, pilotIds: entry.value));
      }
    }

    return ContestResultsInput._(
      input: ContestInput(
        pilotIds: [for (final p in pilots) p.id.value],
        rounds: roundInputs,
        retiredAtRound: {
          for (final p in pilots)
            if (p.retiredAtRound != null) p.id.value: p.retiredAtRound!,
        },
        teams: teams,
      ),
      scored: scored,
      completedRounds: completedRounds,
      incompleteRounds: incompleteRounds,
      incompleteGroups: incompleteGroups,
    );
  }

  /// The recalculation engine's input: the pilots, the rounds with their
  /// entered flights, the pilots' retirement rounds, and the teams.
  final ContestInput input;

  /// Every flight that has an official score.
  final List<ScoredSlot> scored;

  /// The latest round with a score; the standings run up to it.
  final int completedRounds;

  /// Rounds (by ordinal) with a flight that is not scored yet.
  final Set<int> incompleteRounds;

  /// Groups, as (round ordinal, group number), with a flight not scored yet.
  final Set<(int, int)> incompleteGroups;

  /// Whether a standing as of [round] counts a round with missing scores.
  bool isIncompleteAsOf(int round) =>
      incompleteRounds.any((ordinal) => ordinal <= round);
}

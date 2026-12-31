import '../enums/discipline_type.dart';
import '../enums/draw_mode.dart';
import '../enums/score_placeholder_state.dart';
import '../models/contest/core_options.dart';
import '../models/id.dart';
import '../repositories/repository.dart';
import '../repositories/sync_acceptor_store.dart';
import '../scoring/f3k/f3k_task_catalogue.dart';
import '../scoring/task/task_catalogues.dart';

/// The rules of the `round_tasks` option (`plan/data-model/contest-options.md`,
/// "Round tasks"), shared by every path that stores a configuration.
abstract final class RoundTaskRules {
  /// Why [options] is not allowed for a contest of [type], or null.
  static String? problem(DisciplineType type, CoreOptions options) {
    final codes = {for (final task in taskDefinitionsFor(type)) task.code};
    if (codes.isEmpty) {
      return options.roundTasks.isEmpty
          ? null
          : 'round_tasks is only for a discipline with tasks';
    }
    if (type == DisciplineType.f3k &&
        options.drawMode == DrawMode.seededManOnMan) {
      return 'F3K contests cannot use a seeded draw';
    }
    if (type == DisciplineType.f3k) {
      final beyond = [
        for (final entry in options.roundTasks)
          if (entry.round > f3kMaximumRounds) entry.round,
      ];
      if (beyond.isNotEmpty) {
        return 'an F3K contest has tasks for at most $f3kMaximumRounds rounds, '
            'but round ${beyond.first} has one';
      }
    }
    final unknown = [
      for (final entry in options.roundTasks)
        if (!codes.contains(entry.task)) entry.task,
    ];
    return unknown.isEmpty ? null : 'unknown task: ${unknown.join(', ')}';
  }

  /// The rounds whose task differs between [before] and [after].
  static Set<int> changedRounds(CoreOptions before, CoreOptions after) => {
    for (final entry in [...before.roundTasks, ...after.roundTasks])
      if (before.taskForRound(entry.round) != after.taskForRound(entry.round))
        entry.round,
  };

  /// The refusal for changing the tasks of the scored rounds [rounds].
  static String fixedMessage(Iterable<int> rounds) {
    final sorted = rounds.toList()..sort();
    return 'The task of a round with a score cannot change (round '
        '${sorted.join(', ')}). Discard its scores first.';
  }

  /// The numbers of the rounds of [contestId] that hold a score, official or
  /// still waiting, in a flight credited to them.
  static Future<Set<int>> scoredRounds(
    Repository repository,
    Id contestId,
  ) async {
    final scored = {
      for (final placeholder
          in await repository.scorePlaceholderRepository.listForContest(
            contestId,
          ))
        if (placeholder.state != ScorePlaceholderState.notEntered)
          placeholder.assignmentId,
    };
    if (scored.isEmpty) return const {};
    final numbers = {
      for (final round in await repository.roundRepository.listForContest(
        contestId,
      ))
        round.id: round.ordinal,
    };
    final rounds = <int>{};
    for (final revision
        in await repository.matrixRevisionRepository.listForContest(
          contestId,
        )) {
      for (final assignment
          in await repository.matrixAssignmentRepository.listForRevision(
            revision.id,
          )) {
        // A replaced flight's score no longer counts: that is how a discard
        // releases the round.
        if (assignment.supersededByAssignmentId == null &&
            scored.contains(assignment.id)) {
          rounds.add(numbers[assignment.creditedRoundId]!);
        }
      }
    }
    return rounds;
  }

  /// [scoredRounds] as the sync acceptor sees them, inside its transaction.
  static Future<Set<int>> scoredRoundsInSync(
    SyncAcceptorTransaction tx,
    Id contestId,
  ) async {
    final rounds = <int>{};
    for (final placeholder in await tx.findEntitiesWhere(
      'ScorePlaceholder',
      'contest_id',
      contestId,
    )) {
      final assignmentId = placeholder['assignment_id'];
      if (placeholder['state'] == 'NotEntered' || assignmentId is! String) {
        continue;
      }
      final assignment = await tx.findEntity(
        'MatrixAssignment',
        Id.parse(assignmentId),
      );
      if (assignment == null ||
          assignment['superseded_by_assignment_id'] != null) {
        continue;
      }
      final round = await creditedRoundNumber(tx, assignment);
      if (round != null) rounds.add(round);
    }
    return rounds;
  }

  /// The number of the round [assignment] is credited to.
  static Future<int?> creditedRoundNumber(
    SyncAcceptorTransaction tx,
    Map<String, Object?> assignment,
  ) async {
    final roundId = assignment['credited_round_id'];
    if (roundId is! String) return null;
    final round = await tx.findEntity('Round', Id.parse(roundId));
    return round?['ordinal'] as int?;
  }
}

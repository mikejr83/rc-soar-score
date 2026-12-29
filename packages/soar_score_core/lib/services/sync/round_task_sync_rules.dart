import '../../enums/discipline_type.dart';
import '../../models/contest/contest_config.dart';
import '../../models/contest/core_options.dart';
import '../../models/discipline/discipline_profile.dart';
import '../../models/id.dart';
import '../../repositories/sync_acceptor_store.dart';
import '../../scoring/task/task_catalogues.dart';
import '../round_task_rules.dart';

/// The checks a synced write gets for the tasks of a contest, so that a change
/// made offline is held to the rules the service applies online.
abstract final class RoundTaskSyncRules {
  /// Why the configuration revision [entity] may not be stored whatever the
  /// contest holds, or null.
  static Future<String?> configurationProblem(
    SyncAcceptorTransaction tx,
    Map<String, Object?> entity,
  ) async {
    final type = await _disciplineOf(tx, entity);
    if (type == null) return null;
    final core = _core(entity);
    if (taskDefinitionsFor(type).isEmpty &&
        !(core?.containsKey('round_tasks') ?? false)) {
      return null;
    }
    if (core == null) return 'the configuration cannot be read';
    try {
      return RoundTaskRules.problem(type, CoreOptions.fromMap(core));
    } on ArgumentError catch (error) {
      return '$error';
    }
  }

  /// The rounds with a score whose task [next] would change from [latest].
  static Future<Set<int>> fixedRoundsChanged(
    SyncAcceptorTransaction tx,
    Id contestId,
    Map<String, Object?> latest,
    Map<String, Object?> next,
  ) async {
    final before = _options(latest);
    final after = _options(next);
    if (before == null || after == null) return const {};
    final changed = RoundTaskRules.changedRounds(before, after);
    if (changed.isEmpty) return const {};
    return changed.intersection(
      await RoundTaskRules.scoredRoundsInSync(tx, contestId),
    );
  }

  /// Why the score attempt [attempt] was not entered for the task its round
  /// has now, or null. [latest] is the newest stored configuration revision.
  static Future<String?> attemptProblem(
    SyncAcceptorTransaction tx,
    Map<String, Object?> latest,
    Map<String, Object?> attempt,
    Map<String, Object?> assignment,
  ) async {
    final type = await _disciplineOf(tx, latest);
    if (type == null || taskDefinitionsFor(type).isEmpty) return null;
    final round = await RoundTaskRules.creditedRoundNumber(tx, assignment);
    if (round == null) return null;
    final now = _options(latest)?.taskForRound(round);
    if (now == null) {
      return 'Round $round has no task, so it cannot take scores.';
    }
    final enteredId = attempt['config_revision_id'];
    final entered = enteredId is String
        ? await tx.findEntity(
            'ContestConfigurationRevision',
            Id.parse(enteredId),
          )
        : null;
    final then = entered == null
        ? null
        : _options(entered)?.taskForRound(round);
    return then == now
        ? null
        : 'The task of round $round is now $now. This score was entered for '
              '${then == null ? 'another task' : 'task $then'}; enter it again.';
  }

  static Future<DisciplineType?> _disciplineOf(
    SyncAcceptorTransaction tx,
    Map<String, Object?> revision,
  ) async {
    final id = revision['discipline_profile_id'];
    if (id is! String) return null;
    final profile = await tx.findEntity('DisciplineProfile', Id.parse(id));
    return profile == null ? null : DisciplineProfile.fromJson(profile).type;
  }

  static Map<String, Object?>? _core(Map<String, Object?> revision) {
    final config = revision['config'];
    if (config is! Map) return null;
    try {
      return ContestConfig.fromJson(config.cast<String, Object?>()).core;
    } on Object {
      return null;
    }
  }

  static CoreOptions? _options(Map<String, Object?> revision) {
    final core = _core(revision);
    if (core == null) return null;
    try {
      return CoreOptions.fromMap(core);
    } on ArgumentError {
      return null;
    }
  }
}

import 'package:equatable/equatable.dart';

import '../../enums/draw_mode.dart';
import '../../enums/group_score_mode.dart';
import '../../enums/lane_mode.dart';
import '../../enums/officialization_mode.dart';
import '../../enums/public_update_mode.dart';
import '../../enums/rounding_mode.dart';
import 'round_task.dart';

/// The core contest options, resolved against the platform defaults.
///
/// Mirrors the table in `plan/data-model/contest-options.md`, including the
/// dependencies the service enforces. Unknown keys are ignored here so a
/// newer configuration still reads.
class CoreOptions extends Equatable {
  CoreOptions({
    this.teamsEnabled = false,
    this.teamPilotCount,
    this.teamProtection = false,
    this.allowBackToBack = true,
    this.rolesEnabled = false,
    this.drawMode = DrawMode.standardManOnMan,
    this.preliminaryRounds,
    this.laneMode = LaneMode.none,
    this.groupScoreMode = GroupScoreMode.normalized,
    this.roundingMode = RoundingMode.round,
    this.decimalPlaces = 1,
    List<int> dropAfterRounds = const [],
    this.tiebreakerEnabled = false,
    this.classesEnabled = false,
    this.modelsEnabled = false,
    this.participantNumbersEnabled = false,
    this.reviewRequestsEnabled = true,
    this.publicUpdateMode = PublicUpdateMode.roundCompletion,
    this.scoresBecomeOfficial = OfficializationMode.manual,
    this.intendedTotalRounds,
    List<RoundTask> roundTasks = const [],
  }) : dropAfterRounds = List.unmodifiable(dropAfterRounds),
       roundTasks = List.unmodifiable(roundTasks) {
    for (var i = 0; i < this.roundTasks.length; i++) {
      final entry = this.roundTasks[i];
      if (entry.round < 1 ||
          entry.task.isEmpty ||
          (i > 0 && entry.round <= this.roundTasks[i - 1].round)) {
        throw ArgumentError.value(
          [for (final e in roundTasks) e.toJson()],
          'round_tasks',
          'must name each round once, in ascending order',
        );
      }
    }
    if (teamsEnabled) {
      if (teamPilotCount == null) {
        throw ArgumentError('team_pilot_count is required when teams_enabled');
      }
    } else if (teamPilotCount != null || teamProtection) {
      throw ArgumentError(
        'team_pilot_count and team_protection need teams_enabled',
      );
    }
    if (teamPilotCount != null && teamPilotCount! < 1) {
      throw ArgumentError.value(
        teamPilotCount,
        'teamPilotCount',
        'must be 1 or more',
      );
    }
    final seeded = drawMode == DrawMode.seededManOnMan;
    if (seeded && teamProtection) {
      throw ArgumentError(
        'team_protection cannot be used with SeededManOnMan: a seeded draw '
        'deals pilots by standing, so teammates cannot be kept apart',
      );
    }
    if (!seeded && (preliminaryRounds != null || intendedTotalRounds != null)) {
      throw ArgumentError(
        'preliminary_rounds and intended_total_rounds need SeededManOnMan',
      );
    }
    for (final (name, value) in [
      ('preliminaryRounds', preliminaryRounds),
      ('intendedTotalRounds', intendedTotalRounds),
    ]) {
      if (value != null && value < 1) {
        throw ArgumentError.value(value, name, 'must be 1 or more');
      }
    }
    if (decimalPlaces < 0 || decimalPlaces > 3) {
      throw ArgumentError.value(
        decimalPlaces,
        'decimalPlaces',
        'must be 0 to 3',
      );
    }
    if (this.dropAfterRounds.length > 2) {
      throw ArgumentError.value(
        dropAfterRounds,
        'dropAfterRounds',
        'at most two',
      );
    }
    for (var i = 0; i < this.dropAfterRounds.length; i++) {
      final round = this.dropAfterRounds[i];
      if (round < 1 || (i > 0 && round <= this.dropAfterRounds[i - 1])) {
        throw ArgumentError.value(
          dropAfterRounds,
          'dropAfterRounds',
          'must be ascending integers of 1 or more',
        );
      }
    }
  }

  /// Reads the `core` part of a configuration, filling platform defaults.
  ///
  /// Throws [ArgumentError] for a value of the wrong type or an invalid
  /// combination.
  factory CoreOptions.fromMap(Map<String, Object?> map) {
    T read<T>(String key, T Function(Object value) parse, T fallback) {
      final value = map[key];
      if (value == null) return fallback;
      try {
        return parse(value);
      } on TypeError {
        throw ArgumentError.value(value, key, 'has the wrong type');
      }
    }

    T? readOptional<T>(String key, T Function(Object value) parse) {
      final value = map[key];
      if (value == null) return null;
      try {
        return parse(value);
      } on TypeError {
        throw ArgumentError.value(value, key, 'has the wrong type');
      }
    }

    bool asBool(Object v) => v as bool;
    int asInt(Object v) => v as int;
    E asEnum<E>(List<E> values, Object v, String Function(E) json) =>
        values.firstWhere(
          (e) => json(e) == v,
          orElse: () => throw ArgumentError.value(v, 'value', 'is not allowed'),
        );

    final drawMode = read(
      'draw_mode',
      (v) => asEnum(DrawMode.values, v, (e) => e.json),
      DrawMode.standardManOnMan,
    );
    final seeded = drawMode == DrawMode.seededManOnMan;
    return CoreOptions(
      teamsEnabled: read('teams_enabled', asBool, false),
      teamPilotCount: readOptional('team_pilot_count', asInt),
      teamProtection: read('team_protection', asBool, false),
      allowBackToBack: read('allow_back_to_back', asBool, true),
      rolesEnabled: read('roles_enabled', asBool, false),
      drawMode: drawMode,
      preliminaryRounds:
          readOptional('preliminary_rounds', asInt) ?? (seeded ? 1 : null),
      laneMode: read(
        'lane_mode',
        (v) => asEnum(LaneMode.values, v, (e) => e.json),
        LaneMode.none,
      ),
      groupScoreMode: read(
        'group_score_mode',
        (v) => asEnum(GroupScoreMode.values, v, (e) => e.json),
        GroupScoreMode.normalized,
      ),
      roundingMode: read(
        'rounding_mode',
        (v) => asEnum(RoundingMode.values, v, (e) => e.json),
        RoundingMode.round,
      ),
      decimalPlaces: read('decimal_places', asInt, 1),
      dropAfterRounds: read(
        'drop_after_rounds',
        (v) => [for (final r in v as List) r as int],
        const <int>[],
      ),
      tiebreakerEnabled: read('tiebreaker_enabled', asBool, false),
      classesEnabled: read('classes_enabled', asBool, false),
      modelsEnabled: read('models_enabled', asBool, false),
      participantNumbersEnabled: read(
        'participant_numbers_enabled',
        asBool,
        false,
      ),
      reviewRequestsEnabled: read('review_requests_enabled', asBool, true),
      publicUpdateMode: read(
        'public_update_mode',
        (v) => asEnum(PublicUpdateMode.values, v, (e) => e.json),
        PublicUpdateMode.roundCompletion,
      ),
      scoresBecomeOfficial: read(
        'scores_become_official',
        (v) => asEnum(OfficializationMode.values, v, (e) => e.json),
        OfficializationMode.manual,
      ),
      intendedTotalRounds: readOptional('intended_total_rounds', asInt),
      roundTasks: read('round_tasks', (v) {
        return [
          for (final entry in v as List)
            RoundTask(
              round: (entry as Map)['round'] as int,
              task: entry['task'] as String,
            ),
        ];
      }, const <RoundTask>[]),
    );
  }

  /// Every key `core` may hold, as in `plan/data-model/contest-options.md`.
  static const knownKeys = {
    'teams_enabled',
    'team_pilot_count',
    'team_protection',
    'allow_back_to_back',
    'roles_enabled',
    'draw_mode',
    'preliminary_rounds',
    'lane_mode',
    'group_score_mode',
    'rounding_mode',
    'decimal_places',
    'drop_after_rounds',
    'tiebreaker_enabled',
    'classes_enabled',
    'models_enabled',
    'participant_numbers_enabled',
    'review_requests_enabled',
    'public_update_mode',
    'scores_become_official',
    'intended_total_rounds',
    'round_tasks',
  };

  final bool teamsEnabled;

  /// Pilot scores counted for the team result; required with teams.
  final int? teamPilotCount;
  final bool teamProtection;

  /// Whether a pilot may fly in the last group of one round and the first
  /// group of the next. When off, the draw never does that.
  final bool allowBackToBack;
  final bool rolesEnabled;
  final DrawMode drawMode;

  /// Only for `SeededManOnMan`, where it defaults to 1.
  final int? preliminaryRounds;
  final LaneMode laneMode;
  final GroupScoreMode groupScoreMode;
  final RoundingMode roundingMode;
  final int decimalPlaces;

  /// Up to two ascending rounds after which each pilot's lowest score drops.
  final List<int> dropAfterRounds;
  final bool tiebreakerEnabled;
  final bool classesEnabled;
  final bool modelsEnabled;
  final bool participantNumbersEnabled;
  final bool reviewRequestsEnabled;
  final PublicUpdateMode publicUpdateMode;

  /// When submitted scores become official. Independent of
  /// [publicUpdateMode]. A configuration with no stored value reads as
  /// [OfficializationMode.manual]; a new contest stores
  /// [freshContestScoresBecomeOfficial] unless the director chooses another.
  final OfficializationMode scoresBecomeOfficial;

  /// What a fresh contest starts with, as opposed to the reading of a
  /// configuration that has no stored value.
  static const freshContestScoresBecomeOfficial =
      OfficializationMode.endOfRound;

  /// Only for `SeededManOnMan`; shown to people, with no effect on the draw.
  final int? intendedTotalRounds;

  /// The task of each round that has one, in round order. Only for a
  /// discipline with a task catalogue.
  final List<RoundTask> roundTasks;

  /// The task code of round [round], or null when it has none.
  String? taskForRound(int round) {
    for (final entry in roundTasks) {
      if (entry.round == round) return entry.task;
    }
    return null;
  }

  @override
  List<Object?> get props => [
    teamsEnabled,
    teamPilotCount,
    teamProtection,
    allowBackToBack,
    rolesEnabled,
    drawMode,
    preliminaryRounds,
    laneMode,
    groupScoreMode,
    roundingMode,
    decimalPlaces,
    dropAfterRounds,
    tiebreakerEnabled,
    classesEnabled,
    modelsEnabled,
    participantNumbersEnabled,
    reviewRequestsEnabled,
    publicUpdateMode,
    scoresBecomeOfficial,
    intendedTotalRounds,
    roundTasks,
  ];
}

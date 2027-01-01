import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../matrix/matrix_page_data.dart';
import '../matrix/matrix_tasks.dart';
import 'score_entry_area.dart';
import 'score_entry_settings.dart';
import 're_flight_link.dart';
import 'score_grid_options.dart';
import 'scoring_completeness.dart';
import 're_flight_row.dart';
import 'scoring_row.dart';

/// Why entry is closed for a group, with the words the page shows beside the
/// disabled controls.
enum EntryBlock {
  contestCompleted(
    'Contest completed',
    'This contest is completed. Scores cannot be entered.',
  ),
  administrationLocked(
    'Administration locked',
    'Administration is locked. Unlock it to enter or correct scores.',
  ),
  roundLocked('Round locked', 'This round is locked.'),
  groupLocked('Group locked', 'This group is locked.');

  const EntryBlock(this.chip, this.message);

  /// The short words for the context chip.
  final String chip;
  final String message;
}

/// Why a group cannot be re-flown.
enum ReFlyBlock {
  contestCompleted,
  administrationLocked,
  locked,

  /// No pilot of the group has a score yet.
  notFlown,

  /// Nobody left in the group can be granted a re-flight from it.
  allReFlown,

  /// Everyone who could be granted a re-flight has a locked score.
  scoresLocked,
}

/// Why one pilot cannot be selected for a re-flight.
enum ReFlyRowBlock {
  contestCompleted,
  administrationLocked,
  locked,
  retired,

  /// Another flight that stands already re-flies this one.
  alreadyGranted,

  /// No pilot of the group has a score yet.
  notFlown,
  scoreLocked,
}

/// Everything the scoring page shows about one contest: the matrix page's
/// data, plus the scores, the landing table and the contest's entry settings.
class ScoringPageData {
  ScoringPageData({
    required this.base,
    required this.scores,
    required this.landings,
    this.landingTableName,
    this.reFlights = const [],
    this.claimants = const {},
  }) : settings = ScoreEntrySettings.fromDiscipline(
         base.configuration?.config.discipline,
         disciplineType: _disciplineTypeOf(base.configuration),
       ),
       _slots = {
         for (final slot in scores.slots) slot.placeholder.assignmentId: slot,
       };

  /// The discipline the saved configuration belongs to, from its stored
  /// profile id; F5J when none is saved or it is not a system profile.
  static DisciplineType _disciplineTypeOf(
    ContestConfigurationRevision? configuration,
  ) {
    final id = configuration?.disciplineProfileId;
    for (final profile in SystemDisciplineProfiles.all) {
      if (profile.profile.id == id) return profile.profile.type;
    }
    return DisciplineType.f5j;
  }

  /// Loads the contest, the matrix, the scores and the landing table.
  static Future<ScoringPageData> load(ApiClient client, Id id) async {
    final results = await Future.wait<Object?>([
      MatrixPageData.load(client, id),
      client.scores(id),
      client.landingTables(),
      client.reFlightList(id),
    ]);
    final base = results[0]! as MatrixPageData;
    final tables = results[2]! as List<LandingTableView>;
    final tableId = base.configuration?.landingTableId;
    final landings = <LandingResult>[];
    String? tableName;
    for (final view in tables) {
      if (view.table.id == tableId) {
        landings.addAll(view.results);
        tableName = view.table.name;
      }
    }
    landings.sort((a, b) => a.ordinalPosition.compareTo(b.ordinalPosition));
    return ScoringPageData(
      base: base,
      scores: results[1]! as ContestScores,
      landings: landings,
      landingTableName: tableName,
      reFlights: (results[3]! as ReFlightList).reFlights,
      claimants: (results[3]! as ReFlightList).claimants,
    );
  }

  final MatrixPageData base;
  final ContestScores scores;

  /// The lane or number column and the teams this contest shows.
  ScoreGridOptions get gridOptions {
    final lanes = (base.options?.laneMode ?? LaneMode.none) != LaneMode.none;
    return ScoreGridOptions(
      idLabel: lanes ? 'Lane' : (base.showNumbers ? 'No.' : null),
      showTeams: base.showTeams,
    );
  }

  /// The choices of the contest's landing table, in table order.
  final List<LandingResult> landings;

  /// The landing table's name, shown over the landing choice.
  final String? landingTableName;

  /// Every re-flight of the contest, cancelled ones included.
  final List<ReFlight> reFlights;

  /// The participations granted each re-flight that stands.
  final Map<Id, Set<Id>> claimants;

  late final Map<Id, ReFlight> _standing = {
    for (final reFlight in reFlights)
      if (reFlight.status != ReFlightStatus.cancelled) reFlight.id: reFlight,
  };

  late final Map<Id, MatrixAssignment> _assignments = {
    for (final assignment in matrix.assignments) assignment.id: assignment,
  };

  /// The flights of standing re-flights, by the flight each flies again.
  late final Map<Id, List<MatrixAssignment>> _followers = () {
    final followers = <Id, List<MatrixAssignment>>{};
    for (final assignment in matrix.assignments) {
      final source = assignment.sourceAssignmentId;
      if (source != null &&
          assignment.supersededByAssignmentId == null &&
          _standing.containsKey(assignment.reFlightId)) {
        followers.putIfAbsent(source, () => []).add(assignment);
      }
    }
    return followers;
  }();

  /// Whether [assignment] is a re-flight its pilot was granted.
  bool isClaimedFlight(MatrixAssignment assignment) =>
      claimants[assignment.reFlightId]?.contains(
        assignment.contestParticipationId,
      ) ??
      false;

  /// How [assignment] stands in a re-flight, or null when none touches it. A
  /// flight that was granted away again reads as that, whatever it was.
  ReFlightLink? linkOf(MatrixAssignment assignment) {
    ReFlightLink link(ReFlightRole role, MatrixAssignment flown, Id other) =>
        ReFlightLink(
          role: role,
          reFlight: _standing[flown.reFlightId]!,
          other: _assignments[other]!,
        );
    final followers = _followers[assignment.id] ?? const [];
    final claimed = followers.where(isClaimedFlight).firstOrNull;
    if (claimed != null) {
      return link(ReFlightRole.claimedOriginal, claimed, claimed.id);
    }
    final source = assignment.sourceAssignmentId;
    if (_standing.containsKey(assignment.reFlightId) &&
        _assignments.containsKey(source)) {
      return link(
        isClaimedFlight(assignment)
            ? ReFlightRole.claimedFlight
            : ReFlightRole.acceptedFlight,
        assignment,
        source!,
      );
    }
    final next = followers.firstOrNull;
    return next == null
        ? null
        : link(ReFlightRole.acceptedOriginal, next, next.id);
  }

  /// How many pilots were moved into [group] of [round] for a re-flight.
  int movedInto(Round round, int group) => matrix.assignments
      .where(
        (a) =>
            a.scheduledRoundId == round.id &&
            a.group == group &&
            a.supersededByAssignmentId == null &&
            _standing[a.reFlightId]?.type == ReFlightType.moveToGroup,
      )
      .length;

  /// Why [reFlight] cannot be cancelled, or null when it can.
  CancelReFlightBlock? cancelBlock(ReFlight reFlight) {
    final round = matrix.rounds
        .where((r) => r.id == reFlight.scheduledRoundId)
        .firstOrNull;
    switch (round == null ? null : block(round, reFlight.flownGroup)) {
      case EntryBlock.contestCompleted:
        return CancelReFlightBlock.contestCompleted;
      case EntryBlock.administrationLocked:
        return CancelReFlightBlock.administrationLocked;
      case EntryBlock.roundLocked || EntryBlock.groupLocked:
        return CancelReFlightBlock.locked;
      case null:
    }
    if (reFlight.status == ReFlightStatus.finalized) {
      return CancelReFlightBlock.finalized;
    }
    final flights = [
      for (final a in matrix.assignments)
        if (a.reFlightId == reFlight.id && a.supersededByAssignmentId == null)
          a,
    ];
    if (_standing.values.any((r) => r.previousReflightId == reFlight.id) ||
        flights.any(
          (a) => (_followers[a.id] ?? const []).any(
            (next) => next.reFlightId != reFlight.id,
          ),
        )) {
      return CancelReFlightBlock.followUp;
    }
    final slots = [for (final a in flights) ?_slots[a.id]?.placeholder];
    if (slots.any((p) => p.isLocked)) return CancelReFlightBlock.scoreLocked;
    if (slots.any((p) => p.state != ScorePlaceholderState.notEntered)) {
      return CancelReFlightBlock.hasScores;
    }
    return null;
  }

  late final Set<Id> _cancelled = {
    for (final reFlight in reFlights)
      if (reFlight.status == ReFlightStatus.cancelled) reFlight.id,
  };

  final ScoreEntrySettings settings;
  final Map<Id, ScoreSlot> _slots;

  /// Whether each round of the contest is flown for a task of its own.
  bool get usesTasks => base.usesTasks;

  Map<String, Object?> get _options =>
      base.configuration?.config.discipline ?? const {};

  late final ScoreEntryArea _durationEntry = DurationEntryArea(
    settings: settings,
    options: _options,
    landings: landings,
    landingTableName: landingTableName,
  );

  late final Map<int, F3kTask> _tasks = usesTasks ? base.tasks : const {};
  late final Map<int, ScoreEntryArea> _taskEntries = {
    for (final MapEntry(key: round, value: task) in _tasks.entries)
      round: AttemptsEntryArea(task: task, options: _options),
  };

  /// The fields of the flights that count for round [ordinal].
  ScoreEntryArea entryOfRound(int ordinal) => usesTasks
      ? _taskEntries[ordinal] ?? const NoTaskEntryArea()
      : _durationEntry;

  /// The task of round [ordinal], or null when it has none.
  F3kTask? taskOfRound(int ordinal) => _tasks[ordinal];

  late final Map<Id, int> _ordinals = {
    for (final round in matrix.rounds) round.id: round.ordinal,
  };

  /// The round [assignment]'s score counts for: its own, or the one a
  /// re-flight is credited to.
  int? creditedRoundOf(MatrixAssignment assignment) =>
      _ordinals[assignment.creditedRoundId] ??
      _ordinals[assignment.scheduledRoundId];

  /// The fields [assignment]'s flight is scored with.
  ScoreEntryArea entryOf(MatrixAssignment assignment) => usesTasks
      ? entryOfRound(creditedRoundOf(assignment) ?? 0)
      : _durationEntry;

  /// The round whose task [group] of [round] flies: a re-flight group flies
  /// the task of the round it is credited to.
  int taskRoundOf(Round round, int group) {
    final reFlight = reFlightGroup(round, group);
    if (reFlight == null) return round.ordinal;
    final flight = matrix.assignments
        .where((a) => a.reFlightId == reFlight.id)
        .firstOrNull;
    return flight == null
        ? round.ordinal
        : creditedRoundOf(flight) ?? round.ordinal;
  }

  /// The fields the flights of [group] in [round] are scored with, which the
  /// table's headings show.
  ScoreEntryArea entryOfGroup(Round round, int group) =>
      usesTasks ? entryOfRound(taskRoundOf(round, group)) : _durationEntry;

  late final Set<int> _fixedRounds = {
    ...base.scoredRounds,
    // A score saved since the matrix was read fixes its round at once.
    for (final assignment in matrix.assignments)
      if (_slots[assignment.id]?.officialScore != null)
        ?creditedRoundOf(assignment),
  };

  /// Whether the task of round [ordinal] is fixed, because it has a score.
  bool isTaskFixed(int ordinal) => _fixedRounds.contains(ordinal);

  /// Whether the director can choose or change the task of round [ordinal].
  bool canChangeTask(int ordinal) =>
      usesTasks && base.tasksEditable && !isTaskFixed(ordinal);

  /// The assignments this read holds a slot for.
  Iterable<Id> get slotIds => _slots.keys;

  /// The slot of [assignmentId] in this read, or null.
  ScoreSlot? slotOf(Id assignmentId) => _slots[assignmentId];

  Contest get contest => base.contest;
  CurrentMatrix get matrix => base.matrix;
  List<Round> get rounds =>
      [...matrix.rounds]..sort((a, b) => a.ordinal.compareTo(b.ordinal));

  Round? roundByOrdinal(int ordinal) {
    for (final round in matrix.rounds) {
      if (round.ordinal == ordinal) return round;
    }
    return null;
  }

  /// The group numbers of [round] in listing order: the regular groups and
  /// the re-flight groups among them ([ReFlightPlacement]).
  List<int> groupNumbers(Round round) =>
      ReFlightPlacement.groupOrder(round, reFlights);

  /// The re-flight that [group] of [round] was made for, or null for a
  /// regular group.
  ReFlight? reFlightGroup(Round round, int group) {
    if (group <= round.groupCount) return null;
    for (final reFlight in reFlights) {
      if (reFlight.scheduledRoundId == round.id &&
          reFlight.flownGroup == group &&
          reFlight.status != ReFlightStatus.cancelled) {
        return reFlight;
      }
    }
    return null;
  }

  /// Whether another flight that still stands re-flies [assignment].
  bool isReFlown(MatrixAssignment assignment) => matrix.assignments.any(
    (other) =>
        other.sourceAssignmentId == assignment.id &&
        other.reFlightId != null &&
        !_cancelled.contains(other.reFlightId),
  );

  /// Why [group] of [round] cannot be re-flown, or null when it can.
  ReFlyBlock? reFlyBlock(Round round, int group) {
    switch (block(round, group)) {
      case EntryBlock.contestCompleted:
        return ReFlyBlock.contestCompleted;
      case EntryBlock.administrationLocked:
        return ReFlyBlock.administrationLocked;
      case EntryBlock.roundLocked || EntryBlock.groupLocked:
        return ReFlyBlock.locked;
      case null:
    }
    final rows = rowsOf(round, group);
    if (!rows.any((r) => r.isEntered)) return ReFlyBlock.notFlown;
    final unclaimed = rows.where((r) => !r.retired && !isReFlown(r.assignment));
    if (unclaimed.isEmpty) return ReFlyBlock.allReFlown;
    if (!unclaimed.any(canClaimReFlight)) return ReFlyBlock.scoresLocked;
    return null;
  }

  /// Whether the pilot of [row] can be granted a re-flight of its flight: not
  /// retired, not re-flown already, and no lock on the score or above it (the
  /// server refuses a locked claimant).
  bool canClaimReFlight(ScoringRow row) =>
      !row.retired && !row.isLocked && !isReFlown(row.assignment);

  /// Why the pilot of [row], in [group] of [round], cannot be selected for a
  /// re-flight, or null when they can.
  ReFlyRowBlock? reFlyRowBlock(Round round, int group, ScoringRow row) {
    switch (block(round, group)) {
      case EntryBlock.contestCompleted:
        return ReFlyRowBlock.contestCompleted;
      case EntryBlock.administrationLocked:
        return ReFlyRowBlock.administrationLocked;
      case EntryBlock.roundLocked || EntryBlock.groupLocked:
        return ReFlyRowBlock.locked;
      case null:
    }
    if (row.retired) return ReFlyRowBlock.retired;
    if (isReFlown(row.assignment)) return ReFlyRowBlock.alreadyGranted;
    if (!rowsOf(round, group).any((r) => r.isEntered)) {
      return ReFlyRowBlock.notFlown;
    }
    if (row.isLocked) return ReFlyRowBlock.scoreLocked;
    return null;
  }

  /// The flight [assignment] was moved from for a re-flight, or null when it
  /// is not the flight of a pilot moved into a group.
  MatrixAssignment? movedFrom(MatrixAssignment assignment) {
    final moved = reFlights.any(
      (r) =>
          r.id == assignment.reFlightId &&
          r.type == ReFlightType.moveToGroup &&
          r.status != ReFlightStatus.cancelled,
    );
    if (!moved) return null;
    for (final other in matrix.assignments) {
      if (other.id == assignment.sourceAssignmentId) return other;
    }
    return null;
  }

  RoundGroup? groupOf(Round round, int number) {
    for (final group in matrix.groups) {
      if (group.roundId == round.id && group.groupNumber == number) {
        return group;
      }
    }
    return null;
  }

  /// The assignments of one group, as scoring rows. Lane order when the draw
  /// gave lanes, otherwise pilot number, then name.
  List<ScoringRow> rowsOf(
    Round round,
    int group, {
    Map<Id, FlightResult> results = const {},
    RoundResults? roundResults,
  }) {
    final pilots = base.pilots;
    final locked = block(round, group) != null;
    final rows = <ScoringRow>[];
    for (final assignment in matrix.assignments) {
      if (assignment.scheduledRoundId != round.id ||
          assignment.group != group ||
          assignment.supersededByAssignmentId != null ||
          _cancelled.contains(assignment.reFlightId)) {
        continue;
      }
      final pilot = pilots[assignment.contestParticipationId];
      if (pilot == null) continue;
      rows.add(
        ScoringRow(
          assignment: assignment,
          pilot: pilot,
          slot: _slots[assignment.id],
          team: base.markers.of(pilot.teamId),
          result: results[assignment.contestParticipationId],
          reFlight: ReFlightRowFacts.of(
            round: roundResults,
            assignment: assignment,
            result: results[assignment.contestParticipationId],
          ),
          link: linkOf(assignment),
          locked: locked,
          retired: pilot.hasRetiredBy(round.ordinal),
        ),
      );
    }
    rows.sort((a, b) {
      final lane = (a.lane ?? 1 << 20).compareTo(b.lane ?? 1 << 20);
      if (lane != 0) return lane;
      final number = (a.pilot.number ?? 1 << 20).compareTo(
        b.pilot.number ?? 1 << 20,
      );
      return number != 0 ? number : a.pilot.name.compareTo(b.pilot.name);
    });
    return rows;
  }

  /// Why entry is closed for [group] of [round], or null when it is open.
  EntryBlock? block(Round round, int group) {
    if (contest.lifecycleState == LifecycleState.completed) {
      return EntryBlock.contestCompleted;
    }
    if (contest.adminLock == AdminLock.locked) {
      return EntryBlock.administrationLocked;
    }
    if (round.status == RoundStatus.locked) return EntryBlock.roundLocked;
    if (groupOf(round, group)?.status == GroupStatus.locked) {
      return EntryBlock.groupLocked;
    }
    return null;
  }

  /// How complete [group] of [round] is, for the pickers.
  Completeness groupCompleteness(Round round, int group) {
    final rows = rowsOf(round, group).where((r) => r.isCounted).toList();
    return Completeness.of(
      total: rows.length,
      entered: rows.where((r) => r.isEntered).length,
      official: rows.where((r) => r.isOfficial).length,
      locked: block(round, group) != null && rows.isNotEmpty,
    );
  }

  /// How complete [round] is, from every group.
  Completeness roundCompleteness(Round round) {
    var total = 0;
    var entered = 0;
    var official = 0;
    var allLocked = round.groupCount > 0;
    for (final group in groupNumbers(round)) {
      final rows = rowsOf(round, group).where((r) => r.isCounted).toList();
      total += rows.length;
      entered += rows.where((r) => r.isEntered).length;
      official += rows.where((r) => r.isOfficial).length;
      if (block(round, group) == null) allLocked = false;
    }
    return Completeness.of(
      total: total,
      entered: entered,
      official: official,
      locked: allLocked && total > 0,
    );
  }

  /// The slots after one save: [slot] replaces the one it belongs to.
  ScoringPageData withSlot(ScoreSlot slot) {
    final slots = [
      for (final existing in scores.slots)
        if (existing.placeholder.assignmentId == slot.placeholder.assignmentId)
          slot
        else
          existing,
    ];
    return ScoringPageData(
      base: base,
      scores: ContestScores(slots: slots, rounds: scores.rounds),
      landings: landings,
      landingTableName: landingTableName,
      reFlights: reFlights,
      claimants: claimants,
    );
  }

  /// This data with the contest after a score entry moved it to Running.
  ScoringPageData withContest(Contest contest) => ScoringPageData(
    base: MatrixPageData(
      contest: contest,
      configuration: base.configuration,
      participations: base.participations,
      profiles: base.profiles,
      teams: base.teams,
      memberships: base.memberships,
      matrix: base.matrix,
      reFlights: base.reFlights,
    ),
    scores: scores,
    landings: landings,
    landingTableName: landingTableName,
    reFlights: reFlights,
    claimants: claimants,
  );

  /// The round and group to open when the route names none: the first group
  /// that is not completely official (a pending submission still needs the
  /// director), else the first.
  (int round, int group) get firstOpen {
    for (final round in rounds) {
      for (final group in groupNumbers(round)) {
        final c = groupCompleteness(round, group);
        if (c.total > 0 && c.official < c.total) return (round.ordinal, group);
      }
    }
    final first = rounds.isEmpty ? null : rounds.first;
    return (first?.ordinal ?? 1, 1);
  }
}

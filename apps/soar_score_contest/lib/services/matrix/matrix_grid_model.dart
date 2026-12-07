import 'package:soar_score_core/soar_score_core.dart';

import 'draw_form_check.dart';
import 'matrix_pilot.dart';
import 'round_progress_view.dart';

/// One pilot's place in a group of a round.
class GridSlot {
  const GridSlot({
    required this.pilot,
    required this.lane,
    this.assignmentId,
    this.moved = false,
    this.reason,
  });

  final MatrixPilot pilot;
  final int? lane;

  /// The assignment behind the slot, which a move starts from.
  final Id? assignmentId;

  /// Whether a director moved the pilot into this slot.
  final bool moved;

  /// Why the pilot was moved, when [moved].
  final String? reason;
}

/// One row of the grid: an ordinary group, or a re-flight group of its own
/// (a whole group flown again, or a drawn group).
///
/// Rows are shared by every round, so a round that has no such group has an
/// empty cell there. A re-flight group is labelled by the group it re-flies
/// and its number, not by the number it is stored under.
class GridRow {
  const GridRow({
    required this.sourceIndex,
    this.reFlight,
    this.drawn = false,
    this.occurrence = 0,
  });

  /// Tells apart rows with the same label that rounds order differently, as
  /// when a re-flight of one draw in one round follows another draw in
  /// another: they cannot share a row without one round losing its order.
  final int occurrence;

  /// This row as its [occurrence]th occurrence.
  GridRow occurrenceOf(int occurrence) => GridRow(
    sourceIndex: sourceIndex,
    reFlight: reFlight,
    drawn: drawn,
    occurrence: occurrence,
  );

  /// The zero-based index of the ordinary group, or of the group a re-flight
  /// re-flies.
  final int sourceIndex;

  /// The re-flight's number for its source group; null for an ordinary group.
  final int? reFlight;

  /// A drawn re-flight group.
  final bool drawn;

  String get letter => DrawFormCheck.groupLetter(sourceIndex);

  @override
  bool operator ==(Object other) =>
      other is GridRow &&
      other.sourceIndex == sourceIndex &&
      other.reFlight == reFlight &&
      other.drawn == drawn &&
      other.occurrence == occurrence;

  @override
  int get hashCode => Object.hash(sourceIndex, reFlight, drawn, occurrence);
}

/// A round of the drawn matrix with its groups, in group order.
class GridRound {
  const GridRound({
    required this.ordinal,
    required this.status,
    required this.groups,
    this.scored = 0,
    int? total,
    this.absent = const {},
  }) : total = total ?? -1;

  final int ordinal;
  final RoundStatus status;

  /// Flights of the round with an official score.
  final int scored;

  /// Live flights of the round; the pilot slots when the server sent no
  /// count.
  final int total;

  /// Slots per group, group A first.
  final List<List<GridSlot>> groups;

  /// The indexes of the rows whose group this round lacks. The rows are
  /// shared by every round, so a round without another round's re-flight group
  /// has an empty cell there that is not a group of this round.
  final Set<int> absent;

  /// Whether the round has the group of row [g].
  bool has(int g) => !absent.contains(g);

  /// The state shown in the round header.
  RoundProgressView get progress => RoundProgressView.of(
    status,
    scored: scored,
    total: total < 0 ? pilotCount : total,
  );

  /// The slots of group index [g]; empty where this round has fewer groups
  /// than another.
  List<GridSlot> slotsAt(int g) => g < groups.length ? groups[g] : const [];

  bool get isLocked => status == RoundStatus.locked;

  int get pilotCount => groups.fold(0, (total, group) => total + group.length);

  /// How many different pilots the round holds; equals [pilotCount] when
  /// every pilot appears exactly once.
  int get distinctPilots => {
    for (final group in groups)
      for (final slot in group) slot.pilot.participationId,
  }.length;
}

/// The drawn matrix arranged for the grid: rounds by groups by slots, plus
/// how often pilots meet.
class MatrixGridModel {
  MatrixGridModel._({
    required this.rows,
    required this.rounds,
    required this.pilots,
    required this.hasLanes,
    required this._meetings,
  });

  /// Arranges [matrix]; [pilots] gives each participation its display
  /// data. Superseded rounds and assignments are left out.
  ///
  /// [reFlights] says which stored groups are re-flight groups: a whole group
  /// flown again is placed after the group it re-flies, a drawn one after
  /// every other group, and a cancelled one is not shown.
  factory MatrixGridModel.of(
    CurrentMatrix matrix,
    Map<Id, MatrixPilot> pilots, {
    List<ReFlight> reFlights = const [],
  }) {
    final groupsByRound = <Id, List<RoundGroup>>{};
    for (final group in matrix.groups) {
      groupsByRound.putIfAbsent(group.roundId, () => []).add(group);
    }
    final assignmentsByCell = <(Id, int), List<MatrixAssignment>>{};
    for (final assignment in matrix.assignments) {
      if (assignment.isSuperseded) {
        continue;
      }
      assignmentsByCell
          .putIfAbsent((
            assignment.scheduledRoundId,
            assignment.group,
          ), () => [])
          .add(assignment);
    }
    final progressByRound = {
      for (final progress in matrix.progress) progress.roundId: progress,
    };
    final current = matrix.rounds.where((round) => round.isCurrent).toList()
      ..sort((a, b) => a.ordinal.compareTo(b.ordinal));
    var lanes = false;
    final entriesByRound = <Round, Map<GridRow, List<GridSlot>>>{};
    for (final round in current) {
      // The re-flights that have a group of their own in this round, by the
      // stored number of that group.
      final special = <int, ReFlight>{
        for (final reFlight in reFlights)
          if (reFlight.scheduledRoundId == round.id &&
              reFlight.type != ReFlightType.moveToGroup)
            reFlight.flownGroup: reFlight,
      };
      final stored = {
        for (final group in groupsByRound[round.id] ?? const <RoundGroup>[])
          group.groupNumber,
        for (var n = 1; n <= round.groupCount; n++) n,
      };
      // The round's groups in the order they are flown: the service's
      // placement, so a chain of re-flights keeps its predecessors first.
      final numbers = [
        for (final n in ReFlightPlacement.groupOrder(round, reFlights))
          if (stored.contains(n)) n,
        for (final n in stored.toList()..sort())
          if (!ReFlightPlacement.groupOrder(round, reFlights).contains(n)) n,
      ];
      final entries = <GridRow, List<GridSlot>>{};
      for (final number in numbers) {
        final reFlight = special[number];
        if (reFlight != null &&
            reFlight.status != ReFlightStatus.readyToFly &&
            reFlight.status != ReFlightStatus.finalized) {
          // Cancelled, or not formed yet: its group is not shown.
          continue;
        }
        final row = reFlight == null
            ? GridRow(sourceIndex: number - 1)
            : GridRow(
                sourceIndex: reFlight.sourceGroup - 1,
                reFlight: reFlight.sequence,
                drawn: reFlight.type == ReFlightType.randomDraw,
              );
        final slots = <GridSlot>[
          for (final assignment
              in assignmentsByCell[(round.id, number)] ??
                  const <MatrixAssignment>[])
            GridSlot(
              pilot:
                  pilots[assignment.contestParticipationId] ??
                  _unknown(assignment),
              lane: assignment.lane,
              assignmentId: assignment.id,
              moved: assignment.assignmentType == AssignmentType.moved,
              reason: assignment.reason,
            ),
        ];
        lanes = lanes || slots.any((slot) => slot.lane != null);
        slots.sort(_bySlot);
        entries[row] = slots;
      }
      entriesByRound[round] = entries;
    }
    // Every round shares the rows: a group one round has and another lacks is
    // an empty cell there. Each round's own order is kept: a row a round adds
    // goes right after the row before it in that round, and a row of the same
    // label that an earlier round placed differently is a row of its own.
    final rows = <GridRow>[];
    final placedByRound = <Round, Map<GridRow, List<GridSlot>>>{};
    for (final MapEntry(key: round, value: entries) in entriesByRound.entries) {
      final placed = <GridRow, List<GridSlot>>{};
      final here = <GridRow>{};
      var last = -1;
      for (final MapEntry(key: base, value: slots) in entries.entries) {
        var row = base;
        var at = -1;
        for (var k = 0; ; k++) {
          row = base.occurrenceOf(k);
          final existing = rows.indexOf(row);
          if (existing > last) {
            at = existing;
            break;
          }
          if (existing < 0) {
            at = last + 1;
            // Earlier re-flights of the same group come first.
            while (at < rows.length &&
                row.reFlight != null &&
                rows[at].reFlight != null &&
                rows[at].drawn == row.drawn &&
                rows[at].sourceIndex == row.sourceIndex &&
                !here.contains(rows[at]) &&
                rows[at].reFlight! < row.reFlight!) {
              at++;
            }
            rows.insert(at, row);
            break;
          }
        }
        here.add(row);
        placed[row] = slots;
        last = at;
      }
      placedByRound[round] = placed;
    }
    final rounds = <GridRound>[];
    for (final round in current) {
      final progress = progressByRound[round.id];
      final entries = placedByRound[round]!;
      rounds.add(
        GridRound(
          ordinal: round.ordinal,
          status: round.status,
          groups: [for (final row in rows) entries[row] ?? const <GridSlot>[]],
          absent: {
            for (var g = 0; g < rows.length; g++)
              if (!entries.containsKey(rows[g])) g,
          },
          scored: progress?.scored ?? 0,
          total: progress?.total,
        ),
      );
    }

    final seen = <Id, MatrixPilot>{};
    final meetings = <Id, Map<Id, int>>{};
    for (final round in rounds) {
      for (final group in round.groups) {
        for (final a in group) {
          seen[a.pilot.participationId] = a.pilot;
          for (final b in group) {
            if (a.pilot.participationId != b.pilot.participationId) {
              final row = meetings.putIfAbsent(
                a.pilot.participationId,
                () => {},
              );
              row[b.pilot.participationId] =
                  (row[b.pilot.participationId] ?? 0) + 1;
            }
          }
        }
      }
    }
    final ordered = seen.values.toList()..sort(_byPilot);
    return MatrixGridModel._(
      rows: rows,
      rounds: rounds,
      pilots: ordered,
      hasLanes: lanes,
      meetings: meetings,
    );
  }

  static MatrixPilot _unknown(MatrixAssignment assignment) => MatrixPilot(
    participationId: assignment.contestParticipationId,
    number: null,
    name: 'Unknown pilot',
    role: 'Pilot',
    teamId: null,
  );

  static int _byPilot(MatrixPilot a, MatrixPilot b) {
    final byNumber = (a.number ?? 1 << 30).compareTo(b.number ?? 1 << 30);
    return byNumber != 0 ? byNumber : a.name.compareTo(b.name);
  }

  static int _bySlot(GridSlot a, GridSlot b) {
    if (a.lane != null && b.lane != null) {
      return a.lane!.compareTo(b.lane!);
    }
    return _byPilot(a.pilot, b.pilot);
  }

  /// The rows of the grid, top to bottom; each round's `groups` follow them.
  final List<GridRow> rows;

  final List<GridRound> rounds;

  /// Every pilot in the matrix, in number order.
  final List<MatrixPilot> pilots;

  /// Whether the draw gave lanes.
  final bool hasLanes;

  final Map<Id, Map<Id, int>> _meetings;

  /// The number of rows: every round has a cell for each.
  int get groupCount => rows.length;

  /// How often [pilot] shares a group with [other].
  int meetingsBetween(Id pilot, Id other) => _meetings[pilot]?[other] ?? 0;

  /// The other pilots with the number of times each meets [pilot], most
  /// meetings first, then by pilot number.
  List<(MatrixPilot, int)> opponentsOf(Id pilot) => [
    for (final other in pilots)
      if (other.participationId != pilot)
        (other, meetingsBetween(pilot, other.participationId)),
  ]..sort((a, b) => b.$2 != a.$2 ? b.$2.compareTo(a.$2) : _byPilot(a.$1, b.$1));

  /// Every slot where [pilot] flies in [round], with its group index. A pilot
  /// moved in from another round flies twice in this one.
  List<(int group, GridSlot slot)> slotsOf(Id pilot, GridRound round) => [
    for (var g = 0; g < round.groups.length; g++)
      for (final slot in round.groups[g])
        if (slot.pilot.participationId == pilot) (g, slot),
  ];

  /// The round, group letter index and lane where [pilot] flies in [round].
  (int group, int? lane)? placeOf(Id pilot, GridRound round) {
    for (var g = 0; g < round.groups.length; g++) {
      for (final slot in round.groups[g]) {
        if (slot.pilot.participationId == pilot) {
          return (g, slot.lane);
        }
      }
    }
    return null;
  }
}

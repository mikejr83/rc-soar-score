import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/services/matrix/matrix_grid_model.dart';
import 'package:soar_score_contest/services/matrix/matrix_pilot.dart';
import 'package:soar_score_core/soar_score_core.dart';

final _contest = Id.parse('019c0000-0000-7000-8000-000000000017');
final _revision = Id.parse('019c0000-0000-7000-8000-0000000000e1');
final _actor = Id.parse('019c0000-0000-7000-8000-0000000000b1');

Id _id(String kind, int n) =>
    Id.parse('019c0000-0000-7000-8000-$kind${n.toString().padLeft(8, '0')}');

MatrixPilot _pilot(int n) => MatrixPilot(
  participationId: _id('0001', n),
  number: n,
  name: 'Pilot $n',
  role: 'Pilot',
  teamId: null,
);

/// Four pilots, two rounds, two groups: round 1 is {1,2} {3,4}; round 2 is
/// {1,3} {2,4}.
CurrentMatrix _matrix({bool lanes = true}) {
  final rounds = [
    for (var r = 1; r <= 2; r++)
      Round(
        id: _id('0002', r),
        contestId: _contest,
        matrixRevisionId: _revision,
        ordinal: r,
        groupCount: 2,
      ),
  ];
  final groups = [
    for (var r = 1; r <= 2; r++)
      for (var g = 1; g <= 2; g++)
        RoundGroup(
          id: _id('0003', r * 10 + g),
          contestId: _contest,
          roundId: _id('0002', r),
          groupNumber: g,
        ),
  ];
  MatrixAssignment assignment(int round, int group, int pilot, int lane) =>
      MatrixAssignment(
        id: _id('0004', round * 100 + pilot),
        contestId: _contest,
        matrixRevisionId: _revision,
        contestParticipationId: _id('0001', pilot),
        scheduledRoundId: _id('0002', round),
        creditedRoundId: _id('0002', round),
        group: group,
        lane: lanes ? lane : null,
        assignmentType: AssignmentType.original,
        actorId: _actor,
        createdAt: DateTime.utc(2026, 10),
      );
  return CurrentMatrix(
    rounds: rounds,
    groups: groups,
    assignments: [
      assignment(1, 1, 1, 2),
      assignment(1, 1, 2, 1),
      assignment(1, 2, 3, 1),
      assignment(1, 2, 4, 2),
      assignment(2, 1, 1, 1),
      assignment(2, 1, 3, 2),
      assignment(2, 2, 2, 1),
      assignment(2, 2, 4, 2),
    ],
  );
}

void main() {
  final pilots = {for (var n = 1; n <= 4; n++) _id('0001', n): _pilot(n)};

  test('arranges rounds by groups and orders by lane', () {
    final model = MatrixGridModel.of(_matrix(), pilots);
    expect(model.rounds.map((r) => r.ordinal), [1, 2]);
    expect(model.groupCount, 2);
    expect(model.hasLanes, isTrue);
    expect(model.rounds.first.groups.first.map((s) => s.pilot.number), [2, 1]);
  });

  test('rounds with different group counts share the largest', () {
    final base = _matrix();
    // A re-flight adds a group to round 1 only.
    final matrix = CurrentMatrix(
      rounds: base.rounds,
      groups: [
        ...base.groups,
        RoundGroup(
          id: _id('0003', 13),
          contestId: _contest,
          roundId: _id('0002', 1),
          groupNumber: 3,
        ),
      ],
      assignments: base.assignments,
    );
    final model = MatrixGridModel.of(matrix, pilots);
    expect(model.groupCount, 3);
    expect(model.rounds.first.groups, hasLength(3));
    // Rounds share the rows, so the shorter round has an empty cell.
    expect(model.rounds.last.groups, hasLength(3));
    expect(model.rounds.last.slotsAt(2), isEmpty);
    expect(model.rounds.first.slotsAt(2), isEmpty);
  });

  group('re-flight groups', () {
    // Round 1 gets a stored third group holding pilots 1 and 2 again: a
    // whole-group re-flight of group A.
    CurrentMatrix withThirdGroup() {
      final base = _matrix();
      return CurrentMatrix(
        rounds: base.rounds,
        groups: [
          ...base.groups,
          RoundGroup(
            id: _id('0003', 13),
            contestId: _contest,
            roundId: _id('0002', 1),
            groupNumber: 3,
          ),
        ],
        assignments: [
          ...base.assignments,
          for (final pilot in [1, 2])
            MatrixAssignment(
              id: _id('0004', 900 + pilot),
              contestId: _contest,
              matrixRevisionId: _revision,
              contestParticipationId: _id('0001', pilot),
              scheduledRoundId: _id('0002', 1),
              creditedRoundId: _id('0002', 1),
              group: 3,
              lane: pilot,
              assignmentType: AssignmentType.reflight,
              sourceAssignmentId: _id('0004', 100 + pilot),
              reFlightId: _id('0005', 1),
              reason: 'Re-flight granted',
              flightSequence: 2,
              actorId: _actor,
              createdAt: DateTime.utc(2026, 10),
            ),
        ],
      );
    }

    ReFlight reFlight(ReFlightStatus status) => ReFlight(
      id: _id('0005', 1),
      contestId: _contest,
      creditedRoundId: _id('0002', 1),
      sourceRoundId: _id('0002', 1),
      sourceGroup: 1,
      type: ReFlightType.reflyEntireGroup,
      sequence: 1,
      status: status,
      reason: 'Re-flight granted',
      scheduledRoundId: _id('0002', 1),
      flownGroup: 3,
      configRevisionId: _revision,
      createdBy: _actor,
      createdAt: DateTime.utc(2026, 10),
      groupFinalizedBy: _actor,
      groupFinalizedAt: DateTime.utc(2026, 10),
      cancelledBy: status == ReFlightStatus.cancelled ? _actor : null,
      cancelledAt: status == ReFlightStatus.cancelled
          ? DateTime.utc(2026, 10)
          : null,
      cancelReason: status == ReFlightStatus.cancelled ? 'Undone' : null,
    );

    test('a whole-group re-flight follows its source group', () {
      final model = MatrixGridModel.of(
        withThirdGroup(),
        pilots,
        reFlights: [reFlight(ReFlightStatus.readyToFly)],
      );
      expect(model.rows.map((r) => (r.letter, r.reFlight)), [
        ('A', null),
        ('A', 1),
        ('B', null),
      ]);
      expect(model.rounds.first.slotsAt(1).map((s) => s.pilot.number), [1, 2]);
      expect(model.rounds.last.slotsAt(1), isEmpty);
    });

    ReFlight chained(
      int n, {
      int idBase = 0,
      required ReFlightType type,
      required int sourceGroup,
      required int flown,
      Id? previous,
      int roundOrdinal = 1,
      ReFlightStatus status = ReFlightStatus.finalized,
    }) {
      final cancelled = status == ReFlightStatus.cancelled;
      return ReFlight(
        id: _id('0005', idBase + n),
        contestId: _contest,
        creditedRoundId: _id('0002', roundOrdinal),
        sourceRoundId: _id('0002', roundOrdinal),
        sourceGroup: sourceGroup,
        type: type,
        sequence: n,
        status: status,
        reason: 'Re-flight granted',
        scheduledRoundId: _id('0002', roundOrdinal),
        flownGroup: flown,
        previousReflightId: previous,
        configRevisionId: _revision,
        createdBy: _actor,
        createdAt: DateTime.utc(2026, 10),
        groupFinalizedBy: _actor,
        groupFinalizedAt: DateTime.utc(2026, 10),
        finalizedBy: status == ReFlightStatus.finalized ? _actor : null,
        finalizedAt: status == ReFlightStatus.finalized
            ? DateTime.utc(2026, 10)
            : null,
        cancelledBy: cancelled ? _actor : null,
        cancelledAt: cancelled ? DateTime.utc(2026, 10) : null,
        cancelReason: cancelled ? 'Undone' : null,
      );
    }

    CurrentMatrix withGroups(Map<int, List<int>> storedByRound) {
      final base = _matrix();
      return CurrentMatrix(
        rounds: base.rounds,
        groups: [
          ...base.groups,
          for (final MapEntry(key: round, value: numbers)
              in storedByRound.entries)
            for (final n in numbers)
              RoundGroup(
                id: _id('0003', round * 100 + n),
                contestId: _contest,
                roundId: _id('0002', round),
                groupNumber: n,
              ),
        ],
        assignments: base.assignments,
      );
    }

    List<String> labels(MatrixGridModel model) => [
      for (final row in model.rows)
        '${row.letter}${row.reFlight ?? ''}${row.drawn ? 'd' : ''}',
    ];

    test('a whole-group re-flight of a draw follows the draw', () {
      final draw = chained(
        1,
        type: ReFlightType.randomDraw,
        sourceGroup: 1,
        flown: 3,
      );
      final child = chained(
        2,
        type: ReFlightType.reflyEntireGroup,
        sourceGroup: 1,
        flown: 4,
        previous: draw.id,
      );
      for (final order in [
        [draw, child],
        [child, draw],
      ]) {
        final model = MatrixGridModel.of(
          withGroups({
            1: [3, 4],
          }),
          pilots,
          reFlights: order,
        );
        expect(labels(model), ['A', 'B', 'A1d', 'A2']);
      }
    });

    test('a draw after a whole-group re-flight stays after it', () {
      final refly = chained(
        1,
        type: ReFlightType.reflyEntireGroup,
        sourceGroup: 1,
        flown: 3,
      );
      final draw = chained(
        2,
        type: ReFlightType.randomDraw,
        sourceGroup: 1,
        flown: 4,
        previous: refly.id,
      );
      final model = MatrixGridModel.of(
        withGroups({
          1: [3, 4],
        }),
        pilots,
        reFlights: [draw, refly],
      );
      expect(labels(model), ['A', 'A1', 'A2d', 'B']);
    });

    test('siblings and grandchildren keep their predecessors first', () {
      final first = chained(
        1,
        type: ReFlightType.reflyEntireGroup,
        sourceGroup: 1,
        flown: 3,
      );
      final sibling = chained(
        2,
        type: ReFlightType.reflyEntireGroup,
        sourceGroup: 1,
        flown: 4,
      );
      final grandchild = chained(
        3,
        type: ReFlightType.reflyEntireGroup,
        sourceGroup: 1,
        flown: 5,
        previous: first.id,
      );
      final model = MatrixGridModel.of(
        withGroups({
          1: [3, 4, 5],
        }),
        pilots,
        reFlights: [grandchild, sibling, first],
      );
      expect(labels(model), ['A', 'A1', 'A3', 'A2', 'B']);
    });

    test('a cancelled child leaves its predecessor in place', () {
      final draw = chained(
        1,
        type: ReFlightType.randomDraw,
        sourceGroup: 1,
        flown: 3,
      );
      final child = chained(
        2,
        type: ReFlightType.reflyEntireGroup,
        sourceGroup: 1,
        flown: 4,
        previous: draw.id,
        status: ReFlightStatus.cancelled,
      );
      final model = MatrixGridModel.of(
        withGroups({
          1: [3, 4],
        }),
        pilots,
        reFlights: [draw, child],
      );
      expect(labels(model), ['A', 'B', 'A1d']);
    });

    test('different chains in different rounds each keep their order', () {
      final draw = chained(
        1,
        type: ReFlightType.randomDraw,
        sourceGroup: 1,
        flown: 3,
      );
      final child = chained(
        2,
        type: ReFlightType.reflyEntireGroup,
        sourceGroup: 1,
        flown: 4,
        previous: draw.id,
      );
      final other = chained(
        1,
        type: ReFlightType.reflyEntireGroup,
        sourceGroup: 2,
        flown: 3,
        roundOrdinal: 2,
      );
      final model = MatrixGridModel.of(
        withGroups({
          1: [3, 4],
          2: [3],
        }),
        pilots,
        reFlights: [draw, child, other],
      );
      expect(labels(model), ['A', 'B', 'B1', 'A1d', 'A2']);
      expect(model.rounds.first.slotsAt(2), isEmpty);
    });

    test(
      'rounds that order the same labels differently each keep their own',
      () {
        // Round 1: draws 1 and 2 of group A, then a re-flight of draw 1 (A3).
        // Round 2: the same draws, then a re-flight of draw 2 (A3).
        List<ReFlight> chain(int roundOrdinal, int base, {required int of}) {
          final first = chained(
            1,
            idBase: base,
            type: ReFlightType.randomDraw,
            sourceGroup: 1,
            flown: 3,
            roundOrdinal: roundOrdinal,
          );
          final second = chained(
            2,
            idBase: base,
            type: ReFlightType.randomDraw,
            sourceGroup: 1,
            flown: 4,
            roundOrdinal: roundOrdinal,
          );
          final third = chained(
            3,
            idBase: base,
            type: ReFlightType.reflyEntireGroup,
            sourceGroup: 1,
            flown: 5,
            previous: of == 1 ? first.id : second.id,
            roundOrdinal: roundOrdinal,
          );
          return [third, second, first];
        }

        final matrix = withGroups({
          1: [3, 4, 5],
          2: [3, 4, 5],
        });
        // One pilot flies in each re-flight group, so the cells say which
        // group is which.
        final assignments = [
          ...matrix.assignments,
          for (final round in [1, 2])
            for (final (group, pilot) in [(3, 1), (4, 2), (5, 3)])
              MatrixAssignment(
                id: _id('0006', round * 100 + group),
                contestId: _contest,
                matrixRevisionId: _revision,
                contestParticipationId: _id('0001', pilot),
                scheduledRoundId: _id('0002', round),
                creditedRoundId: _id('0002', round),
                group: group,
                assignmentType: AssignmentType.reflight,
                sourceAssignmentId: _id('0004', round * 100 + pilot),
                reFlightId: _id('0005', (round - 1) * 10 + group - 2),
                reason: 'Re-flight granted',
                flightSequence: 2,
                actorId: _actor,
                createdAt: DateTime.utc(2026, 10),
              ),
        ];
        final both = CurrentMatrix(
          rounds: matrix.rounds,
          groups: matrix.groups,
          assignments: assignments,
        );
        for (final reversed in [false, true]) {
          final reFlights = [...chain(1, 0, of: 1), ...chain(2, 10, of: 2)];
          final model = MatrixGridModel.of(
            both,
            pilots,
            reFlights: reversed ? reFlights.reversed.toList() : reFlights,
          );
          List<int> pilotsInOrder(int round) => [
            for (var g = 2; g < model.groupCount; g++)
              for (final slot in model.rounds[round].slotsAt(g))
                slot.pilot.number!,
          ];
          // Pilot 1 flies the first draw, 2 the second, 3 the re-flight.
          expect(pilotsInOrder(0), [1, 3, 2]);
          expect(pilotsInOrder(1), [1, 2, 3]);
        }
      },
    );

    test('a cancelled re-flight has no row', () {
      final model = MatrixGridModel.of(
        withThirdGroup(),
        pilots,
        reFlights: [reFlight(ReFlightStatus.cancelled)],
      );
      expect(model.rows.map((r) => r.reFlight), [null, null]);
      expect(model.groupCount, 2);
    });
  });

  test('without lanes pilots are in number order', () {
    final model = MatrixGridModel.of(_matrix(lanes: false), pilots);
    expect(model.hasLanes, isFalse);
    expect(model.rounds.first.groups.first.map((s) => s.pilot.number), [1, 2]);
  });

  test('every pilot appears exactly once in each round', () {
    final model = MatrixGridModel.of(_matrix(), pilots);
    for (final round in model.rounds) {
      expect(round.pilotCount, 4);
      expect(round.distinctPilots, 4);
    }
  });

  test('counts how often pilots meet', () {
    final model = MatrixGridModel.of(_matrix(), pilots);
    final one = _id('0001', 1);
    expect(model.meetingsBetween(one, _id('0001', 2)), 1);
    expect(model.meetingsBetween(one, _id('0001', 3)), 1);
    expect(model.meetingsBetween(one, _id('0001', 4)), 0);
    final opponents = model.opponentsOf(one);
    expect(opponents.map((o) => o.$1.number), [2, 3, 4]);
    expect(opponents.last.$2, 0);
  });

  test('finds where a pilot flies', () {
    final model = MatrixGridModel.of(_matrix(), pilots);
    expect(model.placeOf(_id('0001', 4), model.rounds.first), (1, 2));
  });

  test('pilot search matches name or number', () {
    final pilot = MatrixPilot(
      participationId: _id('0001', 12),
      number: 12,
      name: 'Ann Lee',
      role: 'Pilot',
      teamId: null,
    );
    expect(pilot.matches('lee'), isTrue);
    expect(pilot.matches('12'), isTrue);
    expect(pilot.matches('1'), isFalse);
    expect(pilot.matches(''), isFalse);
  });
}

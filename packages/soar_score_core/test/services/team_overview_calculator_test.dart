import 'package:soar_score_core/soar_score_core.dart';
import 'package:test/test.dart';

void main() {
  final rob = Id.create();
  final joe = Id.create();
  final amy = Id.create();
  final other = Id.create();
  final other2 = Id.create();

  // Round r has groups 1..5; [flights] places pilots as (round, group).
  List<TeamOverviewSlot> slots(
    Map<Id, List<(int, int)>> flights, {
    Set<(Id, int, int)> scoredPilots = const {},
  }) => [
    for (final entry in flights.entries)
      for (final (round, group) in entry.value)
        TeamOverviewSlot(
          round: round,
          group: group,
          pilotId: entry.key,
          hasScore: scoredPilots.contains((entry.key, round, group)),
          lane: 1,
        ),
  ];

  TeamOverviewPilotResult of(TeamOverviewResult result, Id pilot) =>
      result.pilots.singleWhere((p) => p.pilotId == pilot);

  final team = [
    TeamOverviewPilotInput(pilotId: rob),
    TeamOverviewPilotInput(pilotId: joe),
    TeamOverviewPilotInput(pilotId: amy),
  ];

  // Rob in 4/3, Joe in 4/4, Amy in 5/1; others fill the rest.
  final example = <Id, List<(int, int)>>{
    rob: [(4, 3)],
    joe: [(4, 4)],
    amy: [(5, 1)],
    other: [(4, 3), (4, 4), (4, 5), (5, 1), (5, 2)],
  };

  test('Rob just flown, Joe up now, Amy up next', () {
    final result = calculateTeamOverview(
      slots: slots(example, scoredPilots: {(other, 4, 3)}),
      team: team,
    );
    expect(of(result, rob).justFlown, isTrue);
    expect(of(result, rob).indicator, TeamPilotIndicator.none);
    expect(of(result, joe).indicator, TeamPilotIndicator.upNow);
    expect(of(result, joe).justFlown, isFalse);
    expect(of(result, amy).indicator, TeamPilotIndicator.upNext);
    expect(of(result, amy).upSlot?.round, 5);
    expect(of(result, amy).upSlot?.group, 1);
    expect(result.noFurtherFlightDrawn, isFalse);
  });

  test('first drawn team group not directly after: Up next only', () {
    final result = calculateTeamOverview(
      slots: slots(
        {
          rob: [(1, 6)],
          other: [(1, 1), (1, 2), (1, 3), (1, 4), (1, 5), (1, 6)],
        },
        scoredPilots: {(other, 1, 1)},
      ),
      team: [TeamOverviewPilotInput(pilotId: rob)],
    );
    expect(of(result, rob).indicator, TeamPilotIndicator.upNext);
    expect(
      result.pilots.where((p) => p.indicator == TeamPilotIndicator.upNow),
      isEmpty,
    );
  });

  test('nothing scored: the first group of the first round is Up now', () {
    final result = calculateTeamOverview(
      slots: slots({
        rob: [(1, 1)],
        joe: [(1, 2)],
        other: [(1, 1), (1, 2)],
      }),
      team: [
        TeamOverviewPilotInput(pilotId: rob),
        TeamOverviewPilotInput(pilotId: joe),
      ],
    );
    expect(of(result, rob).indicator, TeamPilotIndicator.upNow);
    expect(of(result, joe).indicator, TeamPilotIndicator.upNext);
    expect(of(result, rob).next?.group, 1);
  });

  test('a correction in an earlier round does not move the latest group', () {
    final result = calculateTeamOverview(
      slots: slots(
        {
          rob: [(1, 1), (2, 1)],
          joe: [(1, 2), (2, 2)],
          other: [(1, 1), (1, 2), (2, 1), (2, 2)],
        },
        scoredPilots: {(other, 2, 1), (other, 1, 2), (rob, 1, 1)},
      ),
      team: [
        TeamOverviewPilotInput(pilotId: rob),
        TeamOverviewPilotInput(pilotId: joe),
      ],
    );
    // Round 2 group 1 is the latest scored group, so Joe in 2/2 is Up now.
    expect(of(result, joe).indicator, TeamPilotIndicator.upNow);
    expect(of(result, rob).justFlown, isTrue);
    expect(of(result, rob).indicator, TeamPilotIndicator.none);
  });

  test('retired pilots get no indicator and no next flight', () {
    final result = calculateTeamOverview(
      slots: slots(
        {
          rob: [(1, 1), (2, 1)],
          joe: [(1, 2), (2, 2)],
          other: [(1, 1), (1, 2), (2, 1), (2, 2)],
        },
        scoredPilots: {(other, 1, 1), (rob, 1, 1)},
      ),
      team: [
        TeamOverviewPilotInput(pilotId: rob, retiredAtRound: 2),
        TeamOverviewPilotInput(pilotId: joe, retiredAtRound: 1),
      ],
    );
    expect(of(result, rob).indicator, TeamPilotIndicator.none);
    expect(of(result, rob).isRetired, isTrue);
    expect(of(result, rob).next, isNull);
    expect(of(result, joe).next, isNull);
    expect(result.noFurtherFlightDrawn, isTrue);
  });

  test('no further flight when every team flight is scored', () {
    final result = calculateTeamOverview(
      slots: slots(
        {
          rob: [(1, 1)],
          other: [(1, 1), (1, 2)],
        },
        scoredPilots: {(rob, 1, 1), (other, 1, 1)},
      ),
      team: [TeamOverviewPilotInput(pilotId: rob)],
    );
    expect(result.noFurtherFlightDrawn, isTrue);
    expect(of(result, rob).indicator, TeamPilotIndicator.none);
    expect(of(result, rob).next, isNull);
  });

  test('a later round that is not drawn yet ends the walk', () {
    final result = calculateTeamOverview(
      slots: slots(
        {
          rob: [(1, 2)],
          amy: [(1, 1)],
          other: [(1, 1), (1, 2), (1, 3)],
        },
        scoredPilots: {(other, 1, 1), (amy, 1, 1)},
      ),
      team: [
        TeamOverviewPilotInput(pilotId: rob),
        TeamOverviewPilotInput(pilotId: amy),
      ],
    );
    expect(of(result, rob).indicator, TeamPilotIndicator.upNow);
    expect(result.noFurtherFlightDrawn, isFalse);
  });

  test('other pilots never get an indicator or appear', () {
    final result = calculateTeamOverview(
      slots: slots(
        {
          rob: [(1, 2)],
          other: [(1, 1), (1, 2)],
          other2: [(1, 2)],
        },
        scoredPilots: {(other, 1, 1)},
      ),
      team: [TeamOverviewPilotInput(pilotId: rob)],
    );
    expect(result.pilots.map((p) => p.pilotId), [rob]);
  });

  test('a pilot can be just flown and up now at once', () {
    final result = calculateTeamOverview(
      slots: slots(
        {
          rob: [(1, 1), (2, 1)],
          other: [(1, 1), (2, 1)],
        },
        scoredPilots: {(other, 1, 1)},
      ),
      team: [TeamOverviewPilotInput(pilotId: rob)],
    );
    final pilot = of(result, rob);
    expect(pilot.justFlown, isTrue);
    expect(pilot.indicator, TeamPilotIndicator.upNow);
    expect(pilot.next?.round, 1);
    expect(pilot.upSlot?.round, 2);
  });

  group('empty groups', () {
    test('an empty group directly after the latest scored one: Up next', () {
      // Group 1 scored; group 2 is empty; Rob is in group 3.
      final result = calculateTeamOverview(
        slots: slots(
          {
            rob: [(1, 3)],
            other: [(1, 1), (1, 3)],
          },
          scoredPilots: {(other, 1, 1)},
        ),
        groups: [(1, 1), (1, 2), (1, 3)],
        team: [TeamOverviewPilotInput(pilotId: rob)],
      );
      expect(of(result, rob).indicator, TeamPilotIndicator.upNext);
      expect(result.noFurtherFlightDrawn, isFalse);
    });

    test('consecutive empty groups across a round boundary', () {
      // Round 1 has groups 1-2 (scored), round 2 has groups 1-3 with 1 and 2
      // empty. Rob is in 2/3.
      final result = calculateTeamOverview(
        slots: slots(
          {
            rob: [(2, 3)],
            other: [(1, 1), (1, 2), (2, 3)],
          },
          scoredPilots: {(other, 1, 1), (other, 1, 2)},
        ),
        groups: [(1, 1), (1, 2), (2, 1), (2, 2), (2, 3)],
        team: [TeamOverviewPilotInput(pilotId: rob)],
      );
      expect(of(result, rob).indicator, TeamPilotIndicator.upNext);
    });

    test('leading empty groups with nothing scored: Up next', () {
      final result = calculateTeamOverview(
        slots: slots({
          rob: [(1, 3)],
          other: [(1, 3)],
        }),
        groups: [(1, 1), (1, 2), (1, 3)],
        team: [TeamOverviewPilotInput(pilotId: rob)],
      );
      expect(of(result, rob).indicator, TeamPilotIndicator.upNext);
    });

    test('Up next stays the first team group after an empty one', () {
      // Group 2 is empty and directly after the scored group 1, so
      // Joe in group 3 is Up next and Amy in 4 is not.
      final result = calculateTeamOverview(
        slots: slots(
          {
            joe: [(1, 3)],
            amy: [(1, 4)],
            other: [(1, 1), (1, 3), (1, 4)],
          },
          scoredPilots: {(other, 1, 1)},
        ),
        groups: [(1, 1), (1, 2), (1, 3), (1, 4)],
        team: [
          TeamOverviewPilotInput(pilotId: joe),
          TeamOverviewPilotInput(pilotId: amy),
        ],
      );
      expect(of(result, joe).indicator, TeamPilotIndicator.upNext);
      expect(of(result, amy).indicator, TeamPilotIndicator.none);
    });
  });

  group('teamOverviewSlots', () {
    final contest = Id.create();
    final revision = Id.create();
    final scheduled = Id.create();
    final reFlight = Id.create();

    MatrixAssignment assignment(
      Id pilot,
      int group, {
      AssignmentType type = AssignmentType.original,
      Id? source,
      Id? reFlightId,
    }) => MatrixAssignment(
      id: Id.create(),
      contestId: contest,
      matrixRevisionId: revision,
      contestParticipationId: pilot,
      scheduledRoundId: scheduled,
      creditedRoundId: scheduled,
      group: group,
      assignmentType: type,
      sourceAssignmentId: source,
      reFlightId: reFlightId,
      reason: type == AssignmentType.original ? null : 'test',
      actorId: Id.create(),
      createdAt: DateTime.utc(2026, 12, 8),
    );

    List<TeamOverviewSlot> build(
      List<MatrixAssignment> live,
      ReflightClaims claims, {
      Set<Id> scored = const {},
    }) => teamOverviewSlots(
      round: 1,
      live: live,
      claims: claims,
      hasScore: (a) => scored.contains(a.id),
    );

    test('re-flight rows are not slots; the claimed source is not owed', () {
      final robOriginal = assignment(rob, 1);
      final joeOriginal = assignment(joe, 1);
      final robReFlight = assignment(
        rob,
        2,
        type: AssignmentType.reflight,
        source: robOriginal.id,
        reFlightId: reFlight,
      );
      final slots = build([
        robOriginal,
        joeOriginal,
        robReFlight,
      ], ReflightClaims(claimants: {(reFlight, rob)}));
      // Rob (claimant) owes nothing here; Joe still owes his original.
      expect(slots.map((s) => s.pilotId), [joe]);
      final result = calculateTeamOverview(
        slots: slots,
        team: [
          TeamOverviewPilotInput(pilotId: rob),
          TeamOverviewPilotInput(pilotId: joe),
        ],
      );
      expect(of(result, rob).next, isNull);
      expect(of(result, rob).indicator, TeamPilotIndicator.none);
      expect(of(result, joe).next?.group, 1);
      expect(of(result, joe).indicator, TeamPilotIndicator.upNow);
    });

    test('an excused source that has a score stays a scored slot', () {
      final robOriginal = assignment(rob, 1);
      final robReFlight = assignment(
        rob,
        2,
        type: AssignmentType.reflight,
        source: robOriginal.id,
        reFlightId: reFlight,
      );
      final slots = build(
        [robOriginal, robReFlight],
        ReflightClaims(claimants: {(reFlight, rob)}),
        scored: {robOriginal.id},
      );
      expect(slots, hasLength(1));
      expect(slots.single.hasScore, isTrue);
    });

    test('a cancelled re-flight excuses nothing', () {
      final robOriginal = assignment(rob, 1);
      final robReFlight = assignment(
        rob,
        2,
        type: AssignmentType.reflight,
        source: robOriginal.id,
        reFlightId: reFlight,
      );
      final slots = build([
        robOriginal,
        robReFlight,
      ], ReflightClaims(cancelled: {reFlight}));
      expect(slots, hasLength(1));
      expect(slots.single.pilotId, rob);
      expect(slots.single.hasScore, isFalse);
    });

    test('a moved assignment is a normal flight', () {
      final moved = assignment(
        rob,
        2,
        type: AssignmentType.moved,
        source: Id.create(),
      );
      final slots = build([moved], ReflightClaims.none);
      expect(slots.single.group, 2);
    });
  });

  group('teamOverviewGroups', () {
    final contest = Id.create();
    final revision = Id.create();
    Round round(int ordinal, int groupCount) => Round(
      id: Id.create(),
      contestId: contest,
      matrixRevisionId: revision,
      ordinal: ordinal,
      groupCount: groupCount,
    );
    RoundGroup group(Round round, int number) => RoundGroup(
      id: Id.create(),
      contestId: contest,
      roundId: round.id,
      groupNumber: number,
    );

    test(
      'a re-flight group after the last regular group is not in the walk',
      () {
        final r1 = round(1, 2);
        final r2 = round(2, 2);
        // Round 1 has regular groups 1-2 and an empty re-flight group 3.
        final all = [
          group(r1, 1),
          group(r1, 2),
          group(r1, 3),
          group(r2, 1),
          group(r2, 2),
        ];
        final groups = teamOverviewGroups([r1, r2], all);
        expect(groups, [(1, 1), (1, 2), (2, 1), (2, 2)]);
        // Round 1 is scored; Rob is first in round 2: Up now, as the
        // re-flight group is not between them.
        final result = calculateTeamOverview(
          slots: slots(
            {
              rob: [(2, 1)],
              other: [(1, 1), (1, 2), (2, 1)],
            },
            scoredPilots: {(other, 1, 1), (other, 1, 2)},
          ),
          groups: groups,
          team: [TeamOverviewPilotInput(pilotId: rob)],
        );
        expect(of(result, rob).indicator, TeamPilotIndicator.upNow);
      },
    );

    test('empty regular groups are kept', () {
      final r1 = round(1, 3);
      final groups = teamOverviewGroups([r1], [group(r1, 1), group(r1, 2)]);
      expect(groups, [(1, 1), (1, 2)]);
    });
  });
}

import 'package:soar_score_core/soar_score_core.dart' as core;

import 'demo_ids.dart';
import 'demo_re_flight.dart';

/// What one demo contest looks like once the seeder has built it.
class DemoContestPlan {
  const DemoContestPlan({
    required this.number,
    required this.name,
    required this.start,
    required this.end,
    required this.city,
    required this.state,
    required this.disciplineProfileId,
    required this.finalState,
    this.pilots = 0,
    this.helpers = 0,
    this.teamSize,
    this.classes = false,
    this.models = false,
    this.rounds = 0,
    this.groupsPerRound = 0,
    this.scoredRounds = 0,
    this.partialSlots = 0,
    this.pendingSlots = 0,
    this.reviewedSlots = 0,
    this.decidedReviews = 0,
    this.lockedReviews = 0,
    this.configured = true,
    this.reFlights = const [],
  });

  /// Names the contest's ids (see [DemoIds]).
  final int number;
  final String name;
  final DateTime start;
  final DateTime end;
  final String city;
  final String state;
  final core.Id disciplineProfileId;

  /// The lifecycle state the contest ends in. `Created` has no configuration,
  /// `Configuring` has participants but no matrix, `Ready` has the drawn
  /// matrix, `Running` has scores entered and scoring open, `Completed` has every round
  /// scored and scoring closed.
  final core.LifecycleState finalState;

  /// Pilots, taken from the start of the roster.
  final int pilots;

  /// Non-flying helpers, taken from the end of the roster. Giving a contest
  /// helpers turns participant roles on.
  final int helpers;

  /// Pilots per team; `null` leaves teams off. Needs a multiple of it as the
  /// pilot count.
  final int? teamSize;

  /// Splits the pilots into Open and Sportsman.
  final bool classes;

  /// Turns pilot models on and gives the first three pilots models: the
  /// first has two, the second one, the third none.
  final bool models;

  /// Rounds and groups of the drawn matrix; `0` rounds leaves it undrawn.
  final int rounds;
  final int groupsPerRound;

  /// Rounds scored whole, and slots scored in the round after them. Any
  /// score makes the contest Running; a Completed contest scores every round.
  final int scoredRounds;
  final int partialSlots;

  /// Slots after the partly scored ones that hold a pilot's own submission
  /// (`Submitted`, no official score), and how many of them (the last) also
  /// have an open review request.
  final int pendingSlots;
  final int reviewedSlots;

  /// Reviews of official scores in the first round that the director has
  /// decided: the first approved, the second rejected, and so on.
  final int decidedReviews;

  /// Reviews the director has not decided, asked for scores the director then
  /// locked: the request stays open and the lock stays (#1213).
  final int lockedReviews;

  /// Whether the contest gets a configuration.
  final bool configured;

  /// Re-flights awarded in scored rounds, scored and finalized before the
  /// contest moves on.
  final List<DemoReFlight> reFlights;

  bool get drawn => rounds > 0;

  bool get scored => scoredRounds > 0 || partialSlots > 0;

  /// The discipline the plan scores, resolved from the profile's id.
  core.DisciplineType get discipline {
    if (disciplineProfileId == core.SystemDisciplineProfiles.f5jId) {
      return core.DisciplineType.f5j;
    }
    if (disciplineProfileId == core.SystemDisciplineProfiles.alesId) {
      return core.DisciplineType.ales;
    }
    if (disciplineProfileId == core.SystemDisciplineProfiles.f3jId) {
      return core.DisciplineType.f3j;
    }
    if (disciplineProfileId == core.SystemDisciplineProfiles.thermalId) {
      return core.DisciplineType.thermalDuration;
    }
    if (disciplineProfileId == core.SystemDisciplineProfiles.f3lId) {
      return core.DisciplineType.f3l;
    }
    if (disciplineProfileId == core.SystemDisciplineProfiles.f5lId) {
      return core.DisciplineType.f5l;
    }
    throw StateError('No shipped discipline for $disciplineProfileId');
  }

  /// The contests the demo database holds, one for each lifecycle state.
  static final List<DemoContestPlan> all = [
    DemoContestPlan(
      number: 1,
      name: 'Autumn F5J Classic',
      start: DateTime.utc(2026, 9, 12, 15),
      end: DateTime.utc(2026, 9, 13, 22),
      city: 'Golden',
      state: 'CO',
      disciplineProfileId: core.SystemDisciplineProfiles.f5jId,
      finalState: core.LifecycleState.completed,
      pilots: 8,
      rounds: 5,
      groupsPerRound: 2,
      scoredRounds: 5,
      reFlights: [
        DemoReFlight(type: core.ReFlightType.randomDraw, round: 2, group: 2),
        DemoReFlight(
          type: core.ReFlightType.reflyEntireGroup,
          round: 4,
          group: 2,
          claimants: 2,
        ),
      ],
    ),
    DemoContestPlan(
      number: 2,
      name: 'Mountain States Team F5J',
      start: DateTime.utc(2026, 10, 3, 14),
      end: DateTime.utc(2026, 10, 4, 22),
      city: 'Boulder',
      state: 'CO',
      disciplineProfileId: core.SystemDisciplineProfiles.f5jId,
      finalState: core.LifecycleState.running,
      pilots: 12,
      helpers: 2,
      teamSize: 3,
      rounds: 6,
      groupsPerRound: 3,
      scoredRounds: 4,
      partialSlots: 5,
      pendingSlots: 4,
      reviewedSlots: 1,
      decidedReviews: 2,
      lockedReviews: 1,
      reFlights: [
        // Round 5 is still being flown: its last group has not flown, which
        // is where a pilot of the first group can be moved to.
        DemoReFlight(
          type: core.ReFlightType.moveToGroup,
          round: 5,
          group: 1,
          targetGroup: 3,
        ),
      ],
    ),
    DemoContestPlan(
      number: 3,
      name: 'Front Range F5J Open',
      start: DateTime.utc(2026, 10, 17, 14),
      end: DateTime.utc(2026, 10, 18, 22),
      city: 'Longmont',
      state: 'CO',
      disciplineProfileId: core.SystemDisciplineProfiles.f5jId,
      finalState: core.LifecycleState.ready,
      pilots: 14,
      helpers: 2,
      classes: true,
      rounds: 8,
      groupsPerRound: 3,
    ),
    DemoContestPlan(
      number: 4,
      name: 'Club Thermal Fun Fly',
      start: DateTime.utc(2026, 11, 7, 16),
      end: DateTime.utc(2026, 11, 7, 23),
      city: 'Fort Collins',
      state: 'CO',
      disciplineProfileId: core.SystemDisciplineProfiles.thermalId,
      finalState: core.LifecycleState.configuring,
      pilots: 6,
      models: true,
    ),
    DemoContestPlan(
      number: 5,
      name: 'Spring F3J Challenge',
      start: DateTime.utc(2027, 4, 24, 15),
      end: DateTime.utc(2027, 4, 25, 22),
      city: 'Lakewood',
      state: 'CO',
      disciplineProfileId: core.SystemDisciplineProfiles.f3jId,
      finalState: core.LifecycleState.created,
      configured: false,
    ),
    DemoContestPlan(
      number: 6,
      name: 'Winter ALES Classic',
      start: DateTime.utc(2026, 11, 21, 15),
      end: DateTime.utc(2026, 11, 22, 22),
      city: 'Golden',
      state: 'CO',
      disciplineProfileId: core.SystemDisciplineProfiles.alesId,
      finalState: core.LifecycleState.completed,
      pilots: 8,
      rounds: 5,
      groupsPerRound: 2,
      scoredRounds: 5,
      reFlights: [
        DemoReFlight(type: core.ReFlightType.randomDraw, round: 2, group: 2),
        DemoReFlight(
          type: core.ReFlightType.reflyEntireGroup,
          round: 4,
          group: 2,
          claimants: 2,
        ),
      ],
    ),
    DemoContestPlan(
      number: 7,
      name: 'High Plains ALES Sprint',
      start: DateTime.utc(2026, 12, 12, 15),
      end: DateTime.utc(2026, 12, 13, 22),
      city: 'Denver',
      state: 'CO',
      disciplineProfileId: core.SystemDisciplineProfiles.alesId,
      finalState: core.LifecycleState.running,
      pilots: 10,
      rounds: 6,
      groupsPerRound: 2,
      scoredRounds: 4,
      partialSlots: 4,
      pendingSlots: 3,
      reviewedSlots: 1,
    ),
    DemoContestPlan(
      number: 8,
      name: 'Sawtooth ALES Classic',
      start: DateTime.utc(2027, 1, 23, 15),
      end: DateTime.utc(2027, 1, 24, 22),
      city: 'Boulder',
      state: 'CO',
      disciplineProfileId: core.SystemDisciplineProfiles.alesId,
      finalState: core.LifecycleState.configuring,
      pilots: 6,
    ),
    DemoContestPlan(
      number: 9,
      name: 'Autumn Thermal Classic',
      start: DateTime.utc(2026, 11, 28, 15),
      end: DateTime.utc(2026, 11, 29, 22),
      city: 'Fort Collins',
      state: 'CO',
      disciplineProfileId: core.SystemDisciplineProfiles.thermalId,
      finalState: core.LifecycleState.completed,
      pilots: 8,
      rounds: 5,
      groupsPerRound: 2,
      scoredRounds: 5,
      reFlights: [
        DemoReFlight(type: core.ReFlightType.randomDraw, round: 2, group: 2),
        DemoReFlight(
          type: core.ReFlightType.reflyEntireGroup,
          round: 4,
          group: 2,
          claimants: 2,
        ),
      ],
    ),
    DemoContestPlan(
      number: 10,
      name: 'High Plains Thermal Sprint',
      start: DateTime.utc(2026, 12, 5, 15),
      end: DateTime.utc(2026, 12, 6, 22),
      city: 'Denver',
      state: 'CO',
      disciplineProfileId: core.SystemDisciplineProfiles.thermalId,
      finalState: core.LifecycleState.running,
      pilots: 10,
      rounds: 6,
      groupsPerRound: 2,
      scoredRounds: 4,
      partialSlots: 4,
      pendingSlots: 3,
      reviewedSlots: 1,
    ),
    DemoContestPlan(
      number: 11,
      name: 'Summer F3J Classic',
      start: DateTime.utc(2026, 7, 11, 15),
      end: DateTime.utc(2026, 7, 12, 22),
      city: 'Golden',
      state: 'CO',
      disciplineProfileId: core.SystemDisciplineProfiles.f3jId,
      finalState: core.LifecycleState.completed,
      pilots: 8,
      rounds: 5,
      groupsPerRound: 2,
      scoredRounds: 5,
      reFlights: [
        DemoReFlight(type: core.ReFlightType.randomDraw, round: 2, group: 2),
        DemoReFlight(
          type: core.ReFlightType.reflyEntireGroup,
          round: 4,
          group: 2,
          claimants: 2,
        ),
      ],
    ),
    DemoContestPlan(
      number: 12,
      name: 'High Plains F3J Sprint',
      start: DateTime.utc(2026, 8, 15, 15),
      end: DateTime.utc(2026, 8, 16, 22),
      city: 'Denver',
      state: 'CO',
      disciplineProfileId: core.SystemDisciplineProfiles.f3jId,
      finalState: core.LifecycleState.running,
      pilots: 10,
      rounds: 6,
      groupsPerRound: 2,
      scoredRounds: 4,
      partialSlots: 4,
      pendingSlots: 3,
      reviewedSlots: 1,
    ),
    DemoContestPlan(
      number: 13,
      name: 'Sawtooth F3J Classic',
      start: DateTime.utc(2027, 5, 8, 15),
      end: DateTime.utc(2027, 5, 9, 22),
      city: 'Boulder',
      state: 'CO',
      disciplineProfileId: core.SystemDisciplineProfiles.f3jId,
      finalState: core.LifecycleState.configuring,
      pilots: 6,
    ),
    // Five rounds, so the class's dropped round (after round 5) shows.
    DemoContestPlan(
      number: 14,
      name: 'Rocky Mountain F3L Classic',
      start: DateTime.utc(2026, 8, 29, 15),
      end: DateTime.utc(2026, 8, 30, 22),
      city: 'Golden',
      state: 'CO',
      disciplineProfileId: core.SystemDisciplineProfiles.f3lId,
      finalState: core.LifecycleState.completed,
      pilots: 8,
      rounds: 5,
      groupsPerRound: 2,
      scoredRounds: 5,
    ),
    DemoContestPlan(
      number: 15,
      name: 'High Plains F5L Sprint',
      start: DateTime.utc(2026, 10, 24, 15),
      end: DateTime.utc(2026, 10, 25, 22),
      city: 'Denver',
      state: 'CO',
      disciplineProfileId: core.SystemDisciplineProfiles.f5lId,
      finalState: core.LifecycleState.running,
      pilots: 10,
      rounds: 6,
      groupsPerRound: 2,
      scoredRounds: 4,
      partialSlots: 4,
      pendingSlots: 3,
      reviewedSlots: 1,
    ),
  ];
}

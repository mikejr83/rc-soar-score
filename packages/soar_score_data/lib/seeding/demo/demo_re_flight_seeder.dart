import 'package:soar_score_core/services/services.dart' as services;
import 'package:soar_score_core/soar_score_core.dart' as core;

import 'demo_contest_plan.dart';
import 'demo_flight.dart';
import 'demo_ids.dart';
import 'demo_re_flight.dart';

/// Awards the re-flights of a demo contest through the re-flight services,
/// flies them through [services.ScoresService] and lets the contest finalize
/// them, as a director's contest does.
class DemoReFlightSeeder {
  DemoReFlightSeeder(
    this._repository, {
    required core.Id actorId,
    required core.MutationMetadata Function() metadata,
  }) : _actorId = actorId,
       _metadata = metadata;

  final core.Repository _repository;
  final core.Id _actorId;
  final core.MutationMetadata Function() _metadata;

  /// Awards and scores every [DemoContestPlan.reFlights] entry of [plan],
  /// then recalculates the results. Run after the regular rounds are scored.
  Future<void> add(DemoContestPlan plan) async {
    if (plan.reFlights.isEmpty) {
      return;
    }
    final contestId = DemoIds.contest(plan.number);
    for (final (index, spec) in plan.reFlights.indexed) {
      final id = DemoIds.reFlight(plan.number, index);
      await _award(plan, spec, id);
      await _fly(plan, contestId, spec, id, index);
    }
    await services.ReFlightService(_repository)
        .finalizeCompleted(contestId, actorId: _actorId, metadata: _metadata());
    await services.ResultsService(_repository).recalculate(contestId);
  }

  Future<void> _award(
    DemoContestPlan plan,
    DemoReFlight spec,
    core.Id id,
  ) async {
    final contestId = DemoIds.contest(plan.number);
    final matrix = await services.MatrixService(_repository).current(contestId);
    final round = matrix.rounds.singleWhere((r) => r.ordinal == spec.round);
    final source = [
      for (final a in matrix.assignments)
        if (a.scheduledRoundId == round.id &&
            a.group == spec.group &&
            a.reFlightId == null)
          a,
    ];
    final claimed = source.take(spec.claimants).toList();
    final reason = spec.reason ?? _reason(spec.type);
    switch (spec.type) {
      case core.ReFlightType.moveToGroup:
        await services.ReFlightService(_repository).moveToGroup(
          contestId,
          id: id,
          sourceAssignmentIds: [for (final a in claimed) a.id],
          targetGroup: spec.targetGroup!,
          reason: reason,
          // The groups of a demo draw are full; the director accepts that.
          allowNotIdeal: true,
          actorId: _actorId,
          metadata: _metadata(),
        );
      case core.ReFlightType.reflyEntireGroup:
        await services.ReFlightService(_repository).reflyGroup(
          contestId,
          id: id,
          roundId: round.id,
          group: spec.group,
          awardedParticipationIds: {
            for (final a in claimed) a.contestParticipationId,
          },
          reason: reason,
          actorId: _actorId,
          metadata: _metadata(),
        );
      case core.ReFlightType.randomDraw:
        await _draw(contestId, round.id, spec, id, claimed, reason);
    }
  }

  Future<void> _draw(
    core.Id contestId,
    core.Id roundId,
    DemoReFlight spec,
    core.Id id,
    List<core.MatrixAssignment> claimed,
    String reason,
  ) async {
    final service = services.ReFlightService(_repository);
    var state = await service.proposeRandomDraw(
      contestId,
      id: id,
      roundId: roundId,
      group: spec.group,
      awardedParticipationIds: {
        for (final a in claimed) a.contestParticipationId,
      },
      reason: reason,
      requestedGroupSize: spec.groupSize,
      seed: 7,
      actorId: _actorId,
      metadata: _metadata(),
    );
    while (state.size < state.requestedSize) {
      final drawn = await service.drawPilot(
        contestId,
        id,
        actorId: _actorId,
        metadata: _metadata(),
      );
      state = await service.recordDrawResponse(
        contestId,
        id,
        drawn.participant.contestParticipationId,
        accepted: true,
        actorId: _actorId,
        metadata: _metadata(),
      );
    }
    await service.finalizeDraw(
      contestId,
      id,
      actorId: _actorId,
      metadata: _metadata(),
    );
  }

  /// Scores the flights of the re-flight, a little differently from the
  /// original flights, so that claimants and the others show the rule.
  Future<void> _fly(
    DemoContestPlan plan,
    core.Id contestId,
    DemoReFlight spec,
    core.Id id,
    int index,
  ) async {
    final matrix = await services.MatrixService(_repository).current(contestId);
    final scores = services.ScoresService(_repository);
    final flights = [
      for (final a in matrix.assignments)
        if (a.reFlightId == id && a.supersededByAssignmentId == null) a,
    ];
    for (final (n, assignment) in flights.indexed) {
      await scores.enterOfficialScore(
        contestId,
        assignment.id,
        clientMutationId: 'demo/${plan.number}/reflight/$index/$n',
        baseScoreRevision: 0,
        components: DemoFlight.of(
          discipline: plan.discipline,
          contest: plan.number,
          round: 20 + spec.round,
          index: n,
        ).components,
        actorId: _actorId,
        metadata: _metadata(),
      );
    }
  }

  String _reason(core.ReFlightType type) => switch (type) {
    core.ReFlightType.moveToGroup => 'Launch line fouled by a tow rope',
    core.ReFlightType.reflyEntireGroup => 'Wind shift during the group',
    core.ReFlightType.randomDraw => 'Mid-air collision in the group',
  };
}

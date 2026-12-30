import 'dart:math';

import '../../enums/discipline_type.dart';
import '../../enums/lifecycle_state.dart';
import '../../enums/role_type.dart';
import '../../enums/score_field_kind.dart';
import '../../enums/score_field_type.dart';
import '../../errors/contest_state_error.dart';
import '../../errors/entity_not_found_error.dart';
import '../../models/contest/contest.dart';
import '../../models/contest/contest_configuration_revision.dart';
import '../../models/discipline/discipline_score_field.dart';
import '../../models/id.dart';
import '../../models/matrix/matrix_assignment.dart';
import '../../models/matrix/matrix_revision.dart';
import '../../models/matrix/round.dart';
import '../../models/participants/contest_participation.dart';
import '../../models/participants/participant_profile.dart';
import '../../models/publication/publication_participant.dart';
import '../../models/publication/publication_projection.dart';
import '../../models/results/participation_standing.dart';
import '../../models/results/team_standing.dart';
import '../../models/shared/shared.dart';
import '../../repositories/repository.dart';
import '../../scoring/profile/scoring_engine_profile.dart';
import '../../scoring/recalculation/recalculation_view.dart';
import '../../scoring/recalculation/round_flight_selection.dart';
import '../../scoring/task/task_catalogues.dart';
import '../../scoring/task/flight_attempt.dart';
import '../../scoring/task/task_definition.dart';
import '../contest_activity.dart';
import '../reflight_claims.dart';
import '../results_service.dart';
import '../round_flight_result.dart';
import '../round_task.dart';
import '../scoring_profile_resolver.dart';
import 'publication_build.dart';
import 'publication_re_flights.dart';

/// Builds the public snapshot of a contest.
///
/// The projection holds no names or other private data: a pilot appears only
/// by an opaque `pilot_key`, and the identifying details go to the
/// [PublicationParticipant] row with that key. A pilot keeps the same key
/// across publishes of one publication.
///
/// The builder reads the stored results and never recalculates. It refuses a
/// contest whose results are stale, so a projection always matches the
/// scores. The builder stores nothing.
class PublicationProjectionBuilder {
  PublicationProjectionBuilder(
    this.repository, {
    ResultsService? results,
    DateTime Function()? clock,
    Id Function()? newId,
    String Function()? newPilotKey,
  }) : _results = results ?? ResultsService(repository),
       _clock = clock ?? DateTime.now,
       _newId = newId ?? Id.create,
       _newPilotKey = newPilotKey ?? _randomKey;

  final Repository repository;
  final ResultsService _results;
  final DateTime Function() _clock;
  final Id Function() _newId;
  final String Function() _newPilotKey;

  /// Builds revision [projectionRevision] of [publicationId] from the
  /// contest's current data.
  ///
  /// Throws an [EntityNotFoundError] when the contest does not exist, and a
  /// [ContestStateError] when the contest has no configuration or finalized
  /// matrix (`nothing_to_publish`), or its results are stale
  /// (`results_stale`).
  ///
  /// [heldBackRounds] are round ordinals whose scores and standings stay out
  /// of the projection (the draw stays), so a publish for another change does
  /// not reveal a round that is not finished yet; `as_of_round` is lowered to
  /// the last round before the first held one.
  ///
  /// [identityContest] is the contest row the projection's identity and
  /// revision are taken from, when they must not follow the live row: the
  /// accepted sync write a pending identity change recovers (#1206).
  Future<PublicationBuild> build({
    required Id contestId,
    required Id publicationId,
    required int projectionRevision,
    required String clientMutationId,
    Id? publishedBy,
    Set<int> heldBackRounds = const {},
    Contest? identityContest,
  }) async {
    final contest =
        identityContest ??
        await repository.contestRepository.findById(contestId);
    if (contest == null) {
      throw EntityNotFoundError(entityType: 'Contest', entityId: contestId);
    }
    final config = await repository.contestConfigurationRevisionRepository
        .latestForContest(contestId);
    final matrix = await _currentMatrix(contestId);
    if (config == null || matrix == null) {
      throw ContestStateError(
        'nothing_to_publish',
        'the contest needs a configuration and a drawn matrix',
      );
    }
    final current = await _results.read(contestId);
    if (current.isStale) {
      throw ContestStateError(
        'results_stale',
        'the results are out of date; recalculate before publishing',
      );
    }
    final profile = await repository.disciplineProfileRepository.findById(
      config.disciplineProfileId,
    );
    if (profile == null) {
      throw EntityNotFoundError(
        entityType: 'DisciplineProfile',
        entityId: config.disciplineProfileId,
      );
    }

    final scoreFields = _publicScoreFields(profile.scoreFields);
    final pilots = await _pilots(contestId, publicationId);
    final keyOf = {for (final p in pilots) p.participation.id: p.key};
    final rounds =
        (await repository.roundRepository.listForContest(contestId))
            .where((round) => round.isCurrent)
            .toList()
          ..sort((a, b) => a.ordinal.compareTo(b.ordinal));
    final teams = await _teams(contestId, keyOf);
    final reFlights = await PublicationReFlights.load(repository, contestId);
    final tasks = await _roundTasks(profile.profile.type, config, rounds);

    final projection = PublicationProjection(
      id: _newId(),
      publicationId: publicationId,
      projectionRevision: projectionRevision,
      contestRevision: contest.revision,
      configRevision: config.revisionNumber,
      matrixRevision: matrix.revisionNumber,
      disciplineType: profile.profile.type,
      disciplineRulesVersion: profile.profile.version,
      calculationVersion: await _calculationVersion(contestId),
      contestIdentity: _identity(
        contest,
        profile.profile.name,
        await ContestActivity(repository).lastActivityAt(contestId),
      ),
      participants: [for (final p in pilots) p.entry(teams.keyByPilot[p.key])],
      teams: teams.entries,
      matrixInfo: await _matrixInfo(rounds, keyOf, reFlights, tasks),
      scores: await _scores(
        contestId,
        [
          for (final round in rounds)
            if (!heldBackRounds.contains(round.ordinal)) round,
        ],
        keyOf,
        scoreFields,
        reFlights,
        tasks,
      ),
      standings: await _standings(
        contestId,
        keyOf,
        teams.keyById,
        heldBackRounds,
      ),
      calculationMetadata: await _metadata(
        contestId,
        _visibleAsOf(current.asOfRound, heldBackRounds),
        scoreFields,
      ),
      publishedAt: _clock(),
      publishedBy: publishedBy,
      clientMutationId: clientMutationId,
    );
    return PublicationBuild(
      projection: projection,
      participants: [
        for (final p in pilots)
          if (p.changed != null) p.changed!,
      ],
    );
  }

  /// The contest details the projection's identity shows, as it stores
  /// them. A change to any of these is a public edit.
  static Map<String, Object?> detailFields(Contest contest) => {
    'name': contest.name,
    'start': formatUtcTimestamp(contest.startDateTime),
    'end': formatUtcTimestamp(contest.endDateTime),
    'timezone': contest.timezone,
    'host': contest.host,
    'city': contest.city,
    'state': contest.state,
    'country': contest.country,
  };

  Map<String, Object?> _identity(
    Contest contest,
    String disciplineName,
    DateTime? lastActivityAt,
  ) => {
    ...detailFields(contest),
    'discipline': disciplineName,
    // What the status is worked out from when the contest is read (#454):
    // the lifecycle state and the last activity at publish time. The status
    // itself is never stored.
    'lifecycle_state': switch (contest.lifecycleState) {
      LifecycleState.created => 'Created',
      LifecycleState.configuring => 'Configuring',
      LifecycleState.ready => 'Ready',
      LifecycleState.running => 'Running',
      LifecycleState.completed => 'Completed',
    },
    'last_activity_at': lastActivityAt == null
        ? null
        : formatUtcTimestamp(lastActivityAt),
  };

  /// The pilots of the contest with their keys. A non-flying role is not
  /// published.
  Future<List<_Pilot>> _pilots(Id contestId, Id publicationId) async {
    final existing = {
      for (final row
          in await repository.publicationParticipantRepository
              .listForPublication(publicationId))
        if (row.sourceParticipationId != null) row.sourceParticipationId!: row,
    };
    final now = _clock();
    final pilots = <_Pilot>[];
    final participations = [
      ...await repository.contestParticipationRepository.listForContest(
        contestId,
      ),
    ]..sort((a, b) => a.id.value.compareTo(b.id.value));
    for (final participation in participations) {
      if (participation.roleType != RoleType.pilot) continue;
      final profile = await repository.participantProfileRepository.findById(
        participation.participantProfileId,
      );
      if (profile == null) continue;
      final row = existing[participation.id];
      final details = _details(profile);
      PublicationParticipant? changed;
      String key;
      if (row == null) {
        key = _newPilotKey();
        changed = PublicationParticipant(
          id: _newId(),
          publicationId: publicationId,
          pilotKey: key,
          sourceParticipationId: participation.id,
          details: details,
          createdAt: now,
          updatedAt: now,
        );
      } else {
        key = row.pilotKey;
        if (!row.isRedacted && _differs(row.details, details)) {
          changed = PublicationParticipant(
            id: row.id,
            publicationId: row.publicationId,
            pilotKey: row.pilotKey,
            sourceParticipationId: row.sourceParticipationId,
            details: details,
            publicProfileId: row.publicProfileId,
            createdAt: row.createdAt,
            updatedAt: now,
          );
        }
      }
      pilots.add(_Pilot(participation, key, changed));
    }
    return pilots;
  }

  bool _differs(Map<String, Object?>? a, Map<String, Object?> b) =>
      a == null ||
      a.length != b.length ||
      b.entries.any((e) => a[e.key] != e.value);

  /// The identifying details the results show. Email, FAI and national
  /// organisation numbers stay private.
  Map<String, Object?> _details(ParticipantProfile profile) => {
    'first_name': profile.firstName,
    'last_name': profile.lastName,
    'club': profile.club,
    'city': profile.city,
    'state': profile.state,
    'country': profile.country,
  };

  Future<_Teams> _teams(Id contestId, Map<Id, String> keyOf) async {
    final memberships = await repository.teamMembershipRepository
        .listForContest(contestId);
    final keyById = <Id, String>{};
    final keyByPilot = <String, String>{};
    final entries = <Object?>[];
    final teams = [...await repository.teamRepository.listForContest(contestId)]
      ..sort((a, b) => a.id.value.compareTo(b.id.value));
    for (final team in teams) {
      final members = [
        for (final m in memberships)
          if (m.teamId == team.id && keyOf[m.contestParticipationId] != null)
            keyOf[m.contestParticipationId]!,
      ]..sort();
      keyById[team.id] = team.id.value;
      for (final member in members) {
        keyByPilot[member] = team.id.value;
      }
      entries.add({
        'team_key': team.id.value,
        'name': team.name,
        'pilots': members,
      });
    }
    return _Teams(entries, keyById, keyByPilot);
  }

  /// The task of each round that has one, for a discipline whose rounds are
  /// flown for tasks.
  Future<_RoundTasks?> _roundTasks(
    DisciplineType discipline,
    ContestConfigurationRevision config,
    List<Round> rounds,
  ) async {
    if (taskDefinitionsFor(discipline).isEmpty) return null;
    final profile = await resolveContestProfile(repository, config);
    if (profile is! ScoringEngineProfile) return null;
    return _RoundTasks(profile, ResultsService.engineOptions(config), {
      for (final round in rounds)
        round.ordinal: ?roundTaskOf(profile, config, round.ordinal),
    });
  }

  /// The draw as the public sees it. Each assignment carries the re-flight
  /// number (#457), what the flight is (`flight_kind`), its `flight_sequence`
  /// in the round, whether the pilot `claimed` the re-flight it belongs to,
  /// and `granted` when it is the flight a claimed re-flight re-flies. Each
  /// round lists its re-flights, whatever their state, in `re_flights`. A
  /// round with a task carries it as `task`.
  Future<Map<String, Object?>> _matrixInfo(
    List<Round> rounds,
    Map<Id, String> keyOf,
    PublicationReFlights reFlights,
    _RoundTasks? tasks,
  ) async => {
    'rounds': [
      for (final round in rounds)
        await _matrixRound(round, keyOf, reFlights, tasks),
    ],
  };

  Future<Map<String, Object?>> _matrixRound(
    Round round,
    Map<Id, String> keyOf,
    PublicationReFlights reFlights,
    _RoundTasks? tasks,
  ) async {
    final live = reFlights.claims.standing(
      await repository.matrixAssignmentRepository.listLiveForRound(round.id),
    );
    final granted = reFlights.claims.excusedSources(live);
    return {
      'round': round.ordinal,
      'group_count': round.groupCount,
      if (tasks?.byRound[round.ordinal] case final task?)
        'task': tasks!.profile.publishedTask(task),
      'group_order': reFlights.groupOrder(round),
      'assignments': [
        for (final a in live)
          if (keyOf[a.contestParticipationId] != null)
            {
              'pilot_key': keyOf[a.contestParticipationId],
              'group': a.group,
              'lane': a.lane,
              're_flight': reFlights.number(a.reFlightId),
              'flight_kind': reFlights.kindOf(a),
              'flight_sequence': a.flightSequence,
              'claimed': reFlights.claims.isClaimed(a),
              'granted': granted.contains(a.id),
            },
      ],
      're_flights': reFlights.listing(round.id, keyOf),
    };
  }

  /// The score fields whose raw values are published: what the scorer enters
  /// or flags, as figures the site can label. A landing is an id into the
  /// landing table (its points are already in the entry), a derived field is
  /// not a raw input, and free text could carry anything.
  List<DisciplineScoreField> _publicScoreFields(
    Iterable<DisciplineScoreField> fields,
  ) => [
    for (final field in fields)
      if (field.fieldKind != ScoreFieldKind.derived &&
          field.fieldType != ScoreFieldType.landing &&
          field.fieldType != ScoreFieldType.string)
        field,
  ];

  /// Each entry carries `raw_components`: the official score's values for the
  /// [fields], by field key, so the site can show flight time and the other
  /// raw inputs. A field the scorer left out is absent.
  ///
  /// A pilot who flew a round more than once has an entry for every flight
  /// (#1085), each with its own `group_score`, normalized in its own group.
  /// `selected` says the flight is the pilot's round score, and `selection`
  /// why it is or is not (`only`, `claimed_re_flight`, `higher_score`,
  /// `replaced_by_claim`, `awaiting_claim`, `lower_score`). `claimed` says
  /// the pilot was awarded the re-flight the entry belongs to. The flight a
  /// claimed re-flight re-flies is `granted`: published, with no score
  /// pieces, even when it was never scored.
  ///
  /// In a round with a task each entry also carries `attempts`, one for each
  /// attempt the task allows.
  Future<List<Object?>> _scores(
    Id contestId,
    List<Round> rounds,
    Map<Id, String> keyOf,
    List<DisciplineScoreField> fields,
    PublicationReFlights reFlights,
    _RoundTasks? tasks,
  ) async {
    final assignmentOfPlaceholder = {
      for (final placeholder
          in await repository.scorePlaceholderRepository.listForContest(
            contestId,
          ))
        placeholder.id: placeholder.assignmentId,
    };
    final claims = reFlights.claims;
    final official = <Id, Map<String, Object?>>{};
    final entries = <Object?>[];
    for (final round in rounds) {
      final task = tasks?.byRound[round.ordinal];
      final live = claims.standing(
        await repository.matrixAssignmentRepository.listLiveForRound(round.id),
      );
      final assignments = {for (final a in live) a.id: a};
      final granted = claims.excusedSources(live);
      final flights = [
        for (final flight in (await _results.round(
          contestId,
          round.ordinal,
        )).flights)
          if (keyOf[flight.participationId] != null) flight,
      ];
      MatrixAssignment? assignmentOf(RoundFlightResult flight) =>
          assignments[assignmentOfPlaceholder[flight
              .result
              .scorePlaceholderId]];
      final scored = {for (final flight in flights) ?assignmentOf(flight)?.id};
      // The newest claimed re-flight a pilot has no score for yet holds the
      // round score back.
      final pending = <Id, int>{};
      for (final a in live) {
        if (scored.contains(a.id) || !claims.isClaimed(a)) continue;
        final seen = pending[a.contestParticipationId] ?? 0;
        if (a.flightSequence > seen) {
          pending[a.contestParticipationId] = a.flightSequence;
        }
      }
      final reasons = _selectionReasons(flights, assignmentOf, pending, claims);
      for (final flight in flights) {
        final assignment = assignmentOf(flight);
        final isGranted = assignment != null && granted.contains(assignment.id);
        final placeholderId = flight.result.scorePlaceholderId;
        final components = official[placeholderId] ??=
            (await repository.officialScoreRepository.currentForPlaceholder(
              placeholderId,
            ))?.components ??
            const {};
        entries.add({
          'round': round.ordinal,
          'group': flight.group,
          're_flight': reFlights.number(assignment?.reFlightId),
          'flight_kind': assignment == null
              ? 'original'
              : reFlights.kindOf(assignment),
          'flight_sequence': assignment?.flightSequence ?? 1,
          'claimed': assignment != null && claims.isClaimed(assignment),
          'granted': isGranted,
          'pilot_key': keyOf[flight.participationId],
          // A granted flight shows no score pieces (#1085).
          'outcome': isGranted ? null : flight.result.outcome.name,
          'raw_points': isGranted ? null : flight.result.rawPoints,
          'landing_points': isGranted ? null : flight.result.landingPoints,
          'penalty_points': isGranted
              ? null
              : flight.result.flightPenaltyPoints,
          'group_score': isGranted ? null : flight.result.groupScore,
          'selected': flight.result.isSelected,
          'selection': reasons[flight.result.scorePlaceholderId],
          'preliminary': flight.result.isPreliminary,
          'raw_components': {
            if (!isGranted)
              for (final field in fields)
                if (components[field.fieldKey] != null)
                  field.fieldKey: components[field.fieldKey],
          },
          if (task != null)
            'attempts': isGranted
                ? const <Object?>[]
                : tasks!.attempts(components, task),
        });
      }
      // A granted flight that was never scored still reads "re-flight
      // granted".
      for (final a in live) {
        if (!granted.contains(a.id) ||
            scored.contains(a.id) ||
            keyOf[a.contestParticipationId] == null) {
          continue;
        }
        entries.add({
          'round': round.ordinal,
          'group': a.group,
          're_flight': reFlights.number(a.reFlightId),
          'flight_kind': reFlights.kindOf(a),
          'flight_sequence': a.flightSequence,
          'claimed': claims.isClaimed(a),
          'granted': true,
          'pilot_key': keyOf[a.contestParticipationId],
          'outcome': null,
          'raw_points': null,
          'landing_points': null,
          'penalty_points': null,
          'group_score': null,
          'selected': false,
          'selection': pending.containsKey(a.contestParticipationId)
              ? 'awaiting_claim'
              : 'replaced_by_claim',
          'preliminary': false,
          'raw_components': <String, Object?>{},
          if (task != null) 'attempts': <Object?>[],
        });
      }
    }
    return entries;
  }

  /// Why each stored flight of a round does or does not count, by score
  /// placeholder: the engine's own rule applied to the stored group scores,
  /// so the reason is never a second opinion. [pending] is, by pilot, the
  /// sequence of the newest claimed re-flight with no score yet, which holds
  /// the round score back.
  ///
  /// When the reasons do not agree with the stored `selected` flags (a
  /// retired pilot's pending claim, say) the flags win and the claim is left
  /// out.
  Map<Id, String> _selectionReasons(
    List<RoundFlightResult> flights,
    MatrixAssignment? Function(RoundFlightResult) assignmentOf,
    Map<Id, int> pending,
    ReflightClaims claims,
  ) {
    final byPilot = <Id, List<RoundFlightResult>>{};
    for (final flight in flights) {
      byPilot.putIfAbsent(flight.participationId, () => []).add(flight);
    }
    final reasons = <Id, String>{};
    for (final MapEntry(key: pilot, value: group) in byPilot.entries) {
      List<FlightSelectionReason> reasonsOf(int? pendingSequence) =>
          selectRoundFlight([
            for (final flight in group)
              FlightCandidate(
                flightSequence: assignmentOf(flight)?.flightSequence ?? 1,
                groupScore: flight.result.groupScore,
                claimed:
                    assignmentOf(flight) != null &&
                    claims.isClaimed(assignmentOf(flight)!),
              ),
          ], pendingClaimSequence: pendingSequence);
      bool agrees(List<FlightSelectionReason> list) => [
        for (var i = 0; i < group.length; i++)
          selectionCounts(list[i]) == group[i].result.isSelected,
      ].every((ok) => ok);

      var list = reasonsOf(pending[pilot]);
      if (!agrees(list)) list = reasonsOf(null);
      for (var i = 0; i < group.length; i++) {
        reasons[group[i].result.scorePlaceholderId] = selectionName(list[i]);
      }
    }
    return reasons;
  }

  Future<Map<String, Object?>> _standings(
    Id contestId,
    Map<Id, String> keyOf,
    Map<Id, String> teamKey,
    Set<int> heldBackRounds,
  ) async {
    final pilotRows = await repository.participationStandingRepository
        .listForContest(contestId);
    final teamRows = await repository.teamStandingRepository.listForContest(
      contestId,
    );
    final rounds = {
      ...pilotRows.map((s) => s.asOfRound),
      ...teamRows.map((s) => s.asOfRound),
    }.where((round) => !_isHeldBack(round, heldBackRounds)).toList()..sort();
    return {
      'rounds': [
        for (final round in rounds)
          {
            'as_of_round': round,
            'pilots': [
              for (final s in pilotRows.where((s) => s.asOfRound == round))
                if (keyOf[s.contestParticipationId] != null)
                  _pilotStanding(s, keyOf[s.contestParticipationId]!),
            ]..sort(_byPlace),
            'teams': [
              for (final s in teamRows.where((s) => s.asOfRound == round))
                if (teamKey[s.teamId] != null)
                  _teamStanding(s, teamKey[s.teamId]!, keyOf),
            ]..sort(_byPlace),
          },
      ],
    };
  }

  /// Cumulative standings from the first held-back round on include that
  /// round's scores, so they stay private too.
  static bool _isHeldBack(int asOfRound, Set<int> heldBackRounds) =>
      heldBackRounds.isNotEmpty &&
      asOfRound >= heldBackRounds.reduce((a, b) => a < b ? a : b);

  /// The `as_of_round` the public site may show: the calculation's, lowered
  /// to the round before the first held-back one.
  static int? _visibleAsOf(int? asOfRound, Set<int> heldBackRounds) {
    if (asOfRound == null || heldBackRounds.isEmpty) return asOfRound;
    final first = heldBackRounds.reduce((a, b) => a < b ? a : b);
    return asOfRound < first ? asOfRound : first - 1;
  }

  static int _byPlace(Map<String, Object?> a, Map<String, Object?> b) =>
      (a['place']! as int).compareTo(b['place']! as int);

  Map<String, Object?> _pilotStanding(ParticipationStanding s, String key) => {
    'pilot_key': key,
    'place': s.place,
    'tied': s.isTied,
    'raw_total': s.rawTotal,
    'dropped_rounds': s.droppedRounds,
    'penalty_total': s.penaltyTotal,
    'overall_score': s.overallScore,
    'preliminary': s.isPreliminary,
  };

  Map<String, Object?> _teamStanding(
    TeamStanding s,
    String key,
    Map<Id, String> keyOf,
  ) => {
    'team_key': key,
    'place': s.place,
    'tied': s.isTied,
    'team_score': s.teamScore,
    'counted_pilots': [
      for (final id in s.countedParticipations)
        if (keyOf[id] != null) keyOf[id],
    ],
    'preliminary': s.isPreliminary,
  };

  Future<String> _calculationVersion(Id contestId) async {
    final standings = await repository.participationStandingRepository
        .listForContest(contestId);
    if (standings.isNotEmpty) return standings.first.calculationVersion;
    final flights = await repository.flightResultRepository.listForContest(
      contestId,
    );
    return flights.isNotEmpty ? flights.first.calculationVersion : 'none';
  }

  Future<Map<String, Object?>> _metadata(
    Id contestId,
    int? asOfRound,
    List<DisciplineScoreField> scoreFields,
  ) async {
    final standings = await repository.participationStandingRepository
        .listForContest(contestId);
    final computedAt = standings.isEmpty
        ? null
        : standings
              .map((s) => s.computedAt)
              .reduce((a, b) => a.isAfter(b) ? a : b);
    return {
      'as_of_round': asOfRound,
      'computed_at': computedAt == null ? null : formatUtcTimestamp(computedAt),
      'score_fields': [
        for (final field in scoreFields)
          {
            'key': field.fieldKey,
            'name': field.name,
            'type': field.toJson()['field_type'],
            'unit': field.unit,
            'precision': field.precision,
          },
      ],
    };
  }

  Future<MatrixRevision?> _currentMatrix(Id contestId) async {
    final finalized = (await repository.matrixRevisionRepository.listForContest(
      contestId,
    )).where((r) => r.isFinalized).toList();
    return finalized.isEmpty ? null : finalized.last;
  }

  static String _randomKey() {
    final random = Random.secure();
    return [
      for (var i = 0; i < 12; i++)
        random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
  }
}

/// The tasks the rounds of a contest are flown for, and what calculates a
/// flight of one.
class _RoundTasks {
  _RoundTasks(this.profile, this.options, this.byRound);

  final ScoringEngineProfile profile;
  final Map<String, Object?> options;

  /// By round ordinal; a round with no task is left out.
  final Map<int, TaskDefinition> byRound;

  /// The attempts of a score of [task], one for each the task allows, in
  /// entry order. What counts of each is the engine's own answer. `entered`
  /// and `counted` are null for an attempt that was not flown.
  List<Object?> attempts(Map<String, Object?> components, TaskDefinition task) {
    final result = profile.calculateFlight(
      components,
      overrides: options,
      task: task,
    );
    // A score holds no gaps, so the flown attempts are the first ones.
    final flown = result is AttemptedFlightResult
        ? result.attempts
        : const <FlightAttempt>[];
    return [
      for (var i = 0; i < task.scoreFields.length; i++)
        {
          'number': i + 1,
          'entered': i < flown.length ? flown[i].enteredTime : null,
          'counted': i < flown.length ? flown[i].countedTime : null,
        },
    ];
  }
}

class _Pilot {
  _Pilot(this.participation, this.key, this.changed);

  final ContestParticipation participation;
  final String key;

  /// The row to save, or null when the stored row is already current.
  final PublicationParticipant? changed;

  Map<String, Object?> entry(String? teamKey) => {
    'pilot_key': key,
    'classification': participation.classification,
    'number': participation.participantNumber,
    'retired_at_round': participation.retiredAtRound,
    'team_key': teamKey,
  };
}

class _Teams {
  _Teams(this.entries, this.keyById, this.keyByPilot);

  final List<Object?> entries;
  final Map<Id, String> keyById;
  final Map<String, String> keyByPilot;
}

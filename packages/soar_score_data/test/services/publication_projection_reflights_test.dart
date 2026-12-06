import 'package:soar_score_core/services/services.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/drawn_contest.dart';
import '../support/fixtures.dart';

void main() => forPostgresOnly(_tests);

/// What the public projection says about re-flights (#1085), built from the
/// real scoring pipeline: both flights of a re-flown round, which one counts
/// and why, who claimed, the claimant's "re-flight granted" flight, and the
/// pending and cancelled re-flights.
///
/// PostgreSQL only, like the rest of the builder tests: publication data is
/// backend-only and an installation never has it.
void _tests(Backend backend) {
  group('PublicationProjectionBuilder re-flights', () {
    late Installation inst;
    late Repository repository;
    late ResultsService results;
    late ReFlightService service;
    late PublicationProjectionBuilder builder;
    late core.Id contestId;
    late core.Id roundId;
    late List<core.MatrixAssignment> originals; // round 1, in group order
    late List<core.MatrixAssignment> groupOne; // the larger group's pilots
    late int sourceGroup; // the larger group
    late int otherGroup;
    final actor = core.Id.create();
    final publicationId = core.Id.create();
    var now = DateTime.utc(2026, 10, 17, 15);
    var mutations = 0;

    setUp(() async {
      inst = await Installation.open(backend, profile: DatabaseProfile.server);
      await SystemDataSeeder(inst.db).seed();
      repository = Repository(inst.db);
      now = DateTime.utc(2026, 10, 17, 15);
      var keys = 0;
      results = ResultsService(repository, clock: () => now);
      service = ReFlightService(repository, clock: () => now);
      builder = PublicationProjectionBuilder(
        repository,
        results: results,
        clock: () => now,
        newPilotKey: () => 'p${keys++}',
      );
      // Seven pilots in two groups: 4 and 3.
      contestId = await drawnContest(
        repository,
        actor,
        pilots: 7,
        groupsPerRound: 2,
      );
      await repository.publicationIdentityRepository.save(
        core.PublicationIdentity(
          id: publicationId,
          contestId: contestId,
          verificationEmail: 'director@example.com',
        ),
      );
      final matrix = await MatrixService(repository).current(contestId);
      final first = matrix.rounds.firstWhere((round) => round.ordinal == 1);
      roundId = first.id;
      originals = [
        for (final a in matrix.assignments)
          if (a.scheduledRoundId == first.id) a,
      ]..sort((a, b) => a.group.compareTo(b.group));
      final sizes = <int, int>{};
      for (final a in originals) {
        sizes.update(a.group, (n) => n + 1, ifAbsent: () => 1);
      }
      sourceGroup = sizes.keys.reduce((a, b) => sizes[a]! >= sizes[b]! ? a : b);
      otherGroup = sizes.keys.firstWhere((g) => g != sourceGroup);
      groupOne = [
        for (final a in originals)
          if (a.group == sourceGroup) a,
      ];
    });

    tearDown(() => inst.close());

    core.MutationMetadata meta() => core.MutationMetadata(
      clientMutationId: 'rfp-${mutations++}',
      authority: core.Authority.director,
      clientTime: now,
      actorId: actor,
    );

    Future<void> enter(core.MatrixAssignment a, int seconds) =>
        ScoresService(repository, clock: () => now).enterOfficialScore(
          contestId,
          a.id,
          clientMutationId: 'entry-${mutations++}',
          baseScoreRevision: 0,
          components: {
            'time_flown': seconds,
            'launch_height': 200,
            'landing': 'points_50',
          },
          actorId: actor,
          metadata: meta(),
        );

    Future<List<core.MatrixAssignment>> flightsOfGroup(
      int group, {
      int sequence = 2,
    }) async => [
      for (final a in (await MatrixService(
        repository,
      ).current(contestId)).assignments)
        if (a.scheduledRoundId == roundId &&
            a.group == group &&
            a.flightSequence == sequence)
          a,
    ];

    Future<core.ReFlight> reflyGroupOne(Set<core.Id> claimants) =>
        service.reflyGroup(
          contestId,
          id: core.Id.create(),
          roundId: roundId,
          group: sourceGroup,
          awardedParticipationIds: claimants,
          reason: 'Interference',
          actorId: actor,
          metadata: meta(),
        );

    var pilotKeys = <core.Id, String>{};

    Future<core.PublicationProjection> publish() async {
      await results.recalculate(contestId);
      final built = await builder.build(
        contestId: contestId,
        publicationId: publicationId,
        projectionRevision: 1,
        clientMutationId: 'm-${mutations++}',
        publishedBy: actor,
      );
      pilotKeys = {
        for (final r in built.participants)
          if (r.sourceParticipationId != null)
            r.sourceParticipationId!: r.pilotKey,
      };
      return built.projection;
    }

    List<Map<String, Object?>> scoresOf(core.PublicationProjection p) => [
      for (final s in p.scores!) s! as Map<String, Object?>,
    ];

    Map<String, Object?> round(core.PublicationProjection p) =>
        ((p.matrixInfo!['rounds']! as List<Object?>).first!
            as Map<String, Object?>);

    /// The round-one entry of [pilot]'s flight number [sequence].
    Map<String, Object?> entry(
      core.PublicationProjection p,
      core.Id participation,
      String keyOf,
      int sequence,
    ) => scoresOf(p).singleWhere(
      (s) =>
          s['round'] == 1 &&
          s['pilot_key'] == keyOf &&
          s['flight_sequence'] == sequence,
    );

    Future<void> scoreOriginals() async {
      const seconds = [500, 540, 580, 520, 560, 570, 510];
      for (var i = 0; i < originals.length; i++) {
        await enter(originals[i], seconds[i]);
      }
    }

    test('a contest with no re-flights carries the new keys with plain '
        'values', () async {
      await scoreOriginals();

      final p = await publish();

      expect(round(p)['re_flights'], isEmpty);
      for (final s in scoresOf(p)) {
        expect(s['flight_kind'], 'original');
        expect(s['flight_sequence'], 1);
        expect(s['claimed'], isFalse);
        expect(s['granted'], isFalse);
        expect(s['selected'], isTrue);
        expect(s['selection'], 'only');
        expect(s['group_score'], isNotNull);
      }
      for (final a in (round(p)['assignments']! as List<Object?>)) {
        expect((a! as Map)['flight_kind'], 'original');
        expect((a as Map)['granted'], isFalse);
      }
    });

    test('a whole-group re-flight publishes both flights of a non-claimant, '
        'the claimant as granted, and says which counts', () async {
      await scoreOriginals();
      final claimant = groupOne[0];
      final improver = groupOne[1]; // 540 then 590: the re-flight is higher
      final keeper = groupOne[2]; // 580 then 500: the original is higher
      final reFlight = await reflyGroupOne({claimant.contestParticipationId});
      final again = await flightsOfGroup(reFlight.flownGroup);
      expect(again, hasLength(groupOne.length));
      for (final a in again) {
        final seconds =
            {
              claimant.contestParticipationId: 560,
              improver.contestParticipationId: 590,
              keeper.contestParticipationId: 500,
            }[a.contestParticipationId] ??
            500;
        await enter(a, seconds);
      }

      final p = await publish();
      final key = pilotKeys;
      final claimantKey = key[claimant.contestParticipationId]!;
      final improverKey = key[improver.contestParticipationId]!;
      final keeperKey = key[keeper.contestParticipationId]!;

      // The claimant's original: published, granted, no score pieces.
      final granted = entry(p, claimant.contestParticipationId, claimantKey, 1);
      expect(granted['granted'], isTrue);
      expect(granted['selected'], isFalse);
      expect(granted['selection'], 'replaced_by_claim');
      for (final k in [
        'outcome',
        'raw_points',
        'landing_points',
        'penalty_points',
        'group_score',
      ]) {
        expect(granted[k], isNull, reason: k);
      }
      expect(granted['raw_components'], isEmpty);

      // The claimant takes the re-flight.
      final claimed = entry(p, claimant.contestParticipationId, claimantKey, 2);
      expect(claimed['flight_kind'], 're_flight');
      expect(claimed['claimed'], isTrue);
      expect(claimed['selected'], isTrue);
      expect(claimed['selection'], 'claimed_re_flight');
      expect(claimed['re_flight'], 1);
      expect(claimed['group_score'], isNotNull);

      // A non-claimant keeps both, and the higher one counts.
      final improvedOriginal = entry(
        p,
        improver.contestParticipationId,
        improverKey,
        1,
      );
      final improvedReflight = entry(
        p,
        improver.contestParticipationId,
        improverKey,
        2,
      );
      expect(improvedOriginal['selected'], isFalse);
      expect(improvedOriginal['selection'], 'lower_score');
      expect(improvedOriginal['group_score'], isNotNull);
      expect(improvedOriginal['re_flight'], isNull);
      expect(improvedReflight['selected'], isTrue);
      expect(improvedReflight['selection'], 'higher_score');
      expect(improvedReflight['claimed'], isFalse);
      expect(improvedReflight['flight_kind'], 're_flight');

      final keptOriginal = entry(
        p,
        keeper.contestParticipationId,
        keeperKey,
        1,
      );
      expect(keptOriginal['selected'], isTrue);
      expect(keptOriginal['selection'], 'higher_score');
      expect(
        entry(p, keeper.contestParticipationId, keeperKey, 2)['selected'],
        isFalse,
      );

      // Exactly one flight counts for each pilot of the round.
      final countedByPilot = <Object?, int>{};
      for (final s in scoresOf(p).where((s) => s['selected'] == true)) {
        countedByPilot.update(s['pilot_key'], (n) => n + 1, ifAbsent: () => 1);
      }
      expect(countedByPilot.values, everyElement(1));
      expect(countedByPilot, hasLength(originals.length));

      // The round lists the re-flight and its claimant.
      final listed =
          (round(p)['re_flights']! as List<Object?>).single!
              as Map<String, Object?>;
      expect(listed['type'], 'refly_entire_group');
      expect(listed['sequence'], 1);
      expect(listed['source_group'], sourceGroup);
      expect(listed['claimants'], [claimantKey]);
      expect(listed['status'], isIn(['ready', 'finalized']));
      expect(listed['group'], isNotNull);

      // The round's group order puts the re-flight group right after the group
      // it re-flies, as the service places it.
      final order = (round(p)['group_order']! as List<Object?>).cast<int>();
      expect(order, contains(listed['group']));
      expect(
        order.indexOf(listed['group']! as int),
        order.indexOf(sourceGroup as int) + 1,
      );

      // The assignments say the same.
      final assignments = [
        for (final a in round(p)['assignments']! as List<Object?>)
          a! as Map<String, Object?>,
      ];
      expect(
        assignments
            .where((a) => a['granted'] == true)
            .map((a) => a['pilot_key']),
        [claimantKey],
      );
      expect(
        assignments
            .where((a) => a['claimed'] == true)
            .map((a) => a['pilot_key']),
        [claimantKey],
      );
    });

    test('an awarded re-flight with no scores yet: the original is granted '
        'and the round score waits', () async {
      await scoreOriginals();
      final claimant = groupOne[0];
      await reflyGroupOne({claimant.contestParticipationId});

      final p = await publish();
      final key = pilotKeys[claimant.contestParticipationId]!;

      final granted = entry(p, claimant.contestParticipationId, key, 1);
      expect(granted['granted'], isTrue);
      expect(granted['selected'], isFalse);
      expect(granted['selection'], 'awaiting_claim');
      expect(granted['group_score'], isNull);
      // The others' originals still count.
      expect(
        scoresOf(p).where((s) => s['pilot_key'] != key),
        everyElement(containsPair('selected', true)),
      );
    });

    test(
      'a claimant whose original was never scored still reads granted',
      () async {
        final claimant = groupOne.first;
        for (final a in originals.where((a) => a.id != claimant.id)) {
          await enter(a, 500 + originals.indexOf(a) * 10);
        }
        await reflyGroupOne({claimant.contestParticipationId});

        final p = await publish();
        final key = pilotKeys[claimant.contestParticipationId]!;

        final granted = entry(p, claimant.contestParticipationId, key, 1);
        expect(granted['granted'], isTrue);
        expect(granted['outcome'], isNull);
        expect(granted['group'], claimant.group);
        expect(granted['raw_components'], isEmpty);
      },
    );

    test('a move to another group: the original is granted, the flown '
        'flight is an ordinary one in its group', () async {
      final claimant = groupOne[0];
      final target = otherGroup;
      // Group 1 flies, then the claimant moves into group 2 before it flies.
      for (final a in groupOne) {
        await enter(a, 500 + groupOne.indexOf(a) * 20);
      }
      await service.moveToGroup(
        contestId,
        id: core.Id.create(),
        sourceAssignmentIds: [claimant.id],
        targetGroup: target,
        reason: 'Interference',
        allowNotIdeal: true,
        actorId: actor,
        metadata: meta(),
      );
      for (final a in originals.where((a) => a.group == target)) {
        await enter(a, 530);
      }
      final moved = (await flightsOfGroup(target)).singleWhere(
        (a) => a.contestParticipationId == claimant.contestParticipationId,
      );
      await enter(moved, 560);

      final p = await publish();
      final key = pilotKeys[claimant.contestParticipationId]!;

      expect(
        entry(p, claimant.contestParticipationId, key, 1)['granted'],
        isTrue,
      );
      final flown = entry(p, claimant.contestParticipationId, key, 2);
      expect(flown['flight_kind'], 'move_to_group');
      expect(flown['claimed'], isTrue);
      expect(flown['selected'], isTrue);
      expect(flown['group'], target);
      expect(flown['re_flight'], isNull, reason: 'no re-flight heading');
      final listed =
          (round(p)['re_flights']! as List<Object?>).single!
              as Map<String, Object?>;
      expect(listed['type'], 'move_to_group');
      expect(listed['claimants'], [key]);
    });

    test(
      'a cancelled re-flight is listed as cancelled and otherwise ignored',
      () async {
        await scoreOriginals();
        final claimant = groupOne[0];
        final reFlight = await reflyGroupOne({claimant.contestParticipationId});
        await service.cancel(
          contestId,
          reFlight.id,
          reason: 'Withdrawn',
          actorId: actor,
          metadata: meta(),
        );

        final p = await publish();

        expect(scoresOf(p), hasLength(originals.length));
        for (final s in scoresOf(p)) {
          expect(s['granted'], isFalse);
          expect(s['selected'], isTrue);
          expect(s['flight_kind'], 'original');
        }
        final listed =
            (round(p)['re_flights']! as List<Object?>).single!
                as Map<String, Object?>;
        expect(listed['status'], 'cancelled');
        expect(listed['group'], isNull);
        // The retained participant rows still say who was awarded it.
        expect(listed['claimants'], [
          pilotKeys[claimant.contestParticipationId],
        ]);
        for (final a in round(p)['assignments']! as List<Object?>) {
          expect((a! as Map)['granted'], isFalse);
          expect((a as Map)['flight_kind'], 'original');
        }
      },
    );

    test('a re-flight of a re-flight: only the last claim counts and every '
        'flight it replaced is granted', () async {
      await scoreOriginals();
      final claimant = groupOne[0];
      final first = await reflyGroupOne({claimant.contestParticipationId});
      for (final a in await flightsOfGroup(first.flownGroup)) {
        await enter(a, 520);
      }
      final secondGroup = (await service.reflyGroup(
        contestId,
        id: core.Id.create(),
        roundId: roundId,
        group: first.flownGroup,
        awardedParticipationIds: {claimant.contestParticipationId},
        reason: 'Interference',
        actorId: actor,
        metadata: meta(),
      )).flownGroup;
      for (final a in await flightsOfGroup(secondGroup, sequence: 3)) {
        await enter(a, 400);
      }

      final p = await publish();
      final key = pilotKeys[claimant.contestParticipationId]!;

      final last = entry(p, claimant.contestParticipationId, key, 3);
      expect(last['selected'], isTrue);
      expect(last['selection'], 'claimed_re_flight');
      for (final sequence in [1, 2]) {
        final replaced = entry(
          p,
          claimant.contestParticipationId,
          key,
          sequence,
        );
        expect(replaced['selected'], isFalse);
        expect(replaced['selection'], 'replaced_by_claim');
        expect(replaced['granted'], isTrue);
        expect(replaced['group_score'], isNull);
      }
      expect(round(p)['re_flights'], hasLength(2));
    });

    test(
      'a forming re-flight is listed as pending, without a group number',
      () async {
        await scoreOriginals();
        final source = originals.first;
        final config = (await repository.contestConfigurationRevisionRepository
            .latestForContest(contestId))!;
        for (final (index, status) in [
          core.ReFlightStatus.proposed,
          core.ReFlightStatus.drawPending,
          core.ReFlightStatus.awaitingResponses,
        ].indexed) {
          await repository.reFlightRepository.save(
            core.ReFlight(
              id: core.Id.create(),
              contestId: contestId,
              creditedRoundId: roundId,
              sourceRoundId: roundId,
              sourceGroup: source.group,
              type: core.ReFlightType.randomDraw,
              sequence: index + 1,
              status: status,
              reason: 'Interference',
              scheduledRoundId: roundId,
              flownGroup: 9,
              configRevisionId: config.id,
              createdBy: actor,
              createdAt: now,
            ),
            metadata: meta(),
          );
        }

        final p = await publish();

        final listed = [
          for (final r in round(p)['re_flights']! as List<Object?>)
            r! as Map<String, Object?>,
        ];
        expect(
          [for (final r in listed) r['status']],
          ['pending', 'pending', 'pending'],
        );
        expect([
          for (final r in listed) r['type'],
        ], everyElement('random_draw'));
        expect([for (final r in listed) r['group']], everyElement(isNull));
        expect([for (final r in listed) r['sequence']], [1, 2, 3]);
      },
    );
  });
}

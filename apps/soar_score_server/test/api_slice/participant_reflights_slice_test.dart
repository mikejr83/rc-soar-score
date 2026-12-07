import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:soar_score_api_handlers/soar_score_api_handlers.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:soar_score_server/handler.dart';
import 'package:test/test.dart';

import 'slice_client.dart';

const _contestId = '019c0000-0000-7000-8000-000000000040';
const _secret = 'a-test-secret-that-is-at-least-32-bytes-long';
const _pilots = 4;

String _profileId(int n) => '019c0000-0000-7000-8000-00000000c1${_two(n)}';
String _participationId(int n) =>
    '019c0000-0000-7000-8000-00000000d2${_two(n)}';
String _two(int n) => n.toString().padLeft(2, '0');

Map<String, Object?> _score(int seconds) => {
  'time_flown': seconds,
  'launch_height': 45,
  'landing': 'points_50',
};

/// What a pilot sees of a re-flight (#1086) over a real database: the card
/// data on the overview, the entry context and submission of the re-flight
/// flight, the two groups' results and the indicators on the overall results.
///
/// Four pilots fly two rounds in two groups. Pilot 1 is the claimant of every
/// re-flight and its group-mate is pilot 2 (found from the draw).
void main() {
  final postgresMissing = PostgresConfig.fromEnvironment() == null;
  for (final backend in SliceBackend.values) {
    group(
      backend.name,
      () => _tests(backend),
      skip: backend == SliceBackend.postgres && postgresMissing
          ? 'no PostgreSQL instance configured (set DATABASE_URL or POSTGRES_PASSWORD)'
          : false,
    );
  }
}

void _tests(SliceBackend backend) {
  late SliceClient api;
  late core.Repository repository;
  late core.InvitationService invitations;
  late core.ReFlightService reFlights;
  late Handler handler;
  late int matrixRevision;
  late List<Map<String, Object?>> rounds;
  late List<Map<String, Object?>> assignments;
  late Map<int, String> tokens;

  var mutation = 0;
  core.MutationMetadata metadata() => core.MutationMetadata(
    clientMutationId: 'reflight-${mutation++}',
    authority: core.Authority.director,
    clientTime: DateTime.utc(2026, 10, 17, 16),
    actorId: api.director,
  );

  Map<String, Object?> slotOf(int round, int pilot) => assignments.singleWhere(
    (a) =>
        a['scheduled_round_id'] == rounds[round - 1]['id'] &&
        a['contest_participation_id'] == _participationId(pilot),
  );

  int groupOf(int round, int pilot) => slotOf(round, pilot)['group']! as int;

  /// The pilot of round [round] who flies with [pilot], not the pilot.
  int mateOf(int round, int pilot) => [
    for (var n = 1; n <= _pilots; n++)
      if (n != pilot && groupOf(round, n) == groupOf(round, pilot)) n,
  ].single;

  /// The director's official score for the pilot's original flight.
  Future<void> official(int round, int pilot, int seconds) => api.expectOk(
    'POST',
    '/contests/$_contestId/assignments/${slotOf(round, pilot)['id']}/scores',
    status: 201,
    body: {
      'client_mutation_id': 'official-$round-$pilot',
      'base_score_revision': 0,
      'components': _score(seconds),
    },
  );

  Future<(int, Map<String, Object?>)> get(int pilot, String path) async {
    final response = await handler(
      Request(
        'GET',
        Uri.parse('http://localhost/api/v1/self-scoring$path'),
        headers: {'authorization': 'Bearer ${tokens[pilot]}'},
      ),
    );
    return (
      response.statusCode,
      jsonDecode(await response.readAsString()) as Map<String, Object?>,
    );
  }

  Future<(int, Map<String, Object?>)> submit(
    int pilot,
    int round,
    int seconds, {
    int? flight,
    String? id,
  }) async {
    final response = await handler(
      Request(
        'POST',
        Uri.parse('http://localhost/api/v1/self-scoring/rounds/$round/scores'),
        body: jsonEncode({
          'client_mutation_id': id ?? 'submit-$pilot-$round-$seconds',
          'matrix_revision': matrixRevision,
          'components': _score(seconds),
          'flight': ?flight,
        }),
        headers: {'authorization': 'Bearer ${tokens[pilot]}'},
      ),
    );
    return (
      response.statusCode,
      jsonDecode(await response.readAsString()) as Map<String, Object?>,
    );
  }

  Future<Map<String, Object?>> roundOf(int pilot, int round) async {
    final (status, overview) = await get(pilot, '/overview');
    expect(status, 200, reason: '$overview');
    return (overview['rounds']! as List)
        .cast<Map<String, Object?>>()
        .singleWhere((r) => r['round'] == round);
  }

  /// Awards pilot 1 a whole-group re-flight of round 1.
  Future<core.ReFlight> reflyGroup() => reFlights.reflyGroup(
    core.Id.parse(_contestId),
    id: core.Id.create(),
    roundId: core.Id.parse(rounds[0]['id']! as String),
    group: groupOf(1, 1),
    awardedParticipationIds: {core.Id.parse(_participationId(1))},
    reason: 'Interference',
    actorId: api.director,
    metadata: metadata(),
  );

  setUp(() async {
    api = await SliceClient.open(backend);
    repository = Repository(api.database);
    invitations = core.InvitationService(
      repository,
      core.InvitationCodec.fromText(_secret),
    );
    reFlights = core.ReFlightService(repository);
    handler = createServerHandler(
      api.database,
      authMiddleware: fixedPrincipal(Principal(accountId: api.director)),
      invitationSecret: _secret,
    );
    await api.expectOk(
      'POST',
      '/contests',
      status: 201,
      body: {
        'id': _contestId,
        'name': 'Spring Open',
        'start_date_time': '2026-10-17T14:00:00.000Z',
        'end_date_time': '2026-10-18T22:00:00.000Z',
        'timezone': 'America/Denver',
      },
    );
    await api.expectOk(
      'POST',
      '/contests/$_contestId/configuration',
      status: 201,
      body: {
        'base_revision_number': 0,
        'discipline_profile_id': core.SystemDisciplineProfiles.f5jId.value,
        'config': {
          'core': <String, Object?>{},
          'discipline': {'working_time': 600},
        },
      },
    );
    for (var n = 1; n <= _pilots; n++) {
      await api.expectOk(
        'POST',
        '/participants',
        status: 201,
        body: {'id': _profileId(n), 'first_name': 'P$n', 'last_name': 'X'},
      );
      await api.expectOk(
        'POST',
        '/contests/$_contestId/participations',
        status: 201,
        body: {
          'id': _participationId(n),
          'participant_profile_id': _profileId(n),
          'role_id': core.SystemRoles.pilotId.value,
        },
      );
    }
    final matrix = await api.expectOk(
      'POST',
      '/contests/$_contestId/matrix/draws',
      status: 201,
      body: {
        'id': '019c0000-0000-7000-8000-000000000503',
        'rounds': 2,
        'groups_per_round': 2,
        'random_seed': 7,
      },
    );
    rounds = (matrix['rounds']! as List).cast<Map<String, Object?>>();
    assignments = (matrix['assignments']! as List).cast<Map<String, Object?>>();
    matrixRevision =
        (await repository.matrixRevisionRepository.latestForContest(
          core.Id.parse(_contestId),
        ))!.revisionNumber;
    await api.expectOk(
      'POST',
      '/contests/$_contestId/actions',
      body: {
        'action': 'openScoring',
        'base_revision': (await api.expectOk(
          'GET',
          '/contests/$_contestId',
        ))['revision'],
      },
    );
    tokens = {};
    for (var n = 1; n <= _pilots; n++) {
      final issued = await invitations.issue(
        contestId: core.Id.parse(_contestId),
        participationId: core.Id.parse(_participationId(n)),
        issuedBy: api.director,
        clientMutationId: 'issue-$n',
      );
      tokens[n] = (await invitations.resolve(issued.credential)).sessionToken;
    }
  });
  tearDown(() => api.close());

  group('a pilot with no re-flight', () {
    test('sees a round exactly as before', () async {
      final round = await roundOf(1, 1);
      expect(round['re_flights'], isEmpty);
      expect(round['replaced_by_re_flight'], false);
      expect(round['round_score'], isNull);
      expect(round['round_score_indicator'], isNull);
      expect(round['round_score_preliminary'], false);
      expect(round['is_next_to_score'], true);
      final (_, entry) = await get(1, '/rounds/1/entry');
      expect(entry['flight'], 1);
      expect(entry['re_flight'], isNull);
    });
  });

  group('whole-group re-flight, pilot 1 claims', () {
    late int mate;

    setUp(() async {
      mate = mateOf(1, 1);
      // Round 1 original flights, entered by the director.
      await official(1, 1, 590);
      await official(1, mate, 500);
      for (var n = 1; n <= _pilots; n++) {
        if (n != 1 && n != mate) await official(1, n, 550);
      }
      await reflyGroup();
    });

    test(
      'the claimant is told the re-flight is granted and flies it next',
      () async {
        final round = await roundOf(1, 1);
        // The original flight stays on the card, replaced by the claim.
        expect(round['state'], 'official');
        expect(round['replaced_by_re_flight'], true);
        expect(round['is_next_to_score'], false);
        final reFlight =
            (round['re_flights']! as List).single as Map<String, Object?>;
        expect(reFlight['type'], 'refly_entire_group');
        expect(reFlight['role'], 'claimant');
        expect(reFlight['source_group'], _letter(groupOf(1, 1)));
        expect(reFlight['number'], 1);
        expect(reFlight['flight_sequence'], 2);
        expect(reFlight['state'], 'not_entered');
        expect(reFlight['is_next_to_score'], true);
        // The re-flight group is a group of its own, after the regular ones.
        expect(reFlight['group'], isNot(_letter(groupOf(1, 1))));
        // Nothing to explain a round score with yet.
        expect(round['round_score'], isNull);

        // Round 2 waits for the re-flight.
        final next = await roundOf(1, 2);
        expect(next['is_next_to_score'], false);
      },
    );

    test(
      'a pilot flying the re-flight group without claiming is selected',
      () async {
        final round = await roundOf(mate, 1);
        expect(round['replaced_by_re_flight'], false);
        final reFlight =
            (round['re_flights']! as List).single as Map<String, Object?>;
        expect(reFlight['role'], 'selected');
        expect(reFlight['source_group'], _letter(groupOf(1, 1)));
        // The better-of rule needs both flights, so the selected pilot has the
        // original flight and the re-flight to score in this order.
        expect(round['is_next_to_score'], false);
        expect(reFlight['is_next_to_score'], true);
      },
    );

    test('a pilot of another group sees nothing of it', () async {
      final other = [
        for (var n = 1; n <= _pilots; n++)
          if (n != 1 && n != mate) n,
      ].first;
      final round = await roundOf(other, 1);
      expect(round['re_flights'], isEmpty);
      expect(round['is_next_to_score'], false);
      expect(round['state'], 'official');
    });

    test('the entry context names the re-flight and defaults to it', () async {
      final (status, entry) = await get(1, '/rounds/1/entry');
      expect(status, 200, reason: '$entry');
      expect(entry['flight'], 2);
      final reFlight = entry['re_flight']! as Map<String, Object?>;
      expect(reFlight['type'], 'refly_entire_group');
      expect(entry['state'], 'not_entered');
      final (_, original) = await get(1, '/rounds/1/entry?flight=1');
      expect(original['flight'], 1);
      expect(original['re_flight'], isNull);
      expect(original['state'], 'official');
      expect(original['group'], _letter(groupOf(1, 1)));
      expect(entry['group'], isNot(original['group']));
      // The re-flight is not scored yet, so no flight counts for the round:
      // the original's own result shows, but not as the round score.
      final originalScore =
          original['submitted_score']! as Map<String, Object?>;
      expect(originalScore['flight_score'], isNotNull);
      expect(originalScore['round_score'], isNull);
      // The flight is part of the address: unknown or malformed ones are not
      // found.
      expect((await get(1, '/rounds/1/entry?flight=9')).$1, 404);
      expect((await get(1, '/rounds/1/entry?flight=x')).$1, 404);
      expect((await get(1, '/rounds/1/entry?flight=2&flight=2')).$1, 404);
    });

    test('the re-flight is scored on its own and the order holds', () async {
      // Round 2 cannot be scored before the re-flight.
      final (early, refusal) = await submit(1, 2, 540, flight: 1);
      expect(early, 409, reason: '$refusal');
      expect(refusal['code'], 'out_of_order');

      final (status, accepted) = await submit(1, 1, 300, flight: 2);
      expect(status, 201, reason: '$accepted');
      expect((accepted['score']! as Map)['state'], 'submitted');
      expect(accepted['next_round'], 2);

      final round = await roundOf(1, 1);
      final reFlight =
          (round['re_flights']! as List).single as Map<String, Object?>;
      expect(reFlight['state'], 'submitted');
      expect(reFlight['entered_by'], 'P1 X');
      expect(reFlight['is_next_to_score'], false);
      // The original keeps its own official score.
      expect(round['state'], 'official');
      // Round 2 opens once the re-flight has its score.
      expect((await roundOf(1, 2))['is_next_to_score'], true);
      // The score is stored once for the re-flight.
      final (again, taken) = await submit(1, 1, 310, flight: 2, id: 'other');
      expect(again, 409);
      expect(taken['code'], 'score_already_submitted');
    });

    test(
      'without a flight a submission is for the flight still owed',
      () async {
        final (status, accepted) = await submit(1, 1, 300);
        expect(status, 201, reason: '$accepted');
        final round = await roundOf(1, 1);
        final reFlight =
            (round['re_flights']! as List).single as Map<String, Object?>;
        expect(reFlight['state'], 'submitted');
      },
    );

    group('once both flights have a score', () {
      setUp(() async {
        // The claimant flies worse than before; its mate flies better.
        expect((await submit(1, 1, 300, flight: 2)).$1, 201);
        expect((await submit(mate, 1, 550, flight: 2)).$1, 201);
      });

      test('the claimant shows the re-flight as its round score', () async {
        final round = await roundOf(1, 1);
        expect(round['round_score_indicator'], 'claimed');
        expect(round['round_score_preliminary'], true);
        // The re-flight counts although it is worse, so the round score is
        // below the 1000 the original got.
        final score = round['round_score']! as num;
        expect(score, lessThan(1000));
        expect(score, greaterThan(0));
      });

      test(
        'the entry context of each flight shows the counting round score',
        () async {
          final (_, original) = await get(1, '/rounds/1/entry?flight=1');
          final (_, reFlight) = await get(1, '/rounds/1/entry?flight=2');
          final round = await roundOf(1, 1);
          for (final entry in [original, reFlight]) {
            expect(
              (entry['submitted_score']! as Map)['round_score'],
              round['round_score'],
            );
          }
          expect(
            (original['submitted_score']! as Map)['flight_score'],
            greaterThan(
              (reFlight['submitted_score']! as Map)['flight_score']! as num,
            ),
          );
        },
      );

      test('the selected pilot keeps the better score and shows it', () async {
        final round = await roundOf(mate, 1);
        expect(round['round_score_indicator'], 'improved');
        expect(round['round_score'], 1000);
        expect(round['round_score_preliminary'], true);
      });

      test('a round without a re-flight carries no round score', () async {
        final round = await roundOf(1, 2);
        expect(round['round_score'], isNull);
        expect(round['round_score_indicator'], isNull);
      });

      test('the original group lists the original flights', () async {
        final (status, group) = await get(
          mate,
          '/rounds/1/group-results?flight=1',
        );
        expect(status, 200, reason: '$group');
        expect(group['flight'], 1);
        expect(group['group'], _letter(groupOf(1, 1)));
        expect(group['re_flight_number'], isNull);
        final rows = (group['rows']! as List).cast<Map<String, Object?>>();
        expect(rows, hasLength(2));
        final claimant = rows.singleWhere((r) => r['pilot_name'] == 'P1 X');
        // The claimant's original reads as granted; the other pilot's original
        // does not count (its re-flight was higher).
        expect(claimant['re_flight_granted'], true);
        expect(claimant['indicator'], 'claimed');
        final mine = rows.singleWhere((r) => r['pilot_name'] == 'P$mate X');
        expect(mine['re_flight_granted'], false);
        expect(mine['counts'], false);
        expect(mine['indicator'], 'improved');
        expect(mine['round_score'], 1000);
        expect(mine['flight_score'], lessThan(1000 + 1));
      });

      test('the re-flight group lists the re-flight flights', () async {
        final (status, group) = await get(
          mate,
          '/rounds/1/group-results?flight=2',
        );
        expect(status, 200, reason: '$group');
        expect(group['flight'], 2);
        expect(group['re_flight_number'], 1);
        expect(group['source_group'], _letter(groupOf(1, 1)));
        final rows = (group['rows']! as List).cast<Map<String, Object?>>();
        expect(rows, hasLength(2));
        final claimant = rows.singleWhere((r) => r['pilot_name'] == 'P1 X');
        expect(claimant['re_flight_granted'], false);
        expect(claimant['counts'], true);
        expect(claimant['time_flown_seconds'], 300);
        final mine = rows.singleWhere((r) => r['pilot_name'] == 'P$mate X');
        expect(mine['counts'], true);
        expect(mine['time_flown_seconds'], 550);
        // The preliminary scores are not official yet.
        expect(group['preliminary'], true);
      });

      test('the default group is the one that counts', () async {
        final (_, claimant) = await get(1, '/rounds/1/group-results');
        expect(claimant['flight'], 2);
        final (_, selected) = await get(mate, '/rounds/1/group-results');
        expect(selected['flight'], 2);
      });

      test('a pilot cannot open a flight they do not have', () async {
        expect((await get(1, '/rounds/1/group-results?flight=3')).$1, 404);
        expect((await get(1, '/rounds/2/group-results?flight=2')).$1, 404);
      });
    });

    test('a cancelled re-flight is ignored', () async {
      final reFlight = (await repository.reFlightRepository.listForContest(
        core.Id.parse(_contestId),
      )).single;
      await reFlights.cancel(
        core.Id.parse(_contestId),
        reFlight.id,
        reason: 'Granted by mistake',
        actorId: api.director,
        metadata: metadata(),
      );
      final round = await roundOf(1, 1);
      expect(round['re_flights'], isEmpty);
      expect(round['replaced_by_re_flight'], false);
      expect(round['is_next_to_score'], false);
      expect((await roundOf(1, 2))['is_next_to_score'], true);
      final (_, entry) = await get(1, '/rounds/1/entry');
      expect(entry['flight'], 1);
      expect(entry['re_flight'], isNull);
      expect((await get(1, '/rounds/1/group-results?flight=2')).$1, 404);
    });
  });

  group('a claim on a flight the pilot scored or not', () {
    late int mate;

    setUp(() async {
      mate = mateOf(1, 1);
      await official(1, mate, 500);
      for (var n = 1; n <= _pilots; n++) {
        if (n != 1 && n != mate) await official(1, n, 550);
      }
    });

    test('a request id reused for another flight is a conflict', () async {
      final (first, accepted) = await submit(1, 1, 300, id: 'reuse');
      expect(first, 201, reason: '$accepted');
      await reflyGroup();

      final (status, refusal) = await submit(1, 1, 300, flight: 2, id: 'reuse');
      expect(status, 409, reason: '$refusal');
      expect(refusal['code'], 'mutation_conflict');
      final reFlight =
          ((await roundOf(1, 1))['re_flights']! as List).single
              as Map<String, Object?>;
      expect(reFlight['state'], 'not_entered');

      // A repeat that names no flight is still answered as before.
      final (again, replay) = await submit(1, 1, 300, id: 'reuse');
      expect(again, 200, reason: '$replay');
      // So is one that names the flight it scored.
      expect((await submit(1, 1, 300, flight: 1, id: 'reuse')).$1, 200);
    });

    test('a request id of the re-flight is not the original\'s', () async {
      await reflyGroup();
      final (first, accepted) = await submit(1, 1, 300, flight: 2, id: 'reuse');
      expect(first, 201, reason: '$accepted');

      final (status, refusal) = await submit(1, 1, 300, flight: 1, id: 'reuse');
      expect(status, 409, reason: '$refusal');
      expect(refusal['code'], 'mutation_conflict');
      // A legacy repeat that names no flight is still answered as before.
      expect((await submit(1, 1, 300, id: 'reuse')).$1, 200);
    });

    test('a flight a claim replaces takes no score', () async {
      await reflyGroup();

      final (status, refusal) = await submit(1, 1, 300, flight: 1);
      expect(status, 409, reason: '$refusal');
      expect(refusal['code'], 'flight_replaced');
      final round = await roundOf(1, 1);
      expect(round['score_revision'], 0);
      expect(round['state'], 'not_entered');

      expect((await submit(1, 1, 310, flight: 2)).$1, 201);
    });
  });

  group('move to group', () {
    test('the claimant is told which group it flies', () async {
      final mate = mateOf(1, 1);
      await official(1, 1, 400);
      await official(1, mate, 500);
      final target = groupOf(1, 1) == 1 ? 2 : 1;
      final move = await reFlights.moveToGroup(
        core.Id.parse(_contestId),
        id: core.Id.create(),
        sourceAssignmentIds: [core.Id.parse(slotOf(1, 1)['id']! as String)],
        targetGroup: target,
        reason: 'Landed in a tree',
        allowNotIdeal: true,
        actorId: api.director,
        metadata: metadata(),
      );
      expect(move.type, core.ReFlightType.moveToGroup);
      final round = await roundOf(1, 1);
      final reFlight =
          (round['re_flights']! as List).single as Map<String, Object?>;
      expect(reFlight['type'], 'move_to_group');
      expect(reFlight['role'], 'claimant');
      // The group it flies is an ordinary group, named as such.
      expect(reFlight['group'], _letter(target));
      expect(reFlight['flight_sequence'], 2);
      expect(round['replaced_by_re_flight'], true);

      // Its group results show the ordinary group, with no re-flight heading.
      final (_, group) = await get(1, '/rounds/1/group-results?flight=2');
      expect(group['group'], _letter(target));
      expect(group['re_flight_number'], isNull);
      expect(group['source_group'], isNull);
    });
  });

  group('random draw still being arranged', () {
    test('the claimant is told, with no group yet', () async {
      await official(1, 1, 400);
      await reFlights.proposeRandomDraw(
        core.Id.parse(_contestId),
        id: core.Id.create(),
        roundId: core.Id.parse(rounds[0]['id']! as String),
        group: groupOf(1, 1),
        awardedParticipationIds: {core.Id.parse(_participationId(1))},
        reason: 'Interference',
        actorId: api.director,
        metadata: metadata(),
      );
      final round = await roundOf(1, 1);
      final reFlight =
          (round['re_flights']! as List).single as Map<String, Object?>;
      expect(reFlight['type'], 'random_draw');
      expect(reFlight['role'], 'claimant');
      expect(reFlight['group'], isNull);
      expect(reFlight['flight_sequence'], isNull);
      expect(reFlight['assignment_id'], isNull);
      expect(reFlight['state'], isNull);
      // There is nothing to enter yet.
      expect(round['is_next_to_score'], false);
      expect(reFlight['is_next_to_score'], false);
    });
  });
}

String _letter(int group) => String.fromCharCode(0x41 + group - 1);

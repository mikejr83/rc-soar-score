import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:soar_score_api_handlers/soar_score_api_handlers.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:soar_score_server/handler.dart';
import 'package:test/test.dart';

import 'slice_client.dart';

const _contestId = '019c0000-0000-7000-8000-000000000035';
const _secret = 'a-test-secret-that-is-at-least-32-bytes-long';

String _profileId(int n) => '019c0000-0000-7000-8000-0000000035${_pad(n)}';
String _participationId(int n) =>
    '019c0000-0000-7000-8000-0000000036${_pad(n)}';
String _pad(int n) => n.toString().padLeft(2, '0');

typedef _Example = ({
  Map<String, Object?> components,
  num raw,
  num group,
  String? zero,
});

/// A class under test with the worked examples of its rules document, one
/// pilot per row. The pilots fly in one group.
class _ResClass {
  const _ResClass(
    this.name,
    this.profileId, {
    required this.targetTime,
    required this.zeroKeys,
    required this.examples,
  });

  final String name;
  final core.Id profileId;
  final int targetTime;
  final Set<String> zeroKeys;
  final List<_Example> examples;
}

final _classes = [
  _ResClass(
    'F3L',
    core.SystemDisciplineProfiles.f3lId,
    targetTime: 360,
    zeroKeys: const {'out_of_bounds', 'overflight_gt_30s'},
    examples: const [
      (
        components: {'time_flown': 355, 'landing': 'points_96'},
        raw: 806,
        group: 993,
        zero: null,
      ),
      (
        components: {'time_flown': 364, 'landing': 'points_100'},
        raw: 812,
        group: 1000,
        zero: null,
      ),
      (
        components: {'time_flown': 360, 'landing': 'points_85'},
        raw: 805,
        group: 991,
        zero: null,
      ),
      (
        components: {'time_flown': 300, 'late_landing': true},
        raw: 600,
        group: 739,
        zero: null,
      ),
      (
        components: {'time_flown': 450, 'landing': 'points_90'},
        raw: 630,
        group: 776,
        zero: null,
      ),
      (
        components: {'out_of_bounds': true},
        raw: 0,
        group: 0,
        zero: 'out_of_bounds',
      ),
    ],
  ),
  _ResClass(
    'F5L',
    core.SystemDisciplineProfiles.f5lId,
    targetTime: 390,
    zeroKeys: const {'out_of_bounds', 'overflight_gt_30s', 'limiter_invalid'},
    examples: const [
      (
        components: {'time_flown': 390, 'landing': 'points_99'},
        raw: 879,
        group: 1000,
        zero: null,
      ),
      (
        components: {'time_flown': 397, 'landing': 'points_91'},
        raw: 857,
        group: 975,
        zero: null,
      ),
      (
        components: {'time_flown': 372, 'landing': 'points_100'},
        raw: 844,
        group: 960,
        zero: null,
      ),
      (
        components: {'limiter_invalid': true},
        raw: 0,
        group: 0,
        zero: 'limiter_invalid',
      ),
    ],
  ),
];

/// F3L and F5L through the deployed handler (#1263): a pilot's score, its
/// correction and review, and the stored results. One real database per test;
/// no socket and no mocks.
void main() {
  final postgresMissing = PostgresConfig.fromEnvironment() == null;
  for (final backend in SliceBackend.values) {
    for (final resClass in _classes) {
      group(
        '${backend.name} ${resClass.name}',
        () => _tests(backend, resClass),
        skip: backend == SliceBackend.postgres && postgresMissing
            ? 'no PostgreSQL instance configured (set DATABASE_URL or POSTGRES_PASSWORD)'
            : false,
      );
    }
  }
}

void _tests(SliceBackend backend, _ResClass resClass) {
  late SliceClient api;
  late core.Repository repository;
  late core.InvitationService service;
  late Handler handler;
  late List<Map<String, Object?>> rounds;
  late List<Map<String, Object?>> assignments;
  late int matrixRevision;
  final examples = resClass.examples;

  /// Opens a contest of two rounds with one group each, a pilot per example.
  Future<void> open({Map<String, Object?> discipline = const {}}) async {
    api = await SliceClient.open(backend);
    repository = Repository(api.database);
    service = core.InvitationService(
      repository,
      core.InvitationCodec.fromText(_secret),
    );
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
        'name': '${resClass.name} Open',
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
        'discipline_profile_id': resClass.profileId.value,
        'config': {
          'core': <String, Object?>{'review_requests_enabled': true},
          'discipline': discipline,
        },
      },
    );
    for (var n = 1; n <= examples.length; n++) {
      await api.expectOk(
        'POST',
        '/participants',
        status: 201,
        body: {
          'id': _profileId(n),
          'first_name': 'P$n',
          'last_name': 'Pilot$n',
        },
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
        'id': '019c0000-0000-7000-8000-000000003501',
        'rounds': 2,
        'groups_per_round': 1,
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
  }

  tearDown(() => api.close());

  Future<String> sessionFor(int n) async {
    final issued = await service.issue(
      contestId: core.Id.parse(_contestId),
      participationId: core.Id.parse(_participationId(n)),
      issuedBy: api.director,
      clientMutationId: 'issue-$n',
    );
    return (await service.resolve(issued.credential)).sessionToken;
  }

  Future<(int, Map<String, Object?>)> call(
    String path,
    int pilot, {
    Object? body,
  }) async {
    final response = await handler(
      Request(
        body == null ? 'GET' : 'POST',
        Uri.parse('http://localhost/api/v1/self-scoring$path'),
        body: body == null ? null : jsonEncode(body),
        headers: {'authorization': 'Bearer ${await sessionFor(pilot)}'},
      ),
    );
    return (
      response.statusCode,
      jsonDecode(await response.readAsString()) as Map<String, Object?>,
    );
  }

  Future<(int, Map<String, Object?>)> submit(
    int pilot,
    Map<String, Object?> components, {
    String mutation = 'm',
  }) => call(
    '/rounds/1/scores',
    pilot,
    body: {
      'client_mutation_id': '$mutation-$pilot',
      'matrix_revision': matrixRevision,
      'components': components,
    },
  );

  String slotOf(int round, int pilot) =>
      assignments.singleWhere(
            (a) =>
                a['scheduled_round_id'] == rounds[round - 1]['id'] &&
                a['contest_participation_id'] == _participationId(pilot),
          )['id']!
          as String;

  Future<Map<String, Object?>> directorEnters(
    int round,
    int pilot,
    Map<String, Object?> components, {
    int base = 0,
  }) => api.expectOk(
    'POST',
    '/contests/$_contestId/assignments/${slotOf(round, pilot)}/scores',
    status: 201,
    body: {
      'client_mutation_id': 'director-$round-$pilot-$base',
      'base_score_revision': base,
      'components': components,
      if (base > 0) 'reason': 'Checked with the timekeeper',
    },
  );

  Future<void> submitExamples() async {
    for (var n = 1; n <= examples.length; n++) {
      final (status, body) = await submit(n, examples[n - 1].components);
      expect(status, 201, reason: 'pilot $n: $body');
    }
  }

  /// The group's rows as pilot 1 sees them, by pilot number.
  Future<Map<int, Map<String, Object?>>> groupRows(int round) async {
    final (status, body) = await call('/rounds/$round/group-results', 1);
    expect(status, 200, reason: '$body');
    final rows = (body['rows']! as List).cast<Map<String, Object?>>();
    return {
      for (var n = 1; n <= examples.length; n++)
        n: rows.singleWhere((r) => r['pilot_name'] == 'P$n Pilot$n'),
    };
  }

  /// The stored results of [round] after a recalculation, by pilot number.
  Future<Map<int, Map<String, Object?>>> storedRound(int round) async {
    await api.expectOk('POST', '/contests/$_contestId/results/recalculation');
    final body = await api.expectOk(
      'GET',
      '/contests/$_contestId/results/rounds/$round',
    );
    final flights = [
      for (final f in (body['flights']! as List).cast<Map>())
        (f['result']! as Map).cast<String, Object?>(),
    ];
    return {
      for (var n = 1; n <= examples.length; n++)
        n: flights.singleWhere(
          (f) => f['contest_participation_id'] == _participationId(n),
        ),
    };
  }

  test('the entry context names the fields and both times', () async {
    await open();
    final (status, context) = await call('/rounds/1/entry', 1);
    expect(status, 200, reason: '$context');
    expect(
      [for (final f in (context['fields']! as List).cast<Map>()) f['key']],
      [
        'time_flown',
        'landing',
        'late_landing',
        'no_landing_bonus',
        ...resClass.zeroKeys,
        'flight_penalty',
      ],
    );
    expect(context['target_time'], resClass.targetTime);
    expect(context['working_time'], 540);
    expect(context['allows_motor_restart'], isFalse);

    final (_, overview) = await call('/overview', 1);
    expect((overview['contest']! as Map)['discipline_type'], resClass.name);
  });

  test('the entry context follows the times of the contest', () async {
    await open(discipline: {'target_time': 300, 'working_time': 480});
    final (_, context) = await call('/rounds/1/entry', 1);
    expect(context['target_time'], 300);
    expect(context['working_time'], 480);

    final (status, body) = await submit(1, {
      'time_flown': 480,
      'landing': 'points_50',
    });
    expect(status, 400, reason: '$body');
  });

  test('a pilot scores the same as the director for the same values', () async {
    await open();
    // Round 1 comes from the pilots, round 2 from the director.
    await submitExamples();
    for (var n = 1; n <= examples.length; n++) {
      await directorEnters(2, n, examples[n - 1].components);
    }
    final mine = await groupRows(1);
    final theirs = await groupRows(2);
    for (var n = 1; n <= examples.length; n++) {
      final example = examples[n - 1];
      expect(mine[n]!['raw_score'], example.raw, reason: 'raw of pilot $n');
      expect(mine[n]!['flight_score'], example.group, reason: 'pilot $n');
      expect(mine[n]!['zero_reason'], example.zero, reason: 'pilot $n');
      expect(mine[n]!['launch_height'], isNull);
      for (final key in [
        'time_flown_seconds',
        'landing',
        'landing_points',
        'raw_score',
        'flight_score',
        'round_score',
        'zero_reason',
      ]) {
        expect(mine[n]![key], theirs[n]![key], reason: '$key of pilot $n');
      }
    }

    // Marked official, the pilots' scores are stored with the same numbers.
    final items = <Map<String, Object?>>[];
    for (var n = 1; n <= examples.length; n++) {
      final slot = (await repository.scorePlaceholderRepository
          .findForAssignment(core.Id.parse(slotOf(1, n))))!;
      items.add({
        'assignment_id': slot.assignmentId.value,
        'source_attempt_id': slot.currentAttemptId!.value,
        'expected_score_revision': slot.scoreRevision,
      });
    }
    await api.expectOk(
      'POST',
      '/contests/$_contestId/rounds/${rounds[0]['id']}/groups/1/scores/official',
      body: {'items': items},
    );
    final first = await storedRound(1);
    final second = await storedRound(2);
    for (var n = 1; n <= examples.length; n++) {
      expect(first[n]!['raw_points'], examples[n - 1].raw);
      expect(first[n]!['group_score'], examples[n - 1].group);
      expect(second[n]!['raw_points'], examples[n - 1].raw);
      expect(second[n]!['group_score'], examples[n - 1].group);
    }
  });

  test('a published contest shows landings and zero reasons', () async {
    await open();
    for (var n = 1; n <= examples.length; n++) {
      await directorEnters(1, n, examples[n - 1].components);
    }
    await directorEnters(2, 1, {'overflight_gt_30s': true});
    final contest = await api.expectOk('GET', '/contests/$_contestId');
    final published = await api.expectOk(
      'POST',
      '/contests/$_contestId/publication',
      status: 201,
      body: {
        'client_mutation_id': 'publish-1',
        'source_contest_revision': contest['revision'],
      },
    );
    final publicationId = published['publication_id']! as String;
    final answer = await api.publicGet('/publications/$publicationId');
    expect(answer.status, 200);
    final projection = answer.body;
    expect(projection['discipline_type'], resClass.name);
    expect((projection['contest']! as Map)['discipline'], resClass.name);

    // The names the public site shows for the flags.
    final fields =
        ((projection['calculation']! as Map)['score_fields']! as List)
            .cast<Map<String, Object?>>();
    final names = {for (final f in fields) f['key']: f['name']};
    expect(names, containsPair('late_landing', 'Late Landing'));
    expect(names, containsPair('no_landing_bonus', 'No Landing Bonus'));
    expect(names, containsPair('out_of_bounds', 'Out of Bounds'));
    expect(names, containsPair('overflight_gt_30s', 'Over 30 Seconds Late'));
    if (resClass.name == 'F5L') {
      expect(names, containsPair('limiter_invalid', 'Launch Limiter Invalid'));
    } else {
      expect(names.keys, isNot(contains('limiter_invalid')));
    }
    expect(names.keys, isNot(contains('launch_height')));
    expect(names.keys, isNot(contains('motor_restart')));

    final pilots = await repository.publicationParticipantRepository
        .listForPublication(core.Id.parse(publicationId));
    final keyOf = {
      for (final p in pilots) p.sourceParticipationId!.value: p.pilotKey,
    };
    final scores = (projection['scores']! as List).cast<Map<String, Object?>>();
    Map<String, Object?> scoreOf(int round, int pilot) => scores.singleWhere(
      (s) =>
          s['round'] == round &&
          s['pilot_key'] == keyOf[_participationId(pilot)],
    );
    for (var n = 1; n <= examples.length; n++) {
      final (:components, :raw, :group, :zero) = examples[n - 1];
      final score = scoreOf(1, n);
      expect(score['raw_points'], raw, reason: 'pilot $n');
      expect(score['group_score'], group, reason: 'pilot $n');
      final landing = components['landing'] as String?;
      expect(
        score['landing_points'],
        // A zero flight has no landing score, a late landing scores 0.
        landing != null
            ? int.parse(landing.split('_').last)
            : (zero == null ? 0 : isNull),
        reason: 'pilot $n',
      );
      final shown = score['raw_components']! as Map<String, Object?>;
      expect(shown.keys, isNot(contains('launch_height')));
      if (zero != null) expect(shown[zero], isTrue, reason: 'pilot $n');
      if (components['late_landing'] == true) {
        expect(shown['late_landing'], isTrue);
      }
    }
    final late = scoreOf(2, 1)['raw_components']! as Map<String, Object?>;
    expect(late['overflight_gt_30s'], isTrue);

    final standings =
        (((projection['standings']! as Map)['rounds']! as List).first
                as Map)['pilots']!
            as List;
    expect(standings, hasLength(examples.length));
  });

  test('a correction recalculates the stored results of the group', () async {
    await open();
    await submitExamples();
    for (var n = 1; n <= examples.length; n++) {
      await directorEnters(1, n, examples[n - 1].components, base: 1);
    }
    // The best flight of the group landed more than 30 seconds late.
    final best = examples.indexWhere((e) => e.group == 1000) + 1;
    final corrected = await directorEnters(1, best, {
      'overflight_gt_30s': true,
    }, base: 2);
    expect((corrected['calculated']! as Map)['zero_reasons'], [
      'overflight_gt_30s',
    ]);

    // The next best flight is the new 1000.
    final expected = switch (resClass.name) {
      'F3L' => [1000, 0, 999, 744, 782, 0],
      _ => [0, 1000, 985, 0],
    };
    final stored = await storedRound(1);
    for (var n = 1; n <= examples.length; n++) {
      expect(stored[n]!['group_score'], expected[n - 1], reason: 'pilot $n');
    }
    final row = (await groupRows(1))[best]!;
    expect(row['state'], 'zero');
    expect(row['zero_reason'], 'overflight_gt_30s');
    expect(row['time_flown_seconds'], isNull);
  });

  test('a time of the working time or more is refused and says why', () async {
    await open();
    for (final (i, time) in [540, 541, 600].indexed) {
      final (status, body) = await submit(1, {
        'time_flown': time,
        'landing': 'points_50',
      }, mutation: 'late-$i');
      expect(status, 400, reason: '$time: $body');
      expect(body['code'], 'validation_failed');
      expect(body['message'], 'Time must be less than the working time.');
      expect(body['field_errors'], [
        {'field': 'time_flown', 'code': 'out_of_range'},
      ]);
    }
    // One second less is accepted, far past the target as it is.
    final (status, body) = await submit(1, {
      'time_flown': 539,
      'landing': 'points_50',
    });
    expect(status, 201, reason: '$body');
    // Counted time 2 * target - 539, two points a second, plus 50.
    expect(
      (body['score']! as Map)['raw_score'],
      2 * (2 * resClass.targetTime - 539) + 50,
    );
  });

  test('conditions that exclude each other are refused', () async {
    await open();
    final zeros = resClass.zeroKeys.toList();
    for (final (i, (components, message)) in [
      ({zeros[0]: true, zeros[1]: true}, 'Select only one zero condition.'),
      (
        {zeros.last: true, 'late_landing': true},
        'Late landing cannot be combined with a zero condition.',
      ),
      (
        {'time_flown': 300, 'late_landing': true, 'no_landing_bonus': true},
        'No landing bonus cannot be combined with a late landing or a zero '
            'condition.',
      ),
    ].indexed) {
      final (status, body) = await submit(1, components, mutation: 'both-$i');
      expect(status, 400, reason: '$body');
      expect(body['message'], message);
    }
  });

  test('a field the class does not have is refused', () async {
    await open();
    for (final (i, key) in [
      'launch_height',
      'motor_restart',
      'overflight_gt_one_min',
      if (resClass.name == 'F3L') 'limiter_invalid',
    ].indexed) {
      final (status, body) = await submit(1, {
        'time_flown': 300,
        'landing': 'points_50',
        key: key == 'launch_height' ? 80 : true,
      }, mutation: 'unknown-$i');
      expect(status, 400, reason: '$key: $body');
      expect(body['field_errors'], [
        {'field': key, 'code': 'not_allowed'},
      ]);
    }
  });

  test('no landing bonus is stored, scored, asked for and shown', () async {
    await open();
    const noBonus = {'time_flown': 355, 'no_landing_bonus': true};
    final (sent, score) = await submit(1, noBonus);
    expect(sent, 201, reason: '$score');

    await submit(2, {'time_flown': 355, 'landing': 'points_50'});
    final (asked, body) = await call(
      '/rounds/1/review',
      2,
      body: {
        'client_mutation_id': 'review-2',
        'base_score_revision': 1,
        'components': noBonus,
      },
    );
    expect(asked, 201, reason: '$body');
    expect((body['review']! as Map)['components'], noBonus);

    final (read, results) = await call('/rounds/1/group-results', 1);
    expect(read, 200, reason: '$results');
    final rows = (results['rows']! as List).cast<Map<String, Object?>>();
    final mine = rows.singleWhere((row) => row['is_you'] == true);
    expect(mine['no_landing_bonus'], isTrue);
    expect(mine['raw_score'], 710);
    expect(rows.where((row) => row['no_landing_bonus'] == true), hasLength(1));
  });

  test('a review request takes every zero condition', () async {
    await open();
    final zeros = resClass.zeroKeys.toList();
    for (final (i, key) in zeros.indexed) {
      final pilot = i + 1;
      await submit(pilot, {'time_flown': 300, 'landing': 'points_50'});
      final (status, body) = await call(
        '/rounds/1/review',
        pilot,
        body: {
          'client_mutation_id': 'review-$pilot',
          'base_score_revision': 1,
          'components': {key: true},
        },
      );
      expect(status, 201, reason: '$key: $body');
      expect((body['review']! as Map)['components'], {key: true});
    }

    // A refused proposal explains itself like a refused score.
    await submit(4, {'time_flown': 300, 'landing': 'points_50'});
    final (status, body) = await call(
      '/rounds/1/review',
      4,
      body: {
        'client_mutation_id': 'review-4',
        'base_score_revision': 1,
        'components': {'time_flown': 540, 'landing': 'points_50'},
      },
    );
    expect(status, 400, reason: '$body');
    expect(body['message'], 'Time must be less than the working time.');
    expect(body['field_errors'], [
      {'field': 'time_flown', 'code': 'out_of_range'},
    ]);
  });
}

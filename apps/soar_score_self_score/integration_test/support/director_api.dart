import 'dart:convert';

import 'package:http/http.dart' as http;

const String _apiBase = String.fromEnvironment('SOAR_SCORE_API_BASE_URL');

/// The F5J discipline profile and the pilot role: system data ids, the same
/// ones the server's own slice tests use.
const _f5jProfileId = '019a3c4a-8f2a-7b1c-9d4e-6f5a3b2c2b01';

/// The other duration profiles the self-scoring form enters.
const f3jProfileId = '019a3c4f-8f2a-7b1c-9d4e-6f5a3b2c1a01';
const alesProfileId = '019a3c4e-8f2a-7b1c-9d4e-6f5a3b2c1d01';
const thermalProfileId = '019a3c4b-8f2a-7b1c-9d4e-6f5a3b2c3c01';
const f3lProfileId = '019a3c50-8f2a-7b1c-9d4e-6f5a3b2c1a01';
const f5lProfileId = '019a3c51-8f2a-7b1c-9d4e-6f5a3b2c1a01';
const f3kProfileId = '019a3c53-8f2a-7b1c-9d4e-6f5a3b2c1a01';
const _pilotRoleId = '019c0000-0000-7000-8000-000000000030';
const _helperRoleId = '019c0000-0000-7000-8000-000000000032';

/// The helper the journey seeds, on the team of the last two pilots.
const helperName = 'Hank Helper';

/// The director's side, called straight on the API of the E2E server (which
/// acts as the Local account for every request), so the journey sets a
/// contest up without driving the contest app.
class DirectorApi {
  DirectorApi([String? base]) : _base = Uri.parse(base ?? _apiBase);

  final Uri _base;
  final http.Client _http = http.Client();

  Uri _uri(String path) => _base.replace(path: '/api/v1$path');

  Future<Map<String, Object?>> call(
    String method,
    String path, {
    Object? body,
    int status = 200,
  }) async {
    final request = http.Request(method, _uri(path))
      ..headers['content-type'] = 'application/json';
    if (body != null) request.body = jsonEncode(body);
    final response = await http.Response.fromStream(await _http.send(request));
    if (response.statusCode != status) {
      throw StateError(
        '$method $path answered ${response.statusCode}, expected $status: '
        '${response.body}',
      );
    }
    return response.body.isEmpty
        ? <String, Object?>{}
        : jsonDecode(response.body) as Map<String, Object?>;
  }
}

/// The contest the journey scores.
class SeededContest {
  SeededContest({
    required this.id,
    required this.links,
    required this.api,
    required this.pilotNames,
    required this.participations,
    required this.rounds,
    required this.assignments,
    required this.helperLink,
  });

  final String id;

  /// The seeded helper's invitation link (the helper is on the team of the
  /// last two pilots).
  final String helperLink;

  /// Invitation link per pilot name.
  final Map<String, String> links;
  final DirectorApi api;
  final List<String> pilotNames;

  /// Participation id per pilot name.
  final Map<String, String> participations;

  /// The draw: rounds (`id`, `ordinal`) and assignments (`id`, `group`,
  /// `scheduled_round_id`, `contest_participation_id`).
  final List<Map<String, Object?>> rounds;
  final List<Map<String, Object?>> assignments;

  Map<String, Object?> _slot(String name, int round) {
    final roundId = rounds.singleWhere((r) => r['ordinal'] == round)['id'];
    return assignments.singleWhere(
      (a) =>
          a['scheduled_round_id'] == roundId &&
          a['contest_participation_id'] == participations[name],
    );
  }

  /// The group [name] flies in during [round].
  int groupOf(String name, int round) => _slot(name, round)['group']! as int;

  /// Other pilots in [name]'s group in [round].
  List<String> groupMates(String name, int round) => [
    for (final other in pilotNames)
      if (other != name && groupOf(other, round) == groupOf(name, round)) other,
  ];

  /// The director's action on the contest (`closeScoring`, `complete`,
  /// `hideResults`, `showResults`).
  Future<void> action(String action) async {
    final contest = await api.call('GET', '/contests/$id');
    await api.call(
      'POST',
      '/contests/$id/actions',
      body: {'action': action, 'base_revision': contest['revision']},
    );
  }

  /// The director enters the official score for [name]'s flight in [round].
  /// [baseRevision] is 1 over a pilot's own submission, 0 for a fresh flight.
  Future<void> scoreAsDirector(
    String name,
    int round, {
    required int timeFlown,
    int launchHeight = 45,
    String landing = 'points_50',
    int baseRevision = 0,
    String mutation = 'director-1',
  }) async {
    await api.call(
      'POST',
      '/contests/$id/assignments/${_slot(name, round)['id']}/scores',
      status: 201,
      body: {
        'client_mutation_id': '$mutation-$name-$round',
        'base_score_revision': baseRevision,
        'components': {
          'time_flown': timeFlown,
          'launch_height': launchHeight,
          'landing': landing,
        },
        'reason': 'E2E director entry',
      },
    );
  }

  /// The director locks ([lock] true) or unlocks the score of [name]'s flight
  /// in [round].
  Future<void> scoreLock(String name, int round, {required bool lock}) async {
    await api.call(
      'POST',
      '/contests/$id/locks',
      body: {
        'action': lock ? 'lock' : 'unlock',
        'scope': 'score',
        'assignment_id': _slot(name, round)['id'],
        'reason': 'E2E ${lock ? 'lock' : 'unlock'}',
      },
    );
  }

  /// The director records a zero for [name]'s flight in [round] with the
  /// score component [flag] (`out_of_bounds`) set and no measurements.
  Future<void> zeroAsDirector(
    String name,
    int round, {
    required String flag,
    required int baseRevision,
    String mutation = 'director-zero',
  }) async {
    await api.call(
      'POST',
      '/contests/$id/assignments/${_slot(name, round)['id']}/scores',
      status: 201,
      body: {
        'client_mutation_id': '$mutation-$name-$round',
        'base_score_revision': baseRevision,
        'components': {flag: true},
        'reason': 'E2E director zero',
      },
    );
  }

  /// The director retires [name] from [round] on (a pilot's first round
  /// without a score).
  Future<void> retire(String name, {required int round}) async {
    final id = participations[name]!;
    final listed = await api.call('GET', '/contests/${this.id}/participations');
    final stored = (listed['participations']! as List)
        .cast<Map<String, Object?>>()
        .singleWhere((p) => p['id'] == id);
    await api.call(
      'PUT',
      '/contests/${this.id}/participations/$id',
      body: {
        'base_revision': stored['revision'],
        'classification': stored['classification'],
        'retired_at_round': round,
      },
    );
  }

  /// The credential in [name]'s link (the last path segment).
  String credentialOf(String name) => Uri.parse(links[name]!).pathSegments.last;

  /// The credential in the helper's link.
  String get helperCredential => Uri.parse(helperLink).pathSegments.last;

  /// Offers the E2E server's seeded pilot account [name]'s profile as an "Is
  /// this you?" match (`state: 'candidate'`), or links it (`'confirmed'`).
  /// The profile gets the pilot account's verified email, as the director
  /// typing the pilot's address would.
  Future<void> linkPilotAccount(String name, {required String state}) async {
    final response = await http.post(
      Uri.parse(
        '${const String.fromEnvironment('SOAR_SCORE_API_BASE_URL')}'
        '/__e2e/pilot-account-link',
      ),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({
        'participation_id': participations[name],
        'state': state,
      }),
    );
    if (response.statusCode != 200) {
      throw StateError(
        'pilot-account-link answered ${response.statusCode}: ${response.body}',
      );
    }
  }

  /// The names of the pilots the seeded pilot account is linked to, read as
  /// the signed-in app would (`GET /account/links`).
  Future<List<String>> linkedPilotNames() async {
    final response = await http.get(
      Uri.parse(
        '${const String.fromEnvironment('SOAR_SCORE_API_BASE_URL')}'
        '/api/v1/account/links',
      ),
      headers: {'authorization': 'Bearer e2e-pilot'},
    );
    if (response.statusCode != 200) {
      throw StateError('account/links answered ${response.statusCode}');
    }
    final links = (jsonDecode(response.body) as Map)['links'] as List;
    return [
      for (final link in links)
        if ((link as Map)['status'] == 'Confirmed')
          link['pilot_name'] as String,
    ];
  }

  /// The seeded pilot account's directory entry as the signed-in app reads it
  /// (`GET /account/directory-entry`), or null when it has none.
  Future<Map<String, Object?>?> pilotDirectoryEntry() async {
    final response = await http.get(
      Uri.parse(
        '${const String.fromEnvironment('SOAR_SCORE_API_BASE_URL')}'
        '/api/v1/account/directory-entry',
      ),
      headers: {'authorization': 'Bearer e2e-pilot'},
    );
    if (response.statusCode != 200) {
      throw StateError('directory-entry answered ${response.statusCode}');
    }
    final entry = (jsonDecode(response.body) as Map)['entry'];
    return entry == null ? null : Map<String, Object?>.from(entry as Map);
  }

  /// Moves the E2E server's invitation clock forward.
  /// The director awards [names] (pilots of [group] in [round]) a re-flight
  /// of the whole group, through the E2E server's hook (there is no REST route
  /// for it).
  Future<void> awardReFlight(
    List<String> names, {
    required int round,
    required int group,
  }) async {
    final response = await http.post(
      Uri.parse(
        '${const String.fromEnvironment('SOAR_SCORE_API_BASE_URL')}'
        '/__e2e/director-reflight',
      ),
      body: jsonEncode({
        'contest_id': id,
        'round': round,
        'group': group,
        'participation_ids': [for (final n in names) participations[n]],
      }),
    );
    if (response.statusCode != 201) {
      throw StateError(
        'director-reflight answered ${response.statusCode}: ${response.body}',
      );
    }
  }

  Future<void> advanceClock(int hours) async {
    final response = await http.post(
      Uri.parse(
        '${const String.fromEnvironment('SOAR_SCORE_API_BASE_URL')}'
        '/__e2e/advance-clock?hours=$hours',
      ),
    );
    if (response.statusCode != 200) {
      throw StateError('advance-clock answered ${response.statusCode}');
    }
  }
}

String _uuid(int n) =>
    '019c0000-0000-7000-8000-${n.toRadixString(16).padLeft(12, '0')}';

/// Creates a contest of [disciplineProfileId] (F5J unless given) with
/// [pilots] pilots, a draw, scoring open, and one invitation per pilot.
/// [idOffset] moves every id the seed makes, so a second contest can be made
/// beside the first.
Future<SeededContest> seedContest({
  String disciplineProfileId = _f5jProfileId,
  Map<String, Object?> discipline = const {'working_time': 600},
  List<String> roundTasks = const [],
  int idOffset = 0,
  String name = 'E2E Self-Scoring Open',
  List<String> pilots = const [
    'Zoe Whitfield',
    'Milo Okafor',
    'Nadia Petrov',
    'Owen Quinn',
  ],
  int rounds = 2,
  int groups = 2,
}) async {
  final api = DirectorApi();
  // A contest under way now: a link expires with the contest's end.
  final start = DateTime.now().toUtc().subtract(const Duration(hours: 2));
  final end = start.add(const Duration(days: 1));
  final contestId = _uuid(idOffset + 0x7000);
  await api.call(
    'POST',
    '/contests',
    status: 201,
    body: {
      'id': contestId,
      'name': name,
      'start_date_time': start.toIso8601String(),
      'end_date_time': end.toIso8601String(),
      'timezone': 'America/Denver',
    },
  );
  await api.call(
    'POST',
    '/contests/$contestId/configuration',
    status: 201,
    body: {
      'base_revision_number': 0,
      'discipline_profile_id': disciplineProfileId,
      'config': {
        // Two pilots count per team (#1123).
        'core': <String, Object?>{
          'teams_enabled': true,
          'team_pilot_count': 2,
          // F3K: the task of each round, from the first.
          if (roundTasks.isNotEmpty)
            'round_tasks': [
              for (final (i, task) in roundTasks.indexed)
                {'round': i + 1, 'task': task},
            ],
        },
        'discipline': discipline,
      },
    },
  );
  final participations = <String, String>{};
  for (var i = 0; i < pilots.length; i++) {
    final parts = pilots[i].split(' ');
    final profileId = _uuid(idOffset + 0x7100 + i);
    final participationId = _uuid(idOffset + 0x7200 + i);
    await api.call(
      'POST',
      '/participants',
      status: 201,
      body: {
        'id': profileId,
        'first_name': parts.first,
        'last_name': parts.skip(1).join(' '),
      },
    );
    await api.call(
      'POST',
      '/contests/$contestId/participations',
      status: 201,
      body: {
        'id': participationId,
        'participant_profile_id': profileId,
        'role_id': _pilotRoleId,
      },
    );
    participations[pilots[i]] = participationId;
  }
  // Teams of two, in seeding order: the first two pilots are team A.
  for (var t = 0; t * 2 < pilots.length; t++) {
    final teamId = _uuid(idOffset + 0x7400 + t);
    await api.call(
      'POST',
      '/contests/$contestId/teams',
      status: 201,
      body: {'id': teamId, 'name': 'Team ${String.fromCharCode(65 + t)}'},
    );
    for (var m = t * 2; m < t * 2 + 2 && m < pilots.length; m++) {
      await api.call(
        'POST',
        '/contests/$contestId/team-memberships',
        status: 201,
        body: {
          'id': _uuid(idOffset + 0x7500 + m),
          'team_id': teamId,
          'contest_participation_id': participations[pilots[m]],
        },
      );
    }
  }
  final draw = await api.call(
    'POST',
    '/contests/$contestId/matrix/draws',
    status: 201,
    body: {
      'id': _uuid(idOffset + 0x7300),
      'rounds': rounds,
      'groups_per_round': groups,
      'random_seed': 7,
    },
  );
  // A helper on the last team, added after the draw so the draw is the
  // pilots' alone.
  final helperProfileId = _uuid(idOffset + 0x7150);
  final helperParticipationId = _uuid(idOffset + 0x7250);
  await api.call(
    'POST',
    '/participants',
    status: 201,
    body: {'id': helperProfileId, 'first_name': 'Hank', 'last_name': 'Helper'},
  );
  await api.call(
    'POST',
    '/contests/$contestId/participations',
    status: 201,
    body: {
      'id': helperParticipationId,
      'participant_profile_id': helperProfileId,
      'role_id': _helperRoleId,
    },
  );
  await api.call(
    'POST',
    '/contests/$contestId/team-memberships',
    status: 201,
    body: {
      'id': _uuid(idOffset + 0x7550),
      'team_id': _uuid(idOffset + 0x7400 + (pilots.length - 1) ~/ 2),
      'contest_participation_id': helperParticipationId,
    },
  );
  final contest = await api.call('GET', '/contests/$contestId');
  await api.call(
    'POST',
    '/contests/$contestId/actions',
    body: {'action': 'openScoring', 'base_revision': contest['revision']},
  );
  final issued = await api.call(
    'POST',
    '/contests/$contestId/invitations',
    body: {
      'request_id': 'e2e-invitations-1',
      'participation_ids': participations.values.toList(),
    },
  );
  final helperIssued = await api.call(
    'POST',
    '/contests/$contestId/invitations',
    body: {
      'request_id': 'e2e-invitations-helper-1',
      'participation_ids': [helperParticipationId],
    },
  );
  final byParticipation = {
    for (final i in issued['invitations']! as List)
      (i as Map)['participation_id'] as String: i['link'] as String,
  };
  return SeededContest(
    id: contestId,
    api: api,
    pilotNames: pilots,
    participations: participations,
    rounds: (draw['rounds']! as List).cast<Map<String, Object?>>(),
    assignments: (draw['assignments']! as List).cast<Map<String, Object?>>(),
    helperLink:
        ((helperIssued['invitations']! as List).single as Map)['link']
            as String,
    links: {
      for (final e in participations.entries) e.key: byParticipation[e.value]!,
    },
  );
}

import 'package:soar_score_api_handlers/soar_score_api_handlers.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import 'slice_client.dart';

const _contestId = '019c0000-0000-7000-8000-000000000051';

String _two(int n) => n.toString().padLeft(2, '0');
String _profileId(int n) => '019c0000-0000-7000-8000-00000000a5${_two(n)}';
String _participationId(int n) =>
    '019c0000-0000-7000-8000-00000000b5${_two(n)}';

const _score = {'time_flown': 540, 'launch_height': 45, 'landing': 'points_50'};

/// Locking a score, group or round and the authorised correction of a locked
/// score (ticket 151), over a real database.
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
  late List<Map<String, Object?>> rounds;
  late List<Map<String, Object?>> assignments;

  setUp(() async {
    api = await SliceClient.open(backend);
    repository = Repository(api.database);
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
    for (var n = 1; n <= 4; n++) {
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
        'id': '019c0000-0000-7000-8000-000000000552',
        'rounds': 2,
        'groups_per_round': 2,
        'random_seed': 7,
      },
    );
    rounds = (matrix['rounds']! as List).cast<Map<String, Object?>>();
    assignments = (matrix['assignments']! as List).cast<Map<String, Object?>>();
  });

  tearDown(() => api.close());

  Future<void> contestAction(String action) async {
    final contest = await api.expectOk('GET', '/contests/$_contestId');
    await api.expectOk(
      'POST',
      '/contests/$_contestId/actions',
      body: {'action': action, 'base_revision': contest['revision']},
    );
  }

  Map<String, Object?> slot(int round, int index) =>
      (assignments
          .where((a) => a['scheduled_round_id'] == rounds[round - 1]['id'])
          .toList()
        ..sort(
          (a, b) => (a['group']! as int).compareTo(b['group']! as int),
        ))[index];

  String idOf(Map<String, Object?> assignment) => assignment['id']! as String;

  Future<SliceResponse> lock(Map<String, Object?> body) =>
      api.send('POST', '/contests/$_contestId/locks', body: body);

  Future<SliceResponse> enter(
    Map<String, Object?> assignment, {
    int base = 0,
    String? reason,
    bool correct = false,
    String mutation = 'm',
  }) => api.send(
    'POST',
    '/contests/$_contestId/assignments/${idOf(assignment)}/scores',
    body: {
      'client_mutation_id': mutation,
      'base_score_revision': base,
      'components': _score,
      'reason': ?reason,
      if (correct) 'correct_locked': true,
    },
  );

  String? code(SliceResponse r) =>
      (r.body['error'] as Map?)?['code'] as String?;

  Future<core.ScorePlaceholder> placeholder(Map<String, Object?> a) async =>
      (await repository.scorePlaceholderRepository.findForAssignment(
        core.Id.parse(idOf(a)),
      ))!;

  /// The lock and unlock events, not the contest's own transitions.
  Future<List<core.AuditEvent>> audits() async =>
      (await repository.auditEventRepository.listForContest(
        core.Id.parse(_contestId),
        action: core.AuditAction.stateTransition,
      )).where((e) => e.entityType != 'Contest').toList();

  group('a score lock', () {
    setUp(() => contestAction('openScoring'));

    test('refuses entry, and unlocking lets entry through', () async {
      final target = slot(1, 0);
      final locked = await lock({
        'action': 'lock',
        'scope': 'score',
        'assignment_id': idOf(target),
        'reason': 'protest filed',
      });
      expect(locked.status, 200, reason: '${locked.body}');
      expect(locked.body['changed'], isTrue);
      expect(locked.body['scores'], 1);
      expect((await placeholder(target)).isLocked, isTrue);

      final refused = await enter(target);
      expect(refused.status, 409);
      expect(code(refused), 'score_locked');
      // Other slots are untouched.
      expect((await enter(slot(1, 1), mutation: 'other')).status, 201);

      final again = await lock({
        'action': 'lock',
        'scope': 'score',
        'assignment_id': idOf(target),
      });
      expect(again.body['changed'], isFalse);

      final unlocked = await lock({
        'action': 'unlock',
        'scope': 'score',
        'assignment_id': idOf(target),
        'reason': 'resolved',
      });
      expect(unlocked.body['changed'], isTrue);
      expect((await placeholder(target)).isLocked, isFalse);
      expect((await enter(target, mutation: 'again')).status, 201);

      final events = (await audits()).map((e) => e.reason!).toList();
      expect(events, hasLength(2), reason: 'a repeat is not audited');
      expect(events.where((e) => e.startsWith('lock: ')), hasLength(1));
      expect(events.where((e) => e.startsWith('unlock: ')), hasLength(1));
      expect(events.join('|'), contains('protest filed'));
      expect(events.join('|'), contains('resolved'));
    });

    test('the scores read carries the lock state', () async {
      final target = slot(1, 0);
      await lock({
        'action': 'lock',
        'scope': 'score',
        'assignment_id': idOf(target),
      });
      await lock({
        'action': 'lock',
        'scope': 'group',
        'round_id': rounds[1]['id'],
        'group': 2,
      });
      await lock({
        'action': 'lock',
        'scope': 'round',
        'round_id': rounds[0]['id'],
      });
      final read = await api.expectOk('GET', '/contests/$_contestId/scores');
      final progress = (read['rounds']! as List).cast<Map<String, Object?>>();
      expect(progress[0]['locked'], isTrue);
      expect(progress[0]['locked_groups'], isEmpty);
      expect(progress[1]['locked'], isFalse);
      expect(progress[1]['locked_groups'], [2]);
      final slots = (read['scores']! as List).cast<Map<String, Object?>>();
      final row = slots.singleWhere(
        (s) => (s['placeholder']! as Map)['assignment_id'] == idOf(target),
      );
      expect((row['placeholder']! as Map)['locked_at'], isNotNull);
    });

    test('a stale expected revision is refused', () async {
      final target = slot(1, 0);
      final response = await lock({
        'action': 'lock',
        'scope': 'score',
        'assignment_id': idOf(target),
        'expected_revision': (await placeholder(target)).revision + 5,
      });
      expect(response.status, 409);
      expect(code(response), 'stale_revision');
      expect((await placeholder(target)).isLocked, isFalse);
    });
  });

  group('a group or round lock', () {
    setUp(() => contestAction('openScoring'));

    test('the dry run names the scope and stores nothing', () async {
      final preview = await lock({
        'action': 'lock',
        'scope': 'round',
        'round_id': rounds[0]['id'],
        'dry_run': true,
      });
      expect(preview.status, 200, reason: '${preview.body}');
      expect(preview.body['groups'], 2);
      expect(preview.body['scores'], 4);
      expect(preview.body['changed'], isTrue);
      expect(preview.body['dry_run'], isTrue);
      expect(await audits(), isEmpty);
      expect((await enter(slot(1, 0))).status, 201);
    });

    test('a locked group blocks its scores only', () async {
      final inside = slot(1, 0);
      final result = await lock({
        'action': 'lock',
        'scope': 'group',
        'round_id': rounds[0]['id'],
        'group': inside['group'],
      });
      expect(result.status, 200, reason: '${result.body}');
      expect(result.body['groups'], 1);
      expect(code(await enter(inside)), 'group_locked');
      final outside = assignments.firstWhere(
        (a) =>
            a['scheduled_round_id'] == rounds[0]['id'] &&
            a['group'] != inside['group'],
      );
      expect((await enter(outside, mutation: 'out')).status, 201);
    });

    test('a locked round blocks every group in it', () async {
      final result = await lock({
        'action': 'lock',
        'scope': 'round',
        'round_id': rounds[0]['id'],
        'reason': 'round closed',
      });
      expect(result.body['groups'], 2);
      expect(result.body['scores'], 4);
      expect(code(await enter(slot(1, 0))), 'round_locked');
      expect(code(await enter(slot(1, 3), mutation: 'b')), 'round_locked');
      expect((await enter(slot(2, 0), mutation: 'r2')).status, 201);

      await lock({
        'action': 'unlock',
        'scope': 'round',
        'round_id': rounds[0]['id'],
      });
      expect((await enter(slot(1, 0), mutation: 'c')).status, 201);
    });

    test('a round that is no longer current is refused', () async {
      final response = await lock({
        'action': 'lock',
        'scope': 'round',
        'round_id': '019c0000-0000-7000-8000-0000000009ff',
      });
      expect(response.status, 404);
    });
  });

  group('the contest administration lock', () {
    test('refuses lock changes until it is unlocked', () async {
      await contestAction('openScoring');
      await contestAction('lock');
      final response = await lock({
        'action': 'lock',
        'scope': 'round',
        'round_id': rounds[0]['id'],
      });
      expect(response.status, 409);
      expect(code(response), 'contest_locked');
    });
  });

  group('an authorised correction', () {
    setUp(() => contestAction('openScoring'));

    test('goes through a lock, keeps it and is audited', () async {
      final target = slot(1, 0);
      expect((await enter(target)).status, 201);
      await lock({
        'action': 'lock',
        'scope': 'score',
        'assignment_id': idOf(target),
      });
      await lock({
        'action': 'lock',
        'scope': 'round',
        'round_id': rounds[0]['id'],
      });

      expect(code(await enter(target, base: 1, mutation: 'x')), 'round_locked');
      final noReason = await enter(
        target,
        base: 1,
        correct: true,
        mutation: 'y',
      );
      expect(noReason.status, 400);

      final corrected = await enter(
        target,
        base: 1,
        correct: true,
        reason: 'stopwatch error',
        mutation: 'z',
      );
      expect(corrected.status, 201, reason: '${corrected.body}');
      final stored = await placeholder(target);
      expect(stored.scoreRevision, 2);
      expect(stored.isLocked, isTrue);
      final official = (await repository.officialScoreRepository
          .currentForPlaceholder(stored.id))!;
      expect(
        official.reason,
        '${core.ScoresService.lockedCorrectionPrefix}stopwatch error',
      );
      final scoreAudit = await repository.auditEventRepository.listForContest(
        core.Id.parse(_contestId),
        action: core.AuditAction.scoreAttempt,
      );
      expect(scoreAudit.last.reason, contains('stopwatch error'));
    });

    test('works in a completed contest', () async {
      final target = slot(1, 0);
      expect((await enter(target)).status, 201);
      await contestAction('complete');
      expect(
        code(await enter(target, base: 1, mutation: 'x')),
        'scoring_not_available',
      );
      final corrected = await enter(
        target,
        base: 1,
        correct: true,
        reason: 'late protest',
        mutation: 'y',
      );
      expect(corrected.status, 201, reason: '${corrected.body}');
    });
  });
}

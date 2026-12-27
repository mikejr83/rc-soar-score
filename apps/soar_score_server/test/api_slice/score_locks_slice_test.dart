import 'dart:convert';

import 'package:shelf/shelf.dart';
import 'package:soar_score_api_handlers/soar_score_api_handlers.dart';
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:soar_score_server/handler.dart';
import 'package:test/test.dart';

import 'gated_repository.dart';
import 'slice_client.dart';

const _contestId = '019c0000-0000-7000-8000-000000000051';

String _two(int n) => n.toString().padLeft(2, '0');
String _profileId(int n) => '019c0000-0000-7000-8000-00000000a5${_two(n)}';
String _participationId(int n) =>
    '019c0000-0000-7000-8000-00000000b5${_two(n)}';

const _secret = 'a-test-secret-that-is-at-least-32-bytes-long';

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
  late GatedRepository repository;
  late List<Map<String, Object?>> rounds;
  late List<Map<String, Object?>> assignments;
  late Handler handler;
  late int matrixRevision;
  final tokens = <int, String>{};

  Future<void> contestAction(String action) async {
    final contest = await api.expectOk('GET', '/contests/$_contestId');
    await api.expectOk(
      'POST',
      '/contests/$_contestId/actions',
      body: {'action': action, 'base_revision': contest['revision']},
    );
  }

  Future<void> open({String? policy, String? mode}) async {
    api = await SliceClient.open(backend);
    repository = GatedRepository(api.database);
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
          'core': <String, Object?>{
            'scores_become_official': ?policy,
            'public_update_mode': ?mode,
          },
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
    matrixRevision =
        (await repository.matrixRevisionRepository.latestForContest(
          core.Id.parse(_contestId),
        ))!.revisionNumber;
    handler = createServerHandler(
      api.database,
      authMiddleware: fixedPrincipal(Principal(accountId: api.director)),
      invitationSecret: _secret,
      repository: repository,
    );
    api.useHandler(handler);
    final invitations = core.InvitationService(
      repository,
      core.InvitationCodec.fromText(_secret),
    );
    await contestAction('openScoring');
    for (var n = 1; n <= 4; n++) {
      final issued = await invitations.issue(
        contestId: core.Id.parse(_contestId),
        participationId: core.Id.parse(_participationId(n)),
        issuedBy: api.director,
        clientMutationId: 'issue-$n',
      );
      tokens[n] = (await invitations.resolve(issued.credential)).sessionToken;
    }
  }

  tearDown(() => api.close());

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
    Map<String, Object?> components = _score,
  }) => api.send(
    'POST',
    '/contests/$_contestId/assignments/${idOf(assignment)}/scores',
    body: {
      'client_mutation_id': mutation,
      'base_score_revision': base,
      'components': components,
      'reason': ?reason,
      if (correct) 'correct_locked': true,
    },
  );

  String? code(SliceResponse r) =>
      (r.body['error'] as Map?)?['code'] as String?;

  /// The pilot who flies [assignment] submits it in self-scoring.
  Future<SliceResponse> pilotSubmits(Map<String, Object?> assignment) async {
    final pilot = [1, 2, 3, 4].singleWhere(
      (n) => _participationId(n) == assignment['contest_participation_id'],
    );
    final round =
        rounds.indexWhere((r) => r['id'] == assignment['scheduled_round_id']) +
        1;
    final response = await handler(
      Request(
        'POST',
        Uri.parse('http://localhost/api/v1/self-scoring/rounds/$round/scores'),
        body: jsonEncode({
          'client_mutation_id': 'pilot-$pilot-$round',
          'matrix_revision': matrixRevision,
          'components': _score,
        }),
        headers: {'authorization': 'Bearer ${tokens[pilot]}'},
      ),
    );
    return SliceResponse(
      response.statusCode,
      jsonDecode(await response.readAsString()) as Map<String, Object?>,
    );
  }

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
    setUp(open);

    test('refuses the pilot, and unlocking lets the pilot through', () async {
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

      final refused = await pilotSubmits(target);
      expect(refused.status, 409);
      expect(code(refused), 'score_locked');
      // Other slots are untouched.
      expect((await pilotSubmits(slot(1, 1))).status, 201);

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
      expect((await pilotSubmits(target)).status, 201);

      // The contest's activity list reads a `lock:` or `unlock:` reason as a
      // contest action: these must not be mistaken for one.
      for (final event in await audits()) {
        expect(core.ContestTransitionAudit.actionOf(event), isNull);
      }
      final events = (await audits()).map((e) => e.reason!).toList();
      expect(events, hasLength(2), reason: 'a repeat is not audited');
      expect(events.where((e) => e.startsWith('lock score: ')), hasLength(1));
      expect(events.where((e) => e.startsWith('unlock score: ')), hasLength(1));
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
    setUp(open);

    var mutations = 0;
    core.MutationMetadata reFlightMetadata() => core.MutationMetadata(
      clientMutationId: 're-flight-${mutations++}',
      authority: core.Authority.director,
      clientTime: DateTime.utc(2026, 10, 17, 16),
      actorId: api.director,
    );

    /// Scores a mate in the first group of round 1 and awards the other pilot
    /// a whole-group re-flight of it; answers the re-flight.
    Future<core.ReFlight> awardReFlight() async {
      final first = slot(1, 0);
      final mate = assignments.firstWhere(
        (a) =>
            a['scheduled_round_id'] == rounds[0]['id'] &&
            a['group'] == first['group'] &&
            a['id'] != first['id'],
      );
      expect((await enter(mate, mutation: 'mate')).status, 201);
      return core.ReFlightService(repository).reflyGroup(
        core.Id.parse(_contestId),
        id: core.Id.create(),
        roundId: core.Id.parse(rounds[0]['id']! as String),
        group: first['group']! as int,
        awardedParticipationIds: {
          core.Id.parse(first['contest_participation_id']! as String),
        },
        reason: 'Interference',
        actorId: api.director,
        metadata: reFlightMetadata(),
      );
    }

    Future<void> cancelReFlight(core.ReFlight reFlight) =>
        core.ReFlightService(repository).cancel(
          core.Id.parse(_contestId),
          reFlight.id,
          reason: 'Awarded by mistake',
          actorId: api.director,
          metadata: reFlightMetadata(),
        );

    test('a cancelled re-flight group is not counted or locked', () async {
      Future<SliceResponse> previewRound() => lock({
        'action': 'lock',
        'scope': 'round',
        'round_id': rounds[0]['id'],
        'dry_run': true,
      });
      final before = await previewRound();
      final reFlight = await awardReFlight();
      final during = await previewRound();
      expect(during.body['groups'], (before.body['groups'] as int) + 1);

      await cancelReFlight(reFlight);
      final after = await previewRound();
      expect(after.body['groups'], before.body['groups']);
      expect(after.body['scores'], before.body['scores']);
      // Same groups and slots as before the re-flight, so the same coverage.
      expect(after.body['coverage'], before.body['coverage']);
    });

    test(
      'a group dialog opened before the cancel cannot lock the group',
      () async {
        final reFlight = await awardReFlight();
        final reGroup = reFlight.flownGroup;
        final request = {
          'action': 'lock',
          'scope': 'group',
          'round_id': rounds[0]['id'],
          'group': reGroup,
        };
        expect((await lock({...request, 'dry_run': true})).status, 200);

        await cancelReFlight(reFlight);
        expect((await lock({...request, 'dry_run': true})).status, 404);
        expect((await lock(request)).status, 404);
        final stored = (await repository.roundGroupRepository.listForRound(
          core.Id.parse(rounds[0]['id']! as String),
        )).singleWhere((g) => g.groupNumber == reGroup);
        expect(stored.isLocked, isFalse);
      },
    );

    test(
      'a re-flight awarded after the preview is refused, then locks',
      () async {
        final first = slot(1, 0);
        // The group has flown once another pilot of it has a score.
        final mate = assignments.firstWhere(
          (a) =>
              a['scheduled_round_id'] == rounds[0]['id'] &&
              a['group'] == first['group'] &&
              a['id'] != first['id'],
        );
        expect((await enter(mate, mutation: 'mate')).status, 201);
        final preview = await lock({
          'action': 'lock',
          'scope': 'round',
          'round_id': rounds[0]['id'],
          'dry_run': true,
        });
        expect(preview.status, 200);
        final coverage = preview.body['coverage'] as String;

        // A whole-group re-flight adds a group and its score slots without
        // touching the round's revision.
        await core.ReFlightService(repository).reflyGroup(
          core.Id.parse(_contestId),
          id: core.Id.create(),
          roundId: core.Id.parse(rounds[0]['id']! as String),
          group: first['group']! as int,
          awardedParticipationIds: {
            core.Id.parse(first['contest_participation_id']! as String),
          },
          reason: 'Interference',
          actorId: api.director,
          metadata: core.MutationMetadata(
            clientMutationId: 'refly-1',
            authority: core.Authority.director,
            clientTime: DateTime.utc(2026, 10, 17, 16),
            actorId: api.director,
          ),
        );

        final stale = await lock({
          'action': 'lock',
          'scope': 'round',
          'round_id': rounds[0]['id'],
          'expected_coverage': coverage,
        });
        expect(stale.status, 409);
        expect(code(stale), 'lock_coverage_changed');
        final after = await api.expectOk('GET', '/contests/$_contestId/scores');
        expect(
          ((after['rounds']! as List).first as Map)['locked'],
          isFalse,
          reason: 'the refused attempt locked nothing',
        );

        final again = await lock({
          'action': 'lock',
          'scope': 'round',
          'round_id': rounds[0]['id'],
          'dry_run': true,
        });
        expect(again.body['coverage'], isNot(coverage));
        expect(
          again.body['groups'],
          greaterThan(preview.body['groups'] as int),
        );
        final done = await lock({
          'action': 'lock',
          'scope': 'round',
          'round_id': rounds[0]['id'],
          'expected_coverage': again.body['coverage'],
        });
        expect(done.status, 200);
        expect(done.body['changed'], isTrue);
      },
    );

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

    test('a locked group blocks its pilots only', () async {
      final inside = slot(1, 0);
      final result = await lock({
        'action': 'lock',
        'scope': 'group',
        'round_id': rounds[0]['id'],
        'group': inside['group'],
      });
      expect(result.status, 200, reason: '${result.body}');
      expect(result.body['groups'], 1);
      expect(code(await pilotSubmits(inside)), 'group_locked');
      final outside = assignments.firstWhere(
        (a) =>
            a['scheduled_round_id'] == rounds[0]['id'] &&
            a['group'] != inside['group'],
      );
      expect((await pilotSubmits(outside)).status, 201);
      // The director's screens hold them back; the service does not.
      expect((await enter(inside)).status, 201);
    });

    test('a locked round blocks every pilot in it', () async {
      final result = await lock({
        'action': 'lock',
        'scope': 'round',
        'round_id': rounds[0]['id'],
        'reason': 'round closed',
      });
      expect(result.body['groups'], 2);
      expect(result.body['scores'], 4);
      expect(code(await pilotSubmits(slot(1, 0))), 'round_locked');
      expect(code(await pilotSubmits(slot(1, 3))), 'round_locked');

      await lock({
        'action': 'unlock',
        'scope': 'round',
        'round_id': rounds[0]['id'],
      });
      expect((await pilotSubmits(slot(1, 0))).status, 201);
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
      await open();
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
    setUp(open);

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

  group('a completed published contest', () {
    setUp(() => open(mode: 'RoundCompletion'));

    test('takes corrections of official scores, not a first score for an '
        'empty slot', () async {
      final scored = slot(1, 0);
      expect((await enter(scored)).status, 201);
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
      final publication = core.Id.parse(published['publication_id']! as String);
      Future<int> count() async =>
          (await repository.publicationProjectionRepository.listForPublication(
            publication,
          )).length;
      await contestAction('complete');
      final before = await count();

      // A round that was never flown stays that way.
      final empty = slot(2, 0);
      final refused = await enter(
        empty,
        correct: true,
        reason: 'late entry',
        mutation: 'first-score',
      );
      expect(code(refused), 'scoring_not_available', reason: '${refused.body}');
      final stored = await placeholder(empty);
      expect(stored.scoreRevision, 0);
      expect(
        await repository.officialScoreRepository.currentForPlaceholder(
          stored.id,
        ),
        isNull,
      );
      expect(await count(), before);
      final shown =
          ((await api.publicGet('/publications/$publication')).body['scores']!
                  as List)
              .cast<Map>();
      expect(shown.where((e) => e['round'] == 2), isEmpty);

      // A stale revision is still refused; a correction of the official
      // score goes through and reaches the public results.
      final stale = await enter(
        scored,
        base: 0,
        correct: true,
        reason: 'late protest',
        mutation: 'stale',
      );
      expect(stale.status, 409, reason: '${stale.body}');
      final corrected = await enter(
        scored,
        base: 1,
        correct: true,
        reason: 'late protest',
        components: {..._score, 'time_flown': 500},
        mutation: 'fix',
      );
      expect(corrected.status, 201, reason: '${corrected.body}');
      expect(await count(), before + 1);
    });
  });

  group('automatic acceptance after an unlock', () {
    Future<void> submit(int pilot, int round) async {
      final response = await handler(
        Request(
          'POST',
          Uri.parse(
            'http://localhost/api/v1/self-scoring/rounds/$round/scores',
          ),
          body: jsonEncode({
            'client_mutation_id': 'm-$pilot-$round',
            'matrix_revision': matrixRevision,
            'components': _score,
          }),
          headers: {'authorization': 'Bearer ${tokens[pilot]}'},
        ),
      );
      final text = await response.readAsString();
      expect(response.statusCode, anyOf(200, 201), reason: text);
    }

    Map<String, Object?> slotOf(int round, int pilot) =>
        assignments.singleWhere(
          (a) =>
              a['scheduled_round_id'] == rounds[round - 1]['id'] &&
              a['contest_participation_id'] == _participationId(pilot),
        );

    Future<core.OfficialScore?> officialOf(int round, int pilot) async =>
        repository.officialScoreRepository.currentForPlaceholder(
          (await placeholder(slotOf(round, pilot))).id,
        );

    Future<SliceResponse> unlock(Map<String, Object?> body) =>
        lock({'action': 'unlock', ...body});

    Map<String, Object?> scoreScope(int pilot) => {
      'scope': 'score',
      'assignment_id': idOf(slotOf(1, pilot)),
    };

    /// Pilot 1 submits and is locked, then every other slot of round 1
    /// arrives, so the round completes with pilot 1 held back.
    Future<void> completeRoundAround(
      Map<String, Object?> hold, {
      int target = 1,
    }) async {
      await submit(target, 1);
      expect((await lock({'action': 'lock', ...hold})).status, 200);
      for (final pilot in [1, 2, 3, 4].where((p) => p != target)) {
        await submit(pilot, 1);
      }
    }

    group('End of Round', () {
      setUp(() => open(policy: 'EndOfRound', mode: 'Automatic'));

      test('a score lock held a submission back until it is lifted', () async {
        await completeRoundAround(scoreScope(1));
        expect(await officialOf(1, 1), isNull);
        expect(await officialOf(1, 2), isNotNull);

        final dry = await unlock({...scoreScope(1), 'dry_run': true});
        expect(dry.body['changed'], isTrue);
        expect(await officialOf(1, 1), isNull);

        final done = await unlock(scoreScope(1));
        expect(done.status, 200, reason: '${done.body}');
        expect(done.body['changed'], isTrue);
        final official = (await officialOf(1, 1))!;
        expect(official.selectionOrigin, core.SelectionOrigin.automatic);
        final attempt = (await repository.scoreAttemptRepository.findById(
          official.scoreAttemptId,
        ))!;
        expect(attempt.authority, core.Authority.participant);
        final revision = (await placeholder(slotOf(1, 1))).scoreRevision;

        // A repeat changes nothing and adds no second revision.
        final again = await unlock(scoreScope(1));
        expect(again.body['changed'], isFalse);
        expect((await placeholder(slotOf(1, 1))).scoreRevision, revision);
      });

      test('a group lock held the group back', () async {
        final group = slotOf(1, 1)['group'];
        final mates = [
          for (final p in [1, 2, 3, 4])
            if (slotOf(1, p)['group'] == group) p,
        ];
        // The locked group takes no more scores, so its pilots submit first.
        for (final pilot in mates) {
          await submit(pilot, 1);
        }
        final scope = {
          'scope': 'group',
          'round_id': rounds[0]['id'],
          'group': group,
        };
        await lock({'action': 'lock', ...scope});
        for (final pilot in [1, 2, 3, 4].where((p) => !mates.contains(p))) {
          await submit(pilot, 1);
        }
        expect(await officialOf(1, 1), isNull);
        final done = await unlock(scope);
        expect(done.body['changed'], isTrue);
        for (final pilot in mates) {
          expect(await officialOf(1, pilot), isNotNull);
        }
      });

      test('a round lock held every slot back', () async {
        await submit(1, 1);
        await lock({
          'action': 'lock',
          'scope': 'round',
          'round_id': rounds[0]['id'],
        });
        for (final pilot in [2, 3, 4]) {
          // The locked round refuses participant scores too.
          final response = await handler(
            Request(
              'POST',
              Uri.parse('http://localhost/api/v1/self-scoring/rounds/1/scores'),
              body: jsonEncode({
                'client_mutation_id': 'x-$pilot',
                'matrix_revision': matrixRevision,
                'components': _score,
              }),
              headers: {'authorization': 'Bearer ${tokens[pilot]}'},
            ),
          );
          expect(response.statusCode, 409);
        }
        final done = await unlock({
          'scope': 'round',
          'round_id': rounds[0]['id'],
        });
        expect(done.body['changed'], isTrue);
        // Round 1 is not complete: nothing is official yet.
        expect(await officialOf(1, 1), isNull);
      });

      test('an overlapping lock keeps the slot pending', () async {
        await completeRoundAround(scoreScope(1));
        await lock({
          'action': 'lock',
          'scope': 'group',
          'round_id': rounds[0]['id'],
          'group': slotOf(1, 1)['group'],
        });
        await unlock(scoreScope(1));
        expect(await officialOf(1, 1), isNull, reason: 'group still locked');
        await unlock({
          'scope': 'group',
          'round_id': rounds[0]['id'],
          'group': slotOf(1, 1)['group'],
        });
        expect(await officialOf(1, 1), isNotNull);
      });

      /// The routes with an acceptance step that fails [failures] times.
      Handler failingAcceptance(int failures) {
        var left = failures;
        final scores = core.ScoresService(repository);
        return createServerHandler(
          api.database,
          authMiddleware: fixedPrincipal(Principal(accountId: api.director)),
          invitationSecret: _secret,
          recalculation: core.RecalculationService(
            core.ResultsService(repository),
            officialize: (contestId) async {
              if (left-- > 0) throw StateError('acceptance failed');
              return scores.officializeAndRecalculate(contestId);
            },
          ),
        );
      }

      Future<Map<String, Object?>> unlockVia(
        Handler routes,
        Map<String, Object?> body,
      ) async {
        final response = await routes(
          Request(
            'POST',
            Uri.parse('http://localhost/api/v1/contests/$_contestId/locks'),
            body: jsonEncode({'action': 'unlock', ...body}),
          ),
        );
        final text = await response.readAsString();
        expect(response.statusCode, 200, reason: text);
        return jsonDecode(text) as Map<String, Object?>;
      }

      test('a repeated unlock recovers a failed acceptance', () async {
        await completeRoundAround(scoreScope(1));
        expect(await officialOf(1, 1), isNull);
        final routes = failingAcceptance(1);

        final first = await unlockVia(routes, scoreScope(1));
        expect(first['changed'], isTrue);
        expect((await placeholder(slotOf(1, 1))).isLocked, isFalse);
        expect(
          first['warning'],
          'follow_up_failed',
          reason: 'acceptance failed',
        );
        expect(await officialOf(1, 1), isNull, reason: 'acceptance failed');

        // The response may have been lost: the same request again.
        final again = await unlockVia(routes, scoreScope(1));
        expect(again['changed'], isFalse);
        expect(again.containsKey('warning'), isFalse);
        final official = (await officialOf(1, 1))!;
        expect(official.selectionOrigin, core.SelectionOrigin.automatic);
        final stored = await placeholder(slotOf(1, 1));
        expect(
          await repository.officialScoreRepository.listForPlaceholder(
            stored.id,
          ),
          hasLength(1),
        );
        // A third repeat adds nothing, and the lock was audited once.
        await unlockVia(routes, scoreScope(1));
        expect(
          (await placeholder(slotOf(1, 1))).scoreRevision,
          stored.scoreRevision,
        );
        expect(
          (await audits()).where((e) => e.reason!.startsWith('unlock score: ')),
          hasLength(1),
        );
      });

      /// A group unlock releases A while a nested lock holds B back; B is
      /// released on its own, optionally corrected, and the group unlock is
      /// sent again.
      Future<void> replayAfterNestedUnlock({
        required bool correctB,
        bool concurrent = false,
      }) async {
        final group = slotOf(1, 1)['group'];
        final mates = [
          for (final p in [1, 2, 3, 4])
            if (slotOf(1, p)['group'] == group) p,
        ];
        expect(mates.length, greaterThan(1));
        final scope = {
          'scope': 'group',
          'round_id': rounds[0]['id'],
          'group': group,
        };
        final b = mates.last;
        for (final pilot in mates) {
          await submit(pilot, 1);
        }
        await lock({'action': 'lock', ...scope});
        await lock({'action': 'lock', ...scoreScope(b)});
        for (final pilot in [1, 2, 3, 4].where((p) => !mates.contains(p))) {
          await submit(pilot, 1);
        }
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
        final publication = core.Id.parse(
          published['publication_id']! as String,
        );
        Future<int> count() async =>
            (await repository.publicationProjectionRepository
                    .listForPublication(publication))
                .length;

        // The outer unlock releases A; B stays held by its own lock.
        final first = await unlock(scope);
        expect(first.body['changed'], isTrue, reason: '${first.body}');
        expect(await officialOf(1, 1), isNotNull);
        expect(await officialOf(1, b), isNull);
        final afterOuter = await count();

        if (concurrent) {
          // The replay of the group unlock is held in its recalculation,
          // which holds the contest's score gate, while B's own unlock runs:
          // B waits, then releases and publishes B once the replay is done.
          final held = repository.pauseOnce(GatedOperation.storeResults);
          final replayRequest = unlock(scope);
          await held.reached.timeout(const Duration(seconds: 30));
          final nestedRequest = unlock(scoreScope(b));
          await Future.any([
            nestedRequest,
            Future<void>.delayed(const Duration(seconds: 2)),
          ]);
          held.release();
          final replay = await replayRequest;
          final nested = await nestedRequest;
          expect(replay.status, 200, reason: '${replay.body}');
          expect(replay.body['changed'], isFalse);
          expect(replay.body.containsKey('warning'), isFalse);
          expect(nested.body['changed'], isTrue, reason: '${nested.body}');
          expect(await officialOf(1, b), isNotNull);
          // B's score was published by its own unlock and nothing else.
          expect(await count(), afterOuter + 1);
          expect(
            (await repository.publicationPendingRepository.listForContest(
              core.Id.parse(_contestId),
            )).length,
            0,
          );
          return;
        }

        // B's own unlock releases and publishes B.
        final nested = await unlock(scoreScope(b));
        expect(nested.body['changed'], isTrue, reason: '${nested.body}');
        expect(await officialOf(1, b), isNotNull);
        expect(await count(), greaterThan(afterOuter));
        if (correctB) {
          final corrected = await enter(
            slotOf(1, b),
            base: (await placeholder(slotOf(1, b))).scoreRevision,
            reason: 'stopwatch error',
            components: {..._score, 'time_flown': 500},
            mutation: 'fix-b',
          );
          expect(corrected.status, 201, reason: '${corrected.body}');
        }
        final baseline = await count();
        final revisionA = (await placeholder(slotOf(1, 1))).scoreRevision;
        final revisionB = (await placeholder(slotOf(1, b))).scoreRevision;

        final replay = await unlock(scope);
        expect(replay.status, 200, reason: '${replay.body}');
        expect(replay.body['changed'], isFalse);
        expect(await count(), baseline, reason: 'the replay writes nothing');
        expect((await placeholder(slotOf(1, 1))).scoreRevision, revisionA);
        expect((await placeholder(slotOf(1, b))).scoreRevision, revisionB);
      }

      test('a group unlock replay held in its request does not take B from '
          'its own unlock', () {
        return replayAfterNestedUnlock(correctB: false, concurrent: true);
      });

      for (final correctB in [false, true]) {
        test('a replayed group unlock stays idempotent after a nested '
            'unlock${correctB ? ' and a correction' : ''}', () {
          return replayAfterNestedUnlock(correctB: correctB);
        });
      }

      test('a replayed group unlock that released nothing publishes nothing '
          'after a nested unlock released the score', () async {
        final group = slotOf(1, 1)['group'];
        final mates = [
          for (final p in [1, 2, 3, 4])
            if (slotOf(1, p)['group'] == group) p,
        ];
        expect(mates.length, greaterThan(1));
        final b = mates.last;
        // The group's other slots are official; B is its only pending score.
        for (final pilot in mates.where((p) => p != b)) {
          expect(
            (await enter(slotOf(1, pilot), mutation: 'd-$pilot')).status,
            201,
          );
        }
        await submit(b, 1);
        final scope = {
          'scope': 'group',
          'round_id': rounds[0]['id'],
          'group': group,
        };
        await lock({'action': 'lock', ...scope});
        await lock({'action': 'lock', ...scoreScope(b)});
        for (final pilot in [1, 2, 3, 4].where((p) => !mates.contains(p))) {
          await submit(pilot, 1);
        }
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
        final publication = core.Id.parse(
          published['publication_id']! as String,
        );
        Future<int> count() async =>
            (await repository.publicationProjectionRepository
                    .listForPublication(publication))
                .length;
        Future<int> auditCount() async =>
            (await repository.auditEventRepository.listForContest(
              core.Id.parse(_contestId),
            )).length;
        final beforeUnlock = await count();

        final first = await unlock(scope);
        expect(first.status, 200, reason: '${first.body}');
        expect(first.body['changed'], isTrue);
        expect((await placeholder(slotOf(1, b))).isLocked, isTrue);
        expect(await officialOf(1, b), isNull);
        expect(await count(), beforeUnlock, reason: 'nothing was released');

        final nested = await unlock(scoreScope(b));
        expect(nested.body['changed'], isTrue, reason: '${nested.body}');
        expect(await officialOf(1, b), isNotNull);
        final shown =
            ((await api.publicGet('/publications/$publication')).body['scores']!
                    as List)
                .cast<Map>();
        expect(shown, hasLength(4));
        final baseline = await count();
        final audits = await auditCount();
        final revisionB = (await placeholder(slotOf(1, b))).scoreRevision;

        final replay = await unlock(scope);
        expect(replay.status, 200, reason: '${replay.body}');
        expect(replay.body['changed'], isFalse);
        expect(await count(), baseline);
        expect(await auditCount(), audits, reason: 'the replay audits nothing');
        expect((await placeholder(slotOf(1, b))).scoreRevision, revisionB);
      });

      /// A published contest whose round is due apart from pilot 1's
      /// submission, held by a score lock: the baseline publication.
      Future<({core.Id publication, Future<int> Function() count})>
      publishedWithHeldScore() async {
        await completeRoundAround(scoreScope(1));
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
        final publication = core.Id.parse(
          published['publication_id']! as String,
        );
        return (
          publication: publication,
          count: () async =>
              (await repository.publicationProjectionRepository
                      .listForPublication(publication))
                  .length,
        );
      }

      Future<int> pendingMarkers() async =>
          (await repository.publicationPendingRepository.listForContest(
            core.Id.parse(_contestId),
          )).length;

      test('a publication that fails after the unlock released a score is '
          'finished by the repeat, once', () async {
        final base = await publishedWithHeldScore();
        final before = await base.count();

        repository.failOnce(GatedOperation.publish);
        final first = await unlock(scoreScope(1));
        expect(first.status, 200, reason: '${first.body}');
        expect(first.body['changed'], isTrue);
        expect(first.body['warning'], 'follow_up_failed');
        expect((await placeholder(slotOf(1, 1))).isLocked, isFalse);
        expect(await officialOf(1, 1), isNotNull);
        expect(await base.count(), before, reason: 'nothing was published');
        expect(await pendingMarkers(), isNonZero, reason: 'the work is owed');

        final again = await unlock(scoreScope(1));
        expect(again.body['changed'], isFalse);
        expect(again.body.containsKey('warning'), isFalse);
        expect(await base.count(), before + 1);
        expect(await pendingMarkers(), 0);
        final shown =
            ((await api.publicGet('/publications/${base.publication}'))
                    .body['scores']!
                as List);
        expect(shown, hasLength(4));
        final stored = await placeholder(slotOf(1, 1));
        expect(
          await repository.officialScoreRepository.listForPlaceholder(
            stored.id,
          ),
          hasLength(1),
        );

        // Another repeat adds nothing.
        await unlock(scoreScope(1));
        expect(await base.count(), before + 1);
        expect(
          (await audits()).where((e) => e.reason!.startsWith('unlock score: ')),
          hasLength(1),
        );
      });

      test('a promotion that fails to commit leaves the score pending and '
          'the repeat promotes and publishes it', () async {
        final base = await publishedWithHeldScore();
        final before = await base.count();

        repository.failOnce(GatedOperation.recordPromotion);
        final first = await unlock(scoreScope(1));
        expect(first.status, 200, reason: '${first.body}');
        expect(first.body['changed'], isTrue);
        expect(first.body['warning'], 'follow_up_failed');
        expect(await officialOf(1, 1), isNull, reason: 'rolled back whole');
        expect(await pendingMarkers(), 0, reason: 'no work without a score');
        expect(await base.count(), before);

        final again = await unlock(scoreScope(1));
        expect(again.body['changed'], isFalse);
        expect(again.body.containsKey('warning'), isFalse);
        expect(await officialOf(1, 1), isNotNull);
        expect(await base.count(), before + 1);
        expect(await pendingMarkers(), 0);
      });

      test('an older recalculation cannot replace newer standings, and the '
          'publication shows the promoted score', () async {
        final base = await publishedWithHeldScore();
        final before = await base.count();

        // Request A: an unlock that releases nothing. Its acceptance pass
        // changes nothing, so it recalculates on its own; it is held after it
        // read the scores, before it stores the standings.
        final held = repository.pauseOnce(GatedOperation.storeResults);
        final older = unlock(scoreScope(2));
        await held.reached.timeout(const Duration(seconds: 30));
        // Request B releases the held submission. The calculation holds the
        // contest's score gate, so B's promotion waits for it.
        final newer = unlock(scoreScope(1));
        // Without the gate B would finish here, before A stores its older
        // standings; with it B is still waiting, so give it a bounded chance
        // to run and go on either way.
        await Future.any([
          newer,
          Future<void>.delayed(const Duration(seconds: 2)),
        ]);
        held.release();
        final first = await older;
        final second = await newer;

        expect(first.status, 200, reason: '${first.body}');
        expect(second.status, 200, reason: '${second.body}');
        expect(second.body['changed'], isTrue);
        expect(second.body.containsKey('warning'), isFalse);
        expect(await officialOf(1, 1), isNotNull);
        // The stored standings are current, so a publication of them is not
        // refused as stale and shows the promoted score.
        final results = await api.expectOk(
          'GET',
          '/contests/$_contestId/results',
        );
        expect(results['stale'], isFalse);
        expect(await base.count(), before + 1);
        expect(await pendingMarkers(), 0);
        final shown =
            ((await api.publicGet('/publications/${base.publication}'))
                        .body['scores']!
                    as List)
                .cast<Map>();
        expect(shown.where((e) => e['round'] == 1), hasLength(4));
      });

      /// The routes with a results recalculation that fails or is refused.
      Handler flakyRecalculation(_FlakyResults results) => createServerHandler(
        api.database,
        authMiddleware: fixedPrincipal(Principal(accountId: api.director)),
        invitationSecret: _secret,
        recalculation: core.RecalculationService(results),
      );

      test('a failed recalculation after an unlock is reported, and a repeat '
          'clears it', () async {
        await enter(slot(1, 0));
        final target = {'scope': 'score', 'assignment_id': idOf(slot(1, 0))};
        await lock({'action': 'lock', ...target});
        final results = _FlakyResults(repository, failures: 2);
        final routes = flakyRecalculation(results);

        final first = await unlockVia(routes, target);
        expect(first['changed'], isTrue);
        expect(first['warning'], 'follow_up_failed');
        expect((await placeholder(slot(1, 0))).isLocked, isFalse);
        expect(results.calls, 2, reason: 'one retry');

        final again = await unlockVia(routes, target);
        expect(again['changed'], isFalse);
        expect(again.containsKey('warning'), isFalse);
        expect(
          (await audits()).where((e) => e.reason!.startsWith('unlock score: ')),
          hasLength(1),
        );
      });

      test(
        'a recalculation that succeeds on its retry is not reported',
        () async {
          await enter(slot(1, 0));
          final target = {'scope': 'score', 'assignment_id': idOf(slot(1, 0))};
          await lock({'action': 'lock', ...target});
          final results = _FlakyResults(repository, failures: 1);
          final first = await unlockVia(flakyRecalculation(results), target);
          expect(first['changed'], isTrue);
          expect(first.containsKey('warning'), isFalse);
          expect(results.calls, 2);
        },
      );

      test('a refused recalculation is reported without a retry', () async {
        await enter(slot(1, 0));
        final target = {'scope': 'score', 'assignment_id': idOf(slot(1, 0))};
        await lock({'action': 'lock', ...target});
        final results = _FlakyResults(repository, failures: 1, refuse: true);
        final first = await unlockVia(flakyRecalculation(results), target);
        expect(first['changed'], isTrue);
        expect(first['warning'], 'follow_up_failed');
        expect(results.calls, 1, reason: 'a refusal is not retried');
        final again = await unlockVia(flakyRecalculation(results), target);
        expect(again.containsKey('warning'), isFalse);
      });

      test('a group unlock accepts only the slots no lock covers', () async {
        final group = slotOf(1, 1)['group'];
        final mates = [
          for (final p in [1, 2, 3, 4])
            if (slotOf(1, p)['group'] == group) p,
        ];
        expect(mates.length, greaterThan(1));
        for (final pilot in mates) {
          await submit(pilot, 1);
        }
        final scope = {
          'scope': 'group',
          'round_id': rounds[0]['id'],
          'group': group,
        };
        await lock({'action': 'lock', ...scope});
        await lock({'action': 'lock', ...scoreScope(mates.last)});
        for (final pilot in [1, 2, 3, 4].where((p) => !mates.contains(p))) {
          await submit(pilot, 1);
        }
        final routes = failingAcceptance(1);
        await unlockVia(routes, scope);
        await unlockVia(routes, scope);
        for (final pilot in mates.take(mates.length - 1)) {
          expect(await officialOf(1, pilot), isNotNull);
        }
        expect(await officialOf(1, mates.last), isNull);
      });

      test(
        'a refresh that raced the unlock cannot hide the promoted score',
        () async {
          await completeRoundAround(scoreScope(1));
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
          final publicationId = core.Id.parse(
            published['publication_id']! as String,
          );
          // The unlock releases the slot but its acceptance fails once.
          final routes = failingAcceptance(1);
          await unlockVia(routes, scoreScope(1));
          expect(await officialOf(1, 1), isNull);
          // A refresh builds from data without the held score and is stamped
          // later than the score will be made official.
          final refreshed =
              await core.PublicationService(
                repository,
                clock: () =>
                    DateTime.now().toUtc().add(const Duration(hours: 1)),
              ).publish(
                core.Id.parse(_contestId),
                actorId: api.director,
                authority: core.Authority.director,
                clientMutationId: 'refresh-late',
                sourceContestRevision:
                    (await api.expectOk(
                          'GET',
                          '/contests/$_contestId',
                        ))['revision']!
                        as int,
              );
          expect(
            (refreshed.view.current!.scores ?? const []).length,
            3,
            reason: 'the held score is not in this projection',
          );

          await unlockVia(routes, scoreScope(1));
          final official = (await officialOf(1, 1))!;
          expect(
            official.setAt.isBefore(refreshed.view.current!.publishedAt),
            isTrue,
          );
          final public = await api.publicGet('/publications/$publicationId');
          expect((public.body['scores']! as List).length, 4);

          // The same unlock again writes nothing new.
          final count =
              (await repository.publicationProjectionRepository
                      .listForPublication(publicationId))
                  .length;
          await unlockVia(routes, scoreScope(1));
          expect(
            (await repository.publicationProjectionRepository
                    .listForPublication(publicationId))
                .length,
            count,
          );
        },
      );

      test('the returned revision serves the next lock write', () async {
        await completeRoundAround(scoreScope(1));
        final done = await unlock(scoreScope(1));
        expect(await officialOf(1, 1), isNotNull);
        final stored = await placeholder(slotOf(1, 1));
        expect(done.body['revision'], stored.revision);

        final relock = await lock({
          'action': 'lock',
          ...scoreScope(1),
          'expected_revision': done.body['revision'],
        });
        expect(relock.status, 200, reason: '${relock.body}');
        expect(relock.body['changed'], isTrue);
        expect((await placeholder(slotOf(1, 1))).isLocked, isTrue);
      });

      test('a replayed unlock publishes the promoted score once', () async {
        await completeRoundAround(scoreScope(1));
        final contest = await api.expectOk('GET', '/contests/$_contestId');
        // Round 1 is complete apart from the held slot, so the contest
        // publishes under Automatic.
        final published = await api.expectOk(
          'POST',
          '/contests/$_contestId/publication',
          status: 201,
          body: {
            'client_mutation_id': 'publish-1',
            'source_contest_revision': contest['revision'],
          },
        );
        final publicationId = core.Id.parse(
          published['publication_id']! as String,
        );
        Future<int> published_() async =>
            (await repository.publicationProjectionRepository
                    .listForPublication(publicationId))
                .length;
        final before = await published_();

        final first = await unlock(scoreScope(1));
        expect(first.body['changed'], isTrue);
        expect(await officialOf(1, 1), isNotNull);
        final afterFirst = await published_();
        expect(afterFirst, before + 1);
        final public = await api.publicGet('/publications/$publicationId');
        expect((public.body['scores']! as List).length, 4);

        final revisions =
            (await repository.officialScoreRepository.listForPlaceholder(
              (await placeholder(slotOf(1, 1))).id,
            )).length;
        final again = await unlock(scoreScope(1));
        expect(again.body['changed'], isFalse);
        expect(again.body['revision'], first.body['revision']);
        expect(await published_(), afterFirst);
        expect(
          (await repository.officialScoreRepository.listForPlaceholder(
            (await placeholder(slotOf(1, 1))).id,
          )).length,
          revisions,
        );

        // A genuine later change is published again.
        await lock({'action': 'lock', ...scoreScope(1)});
        final fixed = await enter(
          slotOf(1, 1),
          base: (await placeholder(slotOf(1, 1))).scoreRevision,
          reason: 'fix',
          correct: true,
          mutation: 'fix',
          components: {..._score, 'time_flown': 500},
        );
        expect(fixed.status, 201, reason: '${fixed.body}');
        expect(await published_(), greaterThan(afterFirst));
        final afterFix = await published_();
        await unlock(scoreScope(1));
        expect(await published_(), afterFix, reason: 'nothing new to publish');
      });

      Future<void> replayAfterCorrection({required bool roundScope}) async {
        final group = slotOf(1, 1)['group'];
        final mates = [
          for (final p in [1, 2, 3, 4])
            if (slotOf(1, p)['group'] == group) p,
        ];
        late final Map<String, Object?> scope;
        late final int other;
        if (roundScope) {
          scope = {'scope': 'round', 'round_id': rounds[0]['id']};
          await submit(1, 1);
          for (var i = 0; i < 4; i++) {
            if (slot(1, i)['contest_participation_id'] != _participationId(1)) {
              expect((await enter(slot(1, i), mutation: 'd-$i')).status, 201);
            }
          }
          await lock({'action': 'lock', ...scope});
          other = 2;
        } else {
          scope = {
            'scope': 'group',
            'round_id': rounds[0]['id'],
            'group': group,
          };
          expect(mates.length, greaterThan(1));
          for (final pilot in mates) {
            await submit(pilot, 1);
          }
          await lock({'action': 'lock', ...scope});
          for (final pilot in [1, 2, 3, 4].where((p) => !mates.contains(p))) {
            await submit(pilot, 1);
          }
          other = mates.firstWhere((p) => p != 1);
        }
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
        final publication = core.Id.parse(
          published['publication_id']! as String,
        );
        Future<int> count() async =>
            (await repository.publicationProjectionRepository
                    .listForPublication(publication))
                .length;
        Future<Map<String, Object?>> public() async =>
            (await api.publicGet('/publications/$publication')).body;

        // The unlock makes slot A official automatically and publishes it.
        final first = await unlock(scope);
        expect(first.body['changed'], isTrue, reason: '${first.body}');
        expect(await officialOf(1, 1), isNotNull);
        expect((await public())['scores'], hasLength(4));

        // A director corrects another covered slot B: its own publication.
        final corrected = await enter(
          slotOf(1, other),
          base: (await placeholder(slotOf(1, other))).scoreRevision,
          reason: 'stopwatch error',
          components: {..._score, 'time_flown': 500},
          mutation: 'fix-b',
        );
        expect(corrected.status, 201, reason: '${corrected.body}');
        final afterFix = await count();
        final shown = (await public())['scores']! as List;
        expect(
          shown.where(
            (e) => ((e as Map)['raw_components'] as Map)['time_flown'] == 500,
          ),
          isNotEmpty,
          reason: 'the correction is public',
        );
        expect(shown, hasLength(4), reason: 'A is still public');
        final revisionA = (await placeholder(slotOf(1, 1))).scoreRevision;
        final revisionB = (await placeholder(slotOf(1, other))).scoreRevision;

        final replay = await unlock(scope);
        expect(replay.status, 200, reason: '${replay.body}');
        expect(replay.body['changed'], isFalse);
        expect(await count(), afterFix, reason: 'the replay writes nothing');
        expect((await placeholder(slotOf(1, 1))).scoreRevision, revisionA);
        expect((await placeholder(slotOf(1, other))).scoreRevision, revisionB);
      }

      test(
        'a replayed group unlock stays idempotent after a covered '
        'correction',
        () => replayAfterCorrection(roundScope: false),
      );

      test(
        'a replayed round unlock stays idempotent after a covered '
        'correction',
        () => replayAfterCorrection(roundScope: true),
      );

      test('an unlock before the round is complete accepts nothing', () async {
        await submit(1, 1);
        await lock({'action': 'lock', ...scoreScope(1)});
        await submit(2, 1);
        await unlock(scoreScope(1));
        expect(await officialOf(1, 1), isNull);
        expect(await officialOf(1, 2), isNull);
      });
    });

    group('Round completion publishing', () {
      setUp(() => open(mode: 'RoundCompletion'));

      Future<core.Id> publishAfterRoundOne() async {
        for (var i = 0; i < 4; i++) {
          expect((await enter(slot(1, i), mutation: 'r1-$i')).status, 201);
        }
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
        return core.Id.parse(published['publication_id']! as String);
      }

      test('a no-op unlock publishes nothing, so a later round stays '
          'private until it is complete', () async {
        final publication = await publishAfterRoundOne();
        Future<int> count() async =>
            (await repository.publicationProjectionRepository
                    .listForPublication(publication))
                .length;
        final before = await count();
        expect((await enter(slot(2, 0), mutation: 'r2-0')).status, 201);
        expect(await count(), before, reason: 'round 2 is incomplete');

        for (final body in [
          {'scope': 'score', 'assignment_id': idOf(slot(1, 0))},
          {
            'scope': 'group',
            'round_id': rounds[0]['id'],
            'group': slot(1, 0)['group'],
          },
          {'scope': 'round', 'round_id': rounds[0]['id']},
        ]) {
          final answer = await lock({'action': 'unlock', ...body});
          expect(answer.status, 200, reason: '${answer.body}');
          expect(answer.body['changed'], isFalse);
          expect(await count(), before, reason: '${body['scope']}');
        }
        final public = await api.publicGet('/publications/$publication');
        expect(
          (public.body['scores']! as List).where(
            (e) => (e as Map)['round'] == 2,
          ),
          isEmpty,
        );

        // Completing round 2 still publishes it.
        for (var i = 1; i < 4; i++) {
          await enter(slot(2, i), mutation: 'r2-$i');
        }
        expect(await count(), before + 1);
      });
    });

    group('Round completion with End of Round', () {
      setUp(() => open(policy: 'EndOfRound', mode: 'RoundCompletion'));

      Future<void> replayStaysInItsRound(Map<String, Object?> scope) async {
        // Pilot 1's score is held by [scope] while the rest of round 1
        // arrives; a publication exists before the unlock.
        final group = slotOf(1, 1)['group'];
        final mates = [
          for (final p in [1, 2, 3, 4])
            if (slotOf(1, p)['group'] == group) p,
        ];
        if (scope['scope'] == 'score') {
          await completeRoundAround(scope);
        } else {
          for (final pilot in mates) {
            await submit(pilot, 1);
          }
          await lock({'action': 'lock', ...scope});
          for (final pilot in [1, 2, 3, 4].where((p) => !mates.contains(p))) {
            await submit(pilot, 1);
          }
        }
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
        final publication = core.Id.parse(
          published['publication_id']! as String,
        );
        Future<int> count() async =>
            (await repository.publicationProjectionRepository
                    .listForPublication(publication))
                .length;
        final before = await count();

        // One round 2 score is official privately before the unlock.
        expect((await enter(slot(2, 0), mutation: 'r2-0')).status, 201);
        expect(await count(), before, reason: 'round 2 is incomplete');

        final first = await lock({'action': 'unlock', ...scope});
        expect(first.body['changed'], isTrue, reason: '${first.body}');
        expect(await officialOf(1, 1), isNotNull);
        expect(await count(), before + 1);
        final afterUnlock = await count();

        // The unlocked score is public; the incomplete round 2 is not.
        final afterPublic = await api.publicGet('/publications/$publication');
        final shown = (afterPublic.body['scores']! as List).cast<Map>();
        expect(shown.where((e) => e['round'] == 1), hasLength(4));
        expect(shown.where((e) => e['round'] == 2), isEmpty);

        final replay = await lock({'action': 'unlock', ...scope});
        expect(replay.status, 200, reason: '${replay.body}');
        expect(replay.body['changed'], isFalse);
        expect(await count(), afterUnlock, reason: 'replay writes nothing');
        final public = await api.publicGet('/publications/$publication');
        expect(
          (public.body['scores']! as List).where(
            (e) => (e as Map)['round'] == 2,
          ),
          isEmpty,
        );

        // Completing round 2 still publishes it.
        for (var i = 1; i < 4; i++) {
          await enter(slot(2, i), mutation: 'r2-$i');
        }
        expect(await count(), afterUnlock + 1);
      }

      test('a replayed score unlock stays out of a later round', () async {
        await replayStaysInItsRound({
          'scope': 'score',
          'assignment_id': idOf(slotOf(1, 1)),
        });
      });

      test('a replayed group unlock stays out of a later round', () async {
        await replayStaysInItsRound({
          'scope': 'group',
          'round_id': rounds[0]['id'],
          'group': slotOf(1, 1)['group'],
        });
      });

      test('a replayed round unlock stays out of a later round', () async {
        // A round lock refuses submissions too, so the round fills by
        // director entry before the lock and only pilot 1's is held.
        await submit(1, 1);
        for (var i = 0; i < 4; i++) {
          if (slot(1, i)['contest_participation_id'] != _participationId(1)) {
            expect((await enter(slot(1, i), mutation: 'd-$i')).status, 201);
          }
        }
        final scope = {'scope': 'round', 'round_id': rounds[0]['id']};
        await lock({'action': 'lock', ...scope});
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
        final publication = core.Id.parse(
          published['publication_id']! as String,
        );
        Future<int> count() async =>
            (await repository.publicationProjectionRepository
                    .listForPublication(publication))
                .length;
        expect((await enter(slot(2, 0), mutation: 'r2-0')).status, 201);
        await lock({'action': 'unlock', ...scope});
        expect(await officialOf(1, 1), isNotNull);
        final afterUnlock = await count();
        final shown =
            ((await api.publicGet('/publications/$publication')).body['scores']!
                    as List)
                .cast<Map>();
        expect(shown.where((e) => e['round'] == 1), hasLength(4));
        expect(shown.where((e) => e['round'] == 2), isEmpty);
        final replay = await lock({'action': 'unlock', ...scope});
        expect(replay.body['changed'], isFalse);
        expect(await count(), afterUnlock);
      });
    });

    group('Manual', () {
      setUp(() => open(policy: 'Manual'));

      test('an unlock never makes a submission official', () async {
        await submit(1, 1);
        await lock({'action': 'lock', ...scoreScope(1)});
        for (final pilot in [2, 3, 4]) {
          await submit(pilot, 1);
        }
        await unlock(scoreScope(1));
        expect(await officialOf(1, 1), isNull);
      });
    });
  });
}

/// A results service whose recalculation fails (or is refused) [failures]
/// times, then works.
class _FlakyResults extends core.ResultsService {
  _FlakyResults(
    super.repository, {
    required this.failures,
    this.refuse = false,
  });

  int failures;
  final bool refuse;
  int calls = 0;

  @override
  Future<core.ContestResults> recalculate(core.Id contestId) {
    calls++;
    if (failures > 0) {
      failures--;
      throw refuse
          ? core.ContestStateError('refused', 'refused for the test')
          : StateError('recalculation failed');
    }
    return super.recalculate(contestId);
  }
}

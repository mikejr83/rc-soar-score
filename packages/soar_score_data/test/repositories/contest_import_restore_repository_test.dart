import 'dart:convert';
import 'dart:io';

import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/fixtures.dart';

void main() => forEachBackend(_tests);

const _fixtures = '../soar_score_core/test/fixtures/gliderscore';

core.GliderScoreImportResult _snapshot(String file) {
  final json = jsonDecode(
    File('$_fixtures/$file').readAsStringSync(),
  ) as Map<String, Object?>;
  return core.GliderScoreImportResult(
    id: core.Id.create(),
    sourceDbFile: json['sourceDbFile']! as String,
    tables: [
      for (final t
          in (json['tables']! as List<Object?>).cast<Map<String, Object?>>())
        core.GliderScoreTable(
          name: t['name']! as String,
          rows: (t['rows']! as List<Object?>).cast<Map<String, Object?>>(),
          rowCount: t['rowCount']! as int,
          rowCapExceeded: t['rowCapExceeded']! as bool,
        ),
    ],
  );
}

core.RestorePlan _mapped(String file, int comp) =>
    const core.GliderScoreRestoreMapper()
        .map(_snapshot(file))
        .firstWhere((p) => p.sourceCompNo == comp);

void _tests(Backend backend) {
  late Installation inst;
  late ContestImportRepository importer;
  late Repository repository;
  final owner = core.Id.create();
  final signedIn = core.ImportOwner(signedInAccountId: owner);

  setUp(() async {
    inst = await Installation.open(backend);
    await SystemDataSeeder(inst.db).seed();
    importer = ContestImportRepository(inst.db);
    repository = Repository(inst.db);
  });
  tearDown(() => inst.close());

  Future<core.RestoreImportPlan> planFor(
    core.RestorePlan restore, {
    bool completed = true,
    bool confirmed = false,
    core.Id? contestId,
  }) async {
    final profiles = <int, core.Id>{};
    for (final p in restore.contest.participants) {
      final existing = await repository.participantProfileRepository
          .listForOwner(owner);
      final name = 'Pilot${p.sourcePilotNo}';
      final found = existing.where((e) => e.lastName == name).firstOrNull;
      if (found != null) {
        profiles[p.sourcePilotNo] = found.id;
        continue;
      }
      final saved = await repository.participantProfileRepository.save(
        core.ParticipantProfile(
          id: core.Id.create(),
          ownerAccountId: owner,
          firstName: 'Pilot',
          lastName: name,
          createdAt: DateTime.utc(2026),
          updatedAt: DateTime.utc(2026),
        ),
        metadata: metadata(),
      );
      profiles[p.sourcePilotNo] = saved.id;
    }
    return core.RestoreImportPlan(
      plan: restore,
      profileIds: profiles,
      owner: signedIn,
      timezone: 'UTC',
      importOperationId: core.Id.create(),
      fileFingerprint: 'sha256:abc',
      toolVersion: '1.0.0',
      completed: completed,
      confirmedReplace: confirmed,
      contestId: contestId,
    );
  }

  Future<core.RestoreImportResult> restore(
    core.RestorePlan plan, {
    bool completed = true,
    bool confirmed = false,
  }) async {
    final result = await importer.importRestore(
      await planFor(plan, completed: completed, confirmed: confirmed),
      metadata: metadata(),
    );
    if (result is core.CompetitionRestoreFailed &&
        result.code == core.RestoreFailure.failed) {
      fail('restore failed: ${result.detail}');
    }
    return result;
  }

  Future<int> count(String table) async =>
      (await inst.db
              .customSelect('SELECT COUNT(*) AS c FROM $table')
              .getSingle())
          .read<int>('c');

  group('importRestore', () {
    test('restores a completed competition', () async {
      final plan = _mapped('scores_reference.json', 35);
      final result = await restore(plan);
      final done = result as core.CompetitionRestored;
      expect(done.updated, isFalse);
      expect(done.flightCount, plan.flights.length);
      expect(done.finalState, core.RestoreFinalState.completed);
      // The reports read stored results, so the restore stores them.
      expect(await count('participation_standings'), greaterThan(0));
      expect(await count('flight_results'), plan.flights.length);
      expect(
        (await core.ResultsService(repository).read(done.contestId)).standings,
        isNotEmpty,
      );

      final contest = (await repository.contestRepository.findById(
        done.contestId,
      ))!;
      expect(contest.lifecycleState, core.LifecycleState.completed);
      expect(contest.adminLock, core.AdminLock.locked);
      expect(await count('official_scores'), plan.flights.length);
      expect(await count('score_attempts'), plan.flights.length);

      final rounds = await repository.roundRepository.listForContest(
        done.contestId,
      );
      expect(
        rounds.where((r) => r.status == core.RoundStatus.cancelled).length,
        plan.trailingUnflownRounds.length,
      );
      final ordinals = rounds
          .where((r) => r.status == core.RoundStatus.locked)
          .length;
      expect(ordinals, rounds.length - plan.trailingUnflownRounds.length);

      final placeholders = await repository.scorePlaceholderRepository
          .listForContest(done.contestId);
      expect(
        placeholders
            .where((p) => p.state == core.ScorePlaceholderState.official)
            .length,
        plan.flights.length,
      );
    });

    test('a running restore stays open for scoring', () async {
      final plan = _mapped('scores_reference.json', 35);
      final done =
          await restore(plan, completed: false) as core.CompetitionRestored;
      expect(done.finalState, core.RestoreFinalState.running);
      final contest = (await repository.contestRepository.findById(
        done.contestId,
      ))!;
      expect(contest.lifecycleState, core.LifecycleState.running);
      expect(contest.adminLock, core.AdminLock.unlocked);
      final rounds = await repository.roundRepository.listForContest(
        done.contestId,
      );
      expect(rounds.every((r) => r.status == core.RoundStatus.open), isTrue);
    });

    test('stores re-flights and retirements', () async {
      final plan = _mapped('draws_reference.json', 21);
      final done = await restore(plan) as core.CompetitionRestored;
      // The re-flown flights count in place of the ones they replaced.
      expect(
        (await core.ResultsService(repository).read(done.contestId)).standings,
        isNotEmpty,
      );
      final reflights = await repository.reFlightRepository.listForContest(
        done.contestId,
      );
      expect(reflights, hasLength(plan.reflights.length));
      expect(
        reflights.every((r) => r.status == core.ReFlightStatus.finalized),
        isTrue,
      );
      final participations = await repository.contestParticipationRepository
          .listForContest(done.contestId);
      expect(
        participations.where((p) => p.isRetired).length,
        plan.retirements.length,
      );
    });

    test('repeating an import writes nothing', () async {
      final plan = _mapped('scores_reference.json', 35);
      final first = await restore(plan) as core.CompetitionRestored;
      final mutations = await count('mutation_records');
      final second = await restore(plan);
      expect(second, isA<core.CompetitionUnchanged>());
      expect((second as core.CompetitionUnchanged).contestId, first.contestId);
      expect(await count('mutation_records'), mutations);
    });

    test('a changed file updates the contest in place', () async {
      final first = await restore(
        _mapped('reimport_v1.json', 19),
      ) as core.CompetitionRestored;
      final second = await restore(
        _mapped('reimport_v2.json', 19),
      ) as core.CompetitionRestored;
      expect(second.updated, isTrue);
      expect(second.contestId, first.contestId);
      expect(await count('contests'), 1);
      expect(
        await count('official_scores'),
        _mapped('reimport_v2.json', 19).flights.length,
      );
    });

    test('a replacement leaves no row of the contest it replaced', () async {
      Future<Set<String>> ids(String sql) async => {
        for (final row in await inst.db.customSelect(sql).get())
          row.read<String>('id'),
      };
      final first = await restore(
        _mapped('reimport_v1.json', 19),
      ) as core.CompetitionRestored;
      final oldResults = await ids('SELECT id FROM flight_results');
      final oldStandings = await ids('SELECT id FROM participation_standings');
      final oldMutations = await ids(
        'SELECT client_mutation_id AS id FROM mutation_records '
        'WHERE contest_id IS NOT NULL',
      );
      expect(oldResults, isNotEmpty);
      expect(oldStandings, isNotEmpty);
      expect(oldMutations, isNotEmpty);

      final second = await restore(
        _mapped('reimport_v2.json', 19),
      ) as core.CompetitionRestored;
      expect(second.contestId, first.contestId);
      expect(
        await ids('SELECT id FROM flight_results'),
        isNot(anyElement(isIn(oldResults))),
      );
      expect(
        await ids('SELECT id FROM participation_standings'),
        isNot(anyElement(isIn(oldStandings))),
      );
      expect(
        await ids(
          'SELECT client_mutation_id AS id FROM mutation_records '
          'WHERE contest_id IS NOT NULL',
        ),
        isNot(anyElement(isIn(oldMutations))),
      );
      expect(await count('tombstones'), 0);
      expect(
        await count('flight_results'),
        _mapped('reimport_v2.json', 19).flights.length,
      );
    });

    test(
      'a pilot of the draw who was not chosen refuses the restore',
      () async {
        final plan = _mapped('draws_reference.json', 21);
        final whole = await planFor(plan);
        final drawn = plan.draw!.flights.first.sourcePilotNo;
        final partial = core.RestoreImportPlan(
          plan: plan,
          profileIds: {
            for (final e in whole.profileIds.entries)
              if (e.key != drawn) e.key: e.value,
          },
          owner: signedIn,
          timezone: 'UTC',
          importOperationId: core.Id.create(),
          fileFingerprint: 'sha256:abc',
          toolVersion: '1.0.0',
          completed: true,
          confirmedReplace: false,
        );
        final result = await importer.importRestore(
          partial,
          metadata: metadata(),
        );
        final failed = result as core.CompetitionRestoreFailed;
        expect(failed.code, core.RestoreFailure.drawParticipantMissing);
        expect(failed.detail, contains('$drawn'));
        expect(await count('contests'), 0);
        expect(await count('official_scores'), 0);
      },
    );

    test('a pilot with two scored re-flights counts one flight', () async {
      final plan = _mapped('draws_reference.json', 21);
      final r = plan.reflights.single;
      // The same group is re-flown a second time with the same results.
      final second = core.ReflightDraft(
        taskNo: r.taskNo,
        roundNo: r.roundNo,
        reflightNo: r.reflightNo + 1,
        sourceGroupNo: r.sourceGroupNo,
        flownGroupNo: r.flownGroupNo + 1,
        members: r.members,
      );
      final again = [
        for (final f in plan.flights)
          if (f.isReflight && f.reflightNo == r.reflightNo)
            core.RestoredFlight(
              taskNo: f.taskNo,
              roundNo: f.roundNo,
              sourceGroupNo: f.sourceGroupNo,
              groupNo: f.groupNo + 1,
              reflightNo: f.reflightNo + 1,
              sourcePilotNo: f.sourcePilotNo,
              kind: f.kind,
              components: f.components,
              rawComponents: f.rawComponents,
              sourceRawScore: f.sourceRawScore,
            ),
      ];
      expect(again, isNotEmpty);
      final twice = core.RestorePlan(
        sourceCompNo: plan.sourceCompNo,
        identity: plan.identity,
        status: plan.status,
        contest: plan.contest,
        draw: plan.draw,
        flights: [...plan.flights, ...again],
        reflights: [r, second],
        retirements: plan.retirements,
        landing: plan.landing,
        trailingUnflownRounds: plan.trailingUnflownRounds,
        contentHash: 'twice',
      );
      final done = await restore(twice) as core.CompetitionRestored;
      final results = await core.ResultsService(repository)
          .read(done.contestId);
      expect(results.standings, isNotEmpty);
      // One result per pilot and round, whatever the number of re-flights.
      final selected = await repository.flightResultRepository.listForContest(
        done.contestId,
      );
      final perPilotRound = <String>{};
      for (final f in selected.where((f) => f.isSelected)) {
        expect(
          perPilotRound.add('${f.contestParticipationId}/${f.creditedRoundId}'),
          isTrue,
        );
      }
    });

    test('a restored contest with re-flights recomputes GliderScore\'s '
        'normalized scores and counts its better flight', () async {
      final plan = _mapped('draws_reference.json', 21);
      expect(plan.reflights, isNotEmpty);
      final done = await restore(plan) as core.CompetitionRestored;

      final flights = await repository.flightResultRepository.listForContest(
        done.contestId,
      );
      final claimants = <core.Id, Set<core.Id>>{};
      for (final reFlight in await repository.reFlightRepository.listForContest(
        done.contestId,
      )) {
        for (final p
            in await repository.reFlightParticipantRepository.listForReFlight(
              reFlight.id,
            )) {
          if (p.role == core.ReFlightParticipantRole.awarded) {
            claimants
                .putIfAbsent(reFlight.id, () => {})
                .add(p.contestParticipationId);
          }
        }
      }
      final byPlaceholder = {
        for (final p
            in await repository.scorePlaceholderRepository.listForContest(
              done.contestId,
            ))
          p.id: p,
      };
      final assignments = {
        for (final round in await repository.roundRepository.listForContest(
          done.contestId,
        ))
          for (final a
              in await repository.matrixAssignmentRepository.listLiveForRound(
                round.id,
              ))
            a.id: a,
      };

      // Each flight is normalized in its own group, as GliderScore does.
      final gliderScore = <core.Id, double>{};
      for (final flight in flights) {
        final official = (await repository.officialScoreRepository
            .currentForPlaceholders([
              flight.scorePlaceholderId,
            ]))[flight.scorePlaceholderId]!;
        final attempt = (await repository.scoreAttemptRepository.findById(
          official.scoreAttemptId,
        ))!;
        final expected = (attempt.rawComponents['normalised_score'] as num)
            .toDouble();
        gliderScore[flight.id] = expected;
        expect(
          flight.groupScore,
          closeTo(expected, 0.1),
          reason: 'flight ${flight.id}',
        );
      }

      // One flight counts per pilot and round; a pilot who was not awarded a
      // re-flight keeps the higher score, as GliderScore does.
      final byPilotRound = <String, List<core.FlightResult>>{};
      for (final f in flights) {
        byPilotRound
            .putIfAbsent(
              '${f.contestParticipationId}/${f.creditedRoundId}',
              () => [],
            )
            .add(f);
      }
      var withReflight = 0;
      for (final group in byPilotRound.values) {
        expect(group.where((f) => f.isSelected), hasLength(1));
        if (group.length < 2) continue;
        withReflight++;
        final selected = group.singleWhere((f) => f.isSelected);
        final later = group.firstWhere(
          (f) =>
              assignments[byPlaceholder[f.scorePlaceholderId]!.assignmentId]!
                  .flightSequence >
              1,
        );
        final claimed =
            claimants.values.any(
              (set) => set.contains(selected.contestParticipationId),
            ) &&
            identical(selected, later);
        if (!claimed) {
          expect(
            gliderScore[selected.id],
            group
                .map((f) => gliderScore[f.id]!)
                .reduce((a, b) => a > b ? a : b),
          );
        }
      }
      expect(withReflight, greaterThan(0));
    });

    test('a re-flight member the file contradicts is refused', () async {
      final plan = _mapped('draws_reference.json', 21);
      final r = plan.reflights.single;
      final broken = core.RestorePlan(
        sourceCompNo: plan.sourceCompNo,
        identity: plan.identity,
        status: plan.status,
        contest: plan.contest,
        draw: plan.draw,
        flights: plan.flights,
        reflights: [
          core.ReflightDraft(
            taskNo: r.taskNo,
            roundNo: r.roundNo,
            reflightNo: r.reflightNo,
            sourceGroupNo: r.sourceGroupNo,
            flownGroupNo: r.flownGroupNo,
            members: [
              for (final (i, m) in r.members.indexed)
                core.ReflightMemberDraft(
                  sourcePilotNo: m.sourcePilotNo,
                  role: m.role,
                  position: m.position,
                  // The first member claims no score although the file has one.
                  scored: i == 0 ? !m.scored : m.scored,
                ),
            ],
          ),
        ],
        retirements: plan.retirements,
        landing: plan.landing,
        trailingUnflownRounds: plan.trailingUnflownRounds,
        contentHash: plan.contentHash,
      );
      final result = await importer.importRestore(
        await planFor(broken),
        metadata: metadata(),
      );
      final failed = result as core.CompetitionRestoreFailed;
      expect(failed.code, core.RestoreFailure.comparisonFailed);
      expect(failed.mismatchCount, greaterThan(0));
      expect(await count('contests'), 0);
      expect(await count('official_scores'), 0);
    });

    test('a forced replacement needs exactly the matching stamp', () async {
      final plan = _mapped('reimport_no_compid.json', 19);
      final first =
          await restore(plan, completed: false) as core.CompetitionRestored;
      final other = _mapped('draws_reference.json', 21);
      final whole = await planFor(other);
      final forced = core.RestoreImportPlan(
        plan: other,
        profileIds: whole.profileIds,
        owner: signedIn,
        timezone: 'UTC',
        importOperationId: core.Id.create(),
        fileFingerprint: 'sha256:abc',
        toolVersion: '1.0.0',
        completed: true,
        confirmedReplace: true,
        updateContestId: first.contestId,
      );
      final result = await importer.importRestore(forced, metadata: metadata());
      expect(
        (result as core.CompetitionRefused).code,
        core.RestoreRefusal.notRestorable,
      );
      expect(await count('contests'), 1);
    });

    test('scores entered in Soar Score need confirming', () async {
      final v1 = _mapped('reimport_v1.json', 19);
      final first = await restore(v1, completed: false);
      final contestId = (first as core.CompetitionRestored).contestId;
      final scores = await repository.scorePlaceholderRepository.listForContest(
        contestId,
      );
      final open = scores.firstWhere(
        (p) => p.state == core.ScorePlaceholderState.notEntered,
        orElse: () => throw StateError('no open slot'),
      );
      await core.ScoresService(repository).enterOfficialScore(
        contestId,
        open.assignmentId,
        clientMutationId: 'later',
        baseScoreRevision: 0,
        components: const {'time_flown': 300, 'launch_height': 50},
        actorId: owner,
        metadata: metadata(),
      );
      final v2 = _mapped('reimport_v2.json', 19);
      final refused = await restore(v2, completed: false);
      expect(
        (refused as core.CompetitionRefused).code,
        core.RestoreRefusal.needsConfirmation,
      );
      final again = await restore(v2, completed: false, confirmed: true);
      expect(again, isA<core.CompetitionRestored>());
    });

    test('refuses a contest whose results are published', () async {
      // The publication table belongs to the server profile.
      await inst.close();
      inst = await Installation.open(backend, profile: DatabaseProfile.server);
      await SystemDataSeeder(inst.db).seed();
      importer = ContestImportRepository(inst.db);
      repository = Repository(inst.db);
      final plan = _mapped('reimport_v1.json', 19);
      final first =
          await restore(plan, completed: false) as core.CompetitionRestored;
      await inst.db.customStatement(
        'INSERT INTO publication_identities '
        '(id, contest_id, claim_status, visibility, published_at, revision) '
        "VALUES ('${core.Id.create().value}', '${first.contestId.value}', "
        "'Unclaimed', 'Public', '2026-05-01T00:00:00Z', 0)",
      );
      final result = await restore(_mapped('reimport_v2.json', 19));
      expect(
        (result as core.CompetitionRefused).code,
        core.RestoreRefusal.resultsPublished,
      );
    });

    test('refuses a contest that reached the server', () async {
      final first = await restore(
        _mapped('reimport_v1.json', 19),
        completed: false,
      ) as core.CompetitionRestored;
      await inst.db.customStatement(
        "UPDATE mutation_records SET outcome = 'Accepted' "
        "WHERE contest_id = '${first.contestId.value}' "
        'AND id IN (SELECT id FROM mutation_records WHERE contest_id = '
        "'${first.contestId.value}' LIMIT 1)",
      );
      final result = await restore(_mapped('reimport_v2.json', 19));
      expect(
        (result as core.CompetitionRefused).code,
        core.RestoreRefusal.contestSynced,
      );
    });

    test('a difference from GliderScore rolls everything back', () async {
      final good = _mapped('scores_reference.json', 35);
      final flights = [...good.flights];
      final f = flights.first;
      flights[0] = core.RestoredFlight(
        taskNo: f.taskNo,
        roundNo: f.roundNo,
        sourceGroupNo: f.sourceGroupNo,
        groupNo: f.groupNo,
        reflightNo: f.reflightNo,
        sourcePilotNo: f.sourcePilotNo,
        kind: f.kind,
        components: f.components,
        rawComponents: f.rawComponents,
        sourceRawScore: (f.sourceRawScore ?? 0) + 1,
      );
      final bad = core.RestorePlan(
        sourceCompNo: good.sourceCompNo,
        identity: good.identity,
        status: good.status,
        contest: good.contest,
        draw: good.draw,
        flights: flights,
        reflights: good.reflights,
        retirements: good.retirements,
        landing: good.landing,
        trailingUnflownRounds: good.trailingUnflownRounds,
        contentHash: 'other',
      );
      final result = await restore(bad);
      final failed = result as core.CompetitionRestoreFailed;
      expect(failed.code, core.RestoreFailure.comparisonFailed);
      expect(failed.mismatchCount, 1);
      expect(failed.mismatches.single.sourcePilotNo, f.sourcePilotNo);
      expect(await count('contests'), 0);
      expect(await count('official_scores'), 0);
      expect(await count('import_provenance'), 0);
    });

    test('every flight that differs is listed', () async {
      final good = _mapped('scores_reference.json', 35);
      final bad = core.RestorePlan(
        sourceCompNo: good.sourceCompNo,
        identity: good.identity,
        status: good.status,
        contest: good.contest,
        draw: good.draw,
        flights: [
          for (final f in good.flights)
            core.RestoredFlight(
              taskNo: f.taskNo,
              roundNo: f.roundNo,
              sourceGroupNo: f.sourceGroupNo,
              groupNo: f.groupNo,
              reflightNo: f.reflightNo,
              sourcePilotNo: f.sourcePilotNo,
              kind: f.kind,
              components: f.components,
              rawComponents: f.rawComponents,
              sourceRawScore: (f.sourceRawScore ?? 0) + 1,
            ),
        ],
        reflights: good.reflights,
        retirements: good.retirements,
        landing: good.landing,
        trailingUnflownRounds: good.trailingUnflownRounds,
        contentHash: 'other',
      );
      final failed = await restore(bad) as core.CompetitionRestoreFailed;
      expect(failed.mismatchCount, greaterThan(5));
      expect(failed.mismatches, hasLength(failed.mismatchCount));
    });

    test('finds an earlier restore without a CompID by number', () async {
      final plan = _mapped('reimport_no_compid.json', 19);
      await restore(plan, completed: false);
      final same = await importer.restoreTarget(signedIn, plan.identity);
      expect(same.kind, core.RestoreTargetKind.same);
      final other = await importer.restoreTarget(
        signedIn,
        core.RestoreIdentity(
          compNo: plan.identity.compNo,
          name: 'Another name',
          date: plan.identity.date,
        ),
      );
      expect(other.kind, core.RestoreTargetKind.numberMatch);
    });
  });

  group('stored flight scores against GliderScore NormalisedScore', () {
    // Per pilot and round, the selected flight's stored group score must be
    // GliderScore's NormalisedScore for the same flight. Re-flights with no
    // score (RawScore 0, declared but not flown) are not candidates.
    Future<Map<String, double>> soarScores(core.Id contestId) async {
      final rows = await inst.db
          .customSelect(
            'SELECT p.last_name AS pn, ro.ordinal AS rn, f.group_score AS gs '
            'FROM flight_results f '
            'JOIN contest_participations cp ON cp.id = f.contest_participation_id '
            'JOIN participant_profiles p ON p.id = cp.participant_profile_id '
            'JOIN rounds ro ON ro.id = f.credited_round_id '
            "WHERE f.contest_id = '${contestId.value}' AND f.is_selected",
          )
          .get();
      return {
        for (final r in rows)
          '${r.read<String>('pn')}|${r.read<int>('rn')}': r.read<double>('gs'),
      };
    }

    Map<String, double> gsScores(String file, int comp) {
      final rows = _snapshot(file).tables
          .firstWhere((t) => t.name == 'Scores')
          .rows
          .where((r) => r['CompNo'] == comp)
          .where((r) => '${r['Updated']}'.toLowerCase() == 'true')
          .where((r) => (r['RawScore'] as num) != 0 || r['ReFlightNo'] == 0);
      final latest = <String, int>{};
      final out = <String, double>{};
      for (final r in rows) {
        final key =
            'Pilot${r['PilotNo']}|${r['OriginalRoundNo'] ?? r['RoundNo']}';
        final reflight = (r['ReFlightNo'] as num).toInt();
        if ((latest[key] ?? -1) <= reflight) {
          latest[key] = reflight;
          out[key] = (r['NormalisedScore'] as num).toDouble();
        }
      }
      return out;
    }

    for (final comp in [16, 19, 29, 35]) {
      test('comp $comp matches on every selected flight', () async {
        final plan = _mapped('scores_reference.json', comp);
        final done = await restore(plan) as core.CompetitionRestored;
        final soar = await soarScores(done.contestId);
        final gs = gsScores('scores_reference.json', comp);
        expect(soar, isNotEmpty);
        for (final e in soar.entries) {
          expect(e.value, closeTo(gs[e.key]!, 0.51), reason: e.key);
        }
      });
    }

    // Built by hand from the FAI rules, not scored by GliderScore. The group
    // scores of 9401 are whole numbers, those of 9402 have one decimal.
    for (final (comp, type, table, tolerance) in [
      (9401, 'F3L', core.SystemLandingTables.resDistanceId, 0.51),
      (9402, 'F5L', core.SystemLandingTables.resStandardId, 0.051),
    ]) {
      test('synthetic $type comp $comp is restored and matches', () async {
        final plan = _mapped('res_synthetic.json', comp);
        final done = await restore(plan) as core.CompetitionRestored;
        final setup = await inst.db
            .customSelect(
              'SELECT p.type AS type, r.landing_table_id AS lt '
              'FROM contest_configuration_revisions r '
              'JOIN discipline_profiles p ON p.id = r.discipline_profile_id '
              "WHERE r.contest_id = '${done.contestId.value}'",
            )
            .getSingle();
        expect(setup.read<String>('type'), type);
        expect(setup.read<String>('lt'), table.value);
        final soar = await soarScores(done.contestId);
        final gs = gsScores('res_synthetic.json', comp);
        expect(soar, hasLength(plan.flights.length));
        for (final e in soar.entries) {
          expect(e.value, closeTo(gs[e.key]!, tolerance), reason: e.key);
        }
      });
    }

    // Real competitions. Comp 20 records times to two decimals and scores to
    // one, and GliderScore normalises the rounded raw score.
    for (final (comp, type, table, tolerance) in [
      (20, 'F3J', core.SystemLandingTables.f3jStandardId, 0.25),
      (2, 'ThermalDuration', null, 0.51),
      (23, 'ALES', core.SystemLandingTables.alesStandardId, 0.51),
    ]) {
      test('$type comp $comp is restored and matches', () async {
        final plan = _mapped('duration_reference.json', comp);
        final done = await restore(plan) as core.CompetitionRestored;
        expect(done.flightCount, plan.flights.length);
        final setup = await inst.db
            .customSelect(
              'SELECT p.type AS type, r.landing_table_id AS lt '
              'FROM contest_configuration_revisions r '
              'JOIN discipline_profiles p ON p.id = r.discipline_profile_id '
              "WHERE r.contest_id = '${done.contestId.value}'",
            )
            .getSingle();
        expect(setup.read<String>('type'), type);
        final pinned = setup.read<String>('lt');
        if (table != null) {
          expect(pinned, table.value);
        } else {
          // A table of metres no Thermal table has: the file's own.
          final entry = await inst.db
              .customSelect(
                'SELECT name FROM landing_tables '
                "WHERE id = '$pinned' AND owner_account_id IS NOT NULL",
              )
              .getSingle();
          expect(entry.read<String>('name'), 'F3J Enter Dist');
        }
        final soar = await soarScores(done.contestId);
        final gs = gsScores('duration_reference.json', comp);
        expect(soar, hasLength(plan.flights.length));
        for (final e in soar.entries) {
          expect(e.value, closeTo(gs[e.key]!, tolerance), reason: e.key);
        }
      });
    }

    test('an F3L penalty comes off the total of the pilot', () async {
      final done = await restore(
        _mapped('res_synthetic.json', 9401),
      ) as core.CompetitionRestored;
      final rows = await inst.db
          .customSelect(
            'SELECT p.last_name AS pn, s.penalty_total AS pt '
            'FROM participation_standings s '
            'JOIN contest_participations cp '
            'ON cp.id = s.contest_participation_id '
            'JOIN participant_profiles p ON p.id = cp.participant_profile_id '
            "WHERE s.contest_id = '${done.contestId.value}'",
          )
          .get();
      expect(
        {
          for (final r in rows)
            if (r.read<double>('pt') != 0)
              r.read<String>('pn'): r.read<double>('pt'),
        },
        {'Pilot2403': 100},
      );
    });

    test('an F3L time with a fraction is restored', () async {
      final snapshot = _snapshot('res_synthetic.json');
      List<Map<String, Object?>> rows(String name) =>
          snapshot.tables.firstWhere((t) => t.name == name).rows;
      rows('Dur')
              .firstWhere((r) => r['CompNo'] == 9401)['durDecimalsForTiming'] =
          1;
      // 5:55.4 and a landing of 96: 355.4 * 2 + 96.
      rows('Scores').first.addAll({'Time1Mins': 555.4, 'RawScore': 806.8});
      final plan = const core.GliderScoreRestoreMapper()
          .map(snapshot)
          .firstWhere((p) => p.sourceCompNo == 9401);
      final done = await restore(plan);
      expect(done, isA<core.CompetitionRestored>());
      final stored = await inst.db
          .customSelect('SELECT components AS c FROM official_scores')
          .get();
      expect([
        for (final r in stored)
          (jsonDecode(r.read<String>('c')) as Map)['time_flown'],
      ], contains(355.4));
    });

    test('an unflown F3L draw is pinned to the table of its file', () async {
      final snapshot = _snapshot('res_synthetic.json');
      List<Map<String, Object?>> rows(String name) =>
          snapshot.tables.firstWhere((t) => t.name == name).rows;
      for (final row in rows('Scores')) {
        row.addAll({
          'Updated': 'False',
          'Time1Mins': 0,
          'Landing': 0,
          'Penalty': 0,
          'RawScore': 0,
          'NormalisedScore': 0,
        });
      }
      rows('LndgPoints').firstWhere(
        (r) => r['LndgNo'] == 2 && r['Distance'] == 5,
      )['Points'] = 10;
      final plan = const core.GliderScoreRestoreMapper()
          .map(snapshot)
          .firstWhere((p) => p.sourceCompNo == 9401);
      final done = await restore(plan) as core.CompetitionRestored;
      final entry = await inst.db
          .customSelect(
            'SELECT t.name AS name, l.point_value AS points '
            'FROM contest_configuration_revisions r '
            'JOIN landing_tables t ON t.id = r.landing_table_id '
            'JOIN landing_results l ON l.landing_table_id = t.id '
            "WHERE r.contest_id = '${done.contestId.value}' "
            "AND l.entry_key = 'gs_5'",
          )
          .getSingle();
      expect(entry.read<String>('name'), 'F3J Enter Dist');
      expect(entry.read<int>('points'), 10);
    });

    test('a wrong F3L raw score refuses the whole competition', () async {
      final snapshot = _snapshot('res_synthetic.json');
      final scores = snapshot.tables.firstWhere((t) => t.name == 'Scores');
      scores.rows.first['RawScore'] = 807;
      final plan = const core.GliderScoreRestoreMapper()
          .map(snapshot)
          .firstWhere((p) => p.sourceCompNo == 9401);
      final failed = await restore(plan) as core.CompetitionRestoreFailed;
      expect(failed.code, core.RestoreFailure.comparisonFailed);
      expect(await count('contests'), 0);
      expect(await count('official_scores'), 0);
    });

    test('comp 21: only the re-flight selection rule differs', () async {
      // Soar Score keeps the higher normalised flight of a re-flown pilot
      // (one rule for all disciplines, docs/reflights); GliderScore's own
      // normalised score is for the latest re-flight. Pilots 75 and 121 in
      // round 8 are the known cases; any other difference is a regression.
      final plan = _mapped('draws_reference.json', 21);
      final done = await restore(plan) as core.CompetitionRestored;
      final soar = await soarScores(done.contestId);
      final gs = gsScores('draws_reference.json', 21);
      final differing = {
        for (final e in soar.entries)
          if ((e.value - gs[e.key]!).abs() > 0.51) e.key,
      };
      expect(differing, {'Pilot75|8', 'Pilot121|8'});
    });
  });
}

import 'package:soar_score_core/services/services.dart' as services;
import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../support/backends.dart';
import '../support/fixtures.dart';

void main() => forEachBackend(_tests);

void _tests(Backend backend) {
  late Installation inst;
  late Repository repository;
  late Map<String, core.Contest> contests;

  setUp(() async {
    inst = await Installation.open(backend);
    await SystemDataSeeder(inst.db).seed();
    repository = Repository(inst.db);
    await DemoDataSeeder(repository, localAccountId: core.Id.create()).seed();
    contests = {
      for (final c in await repository.contestRepository.getAll()) c.name: c,
    };
  });
  tearDown(() => inst.close());

  test('the completed contest has every round scored and results', () async {
    final contest = contests['Autumn F5J Classic']!;

    final scores = await services.ScoresService(repository).list(contest.id);
    expect(scores.rounds, hasLength(5));
    expect(scores.rounds.every((round) => round.isComplete), isTrue);

    final results = await services.ResultsService(repository).read(contest.id);
    expect(results.standings, hasLength(8));
    expect(results.isStale, isFalse);
    expect(contest.lifecycleState, core.LifecycleState.completed);
    expect(contest.scoringAccess, core.ScoringAccess.closed);
  });

  test('the running contest has partial progress and team standings', () async {
    final contest = contests['Mountain States Team F5J']!;

    final scores = await services.ScoresService(repository).list(contest.id);
    // The server's count of entered slots includes pending submissions and the
    // scored re-flight of round 5.
    expect(scores.rounds.map((r) => r.scored), [12, 12, 12, 12, 10, 0]);
    expect(contest.lifecycleState, core.LifecycleState.running);
    expect(contest.scoringAccess, core.ScoringAccess.open);

    final results = await services.ResultsService(repository).read(contest.id);
    expect(results.standings, isNotEmpty);
    expect(results.teams, hasLength(4));
  });

  test('keeps the corrected scores and their reasons', () async {
    final contest = contests['Autumn F5J Classic']!;
    final scores = await services.ScoresService(repository).list(contest.id);

    final corrected = scores.slots
        .where((slot) => slot.officialScore?.scoreRevision == 2)
        .toList();
    expect(corrected, hasLength(2));
    expect(
      corrected.map((slot) => slot.officialScore!.reason),
      unorderedEquals([
        'Timer misread',
        'Penalty removed: the timer slip was a misread',
      ]),
    );
  });

  test('drawn contests without scores stay Ready', () async {
    final contest = contests['Front Range F5J Open']!;

    expect(contest.lifecycleState, core.LifecycleState.ready);
    final scores = await services.ScoresService(repository).list(contest.id);
    expect(scores.slots.every((slot) => slot.officialScore == null), isTrue);
  });

  test('the running contest holds pending submissions and an open review', () async {
    final contest = contests['Mountain States Team F5J']!;
    final scores = await services.ScoresService(repository).list(contest.id);

    final pending = scores.slots
        // The locked score under review also has an attempt: it is official.
        .where(
          (slot) =>
              slot.pendingAttempt != null && slot.placeholder.lockedAt == null,
        )
        .toList();
    expect(pending, hasLength(4));
    expect(pending.every((slot) => slot.officialScore == null), isTrue);
    expect(
      pending.map((slot) => slot.placeholder.state),
      unorderedEquals([
        core.ScorePlaceholderState.submitted,
        core.ScorePlaceholderState.submitted,
        core.ScorePlaceholderState.submitted,
        core.ScorePlaceholderState.inReview,
      ]),
    );
    expect(
      pending.every(
        (slot) => slot.pendingAttempt!.authority == core.Authority.participant,
      ),
      isTrue,
    );

    final reviews = await repository.reviewRequestRepository.listOpenForContest(
      contest.id,
    );
    // The other open review is on a locked score (see the test below).
    final inReview = pending.singleWhere(
      (slot) => slot.placeholder.state == core.ScorePlaceholderState.inReview,
    );
    expect(
      reviews.map((r) => r.scorePlaceholderId),
      contains(inReview.placeholder.id),
    );
    expect(reviews, hasLength(2));

    // Pending scores are not official, so results and publication ignore them.
    final results = await services.ResultsService(repository).read(contest.id);
    expect(results.isStale, isFalse);
  });

  test(
    'the running contest holds one approved and one rejected review',
    () async {
      final contest = contests['Mountain States Team F5J']!;
      final scores = await services.ScoresService(repository).list(contest.id);
      final decided = <core.ReviewRequestState, core.ReviewRequest>{};
      for (final slot in scores.slots) {
        final review = await repository.reviewRequestRepository
            .listForScorePlaceholder(slot.placeholder.id);
        for (final r in review) {
          if (!r.isOpen) decided[r.state] = r;
        }
      }
      expect(
        decided.keys,
        unorderedEquals([
          core.ReviewRequestState.approved,
          core.ReviewRequestState.rejected,
        ]),
      );
      final approved = decided[core.ReviewRequestState.approved]!;
      final slot = scores.slots.singleWhere(
        (s) => s.placeholder.id == approved.scorePlaceholderId,
      );
      expect(slot.officialScore!.components, approved.proposedComponents);
      expect(
        slot.officialScore!.selectionOrigin,
        core.SelectionOrigin.reviewDecision,
      );
      // Each review has its request event as well as its decision.
      final events = await repository.auditEventRepository.listForContest(
        contest.id,
        action: core.AuditAction.scoreReview,
      );
      final reasons = events.map((e) => e.reason ?? '').toList();
      expect(
        reasons.where((r) => r.startsWith('review requested:')),
        hasLength(3),
      );
      expect(
        reasons.where((r) => r.startsWith('review approved:')),
        hasLength(1),
      );
      expect(
        reasons.where((r) => r.startsWith('review rejected:')),
        hasLength(1),
      );
      final rejected = decided[core.ReviewRequestState.rejected]!;
      expect(rejected.decisionMessage, isNotEmpty);
      final kept = scores.slots.singleWhere(
        (s) => s.placeholder.id == rejected.scorePlaceholderId,
      );
      expect(kept.placeholder.reviewClosedScoreRevision, isNotNull);
      expect(
        kept.officialScore!.components,
        isNot(rejected.proposedComponents),
      );
    },
  );

  test('the running contest holds an open review on a locked score', () async {
    final contest = contests['Mountain States Team F5J']!;
    final scores = await services.ScoresService(repository).list(contest.id);

    final locked = scores.slots
        .where(
          (slot) =>
              slot.placeholder.lockedAt != null &&
              slot.placeholder.state == core.ScorePlaceholderState.inReview,
        )
        .toList();
    expect(locked, hasLength(1));
    final reviews = await repository.reviewRequestRepository
        .listForScorePlaceholder(locked.single.placeholder.id);
    expect(reviews.single.isOpen, isTrue);
    expect(reviews.single.participantMessage, isNotEmpty);
    // Only that score is locked: the request did not lock the group or round.
    expect(
      scores.slots.where((s) => s.placeholder.lockedAt != null),
      hasLength(1),
    );
  });

  test('only the running contests have pending submissions', () async {
    for (final contest in contests.values) {
      if (contest.lifecycleState == core.LifecycleState.running) continue;
      expect(
        await repository.reviewRequestRepository.listOpenForContest(contest.id),
        isEmpty,
      );
    }
  });
}

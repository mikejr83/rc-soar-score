import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/soar_score_data.dart';
import 'package:test/test.dart';

import '../../support/acceptor_harness.dart';
import '../../support/backends.dart';

void main() => forEachBackend(_tests);

/// The demo contest's pending pilot submissions are written on the
/// installation with the director's authority, so the installation's upload
/// of them is accepted like any other change.
void _tests(Backend backend) {
  late AcceptorHarness harness;

  setUp(() async => harness = await AcceptorHarness.open(backend));
  tearDown(() => harness.close());

  test(
    'the server accepts the seeded pending submissions and review',
    () async {
      await DemoDataSeeder(
        harness.clientRepository,
        localAccountId: harness.account,
      ).seed();
      final running =
          (await harness.clientRepository.contestRepository.getAll())
              .firstWhere((c) => c.name == 'Mountain States Team F5J');

      // Throws unless every mutation of both scopes is accepted.
      // In the order the engine sends it (oldest first): the reviewed slots'
      // submissions come before the scores that adopt them.
      await harness.uploadAll(running.id, storedOrder: true);

      final placeholders =
          (await harness.server.stores.of('ScorePlaceholder').all())
              .cast<core.ScorePlaceholder>()
              .where((p) => p.contestId == running.id)
              .toList();
      expect(
        placeholders.where(
          (p) => p.state == core.ScorePlaceholderState.submitted,
        ),
        hasLength(3),
      );
      expect(
        placeholders.where(
          (p) => p.state == core.ScorePlaceholderState.inReview,
        ),
        // The pending slot under review and the locked score under review.
        hasLength(2),
      );
      // The pending ones, the open review's slot, the two reviewed slots and
      // the locked score's slot.
      final attempts = (await harness.server.stores.of('ScoreAttempt').all())
          .cast<core.ScoreAttempt>()
          .where((a) => a.authority == core.Authority.participant);
      expect(attempts, hasLength(7));
      // The two open requests (one on a locked score) and the two decided.
      expect(await harness.server.count('review_requests'), 4);

      final reviews = (await harness.server.stores.of('ReviewRequest').all())
          .cast<core.ReviewRequest>()
          .where((r) => r.contestId == running.id);
      final approved = reviews.singleWhere(
        (r) => r.state == core.ReviewRequestState.approved,
      );
      final rejected = reviews.singleWhere(
        (r) => r.state == core.ReviewRequestState.rejected,
      );
      final official = (await harness.server.stores.of('OfficialScore').all())
          .cast<core.OfficialScore>();
      core.OfficialScore current(core.Id placeholderId) => ([
        for (final o in official)
          if (o.scorePlaceholderId == placeholderId) o,
      ]..sort((a, b) => a.scoreRevision.compareTo(b.scoreRevision))).last;

      // Approved: the proposal became the official score.
      final adopted = current(approved.scorePlaceholderId);
      expect(adopted.selectionOrigin, core.SelectionOrigin.reviewDecision);
      expect(adopted.components, approved.proposedComponents);
      // Rejected: the original automatic score stands.
      final kept = current(rejected.scorePlaceholderId);
      expect(kept.selectionOrigin, core.SelectionOrigin.automatic);
      expect(kept.components['time_flown'], 480);
      expect(kept.components, isNot(rejected.proposedComponents));
      final rejectedSlot = placeholders.singleWhere(
        (p) => p.id == rejected.scorePlaceholderId,
      );
      expect(rejectedSlot.reviewClosedScoreRevision, kept.scoreRevision);
    },
  );
}

import '../workspace_fact_source.dart';
import '../workspace_facts.dart';
import 'attention_item.dart';
import 'attention_source.dart';

/// Score review requests waiting for the director's decision (#375). One row
/// counts them; the link opens the Scoring page at the earliest round with an
/// open request. Deciding the last request of a round removes it from the row.
///
/// A review list that could not be read is unavailable, never "none", except
/// for a contest that has [neverReachedService]: no request can exist on a
/// service that never received the contest. A contest that synced once and
/// has no sync lease now (a signed-out or expired session) is not that case.
class ReviewRequestsSource implements AttentionSource {
  const ReviewRequestsSource({this.neverReachedService = false});

  /// True when the contest has no account behind it and has never synced.
  final bool neverReachedService;

  /// How many pilots the detail names before it says "and N more".
  static const int namedPilots = 3;

  @override
  AttentionResult read(WorkspaceFacts facts) {
    if (facts.unavailable.contains(WorkspaceFactSource.reviews)) {
      return neverReachedService
          ? const AttentionResult()
          : const AttentionResult.unavailable();
    }
    final open = facts.openReviews;
    if (open.isEmpty) {
      return const AttentionResult();
    }
    final named = [
      for (final review in open.take(namedPilots))
        '${review.pilot}, round ${review.round}',
    ];
    final more = open.length - named.length;
    return AttentionResult(
      items: [
        AttentionItem(
          kind: AttentionKind.reviewRequests,
          count: open.length,
          title: open.length == 1
              ? '1 review request is open'
              : '${open.length} review requests are open',
          detail: [...named, if (more > 0) 'and $more more'].join('; '),
          linkLabel: 'Open in Scoring',
          scoringRound: open.first.round,
        ),
      ],
    );
  }
}

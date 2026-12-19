import '../workspace_fact_source.dart';
import '../workspace_facts.dart';
import 'attention_item.dart';
import 'attention_source.dart';

/// Score review requests waiting for the director's decision (#375). One row
/// counts them; the link opens the Scoring page at the earliest round with an
/// open request. Deciding the last request of a round removes it from the row.
///
/// A review list that could not be read is unavailable, never "none". There
/// is no exception for a contest that looks local: a restored contest keeps
/// its hosted id and a lost session looks the same, so nothing on the device
/// tells "never hosted" from "hosted, cannot reach it".
class ReviewRequestsSource implements AttentionSource {
  const ReviewRequestsSource();

  /// How many pilots the detail names before it says "and N more".
  static const int namedPilots = 3;

  @override
  AttentionResult read(WorkspaceFacts facts) {
    if (facts.unavailable.contains(WorkspaceFactSource.reviews)) {
      return const AttentionResult.unavailable();
    }
    final open = facts.openReviews;
    if (open.isEmpty) {
      return const AttentionResult();
    }
    final named = [
      for (final review in open.take(namedPilots))
        '${review.pilot}, round ${review.round}'
            '${review.locked ? ' (locked)' : ''}',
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

import 'package:equatable/equatable.dart';

import '../../sync/sync_scope_summary.dart';
import '../workspace_facts.dart';
import 'attention_item.dart';
import 'attention_source.dart';
import 'missing_scores_source.dart';
import 'review_requests_source.dart';

/// The needs-attention list for one set of facts.
///
/// The empty-state sentence says only what the sources can verify: the scores,
/// the review requests and, when the sync status is known and clean, the sync.
/// Each source that lands widens the sentence.
class NeedsAttention extends Equatable {
  const NeedsAttention({
    this.items = const [],
    this.complete = true,
    this.syncClaimed = false,
  });

  /// The sources the list reads, in the order their rows appear.
  static const List<AttentionSource> defaultSources = [
    MissingScoresSource(),
    ReviewRequestsSource(),
  ];

  /// The words under "Nothing needs attention".
  static const String emptyTitle = 'Nothing needs attention';

  /// Shown instead of the empty state when a source could not be read.
  static const String incompleteText =
      'Some of this could not be loaded, so it may be incomplete.';

  factory NeedsAttention.of(
    WorkspaceFacts facts, {
    List<AttentionSource> sources = defaultSources,
    SyncScopeSummary? syncSummary,
  }) {
    final items = <AttentionItem>[];
    var complete = true;
    for (final source in sources) {
      final result = source.read(facts);
      items.addAll(result.items);
      complete = complete && result.available;
    }
    return NeedsAttention(
      items: List.unmodifiable(items),
      complete: complete,
      syncClaimed: _syncClaimed(syncSummary),
    );
  }

  /// True when the empty state may say everything has synced: the scope's sync
  /// status is known and clean — nothing is waiting, nothing was refused for
  /// action or conflicted, the last sync completed, and the contest is not
  /// local only (#376). A null summary, a problem, a local-only contest, or a
  /// scope that never synced does not claim it.
  static bool _syncClaimed(SyncScopeSummary? summary) =>
      summary != null &&
      !summary.localOnly &&
      summary.problem == null &&
      summary.pendingChanges == 0 &&
      summary.rejectedChanges == 0 &&
      summary.conflicts == 0 &&
      summary.lastSyncedAt != null;

  final List<AttentionItem> items;

  /// False when a source could not be read; the list may be missing rows.
  final bool complete;

  /// True when the empty state may claim the sync is done with as well: the
  /// sync status was known and clean when the list was built (#376).
  final bool syncClaimed;

  bool get hasItems => items.isNotEmpty;

  /// True only when every source was read and found nothing.
  bool get isAllClear => items.isEmpty && complete;

  /// The quiet line beside the card title.
  String get summary => switch (items.length) {
    0 => isAllClear ? 'All clear' : 'Not available',
    1 => '1 item',
    final n => '$n items',
  };

  @override
  List<Object?> get props => [items, complete, syncClaimed];
}

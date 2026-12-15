import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../models/score_review.dart';
import '../status_chip.dart';

/// Where a review request stands, in words: waiting, approved, rejected with
/// the director's message, or closed without a decision.
class ReviewStatusCard extends StatelessWidget {
  const ReviewStatusCard({required this.request, super.key});

  final ScoreReviewRequest request;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final (title, body, icon) = switch (request.status) {
      ReviewStatus.open => (
        l10n.reviewPendingTitle,
        l10n.reviewPendingBody,
        Icons.rate_review_outlined,
      ),
      ReviewStatus.approved => (
        l10n.reviewApprovedTitle,
        l10n.reviewApprovedBody,
        Icons.check_circle_outline,
      ),
      ReviewStatus.rejected => (
        l10n.reviewRejectedTitle,
        l10n.reviewRejectedBody,
        Icons.highlight_off,
      ),
      ReviewStatus.superseded => (
        l10n.reviewSupersededTitle,
        l10n.reviewSupersededBody,
        Icons.info_outline,
      ),
    };
    return Semantics(
      liveRegion: true,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StatusChip(
                label: title,
                icon: icon,
                style: request.isOpen
                    ? StatusChipStyle.filled
                    : StatusChipStyle.tonal,
              ),
              const SizedBox(height: 10),
              Text(body, style: theme.textTheme.bodyMedium),
              if (request.status == ReviewStatus.rejected &&
                  (request.decisionMessage?.trim().isNotEmpty ?? false)) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.reviewDirectorMessage(request.decisionMessage!.trim()),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                l10n.reviewRequestedBy(request.requestedBy),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A plain notice card, for a review that cannot be requested.
class ReviewNoticeCard extends StatelessWidget {
  const ReviewNoticeCard({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    ),
  );
}

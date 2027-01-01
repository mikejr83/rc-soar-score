import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../services/scoring/row_save.dart';
import '../page_states/page_banner.dart';

/// A line of text with an icon, and an optional button, under the entry
/// fields. A question or a message, never a modal.
class ScoreInlineNote extends StatelessWidget {
  const ScoreInlineNote({
    super.key,
    required this.icon,
    required this.text,
    this.kind = PageBannerKind.neutral,
    this.actionLabel,
    this.onAction,
    this.actionKey,
    this.actionOrder = 9.5,
  });

  final IconData icon;
  final String text;
  final PageBannerKind kind;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Key? actionKey;

  /// Where the action sits in the Tab order of the row: after the penalties
  /// and before Save row.
  final double actionOrder;

  @override
  Widget build(BuildContext context) => _RowBanner(
    kind: kind,
    icon: icon,
    text: text,
    actions: [
      if (actionLabel != null)
        PageBannerAction(
          actionLabel!,
          onAction,
          key: actionKey,
          focusOrder: actionOrder,
        ),
    ],
  );
}

/// An error message over the entry fields: the error container, an error icon
/// and the full reason. Announced to screen readers.
class ScoreErrorBanner extends StatelessWidget {
  const ScoreErrorBanner({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) =>
      _RowBanner(kind: PageBannerKind.alert, icon: Icons.error, text: text);
}

/// A [PageBanner] card under the entry fields of a score row.
class _RowBanner extends StatelessWidget {
  const _RowBanner({
    required this.kind,
    required this.icon,
    required this.text,
    this.bannerKey,
    this.actions = const [],
    this.child,
  });

  final Widget? child;
  final PageBannerKind kind;
  final IconData icon;
  final String text;
  final Key? bannerKey;
  final List<PageBannerAction> actions;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10),
    child: PageBanner(
      key: bannerKey,
      kind: kind,
      shape: PageBannerShape.card,
      icon: icon,
      text: text,
      actions: actions,
      child: child,
    ),
  );
}

/// What a failed or conflicting save says, and what can be done. The typed
/// values are always kept.
class ScoreSaveBanner extends StatelessWidget {
  const ScoreSaveBanner({
    super.key,
    required this.save,
    required this.mine,
    required this.theirs,
    required this.onRetry,
    required this.onRefresh,
    required this.onKeepMine,
    required this.onTakeTheirs,
    this.comparison,
  });

  /// Both versions of a stale row side by side. Without it the banner's text
  /// lists them.
  final Widget? comparison;

  final RowSave save;
  final Map<String, Object?> mine;
  final Map<String, Object?>? theirs;
  final VoidCallback onRetry;
  final VoidCallback onRefresh;
  final VoidCallback onKeepMine;
  final VoidCallback onTakeTheirs;

  static String _summary(AppLocalizations words, Map<String, Object?>? c) {
    if (c == null || c.isEmpty) return words.scoreSaveNothingEntered;
    return c.entries.map((e) => '${e.key}: ${e.value}').join(', ');
  }

  @override
  Widget build(BuildContext context) {
    if (save.promotion) return _promotion(context);
    final words = AppLocalizations.of(context);
    switch (save.kind) {
      case RowSaveKind.stale:
        return _RowBanner(
          bannerKey: const ValueKey('score-stale'),
          kind: PageBannerKind.status,
          icon: Icons.sync_problem,
          text: comparison != null
              ? words.scoreStaleTitle
              : words.scoreSaveStaleText(
                  _summary(words, mine),
                  _summary(words, theirs),
                ),
          actions: [
            PageBannerAction(
              comparison != null
                  ? words.scoreStaleKeep
                  : words.scoreSaveKeepMine,
              onKeepMine,
              emphasis: PageBannerEmphasis.filled,
              key: const ValueKey('score-keep-mine'),
            ),
            PageBannerAction(
              comparison != null
                  ? words.scoreStaleTake
                  : words.scoreSaveTakeNewer,
              onTakeTheirs,
              emphasis: PageBannerEmphasis.outlined,
              key: const ValueKey('score-take-theirs'),
            ),
          ],
          child: comparison,
        );
      case RowSaveKind.failed:
        return _RowBanner(
          bannerKey: const ValueKey('score-save-failed'),
          kind: PageBannerKind.alert,
          icon: Icons.error_outline,
          text: words.scoreSaveNotSaved(save.message ?? ''),
          actions: [
            if (save.networkProblem)
              PageBannerAction(
                words.scoreSaveRetry,
                onRetry,
                emphasis: PageBannerEmphasis.filled,
                key: const ValueKey('score-retry'),
              )
            else
              PageBannerAction(
                words.scoreSaveRefresh,
                onRefresh,
                emphasis: PageBannerEmphasis.outlined,
                key: const ValueKey('score-refresh'),
              ),
          ],
        );
      case RowSaveKind.refused:
        return ScoreInlineNote(
          icon: Icons.error_outline,
          kind: PageBannerKind.alert,
          text: words.scoreSaveRefused(
            save.message ?? words.scoreSaveRefusedNoReason,
          ),
          actionLabel: words.scoreSaveRefresh,
          onAction: onRefresh,
        );
      case RowSaveKind.idle:
      case RowSaveKind.saving:
        return const SizedBox.shrink();
    }
  }

  /// What a refused or failed "Mark official" says. Nothing was typed over,
  /// so there is no Keep mine: the row shows the newer values, or Retry asks
  /// again.
  Widget _promotion(BuildContext context) {
    final words = AppLocalizations.of(context);
    switch (save.kind) {
      case RowSaveKind.failed:
        return _RowBanner(
          bannerKey: const ValueKey('score-mark-official-failed'),
          kind: PageBannerKind.alert,
          icon: Icons.error_outline,
          text: save.confirm && save.networkProblem
              ? words.scoreConfirmTryAgain
              : save.networkProblem
              ? words.scoreMarkOfficialTryAgain
              : save.confirm && save.message == null
              ? words.scoreConfirmReloadFailed
              : save.message == null
              ? words.scoreMarkOfficialReloadFailed
              : words.scoreMarkOfficialFailed(save.message!),
          actions: [
            PageBannerAction(
              save.networkProblem
                  ? words.scoreMarkOfficialRetry
                  : words.scoreMarkOfficialRefresh,
              save.networkProblem ? onRetry : onRefresh,
              emphasis: PageBannerEmphasis.filled,
              key: ValueKey(
                save.networkProblem ? 'score-retry' : 'score-refresh',
              ),
            ),
          ],
        );
      case RowSaveKind.refused:
      case RowSaveKind.stale:
        return ScoreInlineNote(
          icon: save.changed ? Icons.sync_problem : Icons.error_outline,
          kind: save.changed ? PageBannerKind.status : PageBannerKind.alert,
          text: save.changed && save.confirm
              ? words.scoreConfirmChanged
              : save.changed
              ? words.scoreMarkOfficialChanged
              : save.confirm && save.message != null
              ? words.scoreConfirmRefused(save.message!)
              : save.message == null
              ? words.scoreMarkOfficialRefusedNoReason
              : words.scoreMarkOfficialRefused(save.message!),
        );
      case RowSaveKind.idle:
      case RowSaveKind.saving:
        return const SizedBox.shrink();
    }
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/pilot_import/pilot_import.dart';
import '../gliderscore_import/import_ui.dart';
import '../new_contest/wizard_banner.dart';
import 'pilot_review_row.dart';
import 'pilot_review_texts.dart';

/// The review of the pilots a file holds: those who may be someone already in
/// the list, the new ones and the known ones, each with what happens to them.
/// Both import wizards and the CSV import use it.
class PilotImportReviewList extends StatelessWidget {
  const PilotImportReviewList({
    super.key,
    required this.controller,
    this.useOf,
    this.targets,
  });

  final PilotImportController controller;

  /// What the chosen competitions have to do with the pilot of a GliderScore
  /// number; null when only pilots are imported.
  final PilotUse? Function(int pilotNo)? useOf;

  /// Lets a message lead to a pilot, by GliderScore number.
  final ImportFocusTargets? targets;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final review = controller.review!;
    final draft = review.draft;
    final csv = controller.source == PilotImportSource.csv;
    final maybes = <int>[], news = <int>[], known = <int>[];
    for (final (i, match) in review.matches.indexed) {
      (match.isDuplicateInFile || match.kind == PilotMatchKind.likely
              ? maybes
              : match.kind == PilotMatchKind.exact
              ? known
              : news)
          .add(i);
    }
    final notes = PilotReviewTexts.notes(l10n, draft, csv: csv);
    final empty = review.matches.isEmpty;
    final sections = [
      if (!empty) _totals(context),
      if (empty)
        ImportCard(
          key: const ValueKey('pilot-import-empty'),
          child: Text(
            (csv ? PilotReviewTexts.csvRefusal(l10n, draft) : null) ??
                l10n.pilotImportNoPilots,
          ),
        ),
      if (maybes.isNotEmpty)
        _section(
          l10n.importWizardMaybeTitle,
          l10n.importWizardMaybeHint,
          maybes,
          key: const ValueKey('pilot-import-maybe'),
        ),
      if (news.isNotEmpty)
        _section(l10n.importWizardNewTitle, l10n.importWizardNewHint, news),
      if (known.isNotEmpty)
        _section(
          l10n.importWizardKnownTitle,
          l10n.importWizardKnownHint,
          known,
        ),
      if (notes.isNotEmpty)
        ImportCard(
          key: const ValueKey('pilot-import-notes'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ImportCountTitle(title: l10n.importWizardPilotNotes),
              for (final (icon, text) in notes) ...[
                const SizedBox(height: 12),
                ImportNote(icon: icon, text: text, iconSize: 20),
              ],
            ],
          ),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, section) in sections.indexed) ...[
          if (i > 0) const SizedBox(height: 20),
          section,
        ],
      ],
    );
  }

  /// The banners the state of the review itself calls for. The pages add
  /// their own; the CSV import, which has no remembered links, none.
  static List<Widget> banners(
    AppLocalizations l10n,
    PilotImportController controller, {
    required VoidCallback onReviewAgain,
  }) => [
    if (controller.changedDuringReview)
      WizardBanner(
        key: const ValueKey('pilot-import-changed'),
        tone: WizardBannerTone.error,
        icon: Icons.sync_problem,
        title: l10n.importWizardChangedTitle,
        body: controller.managedElsewhereRefused
            ? l10n.pilotImportManagedElsewhereNow
            : controller.linkReviewPending
            ? l10n.pilotImportLinkReviewPending
            : l10n.importWizardChangedBody,
        actions: [
          WizardBannerAction(
            key: const ValueKey('pilot-import-review-again'),
            label: l10n.pilotImportReviewAgain,
            onPressed: onReviewAgain,
          ),
        ],
      )
    else if (controller.needsOneTimeChoice)
      WizardBanner(
        key: const ValueKey('pilot-import-managed-elsewhere'),
        tone: WizardBannerTone.warning,
        icon: Icons.link_off,
        title: l10n.importWizardLinksTitle,
        body: l10n.pilotImportManagedElsewhere,
        actions: [
          WizardBannerAction(
            key: const ValueKey('pilot-import-without-links'),
            label: l10n.pilotImportWithoutLinks,
            onPressed: controller.importWithoutRememberedLinks,
          ),
        ],
      )
    else if (controller.importingWithoutLinks)
      WizardBanner(
        key: const ValueKey('pilot-import-without-links-active'),
        tone: WizardBannerTone.info,
        icon: Icons.link_off,
        title: l10n.importWizardWithoutLinksTitle,
        body: l10n.pilotImportWithoutLinksActive,
      ),
    if (controller.review case final review?
        when PilotReviewTexts.truncated(review.draft))
      WizardBanner(
        key: const ValueKey('pilot-import-truncated'),
        tone: WizardBannerTone.warning,
        icon: Icons.content_cut,
        title: l10n.importWizardTruncatedTitle,
        body: l10n.pilotImportTruncated,
      ),
  ];

  Widget _totals(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final plan = controller.plan;
    final draft = controller.review!.draft;
    final leftOut = draft.excludedTestUsers + draft.skipped.length;
    final totals = [
      (Icons.person_add_outlined, l10n.importWizardTotalNew(plan.added)),
      (Icons.edit_outlined, l10n.importWizardTotalUpdated(plan.updated)),
      if (plan.unchanged > 0)
        (Icons.check, l10n.importWizardTotalSame(plan.unchanged)),
      if (plan.skipped > 0)
        (Icons.block, l10n.importWizardTotalSkipped(plan.skipped)),
      if (leftOut > 0)
        (Icons.person_off_outlined, l10n.importWizardTotalLeftOut(leftOut)),
    ];
    return Semantics(
      container: true,
      liveRegion: true,
      label: l10n.importWizardPilotTotals,
      child: Wrap(
        key: const ValueKey('pilot-import-plan'),
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (icon, text) in totals)
            Container(
              constraints: const BoxConstraints(minHeight: 32),
              padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
              decoration: BoxDecoration(
                border: Border.all(color: scheme.outlineVariant),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(text, style: theme.textTheme.titleSmall),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _section(String title, String hint, List<int> rows, {Key? key}) {
    final matches = controller.review!.matches;
    return Column(
      key: key,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ImportGroupHeading(title: title, count: rows.length, hint: hint),
        const SizedBox(height: 8),
        ImportCard(
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (at, i) in rows.indexed) ...[
                if (at > 0) const Divider(height: 1),
                PilotReviewRow(
                  controller: controller,
                  index: i,
                  use: switch (matches[i].draft.sourcePilotNo) {
                    final no? => useOf?.call(no),
                    null => null,
                  },
                  focusNode: switch (matches[i].draft.sourcePilotNo) {
                    final no? => targets?.node(no),
                    null => null,
                  },
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

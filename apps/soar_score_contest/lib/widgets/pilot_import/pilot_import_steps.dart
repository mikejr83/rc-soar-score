import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/pilot_import/pilot_import.dart';
import '../gliderscore_import/import_ui.dart';
import 'pilot_review_texts.dart';

/// What a pilot import will do, before anything is written.
class PilotReviewStep extends StatelessWidget {
  const PilotReviewStep({
    super.key,
    required this.controller,
    required this.layout,
  });

  final PilotImportController controller;
  final ImportLayout layout;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (controller.step == PilotImportStep.applying) {
      return ImportProgressCard(
        title: l10n.pilotImportSaving,
        note: l10n.importWizardProgressNotePilots,
      );
    }
    final plan = controller.plan;
    if (!controller.savesAnything()) {
      return ImportEmptyCard(
        key: const ValueKey('pilot-import-nothing'),
        icon: Icons.check_circle_outline,
        title: l10n.importWizardNothingToDoTitle,
        body: l10n.importWizardNothingToDoPilots,
      );
    }
    final draft = controller.review!.draft;
    final columns = PilotReviewTexts.droppedColumns(draft);
    final stays = [
      if (columns.isNotEmpty) l10n.importWizardStaysColumns(columns.join(', ')),
      if (draft.excludedTestUsers > 0) l10n.importWizardStaysTest,
    ];
    return Column(
      key: const ValueKey('pilot-import-review'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ImportTileGrid(
          columns: layout.tileColumns,
          tiles: [
            ImportTile(
              Icons.person_add_outlined,
              l10n.importWizardTileAdded,
              '${plan.added}',
              hint: l10n.importWizardTileAddedSub,
              id: 'added',
            ),
            ImportTile(
              Icons.edit_outlined,
              l10n.importWizardTileUpdated,
              '${plan.updated}',
              hint: l10n.importWizardTileUpdatedSub,
              id: 'updated',
            ),
            if (plan.unchanged > 0)
              ImportTile(
                Icons.check_circle_outline,
                l10n.importWizardResultUnchanged,
                '${plan.unchanged}',
                hint: l10n.importWizardTileUnchangedSub,
                id: 'unchanged',
              ),
            ImportTile(
              Icons.person_off_outlined,
              l10n.importWizardTileLeftOut,
              '${plan.skipped + draft.excludedTestUsers + draft.skipped.length}',
              hint: l10n.importWizardTileLeftOutSub,
              id: 'left-out',
            ),
          ],
        ),
        if (plan.added + plan.updated == 0) ...[
          const SizedBox(height: 20),
          const ImportLinksOnlyNote(),
        ],
        if (stays.isNotEmpty) ...[
          const SizedBox(height: 20),
          ImportCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ImportCountTitle(title: l10n.importWizardStaysTitle),
                const SizedBox(height: 4),
                Text(l10n.importWizardStaysHint, style: importMuted(context)),
                const SizedBox(height: 4),
                ImportBullets(items: stays),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// What a finished pilot import did.
class PilotSummaryStep extends StatelessWidget {
  const PilotSummaryStep({
    super.key,
    required this.controller,
    required this.layout,
  });

  final PilotImportController controller;
  final ImportLayout layout;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final outcome = controller.outcome!;
    final draft = controller.review!.draft;
    final notes = PilotReviewTexts.notes(l10n, draft, csv: false);
    String names(Iterable<ParticipantProfile> people) {
      final all = [for (final p in people) PilotReviewTexts.profileName(p)];
      return all.isEmpty ? l10n.importWizardNone : all.join(', ');
    }

    return Column(
      key: const ValueKey('pilot-import-summary'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ImportHeadline(
          title: l10n.importWizardDonePilots,
          body: l10n.importWizardDonePilotsBody(
            outcome.added.length,
            outcome.updated.length,
          ),
        ),
        const SizedBox(height: 20),
        ImportTileGroup(
          title: l10n.importWizardTilesPilots,
          columns: layout.tileColumns,
          tiles: [
            ImportTile(
              Icons.person_add_outlined,
              l10n.importWizardTileAdded,
              '${outcome.added.length}',
              id: 'added',
            ),
            ImportTile(
              Icons.edit_outlined,
              l10n.importWizardTileUpdated,
              '${outcome.updated.length}',
              id: 'updated',
            ),
            ImportTile(
              Icons.check_circle_outline,
              l10n.importWizardResultUnchanged,
              '${outcome.unchanged}',
              id: 'unchanged',
            ),
            ImportTile(
              Icons.person_off_outlined,
              l10n.importWizardTileLeftOutLong,
              '${outcome.skipped + draft.excludedTestUsers + draft.skipped.length}',
              id: 'left-out',
            ),
          ],
        ),
        const SizedBox(height: 20),
        ImportCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.importWizardFactAdded, style: importLabel(context)),
              Text(names(outcome.added)),
              const SizedBox(height: 12),
              Text(l10n.importWizardFactUpdated, style: importLabel(context)),
              Text(names(outcome.updated)),
            ],
          ),
        ),
        if (notes.isNotEmpty) ...[
          const SizedBox(height: 20),
          ImportCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ImportCountTitle(title: l10n.importWizardNotImportedTitle),
                for (final (icon, text) in notes) ...[
                  const SizedBox(height: 12),
                  ImportNote(icon: icon, text: text, iconSize: 20),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import '../../services/pilot_import/pilot_import.dart';
import '../gliderscore_import/import_ui.dart';
import 'pilot_picker_dialog.dart';
import 'pilot_review_texts.dart';

/// What the chosen competitions have to do with a pilot of the review.
typedef PilotUse = ({
  /// The competitions the pilot has a scored flight in.
  List<String> flew,

  /// The competitions the pilot is only drawn in.
  List<String> drawn,

  /// The competitions that cannot be imported while the pilot is skipped.
  List<String> dropped,
});

/// One pilot of the review. A new pilot or a certain match has a checkbox; one
/// who might be someone else, or whose link can be corrected, has a choice.
class PilotReviewRow extends StatelessWidget {
  const PilotReviewRow({
    super.key,
    required this.controller,
    required this.index,
    this.use,
    this.focusNode,
  });

  final PilotImportController controller;

  /// The pilot's place in [PilotImportReview.matches].
  final int index;
  final PilotUse? use;

  /// Focuses the row, so a message about the pilot can lead to it.
  final FocusNode? focusNode;

  /// Whether [match] is settled by a choice instead of a checkbox.
  static bool needsChoice(PilotMatch match) =>
      match.isDuplicateInFile ||
      match.kind == PilotMatchKind.likely ||
      match.remembered ||
      match.linkReview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selection = controller.selections[index];
    final match = selection.match;
    final draft = match.draft;
    final name = PilotReviewTexts.draftName(draft);
    final no = draft.sourcePilotNo ?? draft.sourceRow;
    final choice = needsChoice(match);
    final use = this.use;
    final small = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final who = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: theme.textTheme.bodyLarge),
        Text(
          [
            if (draft.sourcePilotNo != null)
              l10n.importWizardPilotNumber(draft.sourcePilotNo!)
            else if (draft.sourceRow != null)
              l10n.importWizardPilotRow(draft.sourceRow!),
            PilotReviewTexts.details(draft),
          ].where((s) => s.isNotEmpty).join(' · '),
          style: importMuted(context),
        ),
        if (choice && use != null && use.flew.isNotEmpty)
          Text(l10n.importWizardFlewIn(use.flew.join(', ')), style: small),
        if (choice && use != null && use.drawn.isNotEmpty)
          Text(l10n.importWizardDrawnIn(use.drawn.join(', ')), style: small),
      ],
    );
    final beside = choice ? _match(context) : _fields(context, match);
    final result = _result(l10n, selection);
    final notes = [
      if (match.sourceChanged) l10n.pilotImportSourceChanged,
      for (final change in match.sourceChanges)
        l10n.pilotImportSourceFieldChange(
          PilotReviewTexts.field(l10n, change.field),
          change.from ?? '—',
          change.to,
        ),
      if (match.linkReview) l10n.pilotImportLinkReview,
      if (PilotReviewTexts.countryBlank(draft)) l10n.importWizardCountryBlank,
    ];
    final dropped = use?.dropped ?? const <String>[];
    final row = Container(
      key: ValueKey('pilot-import-pilot-$no'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final checkbox = choice
                  ? null
                  : Checkbox(
                      key: ValueKey('pilot-import-row-$no'),
                      semanticLabel: l10n.importWizardChooseCompetition(name),
                      value: selection.choice != PilotImportChoice.skip,
                      onChanged: (value) => controller.choose(
                        index,
                        value != true
                            ? PilotImportChoice.skip
                            : match.kind == PilotMatchKind.exact
                            ? PilotImportChoice.update
                            : PilotImportChoice.add,
                      ),
                    );
              final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
              if (constraints.maxWidth / scale < 560) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (checkbox != null) ...[
                      checkbox,
                      const SizedBox(width: 4),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          who,
                          if (beside != null) ...[
                            const SizedBox(height: 8),
                            beside,
                          ],
                          const SizedBox(height: 8),
                          result,
                        ],
                      ),
                    ),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (checkbox != null) ...[checkbox, const SizedBox(width: 4)],
                  Expanded(flex: 5, child: who),
                  const SizedBox(width: 20),
                  Expanded(flex: 5, child: beside ?? const SizedBox.shrink()),
                  const SizedBox(width: 20),
                  SizedBox(
                    width: 150 * scale,
                    child: Align(
                      alignment: AlignmentDirectional.topStart,
                      child: result,
                    ),
                  ),
                ],
              );
            },
          ),
          for (final note in notes) ...[
            const SizedBox(height: 8),
            ImportNote(
              icon: Icons.info_outline,
              text: note,
              style: importMuted(context),
            ),
          ],
          if (choice) ...[const SizedBox(height: 10), _choices(context, no)],
          if (dropped.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              key: ValueKey('pilot-import-drops-$no'),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: scheme.errorContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Semantics(
                liveRegion: true,
                child: ImportNote(
                  icon: Icons.error,
                  iconColor: scheme.onErrorContainer,
                  text: l10n.importWizardRowDrops(
                    name,
                    dropped.join(', '),
                    draft.sourcePilotNo ?? 0,
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onErrorContainer,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
    final focusNode = this.focusNode;
    return focusNode == null
        ? row
        : Focus(focusNode: focusNode, skipTraversal: true, child: row);
  }

  /// Which details an update would add, for a certain match.
  Widget? _fields(BuildContext context, PilotMatch match) {
    if (match.kind != PilotMatchKind.exact) return null;
    final l10n = AppLocalizations.of(context);
    return Text(
      match.changes.isEmpty
          ? l10n.importWizardNoNewDetails
          : l10n.pilotImportWillUpdate(
              match.changes
                  .map((c) => PilotReviewTexts.field(l10n, c.field))
                  .join(', '),
            ),
      style: importMuted(context),
    );
  }

  /// Who the pilot may be, or is linked to.
  Widget? _match(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final match = controller.selections[index].match;
    final people = [
      for (final id in match.candidateIds) ?controller.review!.profile(id),
    ];
    final (icon, label) = match.remembered
        ? (Icons.link, l10n.importWizardLinked)
        : match.conflict || people.length > 1
        ? (Icons.call_split, l10n.importWizardMatchesDifferent)
        : people.isEmpty
        ? (Icons.content_copy, l10n.importWizardRepeat)
        : (Icons.compare_arrows, l10n.importWizardMaybeSame);
    final small = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: importLabel(context)),
              for (final p in people) ...[
                Text(
                  PilotReviewTexts.profileName(p),
                  style: theme.textTheme.bodyMedium,
                ),
                if (PilotReviewTexts.profileDetails(p).isNotEmpty)
                  Text(PilotReviewTexts.profileDetails(p), style: small),
              ],
              if (match.conflict) Text(l10n.pilotImportConflict, style: small),
              if (match.duplicateOfSourceRow != null)
                Text(
                  l10n.pilotImportCsvDuplicateOfRow(
                    match.duplicateOfSourceRow!,
                  ),
                  style: small,
                )
              else if (match.isDuplicateInFile)
                Text(l10n.pilotImportDuplicateInFile, style: small),
            ],
          ),
        ),
      ],
    );
  }

  Widget _result(AppLocalizations l10n, PilotImportSelection selection) {
    final match = selection.match;
    final (icon, label) = switch (selection.choice) {
      PilotImportChoice.skip => (Icons.block, l10n.importWizardResultSkipped),
      PilotImportChoice.add => (
        Icons.person_add_outlined,
        l10n.importWizardPilotAdded,
      ),
      PilotImportChoice.update when needsChoice(match) => (
        Icons.edit_outlined,
        l10n.importWizardPilotUpdates(
          PilotReviewTexts.profileName(_target(selection)),
        ),
      ),
      PilotImportChoice.update =>
        match.isUnchanged
            ? (Icons.check, l10n.importWizardPilotSame)
            : (Icons.edit_outlined, l10n.importWizardPilotUpdated),
    };
    return ImportStatusChip(
      field: l10n.importWizardPilotResult,
      icon: icon,
      label: label,
    );
  }

  ParticipantProfile? _target(PilotImportSelection selection) {
    final id =
        selection.targetProfileId ?? selection.match.candidateIds.firstOrNull;
    return id == null ? null : controller.review!.profile(id);
  }

  Widget _choices(BuildContext context, int? no) {
    final l10n = AppLocalizations.of(context);
    final selection = controller.selections[index];
    final match = selection.match;
    final name = PilotReviewTexts.draftName(match.draft);
    // A pilot whose link waits for a decision cannot be chosen for.
    if (match.linkReview) {
      return SizedBox.shrink(key: ValueKey('pilot-import-held-$no'));
    }
    final target = selection.choice == PilotImportChoice.update
        ? _target(selection)
        : null;
    final people = [
      for (final id in match.candidateIds) ?controller.review!.profile(id),
      // Someone picked from the whole list.
      if (target != null && !match.candidateIds.contains(target.id)) target,
    ];
    Widget option(
      String id,
      IconData icon,
      String label,
      bool on,
      VoidCallback f,
    ) => MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        child: ChoiceChip(
          key: ValueKey('pilot-import-choice-$no-$id'),
          avatar: on
              ? null
              : Icon(
                  icon,
                  size: 18,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          label: Text(label),
          selected: on,
          onSelected: (_) => f(),
        ),
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.importWizardChoiceLabel(name),
      child: Wrap(
        key: ValueKey('pilot-import-choice-$no'),
        spacing: 8,
        runSpacing: 8,
        children: [
          option(
            'skip',
            Icons.block,
            l10n.pilotImportChoiceSkip,
            selection.choice == PilotImportChoice.skip,
            () => controller.choose(index, PilotImportChoice.skip),
          ),
          option(
            'add',
            Icons.person_add_outlined,
            l10n.pilotImportChoiceAdd,
            selection.choice == PilotImportChoice.add,
            () => controller.choose(index, PilotImportChoice.add),
          ),
          for (final p in people)
            option(
              'update-${p.id.value}',
              Icons.edit_outlined,
              l10n.pilotImportChoiceUpdate(PilotReviewTexts.profileName(p)),
              target?.id == p.id,
              () => controller.choose(
                index,
                PilotImportChoice.update,
                target: p.id,
              ),
            ),
          // A remembered link can be corrected to anyone in the list.
          if (match.remembered)
            ActionChip(
              key: ValueKey('pilot-import-choice-$no-other'),
              avatar: Icon(
                Icons.person_search_outlined,
                size: 18,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              label: Text(l10n.importWizardChoiceOther),
              onPressed: () async {
                final picked = await showPilotPicker(
                  context,
                  pilotName: name,
                  participants: [...controller.review!.existing]
                    ..sort(
                      (a, b) =>
                          PilotReviewTexts.profileName(a)
                              .compareTo(PilotReviewTexts.profileName(b)),
                    ),
                );
                if (picked != null) {
                  controller.choose(
                    index,
                    PilotImportChoice.update,
                    target: picked.id,
                  );
                }
              },
            ),
        ],
      ),
    );
  }
}

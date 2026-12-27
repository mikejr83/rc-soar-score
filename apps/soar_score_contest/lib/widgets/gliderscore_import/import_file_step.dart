import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_api/soar_score_api.dart';

import '../../l10n/app_localizations.dart';
import '../../services/pilot_import/pilot_import.dart';
import '../../services/preferences/director_time.dart';
import '../api_error_text.dart';
import '../new_contest/wizard_banner.dart';
import 'import_ui.dart';

/// Where the file of an import is.
enum ImportFileState { none, readerMissing, reading, failed, read }

/// The first step of both GliderScore imports: choose the file, see it being
/// read, and what happens to it.
class ImportFileStep extends StatelessWidget {
  const ImportFileStep({
    super.key,
    required this.state,
    required this.layout,
    required this.onChoose,
    required this.onCancelReading,
    this.pilotsOnly = false,
    this.fileName,
    this.facts,
    this.readAt,
    this.competitions,
    this.pilots,
    this.readingStage,
  });

  final ImportFileState state;
  final ImportLayout layout;
  final VoidCallback onChoose;
  final VoidCallback onCancelReading;

  /// Whether only the pilots of the file are imported.
  final bool pilotsOnly;
  final String? fileName;
  final GliderScoreFileFacts? facts;
  final DateTime? readAt;
  final int? competitions;
  final int? pilots;

  /// What the reading is doing, in words.
  final String? readingStage;

  /// The banner that explains a file that cannot be read, if any.
  static WizardBanner? banner(
    AppLocalizations l10n, {
    required ImportFileState state,
    String? fileName,
    Object? error,
    required VoidCallback onChoose,
  }) => switch (state) {
    ImportFileState.readerMissing => WizardBanner(
      key: const ValueKey('import-reader-missing'),
      tone: WizardBannerTone.error,
      icon: Icons.error,
      title: l10n.importWizardReaderMissingTitle,
      body: l10n.importWizardReaderMissingBody,
    ),
    ImportFileState.failed => WizardBanner(
      key: const ValueKey('import-file-error'),
      tone: WizardBannerTone.error,
      icon: Icons.error,
      title: fileName == null
          ? l10n.importWizardFileErrorNoName
          : l10n.importWizardFileErrorTitle(fileName),
      body: [
        l10n.importWizardFileErrorBody,
        if (error is ApiHttpError && error.error?.code == 'import_unavailable')
          l10n.pilotImportUnavailable
        else if (error != null)
          l10n.importWizardErrorDetail(apiErrorText(error)),
      ].join('\n'),
      actions: [
        WizardBannerAction(
          key: const ValueKey('import-choose-again'),
          label: l10n.importWizardChooseDifferent,
          onPressed: onChoose,
        ),
      ],
    ),
    _ => null,
  };

  /// `4.2 MB`, or `640 KB` for a small file.
  static String size(AppLocalizations l10n, int bytes) {
    final number = NumberFormat.decimalPatternDigits(
      locale: l10n.localeName,
      decimalDigits: bytes < 10 * 1024 * 1024 && bytes >= 1024 * 1024 ? 1 : 0,
    );
    return bytes >= 1024 * 1024
        ? l10n.importWizardFileSizeMb(number.format(bytes / (1024 * 1024)))
        : l10n.importWizardFileSizeKb(number.format((bytes / 1024).ceil()));
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (state == ImportFileState.reading)
        _reading(context)
      else
        _file(context),
      const SizedBox(height: 20),
      _facts(context),
    ],
  );

  Widget _reading(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ImportCard(
      key: const ValueKey('import-reading'),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: scheme.surfaceContainer,
                foregroundColor: scheme.onSurfaceVariant,
                child: const Icon(Icons.description_outlined, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.competitionImportReading(fileName ?? ''),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        readingStage ?? '',
                        key: const ValueKey('import-reading-stage'),
                        style: importMuted(context),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton(
                key: const ValueKey('import-cancel-reading'),
                onPressed: onCancelReading,
                child: Text(l10n.competitionImportCancelReading),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // The reader answers in one go, so how far it is isn't known.
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              minHeight: 6,
              semanticsLabel: l10n.importWizardStatusReading,
            ),
          ),
          const SizedBox(height: 14),
          ImportNote(
            icon: Icons.info_outline,
            iconSize: 16,
            text: l10n.importWizardReadNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _file(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = fileName ?? '';
    final problem =
        state == ImportFileState.failed ||
        state == ImportFileState.readerMissing;
    final (icon, title, hint) = switch (state) {
      ImportFileState.read => (
        Icons.task_outlined,
        name,
        [
          if (facts != null) ...[size(l10n, facts!.bytes), facts!.folder],
          if (readAt != null)
            l10n.importWizardFileReadAt(
              DirectorTime.clockOf(context)(readAt!.toUtc()),
            ),
          if (competitions != null)
            l10n.importWizardFileCompetitions(competitions!),
          if (pilots != null) l10n.importWizardFilePilots(pilots!),
        ].join(' · '),
      ),
      ImportFileState.failed when fileName != null => (
        Icons.block,
        l10n.importWizardFileErrorCard(name),
        l10n.importWizardNoFileHint,
      ),
      ImportFileState.readerMissing => (
        Icons.error_outline,
        l10n.importWizardReaderMissingCard,
        l10n.importWizardReaderMissingHint,
      ),
      _ => (
        Icons.description_outlined,
        l10n.importWizardNoFileCard,
        l10n.importWizardNoFileHint,
      ),
    };
    final label =
        state == ImportFileState.none || state == ImportFileState.readerMissing
        ? l10n.pilotImportChooseButton
        : l10n.importWizardChooseDifferent;
    final onPressed = state == ImportFileState.readerMissing ? null : onChoose;

    // One filled button to an area: the footer has it for this step.
    final button = FilledButton.tonalIcon(
      key: const ValueKey('import-choose-file'),
      onPressed: onPressed,
      icon: const Icon(Icons.folder_open, size: 18),
      label: Text(label),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          key: const ValueKey('import-file-title'),
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Text(hint, style: importMuted(context)),
      ],
    );
    final badge = Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: problem ? scheme.errorContainer : scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        size: 26,
        color: problem ? scheme.onErrorContainer : scheme.onSurfaceVariant,
      ),
    );
    return ImportCard(
      padding: const EdgeInsets.all(20),
      child: layout.isNarrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    badge,
                    const SizedBox(width: 16),
                    Expanded(child: words),
                  ],
                ),
                const SizedBox(height: 16),
                button,
              ],
            )
          : Row(
              children: [
                badge,
                const SizedBox(width: 16),
                Expanded(child: words),
                const SizedBox(width: 16),
                button,
              ],
            ),
    );
  }

  Widget _facts(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final facts = [
      (
        Icons.visibility_outlined,
        l10n.importWizardFactReadTitle,
        l10n.importWizardFactReadBody,
      ),
      (
        Icons.computer,
        l10n.importWizardFactLocalTitle,
        l10n.importWizardFactLocalBody,
      ),
      pilotsOnly
          ? (
              Icons.how_to_reg_outlined,
              l10n.importWizardFactPilotsTitle,
              l10n.importWizardFactPilotsBody,
            )
          : (
              Icons.contrast,
              l10n.importWizardFactWholeTitle,
              l10n.importWizardFactWholeBody,
            ),
    ];
    return ImportCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ImportCountTitle(title: l10n.importWizardFactsTitle),
          const SizedBox(height: 14),
          ImportGrid(
            columns: layout.isNarrow ? 1 : 3,
            spacing: 16,
            runSpacing: 16,
            children: [
              for (final (icon, title, text) in facts)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: theme.colorScheme.secondaryContainer,
                      foregroundColor: theme.colorScheme.onSecondaryContainer,
                      child: Icon(icon, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: theme.textTheme.titleSmall),
                          const SizedBox(height: 2),
                          Text(text, style: importMuted(context)),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
          if (!pilotsOnly) ...[
            const SizedBox(height: 14),
            ImportHintBox(icon: Icons.translate, child: _glossary(l10n)),
          ],
        ],
      ),
    );
  }

  /// The two words the wizard keeps apart, each in bold wherever the
  /// translation puts it.
  Widget _glossary(AppLocalizations l10n) {
    const mark = '\u0001';
    final parts = l10n
        .importWizardGlossary(
          '$mark${l10n.importWizardWordCompetition}$mark',
          '$mark${l10n.importWizardWordContest}$mark',
        )
        .split(mark);
    return Text.rich(
      TextSpan(
        children: [
          for (final (i, part) in parts.indexed)
            TextSpan(
              text: part,
              style: i.isOdd
                  ? const TextStyle(fontWeight: FontWeight.w500)
                  : null,
            ),
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../services/gliderscore_import/import_wizard_status.dart';
import '../../services/preferences/director_time.dart';
import 'import_ui.dart';

/// The quiet line in the shell header while a GliderScore import is open: that
/// nothing is written yet, that the import writes, or when it finished.
class ImportStatusLabel extends StatelessWidget {
  const ImportStatusLabel({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: ImportWizardStatus.current,
    builder: (context, _) {
      final l10n = AppLocalizations.of(context);
      final theme = Theme.of(context);
      final color = theme.colorScheme.onSurfaceVariant;
      final status = ImportWizardStatus.current;
      final (icon, text) = switch (status.phase) {
        ImportWizardPhase.preparing => (
          Icons.lock_outline,
          ImportLayout.of(context) == ImportLayout.wide
              ? l10n.importWizardTrust
              : l10n.importWizardTrustShort,
        ),
        ImportWizardPhase.writing => (
          Icons.sync,
          l10n.importWizardTrustWriting,
        ),
        ImportWizardPhase.finished => (
          Icons.check_circle_outline,
          status.finishedAt == null
              ? l10n.importWizardStatusFinished
              : l10n.importWizardTrustDone(
                  DirectorTime.clockOf(context)(status.finishedAt!.toUtc()),
                ),
        ),
      };
      return Semantics(
        liveRegion: true,
        // A narrow window has room for the page's title only.
        child: LayoutBuilder(
          builder: (context, constraints) => constraints.maxWidth < 48
              ? const SizedBox.shrink()
              : Row(
                  key: const ValueKey('import-status'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 16, color: color),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        text,
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      );
    },
  );
}

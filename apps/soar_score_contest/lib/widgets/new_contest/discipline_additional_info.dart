import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../services/new_contest/wizard_discipline.dart';
import '../../services/new_contest/wizard_discipline_info.dart';

/// Shows the additional info of [discipline], one heading with its lines
/// under it, in a dialog the contest director can read while choosing.
Future<void> showDisciplineAdditionalInfo(
  BuildContext context,
  WizardDiscipline discipline,
) {
  final info = discipline.additionalInfo;
  if (info.isEmpty) {
    return Future.value();
  }
  final l10n = AppLocalizations.of(context);
  return showDialog<void>(
    context: context,
    builder: (context) => _DisciplineAdditionalInfoDialog(
      title: l10n.wizardDisciplineAdditionalInfoTitle(discipline.name),
      sections: info,
    ),
  );
}

class _DisciplineAdditionalInfoDialog extends StatelessWidget {
  const _DisciplineAdditionalInfoDialog({
    required this.title,
    required this.sections,
  });

  final String title;
  final List<DisciplineAdditionalInfo> sections;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AlertDialog(
      key: const ValueKey('discipline-additional-info-dialog'),
      title: Text(title),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (index, section) in sections.indexed) ...[
                if (index > 0) const SizedBox(height: 16),
                Text(section.header, style: theme.textTheme.titleSmall),
                const SizedBox(height: 4),
                if (section.text != null) ...[
                  Text(section.text!, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 4),
                ],
                for (final (itemIndex, item) in section.items.indexed)
                  Padding(
                    key: ValueKey(
                      'discipline-additional-info-item-$index-$itemIndex',
                    ),
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Icon(
                            Icons.circle,
                            size: 6,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(item, style: theme.textTheme.bodyMedium),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonClose),
        ),
      ],
    );
  }
}

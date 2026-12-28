import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import 'pilot_review_texts.dart';

/// Asks which of [participants] the pilot called [pilotName] is. Null when
/// the director chose nobody.
Future<ParticipantProfile?> showPilotPicker(
  BuildContext context, {
  required String pilotName,
  required List<ParticipantProfile> participants,
}) => showDialog<ParticipantProfile>(
  context: context,
  builder: (_) =>
      _PilotPicker(pilotName: pilotName, participants: participants),
);

class _PilotPicker extends StatefulWidget {
  const _PilotPicker({required this.pilotName, required this.participants});

  final String pilotName;
  final List<ParticipantProfile> participants;

  @override
  State<_PilotPicker> createState() => _PilotPickerState();
}

class _PilotPickerState extends State<_PilotPicker> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final wanted = _search.trim().toLowerCase();
    final found = [
      for (final p in widget.participants)
        if ('${PilotReviewTexts.profileName(p)} '
                '${PilotReviewTexts.profileDetails(p)}'
            .toLowerCase()
            .contains(wanted))
          p,
    ];
    return AlertDialog(
      key: const ValueKey('pilot-picker'),
      title: Text(l10n.importWizardPickerTitle(widget.pilotName)),
      content: SizedBox(
        width: 440,
        height: 420,
        child: Column(
          children: [
            TextField(
              key: const ValueKey('pilot-picker-search'),
              autofocus: true,
              decoration: InputDecoration(
                labelText: l10n.importWizardPickerSearch,
                prefixIcon: const Icon(Icons.search),
              ),
              onChanged: (value) => setState(() => _search = value),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: found.isEmpty
                  ? Center(child: Text(l10n.importWizardPickerNone))
                  : ListView.builder(
                      itemCount: found.length,
                      itemBuilder: (context, i) {
                        final details = PilotReviewTexts.profileDetails(
                          found[i],
                        );
                        return ListTile(
                          key: ValueKey('pilot-picker-${found[i].id.value}'),
                          title: Text(PilotReviewTexts.profileName(found[i])),
                          subtitle: details.isEmpty ? null : Text(details),
                          onTap: () => Navigator.of(context).pop(found[i]),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancelButton),
        ),
      ],
    );
  }
}

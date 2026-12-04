import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// The answer to "Re-fly whole group?".
enum ReFlyGroupAnswer {
  /// The whole group flies again.
  wholeGroup,

  /// Some of its pilots fly again in a group filled by a random draw.
  drawnGroup,
}

/// Asks whether the whole group is to be re-flown. Null for Cancel.
Future<ReFlyGroupAnswer?> askReFlyGroup(BuildContext context) async {
  final words = AppLocalizations.of(context);
  return showDialog<ReFlyGroupAnswer>(
    context: context,
    builder: (context) => AlertDialog(
      key: const ValueKey('refly-group-dialog'),
      icon: const Icon(Icons.replay),
      title: Text(words.reFlyDialogTitle),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Text(words.reFlyDialogBody),
      ),
      scrollable: true,
      actions: [
        TextButton(
          key: const ValueKey('refly-group-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        TextButton(
          key: const ValueKey('refly-group-no'),
          onPressed: () =>
              Navigator.of(context).pop(ReFlyGroupAnswer.drawnGroup),
          child: Text(words.reFlyDialogNo),
        ),
        FilledButton(
          key: const ValueKey('refly-group-yes'),
          onPressed: () =>
              Navigator.of(context).pop(ReFlyGroupAnswer.wholeGroup),
          child: Text(words.reFlyDialogYes),
        ),
      ],
    ),
  );
}

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Asks whether the whole group is to be re-flown. True for Yes.
///
/// "No" (a drawn re-flight group) joins with the draw page.
Future<bool> askReFlyGroup(BuildContext context) async {
  final words = AppLocalizations.of(context);
  final answer = await showDialog<bool>(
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
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const ValueKey('refly-group-yes'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(words.reFlyDialogYes),
        ),
      ],
    ),
  );
  return answer ?? false;
}

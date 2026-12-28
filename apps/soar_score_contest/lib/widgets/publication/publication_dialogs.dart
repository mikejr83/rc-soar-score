import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';
import 'publication_text.dart';

/// What the director confirmed in the publish dialog.
typedef PublishChoice = ({bool listPublicly});

/// Asks the director to confirm publishing [contest]: the contest revision
/// that goes out, who can see it afterwards and the update policy. Resolves
/// to null when cancelled.
///
/// [listPublicly] is the starting value of the checkbox that also lists the
/// publication on the public site; null leaves the checkbox out and the
/// publication keeps its current [visibility].
Future<PublishChoice?> confirmPublish(
  BuildContext context, {
  required Contest contest,
  required PublicationVisibility visibility,
  required String policyText,
  bool? listPublicly,
}) => showDialog<PublishChoice>(
  context: context,
  builder: (context) => _PublishDialog(
    contest: contest,
    visibility: visibility,
    policyText: policyText,
    listPublicly: listPublicly,
  ),
);

class _PublishDialog extends StatefulWidget {
  const _PublishDialog({
    required this.contest,
    required this.visibility,
    required this.policyText,
    required this.listPublicly,
  });

  final Contest contest;
  final PublicationVisibility visibility;
  final String policyText;
  final bool? listPublicly;

  @override
  State<_PublishDialog> createState() => _PublishDialogState();
}

class _PublishDialogState extends State<_PublishDialog> {
  late bool _listPublicly = widget.listPublicly ?? false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final visibility = _listPublicly
        ? PublicationVisibility.public
        : widget.visibility;
    return AlertDialog(
      key: const ValueKey('publish-dialog'),
      scrollable: true,
      title: Text(l10n.publishDialogTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.publishDialogBody),
          const SizedBox(height: 12),
          Text(
            key: const ValueKey('publish-dialog-revision'),
            l10n.publishDialogRevision('${widget.contest.revision}'),
          ),
          Text(
            key: const ValueKey('publish-dialog-visibility'),
            l10n.publishDialogVisibility(l10n.visibilityName(visibility)),
          ),
          Text(key: const ValueKey('publish-dialog-policy'), widget.policyText),
          if (widget.listPublicly != null) ...[
            const SizedBox(height: 8),
            CheckboxListTile(
              key: const ValueKey('publish-dialog-public'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(l10n.publishDialogListPublicly),
              subtitle: Text(l10n.publishDialogListPubliclyHint),
              value: _listPublicly,
              onChanged: (value) =>
                  setState(() => _listPublicly = value ?? false),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          key: const ValueKey('publish-dialog-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.publicationDialogCancel),
        ),
        FilledButton(
          key: const ValueKey('publish-dialog-confirm'),
          onPressed: () =>
              Navigator.of(context).pop((listPublicly: _listPublicly)),
          child: Text(l10n.publishDialogConfirm),
        ),
      ],
    );
  }
}

/// Asks the director to confirm listing the publication on the public site.
Future<bool> confirmMakePublic(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      key: const ValueKey('public-dialog'),
      title: Text(l10n.publicDialogTitle),
      content: Text(l10n.publicDialogBody),
      actions: [
        TextButton(
          key: const ValueKey('public-dialog-cancel'),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.publicationDialogCancel),
        ),
        FilledButton(
          key: const ValueKey('public-dialog-confirm'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.publicDialogConfirm),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Asks the director to confirm requesting delisting, with an optional
/// reason for the administrator. Resolves to null when cancelled, otherwise
/// to the reason (empty when none was given).
Future<String?> confirmRequestDelisting(BuildContext context) =>
    showDialog<String>(
      context: context,
      builder: (context) => const _DelistDialog(),
    );

class _DelistDialog extends StatefulWidget {
  const _DelistDialog();

  @override
  State<_DelistDialog> createState() => _DelistDialogState();
}

class _DelistDialogState extends State<_DelistDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      key: const ValueKey('delist-dialog'),
      title: Text(l10n.delistDialogTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.delistDialogBody),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('delist-dialog-reason'),
            controller: _reason,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: l10n.delistDialogReasonLabel,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          key: const ValueKey('delist-dialog-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.publicationDialogCancel),
        ),
        FilledButton(
          key: const ValueKey('delist-dialog-confirm'),
          onPressed: () => Navigator.of(context).pop(_reason.text.trim()),
          child: Text(l10n.delistDialogConfirm),
        ),
      ],
    );
  }
}

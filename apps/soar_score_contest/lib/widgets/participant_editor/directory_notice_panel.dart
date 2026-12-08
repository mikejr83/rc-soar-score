import 'package:material_ui/material_ui.dart';

import '../page_states/page_banner.dart';
import 'editor_banner.dart';

/// The notice that a listed pilot directory entry matches this profile and
/// offers the director to take the pilot's details (#651).
class DirectoryNoticePanel extends StatelessWidget {
  const DirectoryNoticePanel({
    required this.title,
    required this.useLabel,
    required this.keepLabel,
    required this.onUse,
    required this.onKeep,
    super.key,
  });

  /// The entry's name, already put into the localized sentence.
  final String title;

  /// The label of the primary action (take the pilot's details).
  final String useLabel;

  /// The label of the secondary action (keep the director's details).
  final String keepLabel;

  final VoidCallback onUse;
  final VoidCallback onKeep;

  @override
  Widget build(BuildContext context) => EditorBanner(
    kind: PageBannerKind.status,
    icon: Icons.person_search,
    title: title,
    actions: [
      EditorBannerAction(keepLabel, onKeep),
      EditorBannerAction(useLabel, onUse, icon: Icons.content_copy),
    ],
  );
}

import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';

/// The F3K penalties of the rules, folded away until opened. It is a
/// reference: the app never applies a penalty by itself.
class PenaltyGuidance extends StatelessWidget {
  const PenaltyGuidance({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final words = AppLocalizations.of(context);
    final style = theme.textTheme.bodySmall;
    final offences = [
      (300, words.scorePenaltyGuidePerson),
      (100, words.scorePenaltyGuideObject),
      (100, words.scorePenaltyGuideOutside),
      (100, words.scorePenaltyGuideRetrieve),
      (100, words.scorePenaltyGuideTime),
      (100, words.scorePenaltyGuideLastLaunch),
    ];
    return Theme(
      // The card already has a border.
      data: theme.copyWith(dividerColor: Colors.transparent),
      // Its ink has to show over the panel's own background.
      child: Material(
        type: MaterialType.transparency,
        child: ExpansionTile(
          key: const ValueKey('penalty-guidance'),
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: 4),
          title: Text(
            words.scorePenaltyGuidance,
            style: theme.textTheme.bodyMedium,
          ),
          children: [
            for (final (points, offence) in offences)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 44,
                      child: Text(
                        '$points',
                        style: style?.copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Expanded(child: Text(offence, style: style)),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            Text(words.scorePenaltyGuideNote, style: style),
          ],
        ),
      ),
    );
  }
}

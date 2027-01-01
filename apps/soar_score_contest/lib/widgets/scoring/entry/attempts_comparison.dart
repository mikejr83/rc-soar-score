import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/scoring/score_entry_area.dart';

/// Two versions of a flight side by side: the one typed here and the one
/// another device saved. A task that takes the times in any order compares
/// them from longest to shortest; another compares each place.
class AttemptsComparison extends StatelessWidget {
  const AttemptsComparison({
    super.key,
    required this.area,
    required this.mine,
    required this.theirs,
  });

  final AttemptsEntryArea area;
  final Map<String, Object?> mine;
  final Map<String, Object?> theirs;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final words = AppLocalizations.of(context);
    List<double?> ordered(Map<String, Object?> components) {
      final times = area.timesOf(components);
      if (!area.anyOrder) return times;
      final sorted = times.nonNulls.toList()..sort((a, b) => b.compareTo(a));
      return [for (var i = 0; i < times.length; i++) sorted.elementAtOrNull(i)];
    }

    String time(double? seconds) => seconds == null
        ? '–'
        : seconds == 0
        ? '0'
        : area.clock(seconds);
    String penalty(Map<String, Object?> components) =>
        switch (components['cumulative_penalty']) {
          null => '–',
          0 => words.scorePenaltyRemoved,
          final points => '$points',
        };
    final a = ordered(mine);
    final b = ordered(theirs);
    final rows = [
      for (var i = 0; i < area.attemptCount; i++)
        (
          area.anyOrder ? words.scoreStaleTime(i + 1) : '${i + 1}',
          time(a[i]),
          time(b[i]),
        ),
      if (mine['cumulative_penalty'] != null ||
          theirs['cumulative_penalty'] != null)
        (words.scoreStalePenalty, penalty(mine), penalty(theirs)),
    ];
    final head = theme.textTheme.bodySmall;
    final body = theme.textTheme.bodyMedium?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    Widget cell(String text, TextStyle? style) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 4),
      child: Text(text, style: style),
    );
    return Column(
      key: const ValueKey('attempts-comparison'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (area.anyOrder) Text(words.scoreStaleAnyOrder, style: head),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Table(
            columnWidths: const {
              0: FlexColumnWidth(2),
              1: FlexColumnWidth(3),
              2: FlexColumnWidth(3),
            },
            children: [
              TableRow(
                children: [
                  cell(words.scoreStaleAttempt, head),
                  cell(words.scoreStaleYours, head),
                  cell(words.scoreStaleTheirs, head),
                ],
              ),
              for (final (label, yours, saved) in rows)
                TableRow(
                  children: [
                    cell(label, body),
                    cell(yours, body),
                    cell(
                      yours == saved ? saved : words.scoreStaleDiffers(saved),
                      yours == saved
                          ? body
                          : body?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

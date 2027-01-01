import 'package:soar_score_core/soar_score_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/scoring/attempts_draft.dart';
import '../../../services/scoring/score_entry_area.dart';
import '../../../services/scoring/time_entry.dart';

/// How a pilot's attempts add up to the raw score: each as typed and as
/// counted, the total, and the limit when it takes something off.
class AttemptsSumTable extends StatelessWidget {
  const AttemptsSumTable({
    super.key,
    required this.area,
    required this.draft,
    required this.saved,
  });

  final AttemptsEntryArea area;
  final AttemptsDraft draft;

  /// Whether what is typed is what is saved.
  final bool saved;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final words = AppLocalizations.of(context);
    final sum = area.breakdown(draft.times);
    final body = theme.textTheme.bodyMedium?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final muted = body?.copyWith(color: scheme.onSurfaceVariant);
    final strong = body?.copyWith(fontWeight: FontWeight.w600);
    Widget cell(String text, {TextStyle? style, bool end = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: Text(
        text,
        textAlign: end ? TextAlign.end : TextAlign.start,
        style: style ?? body,
      ),
    );
    String most(AttemptLine line) {
      final most = line.most;
      if (most == null) {
        return area.isCredited ? words.scoreTaskMostTarget : '–';
      }
      final time = TimeEntry.clock(most);
      return area.matchesByLength
          ? words.scoreSumMatched(time)
          : area.hasLadder
          ? words.scoreSumTarget(time)
          : time;
    }

    TableRow row(AttemptLine line) {
      final time = line.time;
      final typed = draft.texts[line.number - 1].trim();
      return TableRow(
        children: [
          cell('${line.number}'),
          cell(
            time == null
                ? (typed.isEmpty ? words.scoreSumNotFlown : typed)
                : time == 0
                ? words.scoreSumZero
                : area.clock(time),
            style: time == null ? muted : null,
          ),
          cell(most(line), style: muted),
          cell(
            time == null
                ? '–'
                : time == 0
                ? '0'
                : area.clock(line.counted),
            style: time != null && line.counted < time ? strong : null,
            end: true,
          ),
        ],
      );
    }

    Widget total(String label, String value, {TextStyle? style}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: style ?? body)),
          const SizedBox(width: 12),
          Text(value, style: style ?? body),
        ],
      ),
    );
    final raw = area.previewOf(draft);
    return Container(
      key: const ValueKey('attempts-sum'),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            saved ? words.scoreSumTitleSaved : words.scoreSumTitlePreview,
            style: theme.textTheme.labelLarge?.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 6),
          Table(
            columnWidths: const {
              0: FlexColumnWidth(2),
              1: FlexColumnWidth(3),
              2: FlexColumnWidth(3),
              3: FlexColumnWidth(2),
            },
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            children: [
              TableRow(
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: scheme.outlineVariant),
                  ),
                ),
                children: [
                  cell(words.scoreSumAttempt, style: muted),
                  cell(words.scoreSumTyped, style: muted),
                  cell(words.scoreSumMost, style: muted),
                  cell(words.scoreSumCounts, style: muted, end: true),
                ],
              ),
              for (final line in sum.lines) row(line),
            ],
          ),
          Divider(height: 9, color: scheme.outlineVariant),
          total(words.scoreSumTotal, '${sum.sum.toStringAsFixed(1)} s'),
          if (raw != null && sum.isLimited)
            total(
              words.scoreSumLimited(
                TimeEntry.clock(area.workingTimeSeconds!),
                sum.scoring,
              ),
              '${raw.toStringAsFixed(1)} s',
              style: muted,
            ),
          total(
            words.scoreSumRaw,
            raw == null ? '–' : words.scoreSumPoints(raw.toStringAsFixed(1)),
            style: strong,
          ),
        ],
      ),
    );
  }
}

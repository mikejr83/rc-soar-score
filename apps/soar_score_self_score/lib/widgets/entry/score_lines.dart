import 'package:material_ui/material_ui.dart';

/// How a score adds up: a name, a time and its points on each line.
class ScoreBreakdownLines extends StatelessWidget {
  const ScoreBreakdownLines(this.lines, {super.key});

  final List<({String name, String time, String points})> lines;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontSize: 15,
      height: 1.4,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    Widget cell(String text, {bool isEnd = false}) => Padding(
      padding: EdgeInsets.only(top: 2, bottom: 2, right: isEnd ? 0 : 10),
      child: Text(
        text,
        style: style,
        textAlign: isEnd ? TextAlign.end : TextAlign.start,
      ),
    );
    return Table(
      columnWidths: const {
        0: IntrinsicColumnWidth(),
        1: FlexColumnWidth(),
        2: IntrinsicColumnWidth(),
      },
      children: [
        for (final line in lines)
          TableRow(
            children: [
              cell(line.name),
              cell(line.time),
              cell(line.points, isEnd: true),
            ],
          ),
      ],
    );
  }
}

/// A score, large, with its name.
class ScoreLine extends StatelessWidget {
  const ScoreLine({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // At large text the value goes under its name.
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// A note about the score, with an icon; an error is also in its colour.
class ScoreNote extends StatelessWidget {
  const ScoreNote({
    required this.icon,
    required this.text,
    this.isError = false,
    super.key,
  });

  final IconData icon;
  final String text;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: isError ? scheme.error : scheme.onSurfaceVariant,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontSize: 15,
              height: 1.4,
              fontWeight: isError ? FontWeight.w600 : null,
              color: isError ? scheme.error : scheme.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}

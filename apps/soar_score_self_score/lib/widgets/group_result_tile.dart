import 'package:material_ui/material_ui.dart';
import 'package:soar_score_ui/soar_score_ui.dart';

import '../l10n/app_localizations.dart';
import '../l10n/zero_reason_label.dart';
import '../models/group_result_row.dart';
import 'status_chip.dart';

/// The widths of the group-results columns, shared by the header row and each
/// [GroupResultTile] so the columns line up. The table is fixed-width and
/// scrolls sideways on a narrow screen.
abstract final class GroupResultColumns {
  /// The pilot name, "(you)", chip and note.
  static const double name = 132;
  static const double time = 56;
  static const double height = 44;

  /// The landing points: at most three digits, e.g. `100`.
  static const double landing = 40;

  /// "No bonus" on two lines, shown when a pilot in the group has it.
  static const double noBonus = 48;
  static const double raw = 56;

  /// Room for the score and a re-flight indicator (`863 †`).
  static const double score = 62;

  /// Space between the name and the first column.
  static const double gap = 8;

  /// The full table width.
  static double all({bool noBonusColumn = false}) =>
      name +
      gap +
      time +
      height +
      landing +
      (noBonusColumn ? noBonus : 0) +
      raw +
      score;
}

/// One pilot's flight in the group results: name and number, a reason chip
/// when the flight is zero, unscored or under review, then the columns that
/// make up the score. The viewer's row carries a star, "(you)" and a leading
/// bar.
class GroupResultTile extends StatelessWidget {
  const GroupResultTile({
    required this.row,
    this.noBonusColumn = false,
    super.key,
  });

  final GroupResultRow row;

  /// Whether the table has the "No bonus" column.
  final bool noBonusColumn;

  static String _zeroLabel(AppLocalizations l10n, String? code) {
    final reason = zeroReasonLabel(l10n, code);
    // A recorded zero can have no reason code (confirmed with no flag).
    return reason == null
        ? l10n.groupZeroRecorded
        : l10n.groupZeroWithReason(reason);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = scheme.onSurfaceVariant;
    final emphasis = row.isYou ? FontWeight.w700 : FontWeight.w600;
    final chip = switch (row.kind) {
      GroupRowKind.scored => null,
      GroupRowKind.zero => StatusChip(
        label: _zeroLabel(AppLocalizations.of(context), row.zeroReason),
        icon: Icons.location_off_outlined,
        style: StatusChipStyle.tonal,
      ),
      GroupRowKind.noScore => const StatusChip(
        label: 'No score yet',
        icon: Icons.schedule,
        style: StatusChipStyle.quiet,
      ),
      GroupRowKind.retired => const StatusChip(
        label: 'Retired',
        icon: Icons.person_off_outlined,
        style: StatusChipStyle.quiet,
      ),
    };
    final note = switch (row.kind) {
      GroupRowKind.scored => null,
      GroupRowKind.zero => 'Time, height and landing are zeroed.',
      GroupRowKind.noScore => 'Not in the standings for this round.',
      GroupRowKind.retired => 'No flight expected after retirement.',
    };
    final numbers = BrandTypography.numbers.copyWith(
      fontWeight: row.isYou ? FontWeight.w700 : null,
      decoration: row.counts ? null : TextDecoration.lineThrough,
    );
    final tile = Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: scheme.outlineVariant),
          left: row.isYou
              ? BorderSide(color: scheme.onSurface, width: 4)
              : BorderSide.none,
        ),
      ),
      padding: EdgeInsets.fromLTRB(row.isYou ? 8 : 0, 10, 0, 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: GroupResultColumns.name,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  children: [
                    if (row.isYou) const Icon(Icons.star_outline, size: 18),
                    Text(
                      row.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: emphasis,
                        decoration: row.counts
                            ? null
                            : TextDecoration.lineThrough,
                      ),
                    ),
                    if (row.isYou)
                      Text(
                        '(you)',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    else
                      Text(
                        row.pilotNumber == null
                            ? ''
                            : 'Pilot ${row.pilotNumber}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                        ),
                      ),
                  ],
                ),
                if (chip != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: chip,
                  ),
                if (!row.counts)
                  Text(
                    AppLocalizations.of(context).reFlightNotCounted,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                if (note != null)
                  Text(
                    note,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                if (row.reviewPending) ...[
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: StatusChip(
                      label: 'Pending review',
                      icon: Icons.rate_review_outlined,
                    ),
                  ),
                  Text(
                    'The review keeps the original entry.',
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: GroupResultColumns.gap),
          if (row.reFlightGranted)
            // A re-flight was granted of this flight: it reads so in place of
            // the score pieces.
            SizedBox(
              width:
                  GroupResultColumns.all(noBonusColumn: noBonusColumn) -
                  GroupResultColumns.name -
                  GroupResultColumns.gap,
              child: Text(
                AppLocalizations.of(context).reFlightGrantedToPilot,
                textAlign: TextAlign.right,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          else ...[
            _Cell(GroupResultColumns.time, row.time, numbers),
            _Cell(
              GroupResultColumns.height,
              row.height == null ? null : '${row.height} m',
              numbers,
            ),
            _Cell(
              GroupResultColumns.landing,
              row.landing == null ? null : '${row.landing}',
              numbers,
            ),
            if (noBonusColumn)
              SizedBox(
                width: GroupResultColumns.noBonus,
                child: row.noLandingBonus
                    ? Align(
                        alignment: Alignment.centerRight,
                        child: Icon(
                          Icons.check,
                          size: 18,
                          semanticLabel: AppLocalizations.of(context)
                              .entryNoLandingBonusLabel,
                        ),
                      )
                    : null,
              ),
            _Cell(GroupResultColumns.raw, row.rawScore, numbers),
            _Cell(
              GroupResultColumns.score,
              row.score == null
                  ? null
                  : [
                      row.score!,
                      if (row.indicator case final indicator?) indicator.symbol,
                    ].join(' '),
              numbers,
            ),
          ],
        ],
      ),
    );
    // A flight the pilot's round score does not use is struck through and
    // greyed: both, so the state never rests on colour alone.
    if (row.counts) return tile;
    return Opacity(opacity: 0.55, child: tile);
  }
}

/// One value under a column heading; a dash when the value is absent.
class _Cell extends StatelessWidget {
  const _Cell(this.width, this.value, this.style);

  final double width;
  final String? value;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Text(value ?? '–', textAlign: TextAlign.right, style: style),
    );
  }
}

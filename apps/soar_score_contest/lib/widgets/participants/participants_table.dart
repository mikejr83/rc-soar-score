import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../services/new_contest/draft_participant.dart';
import '../../services/participants/participant_option.dart';
import '../../services/participants/participant_row.dart';
import 'participant_cells.dart';
import 'participant_editing.dart';
import 'participant_row_note_view.dart';
import 'participant_source_label.dart';

/// A table column: its header, minimum width, share of extra width and
/// cell.
class _Column {
  const _Column(this.header, this.minWidth, this.flex, this.cell);

  final String header;
  final double minWidth;
  final double flex;
  final Widget Function(BuildContext context, ParticipantCells cells) cell;
}

/// The inline-editable participant table for wide windows. Columns exist
/// only for the options turned on in step 3; when the window is narrower
/// than the columns need, the table scrolls sideways.
class ParticipantsTable extends StatelessWidget {
  const ParticipantsTable({
    super.key,
    required this.editing,
    required this.rows,
    required this.onToggleAll,
    this.selectable = true,
    this.actionsOf,
    this.remoteIds,
  });

  final ParticipantEditing editing;

  /// The rows to show (all, or only those needing fixes).
  final List<ParticipantRow> rows;

  final VoidCallback onToggleAll;

  /// Whether rows can be selected (a read-only list hides the checkboxes).
  final bool selectable;

  /// Optional row actions; omitted by the new-contest wizard.
  final Widget Function(ParticipantRow row)? actionsOf;

  /// The profile ids this device knows to be copies of a directory entry;
  /// present when a directory is available, null when there is none.
  final Set<String>? remoteIds;

  static const double _gap = 8;
  static const double _padding = 12;

  /// The Local/Remote chip beside the name, or none when there is no
  /// directory ([remoteIds] is null).
  Widget _sourceLabel(BuildContext context, ParticipantCells cells) {
    final l10n = AppLocalizations.of(context);
    final participant = cells.participant;
    final remote =
        participant is DraftParticipant &&
            participant.source == ParticipantSource.remote ||
        (remoteIds?.contains(participant.rowId) ?? false);
    return ClipRect(
      child: ParticipantSourceLabel(
        key: ValueKey('participant-source-${participant.rowId}'),
        icon: remote ? Icons.public_outlined : Icons.home_outlined,
        label: remote
            ? l10n.participantsLabelRemote
            : l10n.participantsLabelLocal,
      ),
    );
  }

  List<_Column> _columns(AppLocalizations l10n) => [
    // The number is the first thing a director reads about a pilot, so it
    // leads the row, right after the checkbox.
    if (editing.rules.has(ParticipantOption.pilotNumbers))
      _Column(
        editing.rules.numberHeader,
        110,
        0,
        (context, cells) => cells.number(context),
      ),
    _Column(l10n.participantColumnName, 130, 1.4, (context, cells) {
      final label = remoteIds == null ? null : _sourceLabel(context, cells);
      return IntrinsicWidth(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            cells.avatar(context),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  cells.nameBlock(context),
                  if (label != null) ...[const SizedBox(height: 4), label],
                ],
              ),
            ),
          ],
        ),
      );
    }),
    _Column(
      l10n.participantColumnEmail,
      170,
      1.3,
      (context, cells) => cells.emailCell(context),
    ),
    for (final option in ParticipantCells.columnsFor(editing))
      ...switch (option) {
        ParticipantOption.roles => [
          _Column(
            l10n.participantColumnRole,
            128,
            0,
            (context, cells) => cells.role(context),
          ),
        ],
        ParticipantOption.classes => [
          _Column(
            l10n.participantColumnClass,
            112,
            0,
            (context, cells) => cells.classification(context),
          ),
        ],
        ParticipantOption.teams => [
          _Column(
            l10n.participantColumnTeam,
            150,
            1.2,
            (context, cells) => cells.team(context),
          ),
        ],
        // The number column already leads the row.
        ParticipantOption.pilotNumbers => const [],
        ParticipantOption.models => [
          _Column(
            l10n.participantColumnModels,
            150,
            0,
            (context, cells) => cells.modelsCell(context),
          ),
        ],
      },
    _Column(
      l10n.participantColumnStatus,
      110,
      0,
      (context, cells) => cells.status(context),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final columns = _columns(l10n);
    final checkboxWidth = selectable ? 40.0 : 0.0;
    final minWidth =
        (actionsOf == null ? 0 : 48) +
        checkboxWidth +
        columns.fold<double>(0, (sum, column) => sum + column.minWidth) +
        _gap * columns.length +
        _padding * 2;
    final totalFlex = columns.fold<double>(0, (sum, c) => sum + c.flex);
    final all =
        rows.isNotEmpty &&
        rows.every((p) => editing.selected.contains(p.rowId));
    final some = rows.any((p) => editing.selected.contains(p.rowId));

    return Semantics(
      container: true,
      label: l10n.participantsTableLabel,
      child: Container(
        decoration: BoxDecoration(
          color: scheme.secondaryContainer,
          border: Border.all(color: scheme.outlineVariant),
          borderRadius: BorderRadius.circular(12),
        ),
        clipBehavior: Clip.antiAlias,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth < minWidth
                ? minWidth
                : constraints.maxWidth;
            final extra = width - minWidth;
            final widths = [
              for (final column in columns)
                column.minWidth +
                    (totalFlex == 0 ? 0 : extra * column.flex / totalFlex),
            ];

            Widget line({
              required List<Widget> cells,
              required Widget lead,
              double minHeight = 56,
              Color? color,
              bool divider = true,
              Key? key,
              Widget? note,
              Widget? actions,
            }) => Container(
              key: key,
              constraints: BoxConstraints(minHeight: minHeight),
              padding: const EdgeInsets.symmetric(
                horizontal: _padding,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: color,
                border: divider
                    ? Border(bottom: BorderSide(color: scheme.outlineVariant))
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (selectable)
                        SizedBox(width: checkboxWidth, child: lead),
                      for (final (index, cell) in cells.indexed) ...[
                        if (selectable || index > 0)
                          const SizedBox(width: _gap),
                        SizedBox(width: widths[index], child: cell),
                      ],
                      if (actionsOf != null)
                        SizedBox(width: 48, child: actions),
                    ],
                  ),
                  ?note,
                ],
              ),
            );

            final headerStyle = theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            );
            final table = SizedBox(
              width: width,
              child: Column(
                children: [
                  line(
                    minHeight: 48,
                    lead: Checkbox(
                      value: all ? true : (some ? null : false),
                      tristate: true,
                      semanticLabel: l10n.participantSelectAll,
                      onChanged: (_) => onToggleAll(),
                    ),
                    cells: [
                      for (final column in columns)
                        Semantics(
                          header: true,
                          child: Text(column.header, style: headerStyle),
                        ),
                    ],
                  ),
                  for (final (index, participant) in rows.indexed)
                    () {
                      final cells = ParticipantCells(editing, participant);
                      final style = cells.style;
                      final note = style.note;
                      return line(
                        key: ValueKey('row-${participant.rowId}'),
                        color: style.highlighted && !style.hasChanges
                            ? scheme.primaryContainer
                            : cells.selected
                            ? scheme.onSurface.withValues(alpha: 0.08)
                            : style.hasChanges
                            ? scheme.primary.withValues(alpha: 0.07)
                            : null,
                        note: note == null
                            ? null
                            : Padding(
                                padding: const EdgeInsets.only(
                                  top: 6,
                                  bottom: 2,
                                ),
                                child: ParticipantRowNoteView(
                                  note: note,
                                  rowId: participant.rowId,
                                ),
                              ),
                        divider: index < rows.length - 1,
                        lead: cells.checkbox(context),
                        actions: actionsOf?.call(participant),
                        cells: [
                          for (final column in columns)
                            column.cell(context, cells),
                        ],
                      );
                    }(),
                ],
              ),
            );
            return constraints.maxWidth < minWidth
                ? SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: table,
                  )
                : table;
          },
        ),
      ),
    );
  }
}

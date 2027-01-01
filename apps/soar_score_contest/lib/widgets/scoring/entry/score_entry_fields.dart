import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../services/scoring/score_entry_area.dart';
import '../../../services/scoring/score_entry_draft.dart';
import '../focus_step.dart';
import '../score_grid_columns.dart';
import 'duration_entry_fields.dart';

/// What an entry area's widgets need from the row they sit in.
abstract interface class ScoreEntryHost {
  ScoreGridMode get mode;

  /// Draws the keyboard path numbers over the controls.
  bool get focusOrder;

  /// Whether a score is entered for the flight, official or waiting.
  bool get isEntered;

  /// Where Enter goes after the last field, and where the cursor starts when
  /// no field can be typed in.
  FocusNode get penaltyNode;

  /// The key of the row's control [name].
  String keyOf(String name);

  /// Opens the row.
  void activateRow();

  /// Builds the row again after a change the draft does not report.
  void rebuild();
}

/// One heading of the entry area's columns: a name over its unit.
typedef ScoreEntryHeading = ({String title, String unit, double width});

/// One entry column of a row.
typedef ScoreEntryCell = ({double width, Widget child});

/// The widgets of a [ScoreEntryArea] in one pilot's row: the input cells, and
/// what the open row's panel adds for them. It owns the text controllers and
/// focus nodes of its fields; the row owns it and everything else.
abstract class ScoreEntryFields {
  ScoreEntryFields(this.host);

  /// The widgets for [area] and a [draft] it made.
  factory ScoreEntryFields.of(
    ScoreEntryArea area,
    ScoreEntryDraft draft,
    ScoreEntryHost host,
  ) => switch (area) {
    DurationEntryArea() => DurationEntryFields(area, draft, host),
  };

  final ScoreEntryHost host;

  /// Takes the row's [area] and [draft] after a rebuild. False when they are
  /// for other fields, and new ones have to be made.
  bool update(ScoreEntryArea area, ScoreEntryDraft draft);

  /// Writes what the draft holds now into the text fields.
  void sync();

  void dispose();

  /// Puts the cursor where entry starts.
  void focusFirst();

  /// Puts the cursor in [field], a score field's id.
  void focusField(String field);

  /// The input cells, in column order. [labels] draws each cell's name over
  /// it, for a layout without headings.
  List<ScoreEntryCell> cells(
    BuildContext context,
    MediumColumns medium, {
    required bool labels,
    required bool editable,
  });

  /// Messages about the typed values, over the panel.
  List<Widget> notes(BuildContext context, {required bool enabled});

  /// The entry area's own part of the panel, over the penalties.
  List<Widget> panel(BuildContext context, {required bool enabled});

  /// Why saving now would record a zero.
  String zeroReason(AppLocalizations words);

  /// How Enter moves, beside Save row.
  String enterHint(AppLocalizations words);

  // Shared parts of an input cell.

  /// The entry fields are 44 px tall with 17 px text in the medium table, 48
  /// px with 18 px text elsewhere.
  bool get _mediumFields => host.mode == ScoreGridMode.medium;
  double get _fieldFont => _mediumFields ? 17 : 18;
  double get _fieldHeight => _mediumFields ? 44 : 48;

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(4),
        borderSide: BorderSide(color: color, width: width),
      );

  @protected
  Widget caption(
    BuildContext context,
    String? text, {
    bool error = false,
    IconData? icon,
    Color? color,
    bool bold = false,
  }) {
    final theme = Theme.of(context);
    final tint =
        color ??
        (error ? theme.colorScheme.error : theme.colorScheme.onSurfaceVariant);
    final lead = icon ?? (error ? Icons.error : null);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 32),
      child: text == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (lead != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Icon(lead, size: 14, color: tint),
                    ),
                  Expanded(
                    child: Text(
                      text,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: tint,
                        height: 1.2,
                        fontWeight: bold ? FontWeight.w500 : null,
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  @protected
  Widget field(
    BuildContext context, {
    required Key key,
    required TextEditingController controller,
    required FocusNode node,
    required bool enabled,
    required TextInputType type,
    required List<TextInputFormatter> formatters,
    required ValueChanged<String> onChanged,
    required ValueChanged<String> onSubmitted,
    required bool invalid,
    String? suffix,
    required double order,
    required String badge,
    KeyEventResult Function(KeyEvent event)? onKey,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final input = TextField(
      key: key,
      controller: controller,
      focusNode: node,
      enabled: enabled,
      keyboardType: type,
      textInputAction: TextInputAction.next,
      inputFormatters: formatters,
      onTap: host.activateRow,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      // The design's field is 44 px (medium) or 48 px tall with 17 or 18 px
      // text. The line is pinned to the font size and the rest is padding, so
      // the border is drawn at that height whatever the font's own metrics
      // (a decoration's `constraints` reserve the room but leave the border
      // at the height of the text).
      style: TextStyle(fontSize: _fieldFont, height: 1),
      strutStyle: StrutStyle(
        fontSize: _fieldFont,
        height: 1,
        forceStrutHeight: true,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: !enabled,
        fillColor: scheme.onSurface.withValues(alpha: 0.06),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 10,
          vertical: (_fieldHeight - _fieldFont) / 2,
        ),
        suffixText: suffix,
        suffixStyle: TextStyle(
          fontSize: 14,
          height: 1,
          color: scheme.onSurfaceVariant,
        ),
        border: _border(invalid ? scheme.error : scheme.outline),
        enabledBorder: _border(
          invalid ? scheme.error : scheme.outline,
          invalid ? 2 : 1,
        ),
        disabledBorder: _border(Colors.transparent),
        focusedBorder: _border(scheme.primary, 3),
      ),
    );
    // Desktop themes use compact density, which takes 8 px off a field's
    // height. The design's heights are the standard ones.
    final sized = Theme(
      data: Theme.of(context).copyWith(visualDensity: VisualDensity.standard),
      child: input,
    );
    final keyed = onKey == null
        ? sized
        : Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: (node, event) => onKey(event),
            child: sized,
          );
    return FocusStep(
      order: order,
      badge: host.focusOrder ? badge : null,
      enterPath: true,
      child: keyed,
    );
  }
}

/// The headings of [area]'s columns for the layout [mode].
List<ScoreEntryHeading> scoreEntryHeadings(
  ScoreEntryArea area,
  ScoreGridMode mode,
  MediumColumns medium,
) => switch (area) {
  DurationEntryArea() => DurationEntryFields.headings(area, mode, medium),
};

/// The name of a cell, over it, when [on].
Widget scoreCellLabel(
  BuildContext context,
  String text,
  bool on, [
  TextAlign align = TextAlign.start,
]) => on
    ? Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child: Text(
          text,
          textAlign: align,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      )
    : const SizedBox.shrink();

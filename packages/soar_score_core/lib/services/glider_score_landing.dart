import '../enums/landing_input_unit.dart';
import '../models/imports/restore_plan.dart';
import '../models/landing/landing_table_with_results.dart';

/// One `LndgPoints` row: the value a scorer picks and what it awards.
typedef LandingRow = ({num value, num points});

/// A GliderScore landing value in the one form used as a key: 20.0 is 20, and
/// a distance with a fraction keeps at most three decimals (0.2).
num landingValue(num value) {
  final rounded = double.parse(value.toStringAsFixed(3));
  final whole = rounded.truncate();
  return rounded == whole ? whole : rounded;
}

/// Finds the landing table that stands for the one a competition used.
///
/// The candidates are the [shipped] tables in order (the first is the
/// default), then, when [pointsFallback] names one of them, that table again
/// matched by the points alone, then the competition's own table rebuilt from
/// [tableRows]. The first one that resolves every [observed] value wins;
/// otherwise the one that resolves most.
///
/// With [keepWholeTable] the contest can still get flights, so every value of
/// the competition's table counts and not only the [observed] ones. A shipped
/// table stands for it only when both award the same points for the same
/// values; otherwise the competition's own table is rebuilt. Values that award
/// nothing are not compared: a shipped table has no entry for them.
///
/// The names in [shipped] are the names of the `SystemLandingTables` fields.
LandingSelection selectLandingTable({
  required Map<String, LandingTableWithResults> shipped,
  required int? sourceTableNo,
  required String? sourceTableName,
  required List<LandingRow> tableRows,
  required Set<num> observed,
  String? pointsFallback,
  bool keepWholeTable = false,
}) {
  final whole = keepWholeTable && tableRows.isNotEmpty;
  final awarding = {
    for (final r in tableRows)
      if (r.points != 0) r.value,
  };
  final wanted = whole ? {...observed, ...awarding} : observed;
  if (wanted.isEmpty) {
    return LandingSelection(
      match: LandingMatch.none,
      systemTable: shipped.keys.first,
      sourceTableNo: sourceTableNo,
    );
  }
  // What GliderScore awarded for each landing value. A file without the
  // table is read as a table of points: the value is the points.
  final pointsOf = <num, num>{for (final r in tableRows) r.value: r.points};
  num? awarded(num value) => tableRows.isEmpty ? value : pointsOf[value];

  // A shipped table with more or fewer awards than the competition's own is
  // another table, even when it resolves every value.
  bool sameSize(LandingTableWithResults table) =>
      !whole ||
      table.results.where((r) => r.pointValue != 0).length == awarding.length;

  final candidates = <_Candidate>[
    for (final e in shipped.entries)
      if (sameSize(e.value)) _Candidate.system(e.key, e.value),
    if (pointsFallback != null && sameSize(shipped[pointsFallback]!))
      _Candidate.byPoints(pointsFallback, shipped[pointsFallback]!),
    if (tableRows.isNotEmpty) _Candidate.rebuilt(tableRows),
  ];

  _Candidate? best;
  var bestResolved = -1;
  Map<num, String> bestKeys = const {};
  for (final c in candidates) {
    final keys = <num, String>{};
    for (final value in wanted) {
      final points = awarded(value);
      final key = points == null ? null : c.keyFor(value, points);
      if (key != null) {
        keys[value] = key;
      }
    }
    if (keys.length > bestResolved) {
      best = c;
      bestResolved = keys.length;
      bestKeys = keys;
    }
    if (keys.length == wanted.length) {
      break;
    }
  }
  final chosen = best!;
  final unresolved = {
    for (final v in wanted)
      if (!bestKeys.containsKey(v)) v,
  };
  return LandingSelection(
    match: unresolved.isNotEmpty
        ? LandingMatch.partial
        : chosen.rebuilt
        ? LandingMatch.reconstructed
        : LandingMatch.system,
    systemTable: chosen.rebuilt ? null : chosen.name,
    reconstructedName: chosen.rebuilt
        ? (sourceTableName ?? 'GliderScore landing table $sourceTableNo')
        : null,
    entries: chosen.rebuilt ? chosen.entries : const [],
    entryKeys: bestKeys,
    unresolved: unresolved,
    sourceTableNo: sourceTableNo,
    inputUnit: chosen.inputUnit,
  );
}

/// A landing table the observed values are tried against.
class _Candidate {
  _Candidate._(
    this.name,
    this.rebuilt,
    this.entries,
    this._table, {
    this.inputUnit = LandingInputUnit.points,
    this.pointsOnly = false,
  });

  /// A table the system ships.
  factory _Candidate.system(String name, LandingTableWithResults table) =>
      _Candidate._(name, false, const [], table);

  /// A shipped table of points, whatever the scorer typed in GliderScore: the
  /// points awarded choose the entry.
  factory _Candidate.byPoints(String name, LandingTableWithResults table) =>
      _Candidate._(name, false, const [], table, pointsOnly: true);

  /// The competition's own table, rebuilt from the file: one entry per
  /// landing value.
  factory _Candidate.rebuilt(List<LandingRow> rows) {
    // A table whose values are the points it awards is picked in points;
    // any other is a table of distances, picked in metres.
    final inPoints = rows.every((r) => r.value == r.points);
    final entries = [
      for (final r in rows)
        LandingEntryDraft(
          entryKey: _rebuiltKey(r.value),
          label: inPoints ? '${r.value}' : '${r.value}m',
          points: r.points.round(),
        ),
    ];
    return _Candidate._(
      'rebuilt',
      true,
      entries,
      null,
      inputUnit: inPoints ? LandingInputUnit.points : LandingInputUnit.meters,
    );
  }

  final String name;
  final bool rebuilt;
  final List<LandingEntryDraft> entries;
  final LandingTableWithResults? _table;
  final LandingInputUnit inputUnit;
  final bool pointsOnly;

  static String _rebuiltKey(num value) => 'gs_$value'.replaceAll('.', '_');

  /// The entry that stands for the landing [value] awarding [points].
  ///
  /// A table the scorer picks points from (`LandingInputUnit.points`) fits a
  /// GliderScore table whose values are the points; a table the scorer picks
  /// a distance from (`meters`) fits one whose values are metres. Either way
  /// the entry must award the points GliderScore awarded, and be the only one
  /// that does. The rebuilt table has an entry for every value.
  String? keyFor(num value, num points) {
    final table = _table;
    if (table == null) {
      return _rebuiltKey(value);
    }
    final keys = <String>[
      for (final r in table.results)
        if (r.pointValue == points &&
            (pointsOnly ||
                (table.table.inputUnit == LandingInputUnit.points
                    ? points == value
                    : r.displayValue == '${value}m')))
          r.entryKey,
    ];
    return keys.length == 1 ? keys.single : null;
  }
}

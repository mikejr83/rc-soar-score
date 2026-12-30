import 'score_csv_format.dart';
import 'score_export_options.dart';
import 'score_export_source.dart';

/// The long Flight Details export: one row per flight, every flight in the
/// shown rounds, sorted by round, then group, then score. The [Selected]
/// column marks the flight that counts for the pilot's round; [Place] and
/// [Total] are repeated on each pilot's rows so a pivot on Pilot reproduces
/// the standings.
///
/// A round a pilot had retired by has a row of its own, with a blank group, a
/// round score of 0 and `Retired` in the Status column, which appears only
/// when some pilot retired. A missed round has no row.
///
/// The recorded launch height is shown for every discipline without tasks (in
/// metres); a discipline that does not record it simply leaves it empty.
///
/// When a shown round has a task, the file is about attempts instead: a Task
/// column, and for each attempt the entered time and the time that counts, in
/// place of the time, height, landing and flight penalty columns. An attempt
/// that was not flown is empty; one that scored zero is 0.
class FlightDetailsFormat extends ScoreCsvFormat {
  const FlightDetailsFormat(this.options, {super.writeBom, super.hardenText});

  /// The options that decide which columns appear; the same filters the
  /// viewer is showing.
  final ScoreExportOptions options;

  @override
  String get name => 'Flight Details';

  @override
  String get fileExtension => 'csv';

  @override
  List<List<String?>> build(ScoreExportSource source) {
    final decimals = source.decimalPlaces;
    final hasRetired = source.flights.any((flight) => flight.retired);
    final attempts = source.attemptColumns;
    final hasTasks = attempts > 0;
    final header = <String>[
      'Pilot',
      if (options.number) 'No.',
      if (options.team) 'Team',
      if (options.pilotClass) 'Class',
      'Round',
      if (hasTasks) 'Task',
      'Group',
      if (!hasTasks) ...['Time (s)', 'Height (m)', 'Landing'],
      for (var i = 1; i <= attempts; i++) ...[
        'Attempt $i (s)',
        'Attempt $i counted (s)',
      ],
      'Flight raw',
      if (!hasTasks) 'Flight penalty',
      'Cumulative penalty',
      'Round score',
      'Selected',
      'Place',
      'Total',
      if (hasRetired) 'Status',
    ];
    final rows = <List<String?>>[header];
    for (final flight in source.flights) {
      final cells = <String?>[
        _text(flight.pilot.listName),
        if (options.number) _number(flight.pilot.number),
        if (options.team) _text(flight.pilot.team),
        if (options.pilotClass) _text(flight.pilot.className),
        '${flight.round}',
        if (hasTasks) flight.task,
        flight.group,
        if (!hasTasks) ...[
          flight.seconds?.toString(),
          flight.height?.toString(),
          _num(flight.landing, decimals),
        ],
        for (var i = 0; i < attempts; i++)
          ..._attempt(flight, i, source.timeDecimals),
        _num(flight.raw, decimals),
        if (!hasTasks) _num(flight.flightPenalty, decimals),
        _num(flight.cumulativePenalty, decimals),
        _num(flight.roundScore, decimals),
        flight.selected ? 'Yes' : 'No',
        flight.place?.toString(),
        _num(flight.total, decimals),
        if (hasRetired) flight.retired ? 'Retired' : null,
      ];
      rows.add(cells);
    }
    return rows;
  }

  /// The two cells of attempt [index]. A time that does not fit the round's
  /// task is written as stored, so no digit is rounded away.
  static List<String?> _attempt(ExportFlightRow flight, int index, int places) {
    if (index >= flight.attempts.length) return const [null, null];
    final attempt = flight.attempts[index];
    final counted = attempt.counted;
    return counted == null
        ? ['${attempt.entered}', null]
        : [_num(attempt.entered, places), _num(counted, places)];
  }

  String? _text(String? value) {
    if (value == null) {
      return null;
    }
    return hardenText ? ScoreCsvFormat.harden(value) : value;
  }

  static String? _num(double? value, int decimals) =>
      value?.toStringAsFixed(decimals);

  static String? _number(int? value) => value?.toString();
}

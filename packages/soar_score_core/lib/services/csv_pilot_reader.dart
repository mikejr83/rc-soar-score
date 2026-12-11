import 'dart:convert';

import 'package:csv/csv.dart';

import '../import/glider_score_countries.dart';
import '../models/imports/pilot_import_draft.dart';

/// Turns the text of an RC Soar Score pilot CSV file into a
/// [PilotImportDraft] for the director to review.
///
/// The schema is published in `docs/import-pilots-from-csv.md`. Pure: no I/O,
/// and odd input produces warnings, never an exception. A file that cannot be
/// used at all (empty, a required column missing, over a limit) returns no
/// pilots and one file-level warning.
class CsvPilotReader {
  const CsvPilotReader();

  /// The most data rows (not counting the header) one import accepts.
  static const maxRows = 200;

  /// The largest file, in bytes of UTF-8, one import accepts.
  static const maxBytes = 256 * 1024;

  /// Header names the import reads, after [normalizeHeader].
  static const requiredColumns = ['first_name', 'last_name'];
  static const optionalColumns = [
    'email',
    'fai_number',
    'national_id',
    'club',
    'city',
    'state',
    'country',
  ];

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  /// A header cell lower-cased, with spaces and hyphens read as underscores.
  static String normalizeHeader(String header) =>
      header.trim().toLowerCase().replaceAll(RegExp(r'[\s-]+'), '_');

  /// Reads a file's bytes: UTF-8 text, as [read], with a file over [maxBytes]
  /// or one that is not valid UTF-8 refused. A caller may stop reading at
  /// `maxBytes + 1` bytes, which is enough to refuse an oversized file.
  PilotImportDraft readBytes(List<int> bytes) {
    if (bytes.length > maxBytes) {
      return _refused(PilotImportWarning.csvTooLarge);
    }
    final String text;
    try {
      text = utf8.decode(bytes);
    } on FormatException {
      return _refused(PilotImportWarning.csvUnreadable);
    }
    return read(text);
  }

  /// Reads [text] as a pilot CSV: the file-level checks first, then each
  /// row, whose problems become per-row warnings.
  PilotImportDraft read(String text) {
    if (utf8.encode(text).length > maxBytes) {
      return _refused(PilotImportWarning.csvTooLarge);
    }
    final content = text.startsWith('﻿') ? text.substring(1) : text;
    if (content.trim().isEmpty) {
      return _refused(PilotImportWarning.csvEmpty);
    }

    // A quote that is never closed would swallow every row after it into one
    // cell, so the file is refused instead of previewed with rows missing.
    if (_endsInsideQuotes(content)) {
      return _refused(PilotImportWarning.csvUnreadable);
    }

    final List<List<dynamic>> rows;
    try {
      rows = CsvDecoder(
        fieldDelimiter: _delimiter(content),
        skipEmptyLines: false,
      ).convert(content);
    } on Object {
      return _refused(PilotImportWarning.csvUnreadable);
    }
    // With empty lines kept, there is one record per line except where a
    // quoted cell spans lines; the scan gives each record's real position.
    final starts = _recordStartLines(content);
    // A record of only empty cells (",,,") is as empty as a blank line. Each
    // record that is kept carries the line it starts on.
    final lines = <(int, List<String>)>[];
    for (var i = 0; i < rows.length; i++) {
      final cells = [for (final c in rows[i]) c?.toString().trim() ?? ''];
      if (cells.any((c) => c.isNotEmpty)) {
        lines.add((starts.length == rows.length ? starts[i] : i + 1, cells));
      }
    }
    if (lines.isEmpty) return _refused(PilotImportWarning.csvEmpty);

    final header = [for (final c in lines.first.$2) normalizeHeader(c)];
    final missing = [
      for (final c in requiredColumns)
        if (!header.contains(c)) c,
    ];
    if (missing.isNotEmpty) {
      return _refused(
        PilotImportWarning.csvMissingColumn,
        detail: missing.join(', '),
      );
    }
    final dataLines = lines.skip(1).toList();
    if (dataLines.length > maxRows) {
      return _refused(
        PilotImportWarning.csvTooManyRows,
        detail: '${dataLines.length}',
      );
    }

    final known = {...requiredColumns, ...optionalColumns};
    // Each unused name once, in file order: a repeated header is read from its
    // first column only, like every other column.
    final unknown = [
      for (final h in <String>{...header})
        if (h.isNotEmpty && !known.contains(h)) h,
    ];
    final index = <String, int>{};
    for (var i = 0; i < header.length; i++) {
      // The first of two columns with the same name wins.
      index.putIfAbsent(header[i], () => i);
    }

    String? cell(List<String> cells, String column) {
      final i = index[column];
      if (i == null || i >= cells.length) return null;
      return cells[i].isEmpty ? null : cells[i];
    }

    final pilots = <PilotDraft>[];
    final skipped = <SkippedPilot>[];
    final dropped = <String, int>{};
    for (final (row, cells) in dataLines) {
      final first = cell(cells, 'first_name');
      final last = cell(cells, 'last_name');
      if (first == null || last == null) {
        skipped.add(
          SkippedPilot(
            sourcePilotNo: null,
            sourceRow: row,
            reason: PilotImportWarning.missingName,
          ),
        );
        continue;
      }
      final warnings = <PilotImportWarning>[];

      // Only values of pilots that are imported count as left out.
      for (final column in unknown) {
        if (cell(cells, column) != null) {
          dropped[column] = (dropped[column] ?? 0) + 1;
        }
      }

      var email = cell(cells, 'email');
      if (email != null && !_emailPattern.hasMatch(email)) {
        warnings.add(
          PilotImportWarning(
            PilotImportWarning.emailInvalid,
            sourceRow: row,
            detail: email,
          ),
        );
        email = null;
      }

      final rawCountry = cell(cells, 'country');
      String? country;
      if (rawCountry != null) {
        country = resolveCountryName(rawCountry);
        if (country == null) {
          warnings.add(
            PilotImportWarning(
              PilotImportWarning.countryUnknown,
              sourceRow: row,
              detail: rawCountry,
            ),
          );
        }
      }

      pilots.add(
        PilotDraft(
          sourcePilotNo: null,
          sourceRow: row,
          firstName: first,
          lastName: last,
          email: email,
          faiNumber: _registration(cell(cells, 'fai_number')),
          nationalOrgId: _registration(cell(cells, 'national_id')),
          club: cell(cells, 'club'),
          city: cell(cells, 'city'),
          state: cell(cells, 'state'),
          country: country,
          warnings: warnings,
        ),
      );
    }

    return PilotImportDraft(
      pilots: pilots,
      skipped: skipped,
      excludedTestUsers: 0,
      droppedFieldCounts: dropped,
      warnings: [
        if (unknown.isNotEmpty)
          PilotImportWarning(
            PilotImportWarning.csvUnknownColumns,
            detail: unknown.join(', '),
          ),
      ],
    );
  }

  static PilotImportDraft _refused(String code, {String? detail}) =>
      PilotImportDraft(
        pilots: const [],
        skipped: const [],
        excludedTestUsers: 0,
        droppedFieldCounts: const {},
        warnings: [PilotImportWarning(code, detail: detail)],
      );

  /// A FAI or national number; `0` (as in GliderScore files) means none.
  static String? _registration(String? text) =>
      text == null || RegExp(r'^0+$').hasMatch(text) ? null : text;

  /// The line (1-based) each record of [content] starts on, so a warning can
  /// name a row the director finds in a text editor. A quoted cell that spans
  /// lines moves the next record down by those lines; `\r\n`, `\n` and a lone
  /// `\r` each end one line.
  static List<int> _recordStartLines(String content) {
    final starts = <int>[1];
    var line = 1;
    var quoted = false;
    for (var i = 0; i < content.length; i++) {
      final ch = content[i];
      if (ch == '"') {
        quoted = !quoted;
        continue;
      }
      if (ch != '\n' && ch != '\r') continue;
      // Every line break advances the line, in quotes or not, and CRLF is
      // one; only a break outside quotes ends a record.
      if (ch == '\r' && i + 1 < content.length && content[i + 1] == '\n') i++;
      line++;
      if (!quoted && i + 1 < content.length) starts.add(line);
    }
    return starts;
  }

  /// Whether a quoted cell is still open at the end of [content]. An escaped
  /// quote (two in a row) toggles twice, so only the parity matters.
  static bool _endsInsideQuotes(String content) {
    var quoted = false;
    for (var i = 0; i < content.length; i++) {
      if (content[i] == '"') quoted = !quoted;
    }
    return quoted;
  }

  /// The delimiter of the first line: comma, semicolon or tab, whichever
  /// occurs most outside quotes; a comma when none does.
  static String _delimiter(String content) {
    final counts = {',': 0, ';': 0, '\t': 0};
    var quoted = false;
    for (final unit in content.runes) {
      final ch = String.fromCharCode(unit);
      if (ch == '"') {
        quoted = !quoted;
      } else if (!quoted && (ch == '\n' || ch == '\r')) {
        if (counts.values.any((n) => n > 0)) break;
      } else if (!quoted && counts.containsKey(ch)) {
        counts[ch] = counts[ch]! + 1;
      }
    }
    var best = ',';
    for (final e in counts.entries) {
      if (e.value > counts[best]!) best = e.key;
    }
    return best;
  }
}

import 'package:material_ui/material_ui.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../l10n/app_localizations.dart';

/// The words of the pilot review: names, details and the notes about a file.
abstract final class PilotReviewTexts {
  static String draftName(PilotDraft p) =>
      '${p.firstName} ${p.lastName}'.trim();

  static String profileName(ParticipantProfile? p) =>
      p == null ? '?' : '${p.firstName} ${p.lastName}'.trim();

  static String details(PilotDraft p) => _join([
    p.email,
    p.club,
    _join([p.city, p.state], ', '),
    p.country,
    p.faiNumber,
    p.nationalOrgId,
  ]);

  static String profileDetails(ParticipantProfile p) => _join([
    p.email,
    p.club,
    _join([p.city, p.state], ', '),
    p.country,
    p.faiNumber,
    p.nationalOrgId,
  ]);

  static String _join(List<String?> parts, [String by = ' · ']) => [
    for (final s in parts)
      if (s != null && s.isNotEmpty) s,
  ].join(by);

  static String field(AppLocalizations l10n, String field) => switch (field) {
    'firstName' => l10n.pilotImportFieldFirstName,
    'lastName' => l10n.pilotImportFieldLastName,
    'email' => l10n.pilotImportFieldEmail,
    'faiNumber' => l10n.pilotImportFieldFai,
    'nationalOrgId' => l10n.pilotImportFieldNationalId,
    'club' => l10n.pilotImportFieldClub,
    'city' => l10n.pilotImportFieldCity,
    'state' => l10n.pilotImportFieldState,
    'country' => l10n.pilotImportFieldCountry,
    _ => field,
  };

  /// Whether [p] names a country the app does not know.
  static bool countryBlank(PilotDraft p) =>
      p.warnings.any((w) => w.code == PilotImportWarning.countryUnknown);

  /// Whether the file has more pilots than were read.
  static bool truncated(PilotImportDraft draft) =>
      draft.warnings.any((w) => w.code == PilotImportWarning.rowsTruncated);

  /// The GliderScore columns that hold something the app has no place for.
  static List<String> droppedColumns(PilotImportDraft draft) => [
    for (final entry in draft.droppedFieldCounts.entries)
      if (entry.value > 0) entry.key,
  ];

  /// Why a CSV file was refused outright, or null when it was readable.
  static String? csvRefusal(AppLocalizations l10n, PilotImportDraft draft) {
    for (final w in draft.warnings) {
      switch (w.code) {
        case PilotImportWarning.csvEmpty:
          return l10n.pilotImportCsvEmpty;
        case PilotImportWarning.csvMissingColumn:
          return l10n.pilotImportCsvMissingColumn(w.detail ?? '');
        case PilotImportWarning.csvTooManyRows:
          return l10n.pilotImportCsvTooManyRows(
            int.tryParse(w.detail ?? '') ?? 0,
            CsvPilotReader.maxRows,
          );
        case PilotImportWarning.csvTooLarge:
          return l10n.pilotImportCsvTooLarge(CsvPilotReader.maxBytes ~/ 1024);
        case PilotImportWarning.csvUnreadable:
          return l10n.pilotImportCsvUnreadable;
      }
    }
    return null;
  }

  /// What the director should know about the pilots of the file as a whole.
  static List<(IconData, String)> notes(
    AppLocalizations l10n,
    PilotImportDraft draft, {
    required bool csv,
  }) {
    final noCountry = draft.pilots.where(countryBlank).length;
    final country = [
      if (noCountry > 0)
        (Icons.public_off, l10n.pilotImportCountryNote(noCountry)),
    ];
    if (csv) {
      final badEmails = [
        for (final p in draft.pilots)
          for (final w in p.warnings)
            if (w.code == PilotImportWarning.emailInvalid) w.sourceRow,
      ];
      return [
        if (draft.skipped.isNotEmpty)
          (
            Icons.report_outlined,
            l10n.pilotImportCsvSkippedRows(
              draft.skipped.length,
              _rows(draft.skipped.map((s) => s.sourceRow)),
            ),
          ),
        if (badEmails.isNotEmpty)
          (
            Icons.alternate_email,
            l10n.pilotImportCsvBadEmails(badEmails.length, _rows(badEmails)),
          ),
        ...country,
        for (final w in draft.warnings)
          if (w.code == PilotImportWarning.csvUnknownColumns)
            (
              Icons.view_column_outlined,
              l10n.pilotImportCsvUnusedColumns(w.detail ?? ''),
            ),
      ];
    }
    final columns = droppedColumns(draft);
    return [
      if (draft.excludedTestUsers > 0)
        (
          Icons.science_outlined,
          l10n.pilotImportTestPilots(draft.excludedTestUsers),
        ),
      if (draft.skipped.isNotEmpty)
        (
          Icons.report_outlined,
          l10n.pilotImportSkippedRows(draft.skipped.length),
        ),
      ...country,
      if (columns.isNotEmpty)
        (
          Icons.view_column_outlined,
          l10n.pilotImportDroppedDetails(columns.join(', ')),
        ),
    ];
  }

  /// Row numbers for a sentence: the first few, then an ellipsis.
  static String _rows(Iterable<int?> rows) {
    final list = [for (final r in rows) ?r];
    final shown = list.take(10).join(', ');
    return list.length > 10 ? '$shown, …' : shown;
  }
}

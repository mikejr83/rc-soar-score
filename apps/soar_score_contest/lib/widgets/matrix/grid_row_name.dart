import '../../l10n/app_localizations.dart';
import '../../services/matrix/matrix_grid_model.dart';

/// How the matrix names a row.
extension GridRowName on GridRow {
  /// The short name: "A", or "A, re-flight 1" for a re-flight group, which is
  /// named by the group it re-flies and not by the number it is stored under.
  String name(AppLocalizations l10n) => reFlight == null
      ? letter
      : l10n.matrixReFlightGroupName(letter, reFlight!);

  /// The row heading: "Group A", or "Group A, re-flight 1".
  String heading(AppLocalizations l10n) => reFlight == null
      ? l10n.matrixGroupLabel(letter)
      : l10n.matrixReFlightGroupLabel(letter, reFlight!);
}

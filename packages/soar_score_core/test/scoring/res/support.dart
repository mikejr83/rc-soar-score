import 'package:soar_score_core/soar_score_core.dart';

final f3l = F3lProfile();
final f5l = F5lProfile();

/// Both classes, for the rules they share.
final resProfiles = <ResProfile>[f3l, f5l];

/// The points the RES distance table gives for the entry shown as [label],
/// for example `0.2m`.
double landing(String label) => SystemLandingTables.resDistance.results
    .singleWhere((r) => r.displayValue == label)
    .pointValue
    .toDouble();

List<String> issueCodes(void Function() run) {
  try {
    run();
  } on ScoringValidationError catch (e) {
    return [for (final i in e.issues) i.code];
  }
  return const [];
}

List<ScoringIssue> issues(void Function() run) {
  try {
    run();
  } on ScoringValidationError catch (e) {
    return e.issues;
  }
  return const [];
}

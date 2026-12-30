import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/services/reports/scoring_sheet/scoring_sheet_data.dart';
import 'package:soar_score_contest/services/scoring/scoring_page_data.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../../support/draw_matrix_support.dart';
import '../../../support/matrix_test_support.dart';
import '../../../support/workspace_facts_support.dart';

ScoringSheetData _sheetFor(DisciplineType type) {
  final base = workspaceData(
    matrix: drawnMatrix(),
    disciplineProfileId: SystemDisciplineProfiles.all
        .firstWhere((p) => p.profile.type == type)
        .profile
        .id,
  );
  return ScoringSheetData.of(
    facts: factsOfPage(base),
    page: ScoringPageData(
      base: base,
      scores: scoresFor(base.matrix, const {}),
      landings: const [],
    ),
  );
}

void main() {
  // The fixture stores no time options, so each profile's defaults show.
  for (final (type, working, target) in [
    (DisciplineType.f5j, '10:00', null),
    (DisciplineType.f3j, '10:00', null),
    (DisciplineType.f3l, '9:00', '6:00'),
    (DisciplineType.f5l, '9:00', '6:30'),
    (DisciplineType.ales, null, '10:00'),
    (DisciplineType.thermalDuration, null, '10:00'),
  ]) {
    test('${type.name}: the times of the round rows', () {
      final sheet = _sheetFor(type);
      expect(sheet.workingTime, working);
      expect(sheet.targetTime, target);
    });
  }
}

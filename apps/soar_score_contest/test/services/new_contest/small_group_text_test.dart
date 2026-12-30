import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/services/new_contest/draw_settings.dart';
import 'package:soar_score_contest/services/new_contest/small_group_text.dart';

void main() {
  final l10n = AppLocalizationsEn();

  ({String title, String body})? text({
    required int scoring,
    required int groups,
    int largestTeam = 0,
  }) => smallGroupText(
    l10n,
    GroupPlan(
      scoring: scoring,
      groups: groups,
      teamProtection: largestTeam > 0,
      largestTeam: largestTeam,
      recommendedSize: 5,
    ),
    'F3K',
  );

  test('says nothing when every group is big enough', () {
    expect(text(scoring: 10, groups: 2), isNull);
  });

  test('names too many groups, with the number that fits', () {
    final result = text(scoring: 10, groups: 3)!;
    expect(result.title, l10n.wizardSmallGroups(3, 5));
    expect(result.body, l10n.wizardSmallGroupsTooMany('F3K', 5, 2));
  });

  test('names team protection when it asks for more groups', () {
    final result = text(scoring: 12, groups: 3, largestTeam: 3)!;
    expect(result.title, l10n.wizardSmallGroups(3, 5));
    expect(result.body, l10n.wizardSmallGroupsProtection(3, 'F3K', 5));
  });

  test('names too few pilots when no group can be big enough', () {
    final result = text(scoring: 4, groups: 1)!;
    expect(result.title, l10n.wizardSmallGroups(1, 5));
    expect(result.body, l10n.wizardSmallGroupsPilots('F3K', 5, 4));
  });
}

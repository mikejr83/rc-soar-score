import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/l10n/app_localization_delegates.dart';
import 'package:soar_score_contest/l10n/app_localizations.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/widgets/contest_list.dart';
import 'package:soar_score_core/soar_score_core.dart';

Contest _contest(String suffix) => Contest(
  id: Id.parse('019c0000-0000-7000-8000-0000000000$suffix'),
  name: 'Contest $suffix',
  startDateTime: DateTime.utc(2026, 10, 17),
  endDateTime: DateTime.utc(2026, 10, 18),
  timezone: 'America/Denver',
  createdAt: DateTime.utc(2026, 10),
  updatedAt: DateTime.utc(2026, 10),
);

void main() {
  final l10n = AppLocalizationsEn();
  final copy = _contest('01');
  final ordinary = _contest('02');

  Future<void> pump(WidgetTester tester, {Set<Id> inspectionIds = const {}}) =>
      tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ContestList(
              contests: [copy, ordinary],
              selectedId: null,
              highlight: false,
              inspectionIds: inspectionIds,
              onSelect: (_) {},
            ),
          ),
        ),
      );

  testWidgets('an inspection copy is marked in its row', (tester) async {
    await pump(tester, inspectionIds: {copy.id});

    expect(find.byKey(const ValueKey('inspection-list-badge')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(ValueKey('contest-${copy.id.value}')),
        matching: find.byKey(const ValueKey('inspection-list-badge')),
      ),
      findsOneWidget,
    );
    // The row stays narrow: the label is the badge's tooltip, not its text.
    expect(find.text(l10n.inspectionChipLabel), findsNothing);
    expect(find.byTooltip(l10n.inspectionChipLabel), findsOneWidget);
  });

  testWidgets('an ordinary contest carries no badge', (tester) async {
    await pump(tester);

    expect(find.byKey(const ValueKey('inspection-list-badge')), findsNothing);
    expect(find.byTooltip(l10n.inspectionChipLabel), findsNothing);
  });
}

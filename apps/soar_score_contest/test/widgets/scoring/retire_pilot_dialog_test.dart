import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_contest/l10n/app_localizations.dart';
import 'package:soar_score_contest/services/scoring/retire_impact.dart';
import 'package:soar_score_contest/widgets/scoring/retire_pilot_dialog.dart';

RetireImpact _impact({int? suggested = 22, int entries = 20}) => RetireImpact(
  pilot: 'Bo Ray',
  fromRound: 1,
  changes: const [
    RoundCountChange(ordinal: 1, before: 4, after: 3),
    RoundCountChange(ordinal: 2, before: 4, after: 3),
  ],
  keptScores: entries,
  reinstating: false,
  stranded: [
    for (var i = 1; i <= entries; i++)
      StrandedEntry(round: i, group: 1, waiting: i.isEven),
  ],
  alternative: suggested == null
      ? null
      : RetireImpact(
          pilot: 'Bo Ray',
          fromRound: suggested,
          changes: const [RoundCountChange(ordinal: 22, before: 4, after: 3)],
          keptScores: 0,
          reinstating: false,
        ),
);

Future<List<int>> _open(
  WidgetTester tester,
  RetireImpact impact, {
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(800, 500);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final applied = <int>[];
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Builder(
        builder: (context) => TextButton(
          key: const ValueKey('open'),
          onPressed: () => confirmRetirement(
            context,
            impact: impact,
            apply: (round) async => applied.add(round),
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(const ValueKey('open')));
  await tester.pumpAndSettle();
  return applied;
}

Finder get _scrollable => find.descendant(
  of: find.byKey(const ValueKey('retire-dialog')),
  matching: find.byType(Scrollable),
);

void main() {
  testWidgets('each choice shows its own round count changes', (tester) async {
    await _open(tester, _impact(entries: 1, suggested: 2));
    // The recommended choice (round 2) and the chosen round (1) each have a
    // heading followed by their lines.
    expect(find.text('Retiring from round 2:'), findsOneWidget);
    expect(find.text('Retiring from round 1:'), findsOneWidget);
    final recommended = tester.getTopLeft(find.text('Retiring from round 2:'));
    final chosen = tester.getTopLeft(find.text('Retiring from round 1:'));
    final own = tester.getTopLeft(
      find.text('Round 22 counts 3 flights instead of 4.'),
    );
    final first = tester.getTopLeft(
      find.text('Round 1 counts 3 flights instead of 4.'),
    );
    expect(own.dy, greaterThan(recommended.dy));
    expect(own.dy, lessThan(chosen.dy));
    expect(first.dy, greaterThan(chosen.dy));
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('a long entry list scrolls to its end at text scale $scale', (
      tester,
    ) async {
      await _open(tester, _impact(), textScale: scale);
      expect(tester.takeException(), isNull);

      await tester.scrollUntilVisible(
        find.text('Retiring from round 1:'),
        200,
        scrollable: _scrollable,
      );
      expect(find.text('Round 20, group 1: waiting for you'), findsOneWidget);
      // The buttons stay usable.
      expect(
        find.byKey(const ValueKey('retire-instead')).hitTestable(),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('retire-cancel')).hitTestable(),
        findsOneWidget,
      );
    });
  }

  testWidgets('Retire instead applies the suggested round once', (
    tester,
  ) async {
    final applied = await _open(tester, _impact());
    await tester.tap(find.byKey(const ValueKey('retire-instead')));
    await tester.pumpAndSettle();
    expect(applied, [22]);
  });

  testWidgets('Retire anyway applies the chosen round once', (tester) async {
    final applied = await _open(tester, _impact());
    await tester.tap(find.byKey(const ValueKey('retire-confirm')));
    await tester.pumpAndSettle();
    expect(applied, [1]);
  });

  testWidgets('Cancel applies nothing', (tester) async {
    final applied = await _open(tester, _impact());
    await tester.tap(find.byKey(const ValueKey('retire-cancel')));
    await tester.pumpAndSettle();
    expect(applied, isEmpty);
  });

  testWidgets('with no round left every entry is listed and no alternative', (
    tester,
  ) async {
    await _open(tester, _impact(suggested: null));
    await tester.scrollUntilVisible(
      find.text('Round 20, group 1: waiting for you'),
      200,
      scrollable: _scrollable,
    );
    expect(find.byKey(const ValueKey('retire-instead')), findsNothing);
    expect(find.byKey(const ValueKey('retire-confirm')), findsOneWidget);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_self_score/l10n/app_localization_delegates.dart';
import 'package:soar_score_self_score/models/pilot_round.dart';
import 'package:soar_score_self_score/models/round_task.dart';
import 'package:soar_score_self_score/widgets/pilot_round_card.dart';
import 'package:soar_score_ui/soar_score_ui.dart';

import 'support/brand_fonts.dart';

Future<void> _pump(
  WidgetTester tester, {
  String? code,
  bool taskNotSet = false,
  PilotRoundStatus status = PilotRoundStatus.nextToScore,
  ThemeData? theme,
}) async {
  tester.view.physicalSize = const Size(390, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? SelfScoreAppTheme.lightTheme,
      localizationsDelegates: appLocalizationDelegates,
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        minScaleFactor: 1.3,
        maxScaleFactor: 1.3,
        child: child!,
      ),
      home: Scaffold(
        body: SingleChildScrollView(
          child: PilotRoundCard(
            round: PilotRound(
              number: 6,
              group: 'A',
              lane: 1,
              status: status,
              task: RoundTask.ofCode(code),
              taskNotSet: taskNotSet,
            ),
            nextRound: 4,
            onEnter: () {},
            onView: () {},
            onFlightResults: () {},
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

double _opacity(WidgetTester tester) =>
    tester.widget<Opacity>(find.byType(Opacity).first).opacity;

void main() {
  setUpAll(loadBrandFonts);

  testWidgets('a round names its task, which opens what it asks for', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, code: 'H');
    expect(find.text('Next to score'), findsOneWidget);
    expect(find.text('Enter'), findsOneWidget);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await tester.tap(
      find.bySemanticsLabel('About Task H: One, two, three, four'),
    );
    await tester.pumpAndSettle();
    expect(
      find.textContaining('The four longest attempts count:'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.textContaining('The four longest attempts'), findsNothing);
    handle.dispose();
  });

  testWidgets('the next round waits for its task', (tester) async {
    await _pump(tester, taskNotSet: true);
    expect(find.text('Waiting for task'), findsOneWidget);
    expect(find.text('Next to score'), findsNothing);
    expect(find.text('Task not set yet'), findsOneWidget);
    expect(
      find.text(
        'The contest director has not set the task for this round '
        'yet.',
      ),
      findsOneWidget,
    );
    expect(find.text('Enter'), findsNothing);
  });

  testWidgets('a later round with a task is not dimmed', (tester) async {
    await _pump(tester, code: 'M', status: PilotRoundStatus.upcoming);
    expect(_opacity(tester), 1);
    expect(find.text('For fly-offs'), findsOneWidget);
    await _pump(tester, taskNotSet: true, status: PilotRoundStatus.upcoming);
    expect(_opacity(tester), 1);
    expect(find.text('Not open yet'), findsOneWidget);
    expect(find.text('Task not set yet'), findsOneWidget);
  });

  testWidgets('a round without tasks looks as it did', (tester) async {
    await _pump(tester, status: PilotRoundStatus.upcoming);
    expect(_opacity(tester), 0.8);
    expect(find.textContaining('ask'), findsNothing);
    expect(find.byIcon(Icons.info_outline), findsNothing);
  });

  testWidgets('a task this build does not know is only named', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationDelegates,
        home: Scaffold(
          body: PilotRoundCard(
            round: const PilotRound(
              number: 1,
              group: 'A',
              status: PilotRoundStatus.nextToScore,
              task: RoundTask(code: 'Z', name: 'Z: New task', attemptCount: 2),
            ),
            nextRound: 1,
            onEnter: () {},
            onView: () {},
            onFlightResults: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Z: New task'), findsOneWidget);
    expect(find.byIcon(Icons.info_outline), findsNothing);
  });
}

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_core/soar_score_core.dart';

import 'package:soar_score_contest/l10n/app_localizations_en.dart';

import '../support/scoring_test_support.dart';

final _l10n = AppLocalizationsEn();

Finder _time(int round, int pilot) => find.byKey(
  ValueKey('score-time-${scoringAssignmentId(round, pilot).value}'),
);
Finder _save(int round, int pilot) => find.byKey(
  ValueKey('score-save-${scoringAssignmentId(round, pilot).value}'),
);
Finder _row(int round, int pilot) => find.byKey(
  ValueKey('score-row-${scoringAssignmentId(round, pilot).value}'),
);
Finder _toggle(String name) =>
    find.byKey(ValueKey('score-$name-${scoringAssignmentId(1, 1).value}'));

ScoringServer _thermal() =>
    ScoringServer(disciplineProfileId: SystemDisciplineProfiles.thermalId);

Future<void> _open(WidgetTester tester, ScoringServer server) async {
  await pumpScoringPage(tester, server, round: 1, group: 1);
  await tester.tap(_row(1, 1));
  await tester.pumpAndSettle();
}

/// The Scoring page for a Thermal Duration contest: the statuses it offers,
/// the time it accepts and the zeros it records.
void main() {
  testWidgets('offers over-flight and out of bounds, and nothing else', (
    tester,
  ) async {
    await _open(tester, _thermal());
    expect(find.text(_l10n.scoreOverflight), findsOneWidget);
    expect(find.text(_l10n.scoreOutOfBounds), findsOneWidget);
    expect(find.text(_l10n.scoreLateLanding), findsNothing);
    expect(find.text(_l10n.scoreMotorRestart), findsNothing);
    expect(find.text(_l10n.scoreNoAltitude), findsNothing);
  });

  testWidgets('a time past the target is accepted, not capped', (tester) async {
    final server = _thermal();
    await _open(tester, server);
    // 11:05 (typed 1105) is 65 s past the 600 s target; the server decides about the flag.
    await tester.enterText(_time(1, 1), '1105');
    await tester.pump();
    expect(find.byKey(const ValueKey('score-time-error')), findsNothing);
    expect(tester.widget<FilledButton>(_save(1, 1)).onPressed, isNotNull);
  });

  testWidgets('fractional seconds follow the contest option', (tester) async {
    await _open(tester, _thermal());
    await tester.enterText(_time(1, 1), '950.5');
    await tester.pump();
    // The Thermal profile defaults to whole seconds.
    expect(find.byKey(const ValueKey('score-time-error')), findsOneWidget);
    expect(find.textContaining('at most 0 decimal places'), findsOneWidget);
    expect(tester.widget<FilledButton>(_save(1, 1)).onPressed, isNull);
  });

  testWidgets('over-flight zeroes the row, clears the time and saves only '
      'the flag after the zero is confirmed', (tester) async {
    final server = _thermal();
    await _open(tester, server);
    await tester.enterText(_time(1, 1), '1130');
    await tester.pump();
    final id = scoringAssignmentId(1, 1).value;
    await tester.tap(_toggle('overflight'));
    await tester.pump();
    expect(tester.widget<TextField>(_time(1, 1)).enabled, isFalse);
    expect(tester.widget<TextField>(_time(1, 1)).controller!.text, isEmpty);
    expect(find.textContaining('Scores 0'), findsWidgets);
    // Out of bounds cannot be on at the same time.
    expect(find.text('Off while over-flight is on'), findsWidgets);
    expect(tester.widget<FilledButton>(_save(1, 1)).onPressed, isNull);
    await tester.tap(find.byKey(ValueKey('score-confirm-zero-$id')));
    await tester.pump();
    await tester.tap(_save(1, 1));
    await tester.pumpAndSettle();
    expect(server.entries.single['components'], {
      'overflight_gt_one_min': true,
    });
  });

  testWidgets('out of bounds records only the flag', (tester) async {
    final server = _thermal();
    await _open(tester, server);
    final id = scoringAssignmentId(1, 1).value;
    await tester.tap(_toggle('oob'));
    await tester.pump();
    expect(find.text('Off while out of bounds is on'), findsWidgets);
    await tester.tap(find.byKey(ValueKey('score-confirm-zero-$id')));
    await tester.pump();
    await tester.tap(_save(1, 1));
    await tester.pumpAndSettle();
    expect(server.entries.single['components'], {'out_of_bounds': true});
  });

  testWidgets('a time saves as typed, with no launch height', (tester) async {
    final server = _thermal();
    await _open(tester, server);
    await tester.enterText(_time(1, 1), '950');
    await tester.pump();
    await tester.tap(_save(1, 1));
    await tester.pumpAndSettle();
    expect(server.entries.single['components'], {'time_flown': 590});
  });
}

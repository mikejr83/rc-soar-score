import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';

import '../support/scoring_test_support.dart';

/// The Scoring page of an F3L and an F5L contest (#1262): the statuses each
/// offers, the time it accepts, and that every condition can be entered,
/// corrected and cleared.

final _l10n = AppLocalizationsEn();
final _first = scoringAssignmentId(1, 1);
final _id = _first.value;

Finder _key(String key) => find.byKey(ValueKey(key));
Finder _field(String name) => _key('score-$name-$_id');

String _text(WidgetTester tester, String field) =>
    tester.widget<TextField>(_field(field)).controller!.text;

Future<void> _tap(WidgetTester tester, String name) async {
  await tester.ensureVisible(_field(name));
  await tester.tap(_field(name));
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String field, String text) async {
  await tester.enterText(_field(field), text);
  await tester.pump();
}

Future<void> _land(WidgetTester tester) async {
  await tester.ensureVisible(_key('score-landing-$_id-within_1m'));
  await tester.pumpAndSettle();
  await tester.tap(_key('score-landing-$_id-within_1m'));
  await tester.pump();
}

/// Opens the first pilot's row, holding [saved] when it is given.
Future<ScoringServer> _open(
  WidgetTester tester,
  Id profile, {
  Map<String, Object?>? saved,
}) async {
  final server = ScoringServer(disciplineProfileId: profile);
  if (saved != null) server.seedScore(_first, saved);
  await pumpScoringPage(tester, server, round: 1, group: 1);
  await _tap(tester, 'row');
  return server;
}

void main() {
  for (final (name, profile, zeros) in [
    (
      'F3L',
      SystemDisciplineProfiles.f3lId,
      {'oob': 'out_of_bounds', 'over30': 'overflight_gt_30s'},
    ),
    (
      'F5L',
      SystemDisciplineProfiles.f5lId,
      {
        'oob': 'out_of_bounds',
        'over30': 'overflight_gt_30s',
        'limiter': 'limiter_invalid',
      },
    ),
  ]) {
    group(name, () {
      testWidgets('offers the statuses of its rules and no others', (
        tester,
      ) async {
        await _open(tester, profile);

        for (final toggle in ['late', 'nobonus', ...zeros.keys]) {
          expect(_field(toggle), findsOneWidget, reason: toggle);
        }
        for (final toggle in ['height', 'restart', 'noalt', 'overflight']) {
          expect(_field(toggle), findsNothing, reason: toggle);
        }
        expect(
          _field('limiter'),
          name == 'F5L' ? findsOneWidget : findsNothing,
        );
        expect(find.text(_l10n.scoreOutOfBoundsZoneNote), findsOneWidget);
        expect(find.textContaining('75 m'), findsNothing);
        expect(find.text('Launch height'), findsNothing);
      });

      testWidgets('accepts a time up to the working time', (tester) async {
        final server = await _open(tester, profile);

        await _type(tester, 'time', '900');
        expect(_key('score-time-error'), findsOneWidget);
        expect(tester.widget<FilledButton>(_field('save')).onPressed, isNull);

        // Past the maximum flight time, and still an ordinary flight.
        await _type(tester, 'time', '730');
        expect(_key('score-time-error'), findsNothing);
        await _land(tester);
        await _tap(tester, 'save');
        expect(server.entries.single['components'], {
          'time_flown': 450,
          'landing': 'within_1m',
        });
      });

      testWidgets('a late landing saves the time without a landing', (
        tester,
      ) async {
        final server = await _open(tester, profile);
        await _type(tester, 'time', '500');
        await _land(tester);
        await _tap(tester, 'late');
        await _tap(tester, 'save');
        expect(server.entries.single['components'], {
          'time_flown': 300,
          'late_landing': true,
        });
      });

      testWidgets('no landing bonus saves the time without a landing', (
        tester,
      ) async {
        final server = await _open(tester, profile);
        await _type(tester, 'time', '555');
        await _land(tester);
        await _tap(tester, 'nobonus');
        expect(find.text(_l10n.scoreLandingNoBonus), findsOneWidget);
        expect(find.text(_l10n.scoreLandingOffNoBonus), findsOneWidget);
        await _tap(tester, 'save');
        expect(server.entries.single['components'], {
          'time_flown': 355,
          'no_landing_bonus': true,
        });
      });

      testWidgets('a saved no landing bonus is corrected to a landing', (
        tester,
      ) async {
        final server = await _open(
          tester,
          profile,
          saved: {'time_flown': 355, 'no_landing_bonus': true},
        );
        await _tap(tester, 'nobonus');
        await _land(tester);
        await _tap(tester, 'save');
        expect(server.entries.single['components'], {
          'time_flown': 355,
          'landing': 'within_1m',
        });
      });

      for (final MapEntry(key: toggle, value: flag) in zeros.entries) {
        testWidgets('$flag replaces time and a late landing, and saves', (
          tester,
        ) async {
          final server = await _open(tester, profile);
          await _type(tester, 'time', '500');
          await _tap(tester, 'late');
          await _tap(tester, toggle);

          expect(_text(tester, 'time'), isEmpty);
          expect(tester.widget<TextField>(_field('time')).enabled, isFalse);
          expect(
            tester.widget<FilledButton>(_field('save')).onPressed,
            isNull,
            reason: 'the zero must be confirmed first',
          );
          await _tap(tester, 'confirm-zero');
          await _tap(tester, 'save');
          expect(server.entries.single['components'], {flag: true});
        });

        testWidgets('a saved $flag is corrected to a flown time', (
          tester,
        ) async {
          final server = await _open(tester, profile, saved: {flag: true});
          await _tap(tester, toggle);
          await _type(tester, 'time', '555');
          await _land(tester);
          await _tap(tester, 'save');

          expect(server.entries.single['base_score_revision'], 1);
          expect(server.entries.single['components'], {
            'time_flown': 355,
            'landing': 'within_1m',
          });
        });
      }

      testWidgets('one zero condition turns the others off', (tester) async {
        await _open(tester, profile);
        await _tap(tester, 'over30');
        expect(
          find.text(_l10n.scoreOffOverThirty),
          // Late landing, no landing bonus and out of bounds, and the limiter
          // in F5L.
          findsNWidgets(name == 'F5L' ? 4 : 3),
        );
        expect(find.text(_l10n.scoreZeroOverThirty), findsOneWidget);
        expect(find.text(_l10n.scoreFlagOverThirty), findsOneWidget);
      });
    });
  }

  testWidgets('the F5L limiter shows its own reasons and chip', (tester) async {
    await _open(tester, SystemDisciplineProfiles.f5lId);
    await _tap(tester, 'limiter');
    expect(find.text(_l10n.scoreOffLimiterInvalid), findsNWidgets(4));
    expect(find.text(_l10n.scoreZeroLimiterInvalid), findsOneWidget);
    expect(find.text(_l10n.scoreFlagLimiterInvalid), findsOneWidget);
  });

  testWidgets('F3J keeps the 75 m note', (tester) async {
    await _open(tester, SystemDisciplineProfiles.f3jId);
    expect(find.text(_l10n.scoreOutOfBoundsNote), findsOneWidget);
    expect(find.text(_l10n.scoreOutOfBoundsZoneNote), findsNothing);
    expect(_field('nobonus'), findsNothing);
  });
}

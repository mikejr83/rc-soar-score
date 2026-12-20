import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/scoring_test_support.dart';

/// The Scoring page for the disciplines other than F5J (#1074): the form
/// offers the fields the discipline scores, saves only those, and keeps the
/// F5J behaviour of corrections, errors and stale revisions.

Finder _key(String key) => find.byKey(ValueKey(key));

final _first = scoringAssignmentId(1, 1);
final _id = _first.value;

Future<void> _open(WidgetTester tester) async {
  await tester.tap(_key('score-row-$_id'));
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String field, String text) async {
  await tester.enterText(_key('score-$field-$_id'), text);
  await tester.pump();
}

String _text(WidgetTester tester, String field) =>
    tester.widget<TextField>(_key('score-$field-$_id')).controller!.text;

/// Types a flight the discipline can save: a time, a height where one is
/// recorded, and the landing.
Future<void> _fly(WidgetTester tester, _Form form, String time) async {
  await _type(tester, 'time', time);
  if (form.height) await _type(tester, 'height', '150');
  await tester.tap(_key('score-landing-$_id-within_1m'));
  await tester.pump();
}

Future<void> _save(WidgetTester tester) async {
  await tester.tap(_key('score-save-$_id'));
  await tester.pumpAndSettle();
}

/// What each discipline's form must and must not offer.
class _Form {
  const _Form(
    this.name,
    this.profile, {
    required this.restart,
    required this.overflight,
    required this.late,
    required this.height,
  });

  final String name;
  final Id profile;
  final bool restart;
  final bool overflight;
  final bool late;
  final bool height;
}

void main() {
  final forms = [
    _Form(
      'ALES',
      SystemDisciplineProfiles.alesId,
      restart: true,
      overflight: true,
      late: false,
      height: false,
    ),
    _Form(
      'Thermal Duration',
      SystemDisciplineProfiles.thermalId,
      restart: false,
      overflight: true,
      late: false,
      height: false,
    ),
    _Form(
      'F3J',
      SystemDisciplineProfiles.f3jId,
      restart: false,
      overflight: false,
      late: true,
      height: false,
    ),
    _Form(
      'F5J',
      SystemDisciplineProfiles.f5jId,
      restart: true,
      overflight: false,
      late: true,
      height: true,
    ),
  ];

  for (final form in forms) {
    group(form.name, () {
      ScoringServer server() =>
          ScoringServer(disciplineProfileId: form.profile);

      testWidgets('the form offers only the fields it scores', (tester) async {
        await pumpScoringPage(tester, server(), round: 1, group: 1);
        await _open(tester);

        expect(_key('score-time-$_id'), findsOneWidget);
        expect(
          _key('score-height-$_id'),
          form.height ? findsOneWidget : findsNothing,
        );
        expect(
          _key('score-restart-$_id'),
          form.restart ? findsOneWidget : findsNothing,
        );
        expect(
          _key('score-overflight-$_id'),
          form.overflight ? findsOneWidget : findsNothing,
        );
        expect(
          _key('score-late-$_id'),
          form.late ? findsOneWidget : findsNothing,
        );
        expect(
          _key('score-noalt-$_id'),
          form.height ? findsOneWidget : findsNothing,
        );
        expect(_key('score-oob-$_id'), findsOneWidget);
      });

      testWidgets('enters a score and reads it back', (tester) async {
        final s = server();
        await pumpScoringPage(tester, s, round: 1, group: 1);
        await _open(tester);
        await _type(tester, 'time', '9:00');
        if (form.height) await _type(tester, 'height', '150');
        await tester.tap(_key('score-landing-$_id-within_1m'));
        await tester.pump();
        await _save(tester);

        expect(s.entries, hasLength(1));
        expect(s.entries.single['base_score_revision'], 0);
        expect(s.entries.single['components'], {
          'time_flown': 540,
          if (form.height) 'launch_height': 150,
          'landing': 'within_1m',
        });

        // Opening the saved row shows what was entered.
        await _open(tester);
        expect(_text(tester, 'time'), '9:00');
      });

      testWidgets('corrects a saved score on its next revision', (
        tester,
      ) async {
        final s = server()
          ..seedScore(_first, {
            'time_flown': 540,
            if (form.height) 'launch_height': 150,
            'landing': 'within_1m',
          });
        await pumpScoringPage(tester, s, round: 1, group: 1);
        await _open(tester);
        expect(_text(tester, 'time'), '9:00');

        await _type(tester, 'time', '9:30');
        await _save(tester);

        expect(s.entries, hasLength(1));
        expect(s.entries.single['base_score_revision'], 1);
        expect((s.entries.single['components'] as Map)['time_flown'], 570);
      });

      testWidgets('a failed save keeps the typed values', (tester) async {
        final s = server()
          ..entryStatus = 422
          ..entryCode = 'invalid_score';
        await pumpScoringPage(tester, s, round: 1, group: 1);
        await _open(tester);
        await _fly(tester, form, '8:20');
        await _save(tester);

        expect(s.entries, hasLength(1));
        expect(_text(tester, 'time'), '8:20');
        expect(
          tester.widget<FilledButton>(_key('score-save-$_id')).onPressed,
          isNotNull,
          reason: 'the director can retry',
        );
      });

      testWidgets('a stale revision shows both values', (tester) async {
        final s = server();
        await pumpScoringPage(tester, s, round: 1, group: 1);
        await _open(tester);
        await _fly(tester, form, '9:00');
        s
          ..seedScore(_first, {'time_flown': 500, 'landing': 'within_1m'})
          ..entryStatus = 409
          ..entryCode = 'stale_revision';
        await _save(tester);

        expect(_key('score-stale'), findsOneWidget);
        await tester.tap(_key('score-take-theirs'));
        await tester.pumpAndSettle();
        expect(_text(tester, 'time'), '8:20');
      });
    });
  }

  for (final (name, profile) in [
    ('ALES', SystemDisciplineProfiles.alesId),
    ('Thermal Duration', SystemDisciplineProfiles.thermalId),
  ]) {
    group('$name over-flight', () {
      testWidgets('saves a zero after the director confirms it', (
        tester,
      ) async {
        final s = ScoringServer(disciplineProfileId: profile);
        await pumpScoringPage(tester, s, round: 1, group: 1);
        await _open(tester);
        await tester.tap(_key('score-overflight-$_id'));
        await tester.pumpAndSettle();

        expect(_text(tester, 'time'), isEmpty);
        // The zero must be confirmed before it can be saved.
        if (_key('score-confirm-zero-$_id').evaluate().isNotEmpty) {
          await tester.tap(_key('score-confirm-zero-$_id'));
          await tester.pumpAndSettle();
        }
        await _save(tester);

        expect(s.entries, hasLength(1));
        expect(s.entries.single['components'], {'overflight_gt_one_min': true});
      });
    });
  }

  for (final width in [1280.0, 800.0, 420.0]) {
    testWidgets('the rows leave out launch height at $width px', (
      tester,
    ) async {
      final s = ScoringServer(
        disciplineProfileId: SystemDisciplineProfiles.alesId,
      );
      await pumpScoringPage(
        tester,
        s,
        round: 1,
        group: 1,
        size: Size(width, 1100),
      );

      expect(find.text('Launch height'), findsNothing);
      expect(_key('score-height-$_id'), findsNothing);
      expect(_key('score-time-$_id'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('F5J rows keep the launch height column', (tester) async {
    await pumpScoringPage(tester, ScoringServer(), round: 1, group: 1);

    expect(find.text('Launch height'), findsOneWidget);
    expect(_key('score-height-$_id'), findsOneWidget);
  });

  group('keyboard: Time advances to the next field the row has', () {
    bool focused(WidgetTester tester, String field) => tester
        .widget<EditableText>(
          find.descendant(
            of: _key('score-$field-$_id'),
            matching: find.byType(EditableText),
          ),
        )
        .focusNode
        .hasFocus;

    Future<void> next(WidgetTester tester) async {
      await tester.tap(_key('score-time-$_id'));
      await tester.pump();
      await tester.enterText(_key('score-time-$_id'), '9:00');
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pumpAndSettle();
    }

    testWidgets('F3J with a late landing goes to Flight penalty', (
      tester,
    ) async {
      final s = ScoringServer(
        disciplineProfileId: SystemDisciplineProfiles.f3jId,
      );
      await pumpScoringPage(tester, s, round: 1, group: 1);
      await _open(tester);
      await tester.tap(_key('score-late-$_id'));
      await tester.pumpAndSettle();
      await next(tester);

      expect(focused(tester, 'penalty'), isTrue);
      expect(focused(tester, 'landing'), isFalse);
    });

    testWidgets('an ordinary F3J row goes to Landing', (tester) async {
      final s = ScoringServer(
        disciplineProfileId: SystemDisciplineProfiles.f3jId,
      );
      await pumpScoringPage(tester, s, round: 1, group: 1);
      await _open(tester);
      await next(tester);

      expect(focused(tester, 'landing'), isTrue);
    });

    testWidgets('an F5J row goes to Height', (tester) async {
      await pumpScoringPage(tester, ScoringServer(), round: 1, group: 1);
      await _open(tester);
      await next(tester);

      expect(focused(tester, 'height'), isTrue);
    });
  });

  testWidgets('an F3J late landing saves without a landing', (tester) async {
    final s = ScoringServer(
      disciplineProfileId: SystemDisciplineProfiles.f3jId,
    );
    await pumpScoringPage(tester, s, round: 1, group: 1);
    await _open(tester);
    await _type(tester, 'time', '9:00');
    await tester.tap(_key('score-late-$_id'));
    await tester.pumpAndSettle();
    if (_key('score-confirm-zero-$_id').evaluate().isNotEmpty) {
      await tester.tap(_key('score-confirm-zero-$_id'));
      await tester.pumpAndSettle();
    }
    await _save(tester);

    expect(s.entries.single['components'], {
      'time_flown': 540,
      'late_landing': true,
    });
  });
}

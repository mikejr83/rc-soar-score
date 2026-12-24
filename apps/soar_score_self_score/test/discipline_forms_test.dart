import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_self_score/data/sample_data.dart';
import 'package:soar_score_self_score/data/sample_self_score_repository.dart';
import 'package:soar_score_self_score/data/self_score_repository.dart';
import 'package:soar_score_self_score/data/self_score_scope.dart';
import 'package:soar_score_self_score/l10n/app_localization_delegates.dart';
import 'package:soar_score_self_score/models/entry_context.dart';
import 'package:soar_score_self_score/models/landing_result.dart';
import 'package:soar_score_self_score/models/score_review.dart';
import 'package:soar_score_self_score/models/score_submission.dart';
import 'package:soar_score_self_score/pages/review_page.dart';
import 'package:soar_score_self_score/pages/score_entry_page.dart';
import 'package:soar_score_self_score/services/flight_time_input.dart';
import 'package:soar_score_self_score/session/guest_session_scope.dart';
import 'package:soar_score_self_score/session/guest_session_store.dart';
import 'package:soar_score_self_score/session/key_value_store.dart';
import 'package:soar_score_self_score/session/score_draft_store.dart';

/// The fields each discipline's profile asks for, as the server sends them.
const _f3j = [
  'time_flown',
  'landing',
  'late_landing',
  'out_of_bounds',
  'flight_penalty',
];
const _ales = [
  'time_flown',
  'landing',
  'motor_restart',
  'out_of_bounds',
  'overflight_gt_one_min',
  'flight_penalty',
];
const _thermal = [
  'time_flown',
  'landing',
  'out_of_bounds',
  'overflight_gt_one_min',
  'flight_penalty',
];

const _f3l = [
  'time_flown',
  'landing',
  'late_landing',
  'no_landing_bonus',
  'out_of_bounds',
  'overflight_gt_30s',
  'flight_penalty',
];
const _f5l = [
  'time_flown',
  'landing',
  'late_landing',
  'no_landing_bonus',
  'out_of_bounds',
  'overflight_gt_30s',
  'limiter_invalid',
  'flight_penalty',
];

/// A flight of a chosen discipline, with scripted answers for the send.
class _Repository extends SampleSelfScoreRepository {
  _Repository(
    this.fields, {
    this.decimals,
    this.answers = const [],
    this.stored,
    this.reviewRefusal,
    this.targetTime,
    this.workingTime,
    this.table,
  });

  /// An F3L or F5L flight with the times of its rules document.
  _Repository.res(
    List<String> fields, {
    List<Object> answers = const [],
    Map<String, Object?>? stored,
    List<LandingResult>? landingTable,
  }) : this(
         fields,
         decimals: 0,
         answers: answers,
         stored: stored,
         targetTime: fields == _f3l ? 360 : 390,
         workingTime: 540,
         table: landingTable,
       );

  final List<String> fields;
  final int? decimals;
  final double? targetTime;
  final double? workingTime;

  /// The contest's landing table; the sample one when null.
  final List<LandingResult>? table;
  final List<Object> answers;
  final Map<String, Object?>? stored;

  /// When set, a review request is refused with this answer.
  final ReviewRefused? reviewRefusal;
  final sent = <ScoreSubmission>[];
  final reviews = <ReviewSubmission>[];

  @override
  Future<EntryContext> entryContext(
    String contestId,
    String pilotId,
    int round, {
    int? flight,
  }) async {
    final base = await super.entryContext(
      contestId,
      pilotId,
      round,
      flight: flight,
    );
    return EntryContext(
      pilotName: base.pilotName,
      pilotNumber: base.pilotNumber,
      round: base.round,
      roundCount: base.roundCount,
      group: base.group,
      lane: base.lane,
      fieldKeys: fields,
      timeDecimals: decimals,
      targetTime: targetTime,
      workingTime: workingTime,
      allowsMotorRestart: fields.contains('motor_restart'),
      landingTable: table ?? base.landingTable,
      matrixRevision: 3,
      alreadySubmitted: stored != null,
      submittedScore: stored == null
          ? null
          : SubmittedScore(components: stored!, flightScore: '812.5'),
    );
  }

  @override
  Future<SubmitResult> submitScore(ScoreSubmission submission) async {
    sent.add(submission);
    final answer = answers.removeAt(0);
    if (answer is SubmitResult) return answer;
    throw answer;
  }

  @override
  Future<ScoreReview> scoreReview(
    String contestId,
    String pilotId,
    int round, {
    int flight = 1,
  }) async =>
      ScoreReview(scoreRevision: 7, components: stored ?? {}, available: true);

  @override
  Future<ReviewResult> requestReview(ReviewSubmission submission) async {
    reviews.add(submission);
    if (reviewRefusal != null) return reviewRefusal!;
    return ReviewAccepted(
      ScoreReviewRequest(
        id: 'r1',
        status: ReviewStatus.open,
        components: submission.components,
        requestedBy: 'pilot',
      ),
    );
  }
}

Future<void> _pump(
  WidgetTester tester,
  SelfScoreRepository repository,
  Widget page,
) async {
  tester.view.physicalSize = const Size(800, 2600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [GoRoute(path: '/', builder: (context, state) => page)],
  );
  await tester.pumpWidget(
    GuestSessionScope(
      store: MemoryGuestSessionStore(),
      child: ScoreDraftScope(
        store: ScoreDraftStore(MemoryKeyValueStore()),
        child: SelfScoreScope(
          repository: repository,
          child: MaterialApp.router(
            localizationsDelegates: appLocalizationDelegates,
            routerConfig: router,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _entry(WidgetTester tester, _Repository repository) => _pump(
  tester,
  repository,
  const ScoreEntryPage(
    contestId: SampleData.contestId,
    pilotId: '12',
    roundId: '4',
  ),
);

Future<void> _review(WidgetTester tester, _Repository repository) => _pump(
  tester,
  repository,
  const ReviewPage(
    contestId: SampleData.contestId,
    pilotId: '12',
    roundId: '4',
  ),
);

Future<void> _chooseGood(WidgetTester tester) async {
  await tester.tap(find.text('Choose landing'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Good'));
  await tester.pumpAndSettle();
}

Finder _toggle(String label) => find.widgetWithText(SwitchListTile, label);

const _overflight = 'Over-flight of more than one minute';
const _over30 = 'Over 30 seconds late';
const _limiter = 'Launch limiter invalid';
const _noBonus = 'No landing bonus';

/// A table whose every result earns points, and one whose only zero is a
/// distance: neither can say that a close landing earned nothing.
final _tables = {
  'positive-only': const [
    LandingResult(id: 'near', label: 'Near', points: 50),
    LandingResult(id: 'far', label: 'Far', points: 10),
  ],
  // Past the size of the bottom sheet, so it uses the autocomplete.
  'distance': [
    for (var i = 1; i <= 23; i++)
      LandingResult(id: 'within_${i}m', label: '${i}m', points: 101 - i),
    const LandingResult(id: 'over_23m', label: 'Over 23m', points: 0),
  ],
};

bool _isOn(WidgetTester tester, String label) =>
    tester.widget<SwitchListTile>(_toggle(label)).value;

bool _canSubmit(WidgetTester tester, {String label = 'Submit score'}) =>
    tester
        .widget<FilledButton>(find.widgetWithText(FilledButton, label))
        .onPressed !=
    null;

void main() {
  group('the fields follow the discipline', () {
    testWidgets('F3J: late landing, no height, restart or altitude', (
      tester,
    ) async {
      await _entry(tester, _Repository(_f3j, decimals: 1));
      expect(find.text('Launch height (m)'), findsNothing);
      expect(_toggle('Late landing'), findsOneWidget);
      expect(_toggle('Out of bounds'), findsOneWidget);
      expect(_toggle('Motor restart'), findsNothing);
      expect(_toggle('No altitude recorded'), findsNothing);
      expect(find.textContaining('Over-flight'), findsNothing);
    });

    testWidgets('ALES: motor restart and over-flight, no late landing', (
      tester,
    ) async {
      await _entry(tester, _Repository(_ales, decimals: 0));
      expect(find.text('Launch height (m)'), findsNothing);
      expect(_toggle('Late landing'), findsNothing);
      expect(_toggle('Motor restart'), findsOneWidget);
      expect(_toggle('Out of bounds'), findsOneWidget);
      expect(_toggle('Over-flight of more than one minute'), findsOneWidget);
      expect(_toggle('No altitude recorded'), findsNothing);
    });

    testWidgets('Thermal Duration: over-flight, no restart or late landing', (
      tester,
    ) async {
      await _entry(tester, _Repository(_thermal, decimals: 0));
      expect(_toggle('Motor restart'), findsNothing);
      expect(_toggle('Late landing'), findsNothing);
      expect(_toggle('Over-flight of more than one minute'), findsOneWidget);
    });
  });

  group('entering a score', () {
    testWidgets('F3J: time to a tenth and a landing are sent', (tester) async {
      final repository = _Repository(
        _f3j,
        decimals: 1,
        answers: [const ScoreAccepted(flightScore: '812.5')],
      );
      await _entry(tester, repository);
      await tester.enterText(find.byType(TextField).at(0), '1000.5');
      await _chooseGood(tester);
      await tester.tap(find.text('Submit score'));
      await tester.pumpAndSettle();
      expect(repository.sent.single.components, {
        'time_flown': 600.5,
        'landing': 'good',
      });
      expect(find.text('Submitted'), findsOneWidget);
      expect(find.text('Score: 812.5'), findsOneWidget);
    });

    testWidgets('F3J: a late landing is sent instead of a landing', (
      tester,
    ) async {
      final repository = _Repository(
        _f3j,
        decimals: 1,
        answers: [const ScoreAccepted(flightScore: '700')],
      );
      await _entry(tester, repository);
      await tester.enterText(find.byType(TextField).at(0), '1000');
      await tester.tap(_toggle('Late landing'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit score'));
      await tester.pumpAndSettle();
      expect(repository.sent.single.components, {
        'time_flown': 600,
        'late_landing': true,
      });
    });

    testWidgets('ALES: whole seconds only', (tester) async {
      final repository = _Repository(
        _ales,
        decimals: 0,
        answers: [const ScoreAccepted(flightScore: '900')],
      );
      await _entry(tester, repository);
      expect(
        find.text('Type 630 for 6:30. This contest times whole seconds.'),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField).at(0), '630.4');
      await tester.pumpAndSettle();
      expect(
        find.text('This contest times whole seconds, so no decimals.'),
        findsOneWidget,
      );
      expect(
        tester
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Submit score'),
            )
            .onPressed,
        isNull,
      );
      await tester.enterText(find.byType(TextField).at(0), '630');
      await _chooseGood(tester);
      await tester.tap(find.text('Submit score'));
      await tester.pumpAndSettle();
      expect(repository.sent.single.components, {
        'time_flown': 390,
        'landing': 'good',
      });
    });

    testWidgets('ALES: over-flight scores zero and clears the time', (
      tester,
    ) async {
      final repository = _Repository(
        _ales,
        decimals: 0,
        answers: [const ScoreAccepted(flightScore: '0')],
      );
      await _entry(tester, repository);
      await tester.enterText(find.byType(TextField).at(0), '1500');
      await tester.tap(_toggle('Over-flight of more than one minute'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField).at(0)).controller!.text,
        isEmpty,
      );
      await tester.tap(find.text('Submit score'));
      await tester.pumpAndSettle();
      expect(repository.sent.single.components, {
        'overflight_gt_one_min': true,
      });
    });

    testWidgets('Thermal Duration: a time, a landing and a penalty', (
      tester,
    ) async {
      final repository = _Repository(
        _thermal,
        decimals: 0,
        answers: [const ScoreAccepted(flightScore: '950')],
      );
      await _entry(tester, repository);
      await tester.enterText(find.byType(TextField).at(0), '700');
      await tester.enterText(find.byType(TextField).at(1), '25');
      await _chooseGood(tester);
      await tester.tap(find.text('Submit score'));
      await tester.pumpAndSettle();
      expect(repository.sent.single.components, {
        'time_flown': 420,
        'landing': 'good',
        'flight_penalty': 25,
      });
    });

    for (final (name, fields) in [
      ('F3J', _f3j),
      ('ALES', _ales),
      ('Thermal Duration', _thermal),
    ]) {
      testWidgets('$name: a queued retry reuses the id', (tester) async {
        final repository = _Repository(
          fields,
          decimals: 0,
          answers: [
            const SelfScoreOfflineException('offline'),
            const ScoreAccepted(flightScore: '1'),
          ],
        );
        await _entry(tester, repository);
        await tester.enterText(find.byType(TextField).at(0), '630');
        await _chooseGood(tester);
        await tester.tap(find.text('Submit score'));
        await tester.pumpAndSettle();
        expect(find.text('Not sent yet'), findsOneWidget);
        await tester.tap(find.text('Try again now'));
        await tester.pumpAndSettle();
        expect(find.text('Submitted'), findsOneWidget);
        expect(repository.sent, hasLength(2));
        expect(
          repository.sent[1].clientMutationId,
          repository.sent[0].clientMutationId,
        );
      });

      testWidgets('$name: a refusal keeps the draft and marks the field', (
        tester,
      ) async {
        final repository = _Repository(
          fields,
          decimals: 0,
          answers: [
            const ScoreRejected(
              code: 'validation_failed',
              message: 'no',
              fields: ['time_flown'],
            ),
          ],
        );
        await _entry(tester, repository);
        await tester.enterText(find.byType(TextField).at(0), '630');
        await _chooseGood(tester);
        await tester.tap(find.text('Submit score'));
        await tester.pumpAndSettle();
        expect(
          find.text('The server did not accept this value.'),
          findsOneWidget,
        );
        expect(
          tester
              .widget<TextField>(find.byType(TextField).at(0))
              .controller!
              .text,
          '630',
        );
        expect(find.text('Submit score'), findsOneWidget);
      });
    }
  });

  group('the over-flight rule', () {
    const refused =
        'The time is more than a minute past the target. '
        'Switch on over-flight of more than one minute; the flight then '
        'scores zero.';

    for (final (name, fields) in [('ALES', _ales), ('Thermal', _thermal)]) {
      testWidgets('$name: turning one zero reason on turns the other off', (
        tester,
      ) async {
        final repository = _Repository(
          fields,
          decimals: 0,
          answers: [const ScoreAccepted(flightScore: '0')],
        );
        await _entry(tester, repository);
        await tester.tap(_toggle('Out of bounds'));
        await tester.pumpAndSettle();
        await tester.tap(_toggle(_overflight));
        await tester.pumpAndSettle();
        expect(
          tester.widget<SwitchListTile>(_toggle('Out of bounds')).value,
          isFalse,
        );
        expect(
          tester.widget<SwitchListTile>(_toggle(_overflight)).value,
          isTrue,
        );
        await tester.tap(find.text('Submit score'));
        await tester.pumpAndSettle();
        expect(repository.sent.single.components, {
          'overflight_gt_one_min': true,
        });
      });
    }

    testWidgets('ALES: motor restart gives way to over-flight', (tester) async {
      final repository = _Repository(
        _ales,
        decimals: 0,
        answers: [const ScoreAccepted(flightScore: '0')],
      );
      await _entry(tester, repository);
      await tester.tap(_toggle('Motor restart'));
      await tester.pumpAndSettle();
      await tester.tap(_toggle(_overflight));
      await tester.pumpAndSettle();
      expect(
        tester.widget<SwitchListTile>(_toggle('Motor restart')).value,
        isFalse,
      );
    });

    testWidgets(
      'a refusal names the switch to turn on, and editing clears it',
      (tester) async {
        final repository = _Repository(
          _ales,
          decimals: 0,
          answers: [
            const ScoreRejected(
              code: 'validation_failed',
              message: 'no',
              fields: ['overflight_gt_one_min'],
            ),
          ],
        );
        await _entry(tester, repository);
        await tester.enterText(find.byType(TextField).at(0), '1101');
        await _chooseGood(tester);
        await tester.tap(find.text('Submit score'));
        await tester.pumpAndSettle();
        // The banner and the switch both say what to do.
        expect(find.text(refused), findsNWidgets(2));
        expect(find.text('Submit score'), findsOneWidget);
        await tester.tap(_toggle(_overflight));
        await tester.pumpAndSettle();
        // The instruction is acted on: the switch message and banner go.
        expect(find.text(refused), findsNothing);
      },
    );

    testWidgets('correcting the time takes the instruction away', (
      tester,
    ) async {
      final repository = _Repository(
        _thermal,
        decimals: 0,
        answers: [
          const ScoreRejected(
            code: 'validation_failed',
            message: 'no',
            fields: ['overflight_gt_one_min'],
          ),
        ],
      );
      await _entry(tester, repository);
      await tester.enterText(find.byType(TextField).at(0), '1101');
      await _chooseGood(tester);
      await tester.tap(find.text('Submit score'));
      await tester.pumpAndSettle();
      expect(find.text(refused), findsNWidgets(2));
      await tester.enterText(find.byType(TextField).at(0), '1000');
      await tester.pumpAndSettle();
      expect(find.text(refused), findsNothing);
    });

    testWidgets('a review request refusal says the same', (tester) async {
      final repository = _Repository(
        _thermal,
        decimals: 0,
        stored: {'time_flown': 540, 'landing': 'good'},
        reviewRefusal: const ReviewRefused(
          code: 'validation_failed',
          fields: {'overflight_gt_one_min'},
        ),
      );
      await _review(tester, repository);
      await tester.enterText(find.byType(TextField).at(0), '1101');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send review request'));
      await tester.pumpAndSettle();
      expect(find.text(refused), findsNWidgets(2));
      await tester.enterText(find.byType(TextField).at(0), '1000');
      await tester.pumpAndSettle();
      expect(find.text(refused), findsNothing);
    });
  });

  group('reading a submitted score back', () {
    testWidgets('ALES: an over-flight shows read-only', (tester) async {
      await _entry(
        tester,
        _Repository(
          _ales,
          decimals: 0,
          stored: {'overflight_gt_one_min': true, 'flight_penalty': 10},
        ),
      );
      expect(find.text('Submitted'), findsOneWidget);
      expect(
        tester
            .widget<SwitchListTile>(
              _toggle('Over-flight of more than one minute'),
            )
            .value,
        isTrue,
      );
      expect(find.textContaining('over-flight'), findsWidgets);
    });

    testWidgets('F3J: time and landing come back as entered', (tester) async {
      await _entry(
        tester,
        _Repository(
          _f3j,
          decimals: 1,
          stored: {'time_flown': 600.5, 'landing': 'good'},
        ),
      );
      expect(find.text('Submitted'), findsOneWidget);
      expect(find.textContaining('10:00.5'), findsWidgets);
    });
  });

  group('review requests', () {
    for (final (name, fields, decimals) in [
      ('F3J', _f3j, 1),
      ('ALES', _ales, 0),
      ('Thermal Duration', _thermal, 0),
    ]) {
      testWidgets('$name: the form follows the discipline', (tester) async {
        await _review(
          tester,
          _Repository(
            fields,
            decimals: decimals,
            stored: {'time_flown': 540, 'landing': 'good'},
          ),
        );
        expect(find.text('Launch height (m)'), findsNothing);
        expect(find.text('Send review request'), findsOneWidget);
        expect(find.textContaining('cannot be reviewed'), findsNothing);
      });
    }

    testWidgets('ALES: asking for an over-flight sends only that status', (
      tester,
    ) async {
      final repository = _Repository(
        _ales,
        decimals: 0,
        stored: {'time_flown': 540, 'landing': 'good'},
      );
      await _review(tester, repository);
      await tester.tap(_toggle('Over-flight of more than one minute'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send review request'));
      await tester.pumpAndSettle();
      expect(repository.reviews.single.components, {
        'overflight_gt_one_min': true,
      });
    });

    testWidgets('F3J: a changed time is sent with the stored landing', (
      tester,
    ) async {
      final repository = _Repository(
        _f3j,
        decimals: 1,
        stored: {'time_flown': 540, 'landing': 'good'},
      );
      await _review(tester, repository);
      await tester.enterText(find.byType(TextField).at(0), '930.5');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send review request'));
      await tester.pumpAndSettle();
      expect(repository.reviews.single.components, {
        'time_flown': 570.5,
        'landing': 'good',
      });
    });
  });

  group('F3L and F5L', () {
    const zone =
        'Landed outside the landing zone set by the contest director. '
        'The flight scores zero.';
    const late =
        'Landed up to 30 seconds after the working time ended. '
        'The flight time counts; the landing scores zero.';

    /// The class, its fields, and each zero switch with the component it sends.
    final classes = [
      (
        'F3L',
        _f3l,
        {'Out of bounds': 'out_of_bounds', _over30: 'overflight_gt_30s'},
      ),
      (
        'F5L',
        _f5l,
        {
          'Out of bounds': 'out_of_bounds',
          _over30: 'overflight_gt_30s',
          _limiter: 'limiter_invalid',
        },
      ),
    ];

    for (final (name, fields, zeros) in classes) {
      testWidgets('$name: the entry form shows its own fields', (tester) async {
        await _entry(tester, _Repository.res(fields));
        expect(find.text('Time flown'), findsOneWidget);
        expect(_toggle('Late landing'), findsOneWidget);
        expect(_toggle('Out of bounds'), findsOneWidget);
        expect(_toggle(_over30), findsOneWidget);
        expect(
          _toggle(_limiter),
          name == 'F5L' ? findsOneWidget : findsNothing,
        );
        expect(find.text('Launch height (m)'), findsNothing);
        expect(_toggle('Motor restart'), findsNothing);
        expect(_toggle('No altitude recorded'), findsNothing);
        expect(_toggle(_overflight), findsNothing);
        expect(find.text(zone), findsOneWidget);
        expect(find.text(late), findsOneWidget);
        expect(find.textContaining('75 m'), findsNothing);
      });

      testWidgets('$name: the review form shows the same fields', (
        tester,
      ) async {
        await _review(
          tester,
          _Repository.res(
            fields,
            stored: {'time_flown': 300, 'landing': 'good'},
          ),
        );
        expect(_toggle('Late landing'), findsOneWidget);
        expect(_toggle(_over30), findsOneWidget);
        expect(
          _toggle(_limiter),
          name == 'F5L' ? findsOneWidget : findsNothing,
        );
        expect(find.text('Launch height (m)'), findsNothing);
        expect(_toggle('Motor restart'), findsNothing);
        expect(find.text(zone), findsOneWidget);
        expect(find.text(late), findsOneWidget);
        expect(find.textContaining('75 m'), findsNothing);
      });

      for (final MapEntry(key: label, value: component) in zeros.entries) {
        testWidgets('$name: $label clears the rest and is sent alone', (
          tester,
        ) async {
          final repository = _Repository.res(
            fields,
            answers: [const ScoreAccepted(flightScore: '0')],
          );
          await _entry(tester, repository);
          await tester.enterText(find.byType(TextField).at(0), '500');
          await tester.tap(_toggle('Late landing'));
          await tester.pumpAndSettle();
          // Another zero condition first: only the last one stays on.
          final other = zeros.keys.firstWhere((k) => k != label);
          await tester.tap(_toggle(other));
          await tester.pumpAndSettle();
          await tester.tap(_toggle(label));
          await tester.pumpAndSettle();
          expect(_isOn(tester, label), isTrue);
          expect(_isOn(tester, other), isFalse);
          expect(_isOn(tester, 'Late landing'), isFalse);
          expect(
            tester
                .widget<TextField>(find.byType(TextField).at(0))
                .controller!
                .text,
            isEmpty,
          );
          expect(
            find.text('Zero for the flight: ${label.toLowerCase()}'),
            findsOneWidget,
          );
          await tester.tap(find.text('Submit score'));
          await tester.pumpAndSettle();
          expect(repository.sent.single.components, {component: true});
          // The read-only form still names the reason.
          expect(find.text('Submitted'), findsOneWidget);
          expect(_isOn(tester, label), isTrue);
        });

        testWidgets('$name: $label can be asked for in a review', (
          tester,
        ) async {
          final repository = _Repository.res(
            fields,
            stored: {'time_flown': 300, 'landing': 'good'},
          );
          await _review(tester, repository);
          await tester.tap(_toggle(label));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Send review request'));
          await tester.pumpAndSettle();
          expect(repository.reviews.single.components, {component: true});
        });

        testWidgets('$name: a stored $label reads back', (tester) async {
          await _entry(
            tester,
            _Repository.res(fields, stored: {component: true}),
          );
          expect(find.text('Submitted'), findsOneWidget);
          expect(_isOn(tester, label), isTrue);
          expect(
            find.text('Zero for the flight: ${label.toLowerCase()}'),
            findsOneWidget,
          );
        });
      }

      testWidgets('$name: a late landing keeps the time', (tester) async {
        final repository = _Repository.res(
          fields,
          answers: [const ScoreAccepted(flightScore: '739')],
        );
        await _entry(tester, repository);
        await tester.enterText(find.byType(TextField).at(0), '500');
        await tester.tap(_toggle('Late landing'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Submit score'));
        await tester.pumpAndSettle();
        expect(repository.sent.single.components, {
          'time_flown': 300,
          'late_landing': true,
        });
        expect(find.text('Score: 739'), findsOneWidget);
      });
    }

    for (final (name, fields, zeros) in classes) {
      for (final MapEntry(key: table, value: results) in _tables.entries) {
        testWidgets('$name: no landing bonus is sent without a landing '
            '($table table)', (tester) async {
          final repository = _Repository.res(
            fields,
            landingTable: results,
            answers: [const ScoreAccepted(flightScore: '710')],
          );
          await _entry(tester, repository);
          await tester.enterText(find.byType(TextField).at(0), '555');
          await tester.pumpAndSettle();
          // A forgotten landing still holds the score back.
          expect(_canSubmit(tester), isFalse);
          await tester.tap(_toggle(_noBonus));
          await tester.pumpAndSettle();
          expect(
            find.text('No landing bonus is on, so landing is cleared.'),
            findsOneWidget,
          );
          expect(find.text('5:55 · no landing bonus'), findsOneWidget);
          await tester.tap(find.text('Submit score'));
          await tester.pumpAndSettle();
          expect(repository.sent.single.components, {
            'time_flown': 355,
            'no_landing_bonus': true,
          });
          expect(_isOn(tester, _noBonus), isTrue);
        });

        testWidgets('$name: a review can take the landing away ($table '
            'table)', (tester) async {
          final repository = _Repository.res(
            fields,
            landingTable: results,
            stored: {'time_flown': 355, 'landing': results.first.id},
          );
          await _review(tester, repository);
          expect(_isOn(tester, _noBonus), isFalse);
          await tester.tap(_toggle(_noBonus));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Send review request'));
          await tester.pumpAndSettle();
          expect(repository.reviews.single.components, {
            'time_flown': 355,
            'no_landing_bonus': true,
          });
          expect(_isOn(tester, _noBonus), isTrue);
        });

        testWidgets('$name: a score without a landing bonus can have its '
            'time reviewed ($table table)', (tester) async {
          final repository = _Repository.res(
            fields,
            landingTable: results,
            stored: {'time_flown': 300, 'no_landing_bonus': true},
          );
          await _review(tester, repository);
          expect(_isOn(tester, _noBonus), isTrue);
          expect(_canSubmit(tester, label: 'Send review request'), isFalse);
          await tester.enterText(find.byType(TextField).at(0), '555');
          await tester.pumpAndSettle();
          await tester.tap(find.text('Send review request'));
          await tester.pumpAndSettle();
          expect(repository.reviews.single.components, {
            'time_flown': 355,
            'no_landing_bonus': true,
          });
        });
      }

      testWidgets('$name: a stored no landing bonus reads back', (
        tester,
      ) async {
        await _entry(
          tester,
          _Repository.res(
            fields,
            stored: {'time_flown': 355, 'no_landing_bonus': true},
          ),
        );
        expect(_isOn(tester, _noBonus), isTrue);
        expect(find.text('5:55 · no landing bonus'), findsOneWidget);
      });

      testWidgets('$name: a stored score that only has no landing does not '
          'turn the switch on', (tester) async {
        await _entry(
          tester,
          _Repository.res(fields, stored: {'time_flown': 355}),
        );
        expect(_isOn(tester, _noBonus), isFalse);
      });

      testWidgets('$name: a landing, a late landing and a zero each replace '
          'no landing bonus', (tester) async {
        await _entry(tester, _Repository.res(fields));
        await tester.enterText(find.byType(TextField).at(0), '555');
        await _chooseGood(tester);
        await tester.tap(_toggle(_noBonus));
        await tester.pumpAndSettle();
        expect(find.text('Choose landing'), findsOneWidget);
        // Off again: a landing is needed once more.
        await tester.tap(_toggle(_noBonus));
        await tester.pumpAndSettle();
        expect(_canSubmit(tester), isFalse);
        for (final other in ['Late landing', ...zeros.keys]) {
          await tester.tap(_toggle(_noBonus));
          await tester.pumpAndSettle();
          expect(_isOn(tester, _noBonus), isTrue, reason: other);
          await tester.tap(_toggle(other));
          await tester.pumpAndSettle();
          expect(_isOn(tester, _noBonus), isFalse, reason: other);
          expect(
            tester.widget<SwitchListTile>(_toggle(_noBonus)).onChanged,
            isNull,
            reason: other,
          );
          await tester.tap(_toggle(other));
          await tester.pumpAndSettle();
        }
      });
    }

    testWidgets('only F3L names the stuck nose', (tester) async {
      await _entry(tester, _Repository.res(_f3l));
      expect(find.textContaining('nose'), findsOneWidget);
    });

    testWidgets('F5L does not name the stuck nose', (tester) async {
      await _entry(tester, _Repository.res(_f5l));
      expect(find.textContaining('nose'), findsNothing);
      expect(find.textContaining('A part came off'), findsOneWidget);
    });

    testWidgets('the other classes have no such switch', (tester) async {
      await _entry(tester, _Repository(_f3j, decimals: 1));
      expect(_toggle(_noBonus), findsNothing);
    });

    testWidgets('F3L: the time hint explains the deduction', (tester) async {
      await _entry(tester, _Repository.res(_f3l));
      final time = find.byType(TextField).at(0);
      expect(
        find.text(
          'Type 630 for 6:30. This contest times whole seconds. '
          'Maximum flight time 6:00: each second over it is taken off.',
        ),
        findsOneWidget,
      );
      for (final (typed, hint) in [
        ('555', 'Reads as 5:55.'),
        ('600', 'Reads as 6:00.'),
        (
          '604',
          'Reads as 6:04. Past the maximum flight time of 6:00, '
              'so it counts as 5:56.',
        ),
        (
          '730',
          'Reads as 7:30. Past the maximum flight time of 6:00, '
              'so it counts as 4:30.',
        ),
      ]) {
        await tester.enterText(time, typed);
        await tester.pumpAndSettle();
        expect(find.text(hint), findsOneWidget, reason: typed);
      }
    });

    testWidgets('F5L: the time hint uses the maximum of the class', (
      tester,
    ) async {
      await _entry(tester, _Repository.res(_f5l));
      await tester.enterText(find.byType(TextField).at(0), '637');
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Reads as 6:37. Past the maximum flight time of 6:30, '
          'so it counts as 6:23.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a time of the working time or more cannot be submitted', (
      tester,
    ) async {
      const error = 'The time must be under the working time of 9:00.';
      await _entry(tester, _Repository.res(_f3l));
      await tester.enterText(find.byType(TextField).at(0), '900');
      await _chooseGood(tester);
      expect(find.text(error), findsOneWidget);
      expect(_canSubmit(tester), isFalse);
      await tester.enterText(find.byType(TextField).at(0), '859');
      await tester.pumpAndSettle();
      expect(find.text(error), findsNothing);
      expect(_canSubmit(tester), isTrue);
    });

    testWidgets('a review cannot ask for the working time or more', (
      tester,
    ) async {
      await _review(
        tester,
        _Repository.res(_f5l, stored: {'time_flown': 300, 'landing': 'good'}),
      );
      await tester.enterText(find.byType(TextField).at(0), '900');
      await tester.pumpAndSettle();
      expect(
        find.text('The time must be under the working time of 9:00.'),
        findsOneWidget,
      );
      expect(_canSubmit(tester, label: 'Send review request'), isFalse);
    });

    testWidgets('F5L fits a small phone', (tester) async {
      await _entry(tester, _Repository.res(_f5l));
      tester.view.physicalSize = const Size(320, 3200);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(_toggle(_limiter), findsOneWidget);
    });
  });

  group('score drafts', () {
    test('the F3L and F5L conditions survive a reload', () {
      final store = ScoreDraftStore(MemoryKeyValueStore());
      store.write('c', 'p', 1, const ScoreDraft(over30Late: true));
      expect(store.read('c', 'p', 1)!.over30Late, isTrue);
      expect(store.read('c', 'p', 1)!.limiterInvalid, isFalse);
      store.write('c', 'p', 1, const ScoreDraft(limiterInvalid: true));
      expect(store.read('c', 'p', 1)!.over30Late, isFalse);
      expect(store.read('c', 'p', 1)!.limiterInvalid, isTrue);
      expect(store.read('c', 'p', 1)!.noLandingBonus, isFalse);
      store.write('c', 'p', 1, const ScoreDraft(noLandingBonus: true));
      expect(store.read('c', 'p', 1)!.noLandingBonus, isTrue);
    });

    test('a draft from before F3L and F5L still reads', () {
      final draft = ScoreDraft.fromJson(const {'time': '630'});
      expect(draft.time, '630');
      expect(draft.over30Late, isFalse);
      expect(draft.limiterInvalid, isFalse);
      expect(draft.noLandingBonus, isFalse);
    });
  });

  group('FlightTimeInput at the contest precision', () {
    test('whole seconds refuse a fraction', () {
      expect(FlightTimeInput.parse('630', decimals: 0).seconds, 390);
      expect(FlightTimeInput.parse('630.4', decimals: 0).error, isNotNull);
    });

    test('two places are read and formatted', () {
      final input = FlightTimeInput.parse('630.25', decimals: 2);
      expect(input.seconds, 390.25);
      expect(FlightTimeInput.format(390.25, decimals: 2), '6:30.25');
      expect(FlightTimeInput.typed(390.25, decimals: 2), '630.25');
      expect(FlightTimeInput.typed(390.5, decimals: 2), '630.5');
      expect(FlightTimeInput.parse('630.256', decimals: 2).error, isNotNull);
    });

    test('three places round trip', () {
      expect(FlightTimeInput.parse('1000.125', decimals: 3).seconds, 600.125);
      expect(FlightTimeInput.typed(600.125, decimals: 3), '1000.125');
    });
  });
}

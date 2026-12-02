import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/matrix_test_support.dart';
import '../support/scoring_test_support.dart';
import '../support/standings_fixtures.dart';

final _l10n = AppLocalizationsEn();

Finder _key(String key) => find.byKey(ValueKey(key));

Finder _menu(int pilot) =>
    _key('row-menu-${scoringAssignmentId(1, pilot).value}');

final _reFlightId = Id.parse('019c0000-0000-7000-8000-0000000003e1');

RoundFlightResult _original(
  int pilot,
  double score, {
  required bool counts,
  int group = 1,
}) => RoundFlightResult(
  group: group,
  result: flight(
    pilot,
    1,
    score,
    placeholder: Id.parse(
      '019c0000-0000-7000-8000-${'0005'}${pilot.toString().padLeft(8, '0')}',
    ),
    selected: counts,
  ),
);

RoundFlightResult _again(
  int pilot,
  double score, {
  required bool claimed,
  bool counts = true,
}) => RoundFlightResult(
  group: 3,
  flightSequence: 2,
  reFlightId: _reFlightId,
  claimed: claimed,
  result: flight(pilot, 1, score, placeholder: Id.create(), selected: counts),
);

RoundReFlight _reFlight({
  ReFlightStatus status = ReFlightStatus.finalized,
  List<Id> claimants = const [],
  List<Id> sources = const [],
}) => RoundReFlight(
  id: _reFlightId,
  sequence: 1,
  type: ReFlightType.reflyEntireGroup,
  status: status,
  sourceGroup: 1,
  flownGroup: 3,
  claimants: claimants,
  claimedSources: sources,
);

Color? _rowColor(WidgetTester tester, int pilot) {
  final box = tester.widget<Container>(
    _key('score-row-${scoringAssignmentId(1, pilot).value}'),
  );
  return (box.decoration! as BoxDecoration).color;
}

void main() {
  late ScoringServer server;
  setUp(() => server = ScoringServer());

  testWidgets('a claimant\'s original reads granted; a flight that does not '
      'count is struck through', (tester) async {
    // Pilot 1 claimed the re-flight; pilot 2 did not and did better the
    // second time, so 2's original does not count.
    server.roundResults[1] = RoundResults(
      ordinal: 1,
      flights: [
        _original(1, 0, counts: false),
        _original(2, 800, counts: false),
        _again(1, 880, claimed: true),
        _again(2, 850, claimed: false),
      ],
      reFlights: [
        _reFlight(
          claimants: [participationId(1)],
          sources: [scoringAssignmentId(1, 1)],
        ),
      ],
    );
    await pumpScoringPage(tester, server, round: 1, group: 1);

    expect(find.text(_l10n.scoreReFlightGranted), findsOneWidget);
    // Raw score, group score and pilot all read as not counting.
    final scores = tester.widgetList<Text>(find.text('800.0')).toList();
    expect(scores, hasLength(2));
    for (final score in scores) {
      expect(score.style?.decoration, TextDecoration.lineThrough);
    }
    expect(
      tester.widget<Text>(find.text('Bo Ray')).style?.decoration,
      TextDecoration.lineThrough,
    );
    expect(
      tester.widget<Text>(find.text('Ann Lee')).style?.decoration,
      isNot(TextDecoration.lineThrough),
    );
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            w.properties.label == _l10n.scoreRowNotCounted('Bo Ray'),
      ),
      findsOneWidget,
    );
    // The controls of the row stay usable.
    expect(
      _key('score-row-${scoringAssignmentId(1, 2).value}'),
      findsOneWidget,
    );
    await tester.tap(_menu(2));
    await tester.pumpAndSettle();
    expect(_key('menu-reflight'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (w) =>
            w is Semantics &&
            w.properties.label == _l10n.scoreNotCountedSemantic('800.0'),
      ),
      findsNWidgets(2),
    );
    // The claimant's original shows no score pieces.
    expect(find.text('0.0'), findsNothing);
    // The row menu offers the detail view.
    await tester.tap(_menu(1));
    await tester.pumpAndSettle();
    expect(_key('menu-reflight'), findsOneWidget);
  });

  for (final (label, size) in [
    ('wide', const Size(1280, 1100)),
    ('compact', const Size(420, 1400)),
  ]) {
    testWidgets('the row of a flight that does not count is greyed, $label, '
        'and its controls work', (tester) async {
      server.roundResults[1] = RoundResults(
        ordinal: 1,
        flights: [
          _original(1, 900, counts: true),
          _original(2, 800, counts: false),
          _again(2, 850, claimed: false),
        ],
        reFlights: [_reFlight()],
      );
      await pumpScoringPage(tester, server, round: 1, group: 1, size: size);

      expect(_rowColor(tester, 2), isNotNull);
      expect(_rowColor(tester, 1), isNull);
      // The row is still operable: its menu opens and it can be activated.
      await tester.tap(_menu(2));
      await tester.pumpAndSettle();
      expect(_key('menu-reflight'), findsOneWidget);
      await tester.tapAt(const Offset(2, 2));
      await tester.pumpAndSettle();
      await tester.tap(_key('score-row-${scoringAssignmentId(1, 2).value}'));
      await tester.pumpAndSettle();
      expect(
        _key('score-time-${scoringAssignmentId(1, 2).value}'),
        findsOneWidget,
      );
    });
  }

  testWidgets('a pilot whose only re-flight was cancelled keeps the detail '
      'view, and the original counts as normal', (tester) async {
    server.roundResults[1] = RoundResults(
      ordinal: 1,
      flights: [
        _original(1, 900, counts: true),
        _original(2, 800, counts: true),
      ],
      reFlights: [
        _reFlight(
          status: ReFlightStatus.cancelled,
          claimants: [participationId(1)],
        ),
      ],
    );
    await pumpScoringPage(tester, server, round: 1, group: 1);

    // Not shown as granted, and not struck through.
    expect(find.text(_l10n.scoreReFlightGranted), findsNothing);
    final plain = tester.widget<Text>(find.text('900.0').last);
    expect(plain.style?.decoration, isNot(TextDecoration.lineThrough));

    await tester.tap(_menu(1));
    await tester.pumpAndSettle();
    await tester.tap(_key('menu-reflight'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining(
        'Group A, Re-Flight 1: whole group flown again as '
        'Group C · cancelled',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a pilot with no re-flight has none of it', (tester) async {
    server.roundResults[1] = RoundResults(
      ordinal: 1,
      flights: [
        _original(1, 900, counts: true),
        _original(2, 800, counts: true),
      ],
    );
    await pumpScoringPage(tester, server, round: 1, group: 1);

    expect(find.text(_l10n.scoreReFlightGranted), findsNothing);
    final plain = tester.widget<Text>(find.text('900.0').last);
    expect(plain.style?.decoration, isNot(TextDecoration.lineThrough));
    await tester.tap(_menu(1));
    await tester.pumpAndSettle();
    expect(_key('menu-history'), findsOneWidget);
    expect(_key('menu-reflight'), findsNothing);
  });

  testWidgets('the detail view shows both scores, the flight that counted, '
      'the claim, and pending and cancelled re-flights', (tester) async {
    server.roundResults[1] = RoundResults(
      ordinal: 1,
      flights: [
        _original(2, 800, counts: false),
        _again(2, 850, claimed: false),
      ],
      reFlights: [
        _reFlight(claimants: [participationId(1)]),
        RoundReFlight(
          id: Id.parse('019c0000-0000-7000-8000-0000000003e2'),
          sequence: 2,
          type: ReFlightType.randomDraw,
          status: ReFlightStatus.cancelled,
          sourceGroup: 1,
          flownGroup: 4,
        ),
        RoundReFlight(
          id: Id.parse('019c0000-0000-7000-8000-0000000003e3'),
          sequence: 3,
          type: ReFlightType.moveToGroup,
          status: ReFlightStatus.awaitingResponses,
          sourceGroup: 1,
          flownGroup: 2,
          claimants: [participationId(2)],
        ),
      ],
    );
    await pumpScoringPage(tester, server, round: 1, group: 1);

    await tester.tap(_menu(2));
    await tester.pumpAndSettle();
    await tester.tap(_key('menu-reflight'));
    await tester.pumpAndSettle();

    expect(_key('re-flight-detail-dialog'), findsOneWidget);
    expect(find.text(_l10n.reFlightDetailTitle(1, 'Bo Ray')), findsOneWidget);
    expect(
      find.textContaining(
        'Group A, original flight: 800.0 in its own group · Does not count',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        'Group C, re-flight: 850.0 in its own group · Counts for the round '
        '· Did not claim the re-flight',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        'Group A, Re-Flight 2: random draw, flown as Group D · cancelled',
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        'Group A, Re-Flight 3: moved into Group B · being arranged '
        '· This pilot was awarded it',
      ),
      findsOneWidget,
    );
  });
}

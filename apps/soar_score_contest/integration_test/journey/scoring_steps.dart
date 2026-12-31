import 'dart:math' show min;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/services/scoring/scoring_row.dart';
import 'package:soar_score_contest/widgets/scoring/score_row_tile.dart';

import '../support/interact.dart';
import '../support/launch_app.dart';
import '../support/open_demo_contest.dart';
import '../support/pump_until_gone.dart';
import 'journey.dart';

/// What the director types for one flight: digits for the time field (`630`
/// is 6:30) and the launch height in metres.
typedef Flight = ({String time, String height, String landing});

/// The flight of the pilot called [name], derived from where the name stands
/// in [JourneyContext.pilotNames], so the standings do not depend on the
/// draw: the first pilot flies the longest and launches lowest, each later
/// pilot flies 20 s less, and the last pilot flies far less than anyone.
/// [bonusSeconds] is added on a correction.
Flight flightOf(JourneyContext data, String name, {int bonusSeconds = 0}) {
  final index = data.pilotNames.indexOf(name);
  expect(index, greaterThanOrEqualTo(0), reason: '$name is not a pilot');
  final last = index == data.pilotNames.length - 1;
  final seconds = (last ? 150 : 590 - 20 * index) + bonusSeconds;
  final time = '${seconds ~/ 60}${(seconds % 60).toString().padLeft(2, '0')}';
  return (time: time, height: index == 0 ? '100' : '190', landing: '50');
}

Finder _key(String key) => find.byKey(ValueKey(key));

Finder _tiles() => find.byType(ScoreRowTile);

/// The tiles built right now, in tree order.
List<ScoreRowTile> _built(WidgetTester tester) =>
    tester.widgetList<ScoreRowTile>(_tiles()).toList();

/// The row of the pilot called [name] in the open group, or null when that
/// pilot is not in it. A list builds only the rows near the screen, so the
/// table is looked at from its top and, failing that, scrolled down in steps
/// to its end, where it is left.
Future<ScoringRow?> rowOf(WidgetTester tester, String name) async {
  ScoringRow? built() {
    for (final tile in _built(tester)) {
      if (tile.row.pilot.name == name) {
        return tile.row;
      }
    }
    return null;
  }

  final table = _key('score-table');
  await tester.drag(table, const Offset(0, 2000));
  await tester.pump(const Duration(milliseconds: 300));
  final top = built();
  if (top != null) {
    return top;
  }
  // Walk down in steps: a small window builds only a few rows at a time, so
  // a pilot in the middle of the list is built at neither the top nor the end.
  for (var step = 0; step < 12; step++) {
    await tester.drag(table, const Offset(0, -240));
    await tester.pump(const Duration(milliseconds: 150));
    final found = built();
    if (found != null) {
      return found;
    }
  }
  return built();
}

/// The pilots in the open group who have no score yet, leaving out [skip].
/// Walk the list so rows outside the viewport are included.
Future<List<String>> openRowNames(
  WidgetTester tester, {
  Set<String> skip = const {},
}) async {
  final list = find.descendant(
    of: _key('score-table'),
    matching: find.byType(Scrollable),
  );
  final position = tester.state<ScrollableState>(list.first).position;
  final initialOffset = position.pixels;
  final names = <String>{};
  position.jumpTo(position.minScrollExtent);
  try {
    while (true) {
      await tester.pump();
      names.addAll([
        for (final tile in _built(tester))
          if (tile.row.status == RowStatus.notEntered &&
              !skip.contains(tile.row.pilot.name))
            tile.row.pilot.name,
      ]);
      final remaining = position.maxScrollExtent - position.pixels;
      if (remaining <= 0) return names.toList();
      position.jumpTo(
        position.pixels + min(remaining, position.viewportDimension),
      );
    }
  } finally {
    position.jumpTo(initialOffset);
    await tester.pump();
  }
}

/// Every pilot with a row built now, with its status, to say what a step saw.
List<String> builtRowNames(WidgetTester tester) => [
  for (final tile in _built(tester))
    '${tile.row.pilot.name} (${tile.row.status.name})',
];

/// The pilots of [round]'s [group] first, then the rest of the roster, none of
/// [skip]. A step that uses up unscored pilots takes them from this group
/// first, so a group the draw put elsewhere keeps its open rows for the steps
/// that need several at once. It ends back in the contest's workspace.
Future<List<String>> pilotsStartingIn(
  WidgetTester tester,
  JourneyContext data,
  int round,
  int group, {
  Set<String> skip = const {},
}) async {
  await openRoundGroup(tester, round, group);
  final inGroup = [
    for (final tile in _built(tester))
      if (!skip.contains(tile.row.pilot.name)) tile.row.pilot.name,
  ];
  // Leave the page so the step that submits next reads the group fresh: an
  // open page would not know about the submission.
  await goToMainPage(tester);
  await openContest(tester, data.contestName);
  return [
    ...inGroup,
    for (final name in data.pilotNames)
      if (!inGroup.contains(name) && !skip.contains(name)) name,
  ];
}

/// Any row of the open group (the tree does not list them in screen order).
ScoringRow anyRow(WidgetTester tester) => _built(tester).first.row;

/// Opens Scoring at [round] and [group] with the page's own pickers, so the
/// call works from wherever the journey stands inside the contest.
Future<void> openRoundGroup(WidgetTester tester, int round, int group) async {
  if (find.byKey(const ValueKey('round-picker')).evaluate().isEmpty) {
    await tapRail(tester, 'Scoring');
    await pumpUntilFound(tester, _key('round-picker'));
  }
  await pumpUntilFound(tester, _tiles());
  if (find.text('Round $round of ${_roundCount(tester)}').evaluate().isEmpty) {
    await tapVisible(tester, _key('round-picker'));
    await pumpUntilFound(tester, _key('picker-item-$round'));
    await tapVisible(tester, _key('picker-item-$round'));
    await pumpUntilFound(tester, find.textContaining('Round $round of'));
  }
  if (find.textContaining('Group ${_letter(group)} of').evaluate().isEmpty) {
    await tapVisible(tester, _key('group-picker'));
    await pumpUntilFound(tester, _key('picker-item-$group'));
    await tapVisible(tester, _key('picker-item-$group'));
    await pumpUntilFound(
      tester,
      find.textContaining('Group ${_letter(group)} of'),
    );
  }
  await pumpUntilFound(tester, _tiles());
}

String _letter(int group) => String.fromCharCode(0x40 + group);

int _roundCount(WidgetTester tester) {
  final title = tester
      .widgetList<Text>(find.textContaining(RegExp(r'^Round \d+ of \d+$')))
      .firstOrNull;
  return int.parse(RegExp(r'of (\d+)').firstMatch(title?.data ?? '')![1]!);
}

/// Opens the group of [round] that [name] flies in and returns the group's
/// number. The draw decides which group that is, so every group is looked at.
Future<int> openGroupOf(
  WidgetTester tester,
  JourneyContext data,
  int round,
  String name,
) async {
  for (var group = 1; group <= data.groupsPerRound; group++) {
    await openRoundGroup(tester, round, group);
    if (await rowOf(tester, name) != null) {
      return group;
    }
  }
  fail('$name flies in no group of round $round.');
}

/// What to do with a pilot's row before it is saved.
typedef BeforeSave = Future<void> Function(WidgetTester tester, ScoringRow row);

/// Enters the flight of every row of the open group that has no score yet and
/// saves each one, in the order the page lists them. [only] limits it to the
/// first [only] rows. A cumulative penalty from [penalties] (by pilot name) is
/// applied with the save. Returns the names of the pilots scored.
Future<List<String>> scoreOpenRows(
  WidgetTester tester,
  JourneyContext data, {
  int? only,
  Map<String, int> penalties = const {},
  Set<String> skip = const {},
}) async {
  final scored = <String>[];
  while (only == null || scored.length < only) {
    final next = await _firstOpenRow(tester, skip: skip);
    if (next == null) {
      break;
    }
    final id = next.id.value;
    final name = next.pilot.name;
    await _enterFlight(tester, data, next, penalties[name]);
    final officialBefore = _officialCount(tester);
    await tapVisible(tester, _key('score-save-$id'));
    // The strip's count, not the row, tells the save landed: saving moves on
    // to the next pilot and the saved row may have scrolled out of the list.
    await _pumpUntilOfficial(tester, officialBefore + 1, name);
    scored.add(name);
  }
  return scored;
}

/// Opens [row], types the flight of its pilot and saves it as the official
/// score, waiting until the group's official count has gone up. A pilot's
/// waiting submission is replaced by the typed values.
Future<void> saveFlightOf(
  WidgetTester tester,
  JourneyContext data,
  ScoringRow row,
) async {
  final before = _officialCount(tester);
  await _enterFlight(tester, data, row, null);
  await tapVisible(tester, _key('score-save-${row.id.value}'));
  await _pumpUntilOfficial(tester, before + 1, row.pilot.name);
}

/// Opens the entry form of [row] in the open group.
///
/// Every row in the list shows its fields, open or not, so the band below them
/// (the landings and switches) tells which one is open. Saving a row opens the
/// next one, and the list scrolls to it over a few frames: a row that is there
/// at first can leave the built part of the list. So look again before each tap.
Future<void> openScoringRow(WidgetTester tester, ScoringRow row) async {
  final id = row.id.value;
  final band = _key('score-band-$id');
  for (var attempt = 0; attempt < 3; attempt++) {
    await tester.pump(const Duration(milliseconds: 500));
    if (band.evaluate().isNotEmpty) return;
    if (_key('score-row-$id').evaluate().isEmpty) {
      await rowOf(tester, row.pilot.name);
    }
    await tapVisible(tester, _key('score-row-$id'));
  }
  if (band.evaluate().isEmpty) {
    final rows = [
      for (final tile in _built(tester))
        '${tile.row.pilot.name} ${tile.row.id.value} ${tile.row.status}',
    ];
    fail('Could not open the row of ${row.pilot.name} ($id). Built: $rows');
  }
}

/// Types the flight of [row] (and [penalty] when given) without saving it.
Future<void> _enterFlight(
  WidgetTester tester,
  JourneyContext data,
  ScoringRow row,
  int? penalty,
) async {
  final id = row.id.value;
  final name = row.pilot.name;
  final flight = flightOf(data, name);
  await openScoringRow(tester, row);
  Finder time() => fieldWithKey('score-time-$id');
  await tapVisible(tester, time());
  await enterIn(tester, time(), flight.time);
  await enterIn(tester, fieldWithKey('score-height-$id'), flight.height);
  // Landing is typed as table points, after the height; the caption names
  // the band it selected.
  final landing = fieldWithKey('score-landing-$id');
  await enterIn(tester, landing, flight.landing);
  expect(tester.widget<TextField>(landing).controller!.text, flight.landing);
  if (penalty != null) {
    await pumpUntilFound(tester, _key('cumulative-penalty'));
    await enterIn(tester, _key('cumulative-penalty'), '$penalty');
    await pumpUntilFound(
      tester,
      find.text('Applied: −$penalty points from the contest total.'),
    );
  }
}

/// Enters the flights of the first [count] open rows of the group, leaving
/// out the pilots in [skip], and saves them all at once with the group's Save
/// (one bulk request). Returns the names scored.
Future<List<String>> scoreOpenRowsTogether(
  WidgetTester tester,
  JourneyContext data,
  int count, {
  Set<String> skip = const {},
}) async {
  final rows = [
    for (final tile in _built(tester))
      if (tile.row.status == RowStatus.notEntered &&
          !skip.contains(tile.row.pilot.name))
        tile.row,
  ].take(count).toList();
  expect(rows, hasLength(count), reason: 'the group has $count open rows');
  final names = [for (final row in rows) row.pilot.name];
  for (final name in names) {
    // Entering a flight can scroll the list, which unbuilds the other rows:
    // find each row again when its turn comes.
    final row = (await rowOf(tester, name))!;
    await tapVisible(tester, _key('score-row-${row.id.value}'));
    await _enterFlight(tester, data, row, null);
  }
  final officialBefore = _officialCount(tester);
  await tapVisible(tester, _key('score-save-all'));
  await _pumpUntilOfficial(
    tester,
    officialBefore + count,
    rows.first.pilot.name,
  );
  return [for (final row in rows) row.pilot.name];
}

/// The first built row that has no score and is not retired. A list builds
/// only the rows near the screen, so the table is scrolled once to reach the
/// rest before the group counts as done.
Future<ScoringRow?> _firstOpenRow(
  WidgetTester tester, {
  Set<String> skip = const {},
}) async {
  ScoringRow? open() {
    for (final tile in _built(tester)) {
      if (tile.row.status == RowStatus.notEntered &&
          !skip.contains(tile.row.pilot.name)) {
        return tile.row;
      }
    }
    return null;
  }

  final first = open();
  if (first != null) {
    return first;
  }
  final table = find.byKey(const ValueKey('score-table'));
  await tester.drag(table, const Offset(0, -600));
  await tester.pump(const Duration(milliseconds: 300));
  var lower = open();
  await tester.drag(table, const Offset(0, 2000));
  await tester.pump(const Duration(milliseconds: 300));
  if (lower == null && _entered(tester) + skip.length < _total(tester)) {
    // The strip says a pilot has no entry yet, but none is built: an open
    // row (a pilot's waiting entry opens as a form) is tall and can push the
    // rest of the list far down, so walk the whole list for the row.
    final names = await openRowNames(tester, skip: skip);
    lower = names.isEmpty ? null : await rowOf(tester, names.first);
    await tester.drag(table, const Offset(0, 4000));
    await tester.pump(const Duration(milliseconds: 300));
  }
  return lower;
}

int _entered(WidgetTester tester) => _stripNumber(tester, 1);

int _total(WidgetTester tester) => _stripNumber(tester, 2);

int _stripNumber(WidgetTester tester, int group) {
  for (final text in tester.widgetList<Text>(find.byType(Text))) {
    final match = _stripCount.firstMatch(text.data ?? '');
    if (match != null) {
      return int.parse(match[group]!);
    }
  }
  fail('The group strip is not on screen.');
}

/// Scores every group of [round] completely and checks the strip says so.
Future<void> scoreRound(
  WidgetTester tester,
  JourneyContext data,
  int round, {
  Map<String, int> penalties = const {},
  Set<String> waiting = const {},
}) async {
  for (var group = 1; group <= data.groupsPerRound; group++) {
    await openRoundGroup(tester, round, group);
    if (waiting.isNotEmpty) {
      // A snackbar left by an earlier step (for example the results "Undo")
      // can still be sitting over the status bar's Refresh on the web run.
      await pumpUntilGone(tester, find.byType(SnackBar));
      // The waiting entries arrived after the page was read: load it again.
      await tapVisible(tester, find.text('Refresh'));
      await tester.pump(const Duration(seconds: 2));
    }
    final scored = await scoreOpenRows(tester, data, penalties: penalties);
    // A pilot's waiting entry is entered, not official: the director has not
    // decided it, so the rows named in [waiting] are left alone.
    var left = 0;
    for (final name in waiting) {
      if (await rowOf(tester, name) != null) left++;
    }
    expectGroupScored(
      tester,
      waiting: left,
      detail:
          'round $round group $group scored $scored; rows '
          '${[for (final t in _built(tester)) '${t.row.pilot.name} ${t.row.status}']}',
    );
  }
  if (waiting.isEmpty) {
    await pumpUntilFound(tester, find.text('Round scored'));
  }
}

/// Checks the strip counts every pilot of the group as entered and official.
void expectGroupScored(
  WidgetTester tester, {
  int waiting = 0,
  int open = 0,
  String detail = '',
}) {
  final counts = RegExp(r'^(\d+) of (\d+) entered · (\d+) official$');
  final texts = tester
      .widgetList<Text>(find.byType(Text))
      .map((t) => t.data)
      .whereType<String>()
      .map(counts.firstMatch)
      .whereType<RegExpMatch>()
      .toList();
  expect(texts, hasLength(1), reason: 'the strip shows one count');
  final m = texts.single;
  expect(
    int.parse(m[1]!),
    int.parse(m[2]!) - open,
    reason: 'every pilot but $open left open is entered; $detail',
  );
  expect(
    int.parse(m[3]!),
    int.parse(m[2]!) - open - waiting,
    reason: 'every score is official but $waiting waiting; $detail',
  );
}

/// Opens the history of the row of [name] from its row menu.
Future<void> openRowHistory(WidgetTester tester, ScoringRow row) async {
  final menu = _key('row-menu-${row.id.value}');
  if (menu.evaluate().isEmpty) {
    // A list builds only the rows near the screen; saving moved on to the
    // next pilot, so go back to the top.
    await tester.drag(_key('score-table'), const Offset(0, 2000));
    await tester.pump(const Duration(milliseconds: 300));
  }
  await pumpUntilFound(tester, menu);
  await tapVisible(tester, menu);
  await pumpUntilFound(tester, _key('menu-history'));
  await tapVisible(tester, _key('menu-history'));
  await pumpUntilFound(tester, _key('score-history-dialog'));
}

Future<void> closeHistory(WidgetTester tester) async {
  await tapVisible(tester, _key('score-history-close'));
  await pumpUntilGone(tester, _key('score-history-dialog'));
}

final _stripCount = RegExp(r'^(\d+) of (\d+) entered · (\d+) official$');

/// The counts in the open group's strip: (entered, total, official).
(int entered, int total, int official) groupStripCounts(WidgetTester tester) {
  for (final text in tester.widgetList<Text>(find.byType(Text))) {
    final match = _stripCount.firstMatch(text.data ?? '');
    if (match != null) {
      return (int.parse(match[1]!), int.parse(match[2]!), int.parse(match[3]!));
    }
  }
  fail('The group strip is not on screen.');
}

/// The official count in the group's strip.
int _officialCount(WidgetTester tester) {
  for (final text in tester.widgetList<Text>(find.byType(Text))) {
    final match = _stripCount.firstMatch(text.data ?? '');
    if (match != null) {
      return int.parse(match[3]!);
    }
  }
  fail('The group strip is not on screen.');
}

Future<void> _pumpUntilOfficial(
  WidgetTester tester,
  int expected,
  String name,
) async {
  final end = DateTime.now().add(const Duration(seconds: 30));
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 200));
    if (_officialCount(tester) >= expected) {
      return;
    }
  }
  fail('The score of $name did not become official ($expected official).');
}

import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soar_score_contest/l10n/app_localization_delegates.dart';
import 'package:soar_score_contest/l10n/app_localizations.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/services/tasks/round_task_text.dart';
import 'package:soar_score_contest/widgets/tasks/task_list_editor.dart';
import 'package:soar_score_core/soar_score_core.dart';

final _l10n = AppLocalizationsEn();

F3kTask _task(String code) => f3kTaskForCode(code)!;

/// Holds the tasks the editor edits, as a page would.
class _Host extends StatefulWidget {
  const _Host({
    required this.rounds,
    required this.initial,
    this.fixed = const {},
    this.showErrors = false,
    this.first = 1,
  });

  final int rounds;
  final Map<int, String> initial;
  final Set<int> fixed;
  final bool showErrors;
  final int first;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late Map<int, F3kTask> tasks = {
    for (final MapEntry(:key, :value) in widget.initial.entries)
      key: _task(value),
  };

  @override
  Widget build(BuildContext context) => TaskListEditor(
    firstRound: widget.first,
    rounds: widget.rounds,
    tasks: tasks,
    fixedRounds: widget.fixed,
    showErrors: widget.showErrors,
    random: Random(7),
    onChanged: (changed) => setState(() => tasks = {...tasks, ...changed}),
  );
}

Future<void> _pump(
  WidgetTester tester,
  _Host host, {
  Size size = const Size(1000, 1400),
  double textScale = 1,
  Brightness brightness = Brightness.light,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: ThemeData(brightness: brightness),
      localizationsDelegates: appLocalizationDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: child!,
      ),
      home: Scaffold(body: SingleChildScrollView(child: host)),
    ),
  );
  await tester.pumpAndSettle();
}

Map<int, String> _codes(WidgetTester tester) => tester
    .state<_HostState>(find.byType(_Host))
    .tasks
    .map((round, task) => MapEntry(round, task.code));

Finder _row(int round) => find.byKey(ValueKey('task-round-$round'));

Finder _in(int round, String text) =>
    find.descendant(of: _row(round), matching: find.text(text));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _key(String key) => find.byKey(ValueKey(key));

void main() {
  testWidgets('a round is given a task and a variant from the picker', (
    tester,
  ) async {
    await _pump(tester, const _Host(rounds: 3, initial: {2: 'G'}));
    expect(find.text(_l10n.taskListStatus(1, 3, 2)), findsOneWidget);
    expect(_in(1, _l10n.taskMissing), findsOneWidget);
    // Not an error until the director tries to continue.
    expect(_in(1, _l10n.taskMissingError(1)), findsNothing);

    await _tap(tester, _key('choose-task-1'));
    expect(find.text(_l10n.taskPickerTitle(1)), findsOneWidget);
    expect(find.byType(RadioListTile<String>), findsNWidgets(14));
    expect(find.text(_l10n.taskUsedIn(1, '2')), findsOneWidget);
    expect(find.text(_l10n.taskSameAs(1, '2')), findsOneWidget);
    expect(find.text(_l10n.taskForFlyOffs), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    final use = tester.widget<FilledButton>(_key('use-task'));
    expect(use.onPressed, isNull);

    await _tap(tester, _key('task-option-B'));
    await _tap(tester, _key('task-variant-B7'));
    await _tap(tester, _key('use-task'));

    expect(_codes(tester), {1: 'B7', 2: 'G'});
    expect(_in(1, taskTitle(_l10n, _task('B7'))), findsOneWidget);
    expect(_in(1, '7:00 · 3:00 each'), findsOneWidget);
  });

  testWidgets('a task with variants starts at 10:00, or 3 launches', (
    tester,
  ) async {
    await _pump(tester, const _Host(rounds: 5, initial: {}));
    await _tap(tester, _key('choose-task-1'));
    await _tap(tester, _key('task-option-C'));
    await _tap(tester, _key('use-task'));
    expect(_codes(tester), {1: 'C3'});
    expect(_in(1, '3 launches'), findsOneWidget);
  });

  testWidgets('cancelling the picker changes nothing', (tester) async {
    await _pump(tester, const _Host(rounds: 5, initial: {1: 'A7'}));
    await _tap(tester, _key('choose-task-1'));
    await _tap(tester, _key('task-option-N'));
    await _tap(tester, find.text(_l10n.cancelButton));
    expect(_codes(tester), {1: 'A7'});
  });

  testWidgets('the description opens and closes', (tester) async {
    await _pump(tester, const _Host(rounds: 5, initial: {1: 'L7'}));
    final description = taskDescription(_l10n, _task('L7'));
    expect(find.text(description), findsNothing);
    await _tap(tester, _key('task-description-1'));
    expect(find.text(description), findsOneWidget);
    await _tap(tester, _key('task-description-1'));
    expect(find.text(description), findsNothing);
  });

  testWidgets('Suggest tasks fills the empty rounds and announces it', (
    tester,
  ) async {
    await _pump(tester, const _Host(rounds: 6, initial: {2: 'M', 4: 'A7'}));
    await _tap(tester, _key('suggest-tasks'));

    expect(find.byType(AlertDialog), findsNothing);
    final codes = _codes(tester);
    expect(codes, hasLength(6));
    expect(codes[2], 'M');
    expect(codes[4], 'A7');
    expect(
      tester.takeAnnouncements().map((a) => a.message),
      contains(_l10n.taskSuggested(4)),
    );
    expect(find.text(_l10n.taskListComplete), findsOneWidget);
    expect(find.text(_l10n.taskSuggestAgain), findsOneWidget);
  });

  testWidgets('Suggest again asks, and keeps Task M and fixed rounds', (
    tester,
  ) async {
    const tasks = {1: 'G', 2: 'M', 3: 'A7', 4: 'E15', 5: 'C5'};
    await _pump(tester, const _Host(rounds: 5, initial: tasks, fixed: {1}));

    await _tap(tester, _key('suggest-tasks'));
    expect(find.text(_l10n.taskReplaceTitle(3)), findsOneWidget);
    expect(find.text(_l10n.taskReplaceBody(3, '3, 4 and 5')), findsOneWidget);
    expect(find.text(_l10n.taskReplaceKeepsFlyOff(1, '2')), findsOneWidget);
    expect(find.text(_l10n.taskReplaceKeepsFixed(1, '1')), findsOneWidget);
    await _tap(tester, find.text(_l10n.taskReplaceCancel));
    expect(_codes(tester), tasks);

    await _tap(tester, _key('suggest-tasks'));
    await _tap(tester, find.text(_l10n.taskReplaceConfirm));
    final codes = _codes(tester);
    expect(codes[1], 'G');
    expect(codes[2], 'M');
    // Suggestions only use the 10:00 and 3-launch variants.
    expect(codes[3], isNot('A7'));
    expect(codes[4], isNot('E15'));
    expect(codes[5], isNot('C5'));
  });

  testWidgets('a round with scores is fixed', (tester) async {
    await _pump(tester, const _Host(rounds: 1, initial: {1: 'G'}, fixed: {1}));
    expect(_in(1, _l10n.taskFixed), findsOneWidget);
    expect(_key('choose-task-1'), findsNothing);
    // Nothing is left that Suggest again could replace.
    final suggest = tester.widget<OutlinedButton>(_key('suggest-tasks'));
    expect(suggest.onPressed, isNull);
  });

  testWidgets('a fixed round without a task is not filled', (tester) async {
    await _pump(tester, const _Host(rounds: 3, initial: {2: 'G'}, fixed: {1}));
    await _tap(tester, _key('suggest-tasks'));
    expect(_codes(tester).keys, unorderedEquals([2, 3]));
    // Nothing is left to fill, so the next press replaces.
    expect(find.text(_l10n.taskSuggestAgain), findsOneWidget);
  });

  testWidgets('warnings name the problem', (tester) async {
    await _pump(
      tester,
      const _Host(
        rounds: 5,
        initial: {1: 'C3', 2: 'C4', 3: 'C3', 4: 'G', 5: 'M'},
      ),
    );
    expect(_in(1, _l10n.taskSameAs(1, '2')), findsOneWidget);
    expect(_in(2, _l10n.taskSameAs(2, '1 and 3')), findsOneWidget);
    expect(_in(5, _l10n.taskFlyOffWarning), findsOneWidget);
    expect(find.text(_l10n.taskTooFewDifferent(3, 5)), findsOneWidget);
    expect(find.text(_l10n.taskTooFewRounds), findsNothing);
  });

  testWidgets('fewer than five rounds warns', (tester) async {
    await _pump(tester, const _Host(rounds: 4, initial: {}));
    expect(find.text(_l10n.taskTooFewRounds), findsOneWidget);
  });

  testWidgets('a missing task is an error once the director continues', (
    tester,
  ) async {
    await _pump(
      tester,
      const _Host(rounds: 2, initial: {1: 'G'}, showErrors: true),
    );
    expect(_in(2, _l10n.taskMissingError(2)), findsOneWidget);
    expect(_in(1, _l10n.taskMissingError(1)), findsNothing);
  });

  testWidgets('a task can be chosen with the keyboard', (tester) async {
    await _pump(tester, const _Host(rounds: 1, initial: {}));
    tester
        .state<TaskListEditorState>(find.byType(TaskListEditor))
        .focusRound(1);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.text(_l10n.taskPickerTitle(1)), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(_key('use-task')).onPressed, isNotNull);
  });

  for (final brightness in Brightness.values) {
    testWidgets('fits a narrow window at 130% text (${brightness.name}), with '
        '48dp targets', (tester) async {
      await _pump(
        tester,
        const _Host(
          rounds: 6,
          initial: {1: 'E15', 2: 'E10', 3: 'M', 4: 'B10', 5: 'L10'},
          fixed: {1},
          showErrors: true,
        ),
        size: const Size(400, 1800),
        textScale: 1.3,
        brightness: brightness,
      );
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));

      await _tap(tester, _key('choose-task-2'));
      expect(find.text(_l10n.taskPickerTitle(2)), findsOneWidget);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    });
  }

  group('only some rounds', () {
    testWidgets('shows them with the round before, and counts only them', (
      tester,
    ) async {
      await _pump(
        tester,
        const _Host(first: 4, rounds: 5, initial: {1: 'A10', 3: 'D', 4: 'D'}),
      );

      expect(_row(3), findsNothing);
      expect(_row(4), findsOneWidget);
      expect(find.text(_l10n.taskListRange(2, 4, 5)), findsOneWidget);
      expect(find.text(_l10n.taskListStatus(1, 2, 1)), findsOneWidget);
      expect(
        find.text(_l10n.taskListBefore(3, taskTitle(_l10n, _task('D')))),
        findsOneWidget,
      );
      // The round before the list counts as a neighbour.
      expect(_in(4, _l10n.taskSameAs(1, '3')), findsOneWidget);
    });

    testWidgets('Suggest and Suggest again leave the hidden rounds alone', (
      tester,
    ) async {
      await _pump(
        tester,
        const _Host(first: 4, rounds: 5, initial: {1: 'A10', 3: 'D'}),
      );
      await _tap(tester, find.byKey(const ValueKey('suggest-tasks')));
      expect(_codes(tester).keys, unorderedEquals([1, 3, 4, 5]));
      expect(find.text(_l10n.taskListRangeComplete), findsOneWidget);

      await _tap(tester, find.byKey(const ValueKey('suggest-tasks')));
      expect(find.text(_l10n.taskReplaceTitle(2)), findsOneWidget);
      await _tap(tester, find.text(_l10n.taskReplaceConfirm));
      final codes = _codes(tester);
      expect(codes[1], 'A10');
      expect(codes[3], 'D');
      expect(codes[2], isNull);
    });
  });
}

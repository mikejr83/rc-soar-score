import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_core/soar_score_core.dart';
import 'package:soar_score_self_score/l10n/app_localizations_en.dart';
import 'package:soar_score_self_score/services/task_text.dart';

final _l10n = AppLocalizationsEn();

String _instruction(String code) =>
    taskInstruction(_l10n, f3kTaskForCode(code)!);

void main() {
  test('the descriptions are the ones in the F3K requirements', () {
    final rules = File('../../plan/business-requirements/disciplines/f3k.md')
        .readAsStringSync();
    final section = rules
        .split('### Task descriptions')[1]
        .split('\n### ')
        .first;
    final settled = {
      for (final row in RegExp(
        r'^\| ([A-N]) +\| (.+?) +\|\r?$',
        multiLine: true,
      ).allMatches(section))
        row.group(1)!: row.group(2)!.replaceAll(RegExp('[{}]'), ''),
    };
    expect(settled, hasLength(14));
    // The values in braces are those of each task's first variant.
    for (final letter in settled.keys) {
      final task = f3kTaskCatalogue.firstWhere((t) => t.letter == letter);
      expect(taskDescription(_l10n, task), settled[letter], reason: letter);
    }
  });

  test('a variant has its own values', () {
    String text(String code) => taskDescription(_l10n, f3kTaskForCode(code)!);
    expect(text('A7'), startsWith('Any number of launches in 7:00.'));
    expect(text('B7'), contains('in 7:00. Only the last two attempts'));
    expect(text('B7'), contains('up to 3:00 each'));
    expect(text('C5'), contains('together, 5 times'));
    expect(text('E15'), contains('targets count in 15:00'));
    expect(text('L7'), 'One launch in 7:00. It counts up to 6:59.');
  });

  test('every task has a name of its own', () {
    for (final task in f3kTaskCatalogue) {
      expect(taskTitle(_l10n, task), startsWith('${task.letter}: '));
    }
    expect(taskTitle(_l10n, f3kTaskForCode('M')!), 'M: Huge Ladder');
    expect(f3kTaskCatalogue.where(isFlyOffTask).map((t) => t.code), ['M']);
  });

  test('the instruction says which attempts, and in what order', () {
    expect(_instruction('A10'), 'Enter the last attempt');
    expect(_instruction('B7'), 'Enter the last 2 attempts, in the order flown');
    expect(_instruction('C3'), 'Enter all 3 attempts, in the order flown');
    expect(_instruction('D'), 'Enter both attempts, in the order flown');
    expect(_instruction('E15'), 'Enter one credited time for each target met');
    expect(_instruction('G'), 'Enter the 5 longest attempts, in any order');
    expect(_instruction('L10'), 'Enter the one attempt');
    expect(_instruction('N'), 'Enter the longest attempt');
  });

  test('the most each attempt can score', () {
    String most(String code) => taskMost(_l10n, f3kTaskForCode(code)!);
    expect(most('G'), '2:00');
    expect(most('H'), '4:00, 3:00, 2:00, 1:00');
    expect(most('K'), '1:00, 1:30, 2:00, 2:30, 3:00');
    expect(most('E10'), 'the target');
  });
}

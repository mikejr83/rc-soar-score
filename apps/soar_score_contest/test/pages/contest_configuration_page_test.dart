import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:soar_score_api/soar_score_api.dart';
import 'package:soar_score_contest/api_client_provider.dart';
import 'package:soar_score_contest/l10n/app_localization_delegates.dart';
import 'package:soar_score_contest/l10n/app_localizations.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/pages/contest/configuration_page.dart';
import 'package:soar_score_contest/services/configuration/setting_keys.dart';
import 'package:soar_score_contest/services/new_contest/wizard_discipline.dart';
import 'package:soar_score_contest/widgets/configuration/fixed_chip.dart';
import 'package:soar_score_contest/widgets/configuration/round_tasks_summary.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../support/configuration_fixtures.dart';

Future<void> _pump(
  WidgetTester tester,
  ConfigServer server, {
  Size size = const Size(1280, 900),
  Future<http.Response> Function(http.Request)? handler,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ApiClientInherited(
      client: ApiClient(
        baseUrl: Uri.parse('http://localhost'),
        httpClient: MockClient(handler ?? server.handle),
      ),
      child: const MaterialApp(
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: ContestConfigurationPage(contestId: configContestId),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

final _saveButton = find.widgetWithText(FilledButton, 'Save configuration');
final _confirmSave = find.byKey(const ValueKey('confirm-save'));
final _l10n = AppLocalizationsEn();

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

/// Taps the segment labelled [label] in the setting [setting].
Future<void> _segment(WidgetTester tester, String setting, String label) async {
  final row = find.byKey(ValueKey('field-$setting'));
  final segment = find.descendant(of: row, matching: find.text(label));
  await _scrollTo(tester, segment);
  await tester.tap(segment);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('shows every section of the saved configuration', (tester) async {
    await _pump(tester, ConfigServer(revision: configRevision(1)));

    for (final title in [
      'Contest details',
      'Discipline and rules',
      'Landing table',
      'Scoring',
      'Participant options',
      'Participants',
      'Draw options',
      'Scoring access',
      'Administration lock',
      'Public updates and reviews',
    ]) {
      expect(find.text(title, skipOffstage: false), findsWidgets);
    }
    expect(find.text('F5J default', skipOffstage: false), findsWidgets);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('field-discipline'), skipOffstage: false),
        matching: find.text(WizardDiscipline.f5j.name, skipOffstage: false),
      ),
      findsOneWidget,
    );
    expect(
      find.text(WizardDiscipline.f5j.task!, skipOffstage: false),
      findsOneWidget,
    );
    expect(find.text('Ready to draw'), findsNothing);
    expect(find.text('Can’t be drawn yet'), findsOneWidget);
  });

  testWidgets('scoring access and the lock are shown, changed in Workspace', (
    tester,
  ) async {
    await _pump(
      tester,
      ConfigServer(
        contest: configContest(lock: AdminLock.locked),
        revision: configRevision(1),
      ),
    );

    final access = find.byKey(const ValueKey('state-scoringAccess'));
    final lock = find.byKey(const ValueKey('state-adminLock'));
    expect(tester.widget<Text>(access.first).data, 'Closed');
    expect(tester.widget<Text>(lock.first).data, 'Locked');
    expect(
      find.text('Change in Workspace', skipOffstage: false),
      findsNWidgets(2),
    );
  });

  testWidgets('a drawn matrix shows its revision, group sizes and fairness', (
    tester,
  ) async {
    await _pump(
      tester,
      ConfigServer(
        revision: configRevision(1),
        participations: [for (var i = 1; i <= 4; i++) configParticipation(i)],
        matrix: configDrawnMatrix(fairnessSummary: {'fairness_score': 92.0}),
      ),
    );

    expect(find.text('Revision 1'), findsOneWidget);
    expect(find.text('Good draw, 92%'), findsOneWidget);
  });

  testWidgets('the save bar appears only while the draft differs', (
    tester,
  ) async {
    await _pump(tester, ConfigServer(revision: configRevision(1)));
    expect(find.text('Discard changes'), findsNothing);

    await _segment(tester, 'decimal_places', '2');
    expect(find.text('1 unsaved change'), findsOneWidget);
    expect(find.text('No effect on the matrix or results'), findsOneWidget);

    await tester.tap(find.text('Discard changes'));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes'), findsNothing);
  });

  testWidgets('saving posts the next revision and clears the bar', (
    tester,
  ) async {
    final server = ConfigServer(revision: configRevision(1));
    await _pump(tester, server);

    await _segment(tester, 'decimal_places', '2');
    await tester.tap(_saveButton);
    await tester.pumpAndSettle();

    expect(server.saved!['base_revision_number'], 1);
    expect((server.saved!['config'] as Map)['core']['decimal_places'], 2);
    expect(find.text('Discard changes'), findsNothing);
    expect(server.updatedContest, isNull);
  });

  testWidgets('scores become official: three options, the default tagged', (
    tester,
  ) async {
    await _pump(
      tester,
      ConfigServer(
        revision: configRevision(
          1,
          core: {'scores_become_official': 'EndOfRound'},
        ),
      ),
    );
    final field = find.byKey(
      const ValueKey('field-scores_become_official'),
      skipOffstage: false,
    );
    expect(field, findsOneWidget);
    for (final title in [
      'At end of round',
      'At end of flight group',
      'Manually',
    ]) {
      expect(
        find.descendant(
          of: field,
          matching: find.text(title, skipOffstage: false),
        ),
        findsOneWidget,
      );
    }
    // Only the option new contests start with is tagged as the default.
    expect(
      find.descendant(
        of: field,
        matching: find.text('F5J default', skipOffstage: false),
      ),
      findsOneWidget,
    );
  });

  testWidgets('a contest with no stored setting reads Manually', (
    tester,
  ) async {
    final server = ConfigServer(revision: configRevision(1));
    await _pump(tester, server);

    final field = find.byKey(const ValueKey('field-scores_become_official'));
    await _scrollTo(tester, field);
    final selected = tester
        .widget<RadioGroup<Object>>(
          find.descendant(of: field, matching: find.byType(RadioGroup<Object>)),
        )
        .groupValue;
    expect(selected, 'Manual');
    // Nothing differs from what is stored, so there is nothing to save.
    expect(find.text('Discard changes'), findsNothing);
  });

  testWidgets('scores become official is saved with the next revision, also '
      'while the contest is running', (tester) async {
    final server = ConfigServer(
      contest: configContest(state: LifecycleState.running),
      revision: configRevision(1, core: {'scores_become_official': 'Manual'}),
    );
    await _pump(tester, server);

    final choice = find.descendant(
      of: find.byKey(const ValueKey('field-scores_become_official')),
      matching: find.text('At end of flight group'),
    );
    await _scrollTo(tester, choice);
    await tester.tap(choice);
    await tester.pumpAndSettle();
    await tester.tap(_saveButton);
    await tester.pumpAndSettle();
    if (_confirmSave.evaluate().isNotEmpty) {
      await tester.tap(_confirmSave);
      await tester.pumpAndSettle();
    }

    expect(server.saved!['base_revision_number'], 1);
    expect(
      (server.saved!['config'] as Map)['core']['scores_become_official'],
      'EndOfGroup',
    );
  });

  testWidgets('a failed recalculation after saving is reported', (
    tester,
  ) async {
    final server = ConfigServer(
      revision: configRevision(1),
      recalculationWarning:
          'Recalculation failed after a configuration change; the results are '
          'stale',
    );
    await _pump(tester, server);

    await _segment(tester, 'decimal_places', '2');
    await tester.tap(_saveButton);
    await tester.pumpAndSettle();

    expect(
      find.textContaining(_l10n.configSavedRevision(2, '')),
      findsOneWidget,
    );
    expect(find.textContaining('the results are stale.'), findsOneWidget);
  });

  testWidgets('changed contest details are saved to the contest', (
    tester,
  ) async {
    final server = ConfigServer(revision: configRevision(1));
    await _pump(tester, server);

    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('field-city')),
        matching: find.byType(TextField),
      ),
      'Boulder',
    );
    await tester.pumpAndSettle();
    await tester.tap(_saveButton);
    await tester.pumpAndSettle();

    expect(server.updatedContest!['city'], 'Boulder');
    expect(server.saved, isNull);
  });

  testWidgets('an invalid value blocks Save and is listed in the bar', (
    tester,
  ) async {
    await _pump(tester, ConfigServer(revision: configRevision(1)));

    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('field-name')),
        matching: find.byType(TextField),
      ),
      '',
    );
    await tester.pumpAndSettle();

    expect(find.text('Enter a contest name.'), findsOneWidget);
    expect(
      find.text('1 setting needs fixing before you can save'),
      findsOneWidget,
    );
    expect(find.text('Fix 1 error to save'), findsOneWidget);
    expect(tester.widget<FilledButton>(_saveButton).onPressed, isNull);
  });

  testWidgets('a working time over the limit says what to enter', (
    tester,
  ) async {
    await _pump(tester, ConfigServer(revision: configRevision(1)));

    final field = find.descendant(
      of: find.byKey(const ValueKey('field-d_working_time')),
      matching: find.byType(TextField),
    );
    await _scrollTo(tester, field);
    await tester.enterText(field, '10:75');
    await tester.pumpAndSettle();

    expect(find.textContaining('Seconds go up to 59'), findsWidgets);
  });

  testWidgets('F3L: a maximum flight time over the working time blocks Save', (
    tester,
  ) async {
    final server = ConfigServer(
      revision: configRevision(1, profile: SystemDisciplineProfiles.f3l),
    );
    await _pump(tester, server);
    Finder input(String key) => find.descendant(
      of: find.byKey(ValueKey('field-$key')),
      matching: find.byType(TextField),
    );
    String text(String key) =>
        tester.widget<TextField>(input(key)).controller!.text;

    await _scrollTo(tester, input('d_target_time'));
    expect(text('d_target_time'), '6:00');
    expect(text('d_working_time'), '9:00');

    await tester.enterText(input('d_target_time'), '9:30');
    await tester.pumpAndSettle();
    expect(
      find.text('Can’t be longer than the working time (9:00).'),
      findsOneWidget,
    );
    expect(tester.widget<FilledButton>(_saveButton).onPressed, isNull);

    await tester.enterText(input('d_target_time'), '7:00');
    await tester.pumpAndSettle();
    await tester.tap(_saveButton);
    await tester.pumpAndSettle();
    final discipline = (server.saved!['config'] as Map)['discipline'] as Map;
    expect(discipline['target_time'], 420);
    expect(discipline['working_time'], 540);
  });

  testWidgets('F3L: the default drop after a four-round draw does not block '
      'other edits', (tester) async {
    final server = ConfigServer(
      revision: configRevision(
        1,
        profile: SystemDisciplineProfiles.f3l,
        core: {
          'drop_after_rounds': [5],
        },
      ),
      matrix: configDrawnMatrix(),
    );
    await _pump(tester, server);
    final host = find.descendant(
      of: find.byKey(const ValueKey('field-${SettingKeys.host}')),
      matching: find.byType(TextField),
    );
    await _scrollTo(tester, host);
    await tester.enterText(host, 'Another club');
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(_saveButton).onPressed, isNotNull);
    await tester.tap(_saveButton);
    await tester.pumpAndSettle();
    expect(server.updatedContest!['host'], 'Another club');
  });

  testWidgets('a house rule shows the official value and resets to it', (
    tester,
  ) async {
    await _pump(
      tester,
      ConfigServer(
        revision: configRevision(1, discipline: {'working_time': 480}),
      ),
    );

    expect(find.text('1 house rule', skipOffstage: false), findsOneWidget);
    final reset = find.text('Reset to F5J default');
    await _scrollTo(tester, reset);
    await tester.tap(reset);
    await tester.pumpAndSettle();
    expect(find.text('Reset to F5J default'), findsNothing);
    expect(find.text('F5J default', skipOffstage: false), findsWidgets);
  });

  testWidgets('motor restart has three options and the drop note follows', (
    tester,
  ) async {
    await _pump(
      tester,
      ConfigServer(
        revision: configRevision(
          1,
          core: {
            'drop_after_rounds': [4],
          },
          discipline: {'motor_restart_mode': 'non_droppable'},
        ),
      ),
    );

    for (final title in ['Allowed', 'Allowed, not dropped', 'Not allowed']) {
      expect(find.text(title, skipOffstage: false), findsWidgets);
    }
    expect(
      find.text(_l10n.configNoteMotorRestart, skipOffstage: false),
      findsOneWidget,
    );
    expect(find.text('Not revisioned', skipOffstage: false), findsNothing);
    expect(find.text('Rules version', skipOffstage: false), findsNothing);
  });

  testWidgets('team protection blocks Seeded with a one-tap fix', (
    tester,
  ) async {
    await _pump(
      tester,
      ConfigServer(
        revision: configRevision(
          1,
          core: {
            'teams_enabled': true,
            'team_pilot_count': 3,
            'team_protection': true,
          },
        ),
      ),
    );

    final fix = find.text(_l10n.configFixTurnOffTeamProtection);
    await _scrollTo(tester, fix);
    await tester.tap(fix);
    await tester.pumpAndSettle();

    expect(find.text(_l10n.configFixTurnOffTeamProtection), findsNothing);
    expect(find.text('2 unsaved', skipOffstage: false), findsWidgets);
  });

  testWidgets('a change that outdates the drawn matrix asks first', (
    tester,
  ) async {
    final server = ConfigServer(
      revision: configRevision(1),
      participations: [configParticipation(1), configParticipation(2)],
      matrix: configDrawnMatrix(),
    );
    await _pump(tester, server);
    expect(find.text('Drawn and in sync'), findsOneWidget);

    await _segment(tester, 'lane_mode', 'Random');
    expect(find.text('Makes the drawn matrix out of date'), findsOneWidget);

    await tester.tap(_saveButton);
    await tester.pumpAndSettle();
    expect(find.text('The drawn matrix becomes out of date'), findsOneWidget);
    expect(server.saved, isNull);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(server.saved, isNull);

    await tester.tap(_saveButton);
    await tester.pumpAndSettle();
    await tester.tap(_confirmSave);
    await tester.pumpAndSettle();
    expect((server.saved!['config'] as Map)['core']['lane_mode'], 'Random');
  });

  testWidgets('a lane change with no matrix saves without a dialog', (
    tester,
  ) async {
    final server = ConfigServer(revision: configRevision(1));
    await _pump(tester, server);

    await _segment(tester, 'lane_mode', 'Random');
    await tester.tap(_saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Save configuration?'), findsNothing);
    expect(server.saved, isNotNull);
  });

  testWidgets('fixed settings once scoring has started', (tester) async {
    final server = ConfigServer(
      contest: configContest(state: LifecycleState.running),
      revision: configRevision(1),
      participations: [configParticipation(1), configParticipation(2)],
      matrix: configDrawnMatrix(),
    );
    await _pump(tester, server);

    expect(find.text(_l10n.configScoringStartedTitle), findsOneWidget);
    // The reason is the Fixed chip's tooltip, not a block under the setting.
    expect(
      find.text('Fixed once scoring has started.', skipOffstage: false),
      findsNothing,
    );
    expect(find.text(_l10n.configFixedChip, skipOffstage: false), findsWidgets);
    final lanes = find.descendant(
      of: find.byKey(const ValueKey('field-lane_mode')),
      matching: find.byType(FixedChip),
    );
    await _scrollTo(tester, lanes);
    await tester.tap(lanes);
    await tester.pumpAndSettle();
    expect(find.text('Fixed once scoring has started.'), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        _l10n.configFixedChipSemantics('Fixed once scoring has started.'),
      ),
      findsWidgets,
    );

    await _segment(tester, 'decimal_places', '2');
    expect(find.text('Recalculates all results'), findsOneWidget);
  });

  testWidgets('a locked contest is read-only', (tester) async {
    await _pump(
      tester,
      ConfigServer(
        contest: configContest(lock: AdminLock.locked),
        revision: configRevision(1),
        participations: [configParticipation(1), configParticipation(2)],
      ),
    );

    expect(find.text(_l10n.configAdminLockedTitle), findsOneWidget);
    final classes = find.descendant(
      of: find.byKey(const ValueKey('field-classes_enabled')),
      matching: find.byType(Switch),
    );
    await _scrollTo(tester, classes);
    expect(tester.widget<Switch>(classes).onChanged, isNull);
    expect(find.text('Discard changes'), findsNothing);
  });

  testWidgets('a completed contest is read-only', (tester) async {
    await _pump(
      tester,
      ConfigServer(
        contest: configContest(state: LifecycleState.completed),
        revision: configRevision(1),
      ),
    );
    // The page banner and the readiness panel both say it now.
    expect(find.text(_l10n.configCompletedTitle), findsWidgets);
  });

  testWidgets(
    'a completed contest with a drawn matrix: finished, participants locked',
    (tester) async {
      await _pump(
        tester,
        ConfigServer(
          contest: configContest(state: LifecycleState.completed),
          revision: configRevision(1),
          participations: [configParticipation(1), configParticipation(2)],
          matrix: configDrawnMatrix(),
        ),
      );
      expect(
        find.text(_l10n.configCompletedTitle, skipOffstage: false),
        findsWidgets,
      );
      expect(find.text('Drawn and in sync'), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('nav-participants')),
          matching: find.byIcon(Icons.lock),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'an admin-locked contest does not add a read-only mark to participants',
    (tester) async {
      await _pump(
        tester,
        ConfigServer(
          contest: configContest(lock: AdminLock.locked),
          revision: configRevision(1),
          participations: [configParticipation(1), configParticipation(2)],
        ),
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('nav-participants')),
          matching: find.text('Read-only'),
        ),
        findsNothing,
      );
    },
  );

  testWidgets('another device saved first: latest is shown, edits kept', (
    tester,
  ) async {
    final server = ConfigServer(
      revision: configRevision(1),
      conflictOnSave: true,
    );
    await _pump(tester, server);

    await _segment(tester, 'decimal_places', '2');
    await tester.tap(_saveButton);
    await tester.pumpAndSettle();

    expect(find.text(_l10n.configUpdatedTitle), findsOneWidget);
    await tester.tap(find.text(_l10n.commonOk));
    await tester.pumpAndSettle();
    expect(find.text('1 unsaved change'), findsOneWidget);
  });

  testWidgets('a failed save keeps the values and offers Retry', (
    tester,
  ) async {
    final server = ConfigServer(revision: configRevision(1));
    var fail = true;
    await _pump(
      tester,
      server,
      handler: (request) async => fail && request.method == 'POST'
          ? http.Response('boom', 500)
          : server.handle(request),
    );

    await _segment(tester, 'decimal_places', '2');
    await tester.tap(_saveButton);
    await tester.pumpAndSettle();
    expect(find.text('Couldn’t save the configuration'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(server.saved, isNotNull);
  });

  testWidgets('the landing picker previews a table and uses it', (
    tester,
  ) async {
    await _pump(tester, ConfigServer(revision: configRevision(1)));

    await _scrollTo(tester, find.text('Change table'));
    await tester.tap(find.text('Change table'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a landing table'), findsOneWidget);

    await tester.tap(find.text('Club tape'));
    await tester.pumpAndSettle();
    expect(find.text('Preview'), findsOneWidget);
    await tester.tap(find.text('Use this table'));
    await tester.pumpAndSettle();

    expect(find.text('Club tape'), findsOneWidget);
    expect(find.text('Saved: F5J standard'), findsOneWidget);
  });

  testWidgets('narrow pages use the chip row and show readiness inline', (
    tester,
  ) async {
    await _pump(
      tester,
      ConfigServer(revision: configRevision(1)),
      size: const Size(700, 900),
    );
    expect(find.byType(ChoiceChip), findsWidgets);
    expect(find.text('On this page'), findsNothing);
    expect(find.text('Matrix readiness', skipOffstage: false), findsOneWidget);
  });

  testWidgets('a load refused for access has no Retry', (tester) async {
    final server = ConfigServer(revision: configRevision(1));
    await _pump(
      tester,
      server,
      handler: (request) async => http.Response(
        '{"code":"forbidden","message":"No access."}',
        403,
        headers: {'content-type': 'application/json'},
      ),
    );
    expect(find.text(_l10n.configLoadFailed), findsOneWidget);
    expect(find.text('Retry'), findsNothing);
  });

  testWidgets('a load failure offers Retry', (tester) async {
    var fail = true;
    final server = ConfigServer(revision: configRevision(1));
    await _pump(
      tester,
      server,
      handler: (request) async =>
          fail ? http.Response('boom', 500) : server.handle(request),
    );
    expect(find.text(_l10n.configLoadFailed), findsOneWidget);

    fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Contest details'), findsWidgets);
  });

  group('F3K', () {
    ContestConfigurationRevision revision(Map<int, String> tasks) =>
        configRevision(
          1,
          core: {
            'round_tasks': [
              for (final MapEntry(:key, :value) in tasks.entries)
                {'round': key, 'task': value},
            ],
          },
          profile: SystemDisciplineProfiles.f3k,
        );
    ConfigServer server(Map<int, String> tasks, {CurrentMatrix? matrix}) =>
        ConfigServer(
          revision: revision(tasks),
          participations: [for (var n = 1; n <= 4; n++) configParticipation(n)],
          matrix: matrix,
        );
    Finder field(String key) =>
        find.byKey(ValueKey('field-$key'), skipOffstage: false);
    final summary = find.byType(RoundTasksSummary, skipOffstage: false);
    Finder inSummary(String text) => find.descendant(
      of: summary,
      matching: find.textContaining(text, skipOffstage: false),
      skipOffstage: false,
    );

    testWidgets('offers no seeded draw, lanes or landing table', (
      tester,
    ) async {
      await _pump(tester, server({1: 'A10'}));
      for (final key in [
        SettingKeys.drawMode,
        SettingKeys.preliminaryRounds,
        SettingKeys.intendedTotalRounds,
        SettingKeys.laneMode,
      ]) {
        expect(field(key), findsNothing, reason: key);
      }
      expect(field(SettingKeys.allowBackToBack), findsOneWidget);
      expect(find.text('Landing table', skipOffstage: false), findsNothing);
      expect(
        find.text(_l10n.configDrawPurposeTasks, skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('lists the task of each round, with a link to the Matrix', (
      tester,
    ) async {
      await _pump(tester, server({1: 'A7', 3: 'G'}));
      expect(inSummary('A: Last flight (7:00)'), findsOneWidget);
      expect(inSummary('No task yet'), findsOneWidget);
      expect(inSummary('G: Five longest flights'), findsOneWidget);
      expect(inSummary('Change on the Matrix page'), findsOneWidget);
      // The draw waits for round 2.
      expect(find.text('Can’t be drawn yet'), findsOneWidget);
      expect(find.text('Round 2 needs a task'), findsOneWidget);
    });

    testWidgets('is ready to draw once every round has a task', (tester) async {
      await _pump(tester, server({1: 'A10', 2: 'G'}));
      expect(find.text('Ready to draw'), findsOneWidget);
    });

    testWidgets('offers to remove tasks of rounds that cannot have one', (
      tester,
    ) async {
      final f3k = server({1: 'A10', 2: 'G', 900000000: 'D'});
      await _pump(tester, f3k);
      expect(inSummary(_l10n.configTasksBeyondTitle(50)), findsOneWidget);
      expect(inSummary('1 task is stored for a later round'), findsOneWidget);

      // An unsaved change is neither saved nor lost.
      await _segment(tester, SettingKeys.roundingMode, 'Truncate');
      final remove = find.byKey(
        const ValueKey('config-tasks-beyond-remove'),
        skipOffstage: false,
      );
      await tester.ensureVisible(remove);
      await tester.pumpAndSettle();
      await tester.tap(remove);
      await tester.pumpAndSettle();

      final core = (f3k.saved!['config'] as Map)['core'] as Map;
      expect(core['round_tasks'], [
        {'round': 1, 'task': 'A10'},
        {'round': 2, 'task': 'G'},
      ]);
      expect(core['rounding_mode'], isNot('Truncate'));
      expect(remove, findsNothing);
      expect(_saveButton, findsOneWidget);
    });

    testWidgets('says when no task is chosen', (tester) async {
      await _pump(tester, server({}));
      expect(inSummary('No tasks chosen yet'), findsOneWidget);
    });

    testWidgets('saving keeps the tasks, Man on Man and no lanes', (
      tester,
    ) async {
      final f3k = server({1: 'A10', 2: 'G'});
      await _pump(tester, f3k);
      await _segment(tester, SettingKeys.roundingMode, 'Truncate');
      await tester.tap(_saveButton);
      await tester.pumpAndSettle();
      if (_confirmSave.evaluate().isNotEmpty) {
        await tester.tap(_confirmSave);
        await tester.pumpAndSettle();
      }
      final core = (f3k.saved!['config'] as Map)['core'] as Map;
      expect(core['round_tasks'], hasLength(2));
      expect(core['draw_mode'], 'StandardManOnMan');
      expect(core['lane_mode'], 'None');
    });

    testWidgets('opens when the matrix was drawn with lanes', (tester) async {
      // Copied, because the fixture's draw configuration is constant.
      final json = jsonDecode(
        jsonEncode(configDrawnMatrix().toJson()),
      ) as Map<String, dynamic>;
      ((json['revision'] as Map)['draw_config'] as Map)['lane_mode'] = 'Random';
      await _pump(
        tester,
        server({1: 'A10'}, matrix: CurrentMatrix.fromJson(json)),
      );
      expect(tester.takeException(), isNull);
      expect(inSummary('No task yet'), findsNWidgets(3));
    });

    testWidgets('fits a phone at 130% text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _pump(
        tester,
        server({1: 'A10', 2: 'G'}),
        size: const Size(390, 844),
      );
      final link = find.byKey(const ValueKey('config-tasks-matrix'));
      await _scrollTo(tester, link);
      expect(tester.getSize(link).height, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('other disciplines list no tasks', (tester) async {
    await _pump(tester, ConfigServer(revision: configRevision(1)));
    expect(find.byType(RoundTasksSummary, skipOffstage: false), findsNothing);
    expect(
      find.byKey(const ValueKey('field-draw_mode'), skipOffstage: false),
      findsOneWidget,
    );
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/l10n/app_localizations_en.dart';
import 'package:soar_score_contest/services/new_contest/contest_draft.dart';
import 'package:soar_score_contest/services/new_contest/contest_draft_codec.dart';
import 'package:soar_score_contest/services/new_contest/draft_validation.dart';
import 'package:soar_score_contest/services/new_contest/draw_settings.dart';
import 'package:soar_score_contest/services/new_contest/wizard_discipline.dart';
import 'package:soar_score_contest/services/participants/participant_option.dart';

import '../../support/participants_step_support.dart';

final _l10n = AppLocalizationsEn();

/// [pilots] pilots, the first [team] of them on one team.
ContestDraft _draft(int pilots, int team, DrawSettings draw) => ContestDraft(
  discipline: WizardDiscipline.f5j,
  options: const {ParticipantOption.teams},
  participants: [
    for (var i = 0; i < pilots; i++)
      row(0).copyWith(team: i < team ? 'Hawks' : ''),
  ],
  draw: draw,
);

void main() {
  group('the number of groups', () {
    test('is raised by team protection, and goes back', () {
      final on = const DrawSettings(groups: '2').withTeamProtection(4);
      expect((on.teamProtection, on.groups), (true, '4'));
      final off = on.withoutTeamProtection();
      expect((off.teamProtection, off.groups), (false, '2'));
      expect(off.groupsBeforeProtection, isNull);
    });

    test('stays when the director typed another one since', () {
      final on = const DrawSettings(groups: '2').withTeamProtection(4);
      expect(on.withGroups('5').withoutTeamProtection().groups, '5');
    });

    test('stays when it was enough already', () {
      final on = const DrawSettings(groups: '4').withTeamProtection(3);
      expect(on.groups, '4');
      expect(on.withoutTeamProtection().groups, '4');
    });

    test('follows the teams both ways when none was typed', () {
      final on = const DrawSettings().withTeamProtection(4);
      expect(on.groups, isNull);
      expect(GroupPlan.of(_draft(12, 4, on)).groups, 4);
      final off = on.withoutTeamProtection();
      expect(GroupPlan.of(_draft(12, 4, off)).groups, 2);
    });

    test('goes back after the draft was closed and opened', () {
      final on = const DrawSettings(groups: '2').withTeamProtection(4);
      final opened = ContestDraftCodec.decode(
        ContestDraftCodec.encode(_draft(12, 4, on)),
      );
      expect(opened.draw.withoutTeamProtection().groups, '2');
    });
  });

  group('a team too big for the pilots', () {
    for (final groups in [null, '3', '4']) {
      test('says so with ${groups ?? 'the suggested number of'} groups', () {
        final draft = _draft(
          6,
          4,
          DrawSettings(teamProtection: true, groups: groups),
        );
        expect(GroupPlan.of(draft).protectionImpossible, isTrue);
        expect(
          DraftValidation.draw(draft, _l10n).groups,
          _l10n.wizardValidationProtectionImpossible,
        );
      });
    }

    test('is no problem with enough pilots, or without protection', () {
      const on = DrawSettings(teamProtection: true);
      expect(GroupPlan.of(_draft(8, 4, on)).protectionImpossible, isFalse);
      expect(DraftValidation.drawOptions(_draft(8, 4, on), _l10n), isTrue);
      final off = GroupPlan.of(_draft(6, 4, const DrawSettings()));
      expect(off.protectionImpossible, isFalse);
    });
  });
}

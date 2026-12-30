import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/services/new_contest/contest_draft.dart';
import 'package:soar_score_contest/services/new_contest/contest_draft_codec.dart';
import 'package:soar_score_core/soar_score_core.dart';

import '../../support/rich_contest_draft.dart';

void main() {
  Object? throughJson(Object? data) => jsonDecode(jsonEncode(data));

  test('a draft with every field set survives a JSON round trip', () {
    final draft = richDraft();

    final restored = ContestDraftCodec.decode(
      throughJson(ContestDraftCodec.encode(draft)),
    );

    expect(
      jsonEncode(ContestDraftCodec.encode(restored)),
      jsonEncode(ContestDraftCodec.encode(draft)),
    );
    expect(restored.name, 'Gator Cup F5J');
    expect(restored.source!.contest.name, draft.source!.contest.name);
    expect(restored.source!.pilots.single.name, 'Avery Brooks');
    expect(restored.participants.single.team, 'Gators');
    final models = restored.participants.single.models;
    expect(models.map((m) => m.name), ['Supra', 'Home-built']);
    expect(models.first.catalogId, isNotNull);
    expect(models.first.contestIdentifier, 'A7');
    expect(models.last.catalogId, isNull);
    expect(restored.scoring!.secondDrop, 'x');
    expect(
      restored.scoring!.scoresBecomeOfficial,
      OfficializationMode.endOfGroup,
    );
    expect(restored.draw.seededRounds, '2');
    // Round 9 is beyond a shorter contest, but must survive to come back.
    expect(restored.roundTasks, {1: 'A7', 2: 'G', 9: 'M'});
    expect(restored.tasksCopiedFrom, 'Spring Hand Launch');
    expect(restored.scoring!.tiebreakerEnabled, isTrue);
    expect(restored.visitedThrough, 5);
  });

  test('a draft saved before F3K could be chosen still opens', () {
    final data =
        Map<String, Object?>.from(
            throughJson(ContestDraftCodec.encode(richDraft()))! as Map,
          )
          ..remove('round_tasks')
          ..remove('tasks_copied_from');
    final scoring = Map<String, Object?>.from(data['scoring']! as Map)
      ..remove('tiebreaker_enabled');

    final restored = ContestDraftCodec.decode({...data, 'scoring': scoring});

    expect(ContestDraftCodec.version, 1);
    expect(restored.name, 'Gator Cup F5J');
    expect(restored.roundTasks, isEmpty);
    expect(restored.tasksCopiedFrom, isNull);
    expect(restored.scoring!.tiebreakerEnabled, isFalse);
  });

  test('a draft saved before the setting existed gets the new default', () {
    final data = Map<String, Object?>.from(
      throughJson(ContestDraftCodec.encode(richDraft()))! as Map,
    );
    final scoring = Map<String, Object?>.from(data['scoring']! as Map)
      ..remove('scores_become_official');

    final restored = ContestDraftCodec.decode({...data, 'scoring': scoring});

    expect(
      restored.scoring!.scoresBecomeOfficial,
      OfficializationMode.endOfRound,
    );
  });

  test('an unknown acceptance policy is unreadable, not the default', () {
    final data = Map<String, Object?>.from(
      throughJson(ContestDraftCodec.encode(richDraft()))! as Map,
    );
    final scoring = Map<String, Object?>.from(data['scoring']! as Map)
      ..['scores_become_official'] = 'SomeNewMode';

    expect(
      () => ContestDraftCodec.decode({...data, 'scoring': scoring}),
      throwsFormatException,
    );
  });

  test('a new draft round trips and stays blank', () {
    final restored = ContestDraftCodec.decode(
      throughJson(ContestDraftCodec.encode(const ContestDraft())),
    );

    expect(restored.isBlank, isTrue);
  });

  test('data it cannot read is a FormatException, never a draft', () {
    final good = Map<String, Object?>.from(
      throughJson(ContestDraftCodec.encode(richDraft()))! as Map,
    );

    for (final bad in <Object?>[
      null,
      'text',
      <String, Object?>{},
      {...good, 'copy_mode': 'someNewMode'},
      {...good, 'participants': 'many'},
      {...good, 'visited_through': '5'},
      {
        ...good,
        'round_tasks': [
          {'round': 1, 'task': 'Z9'},
        ],
      },
      {
        ...good,
        'round_tasks': [
          {'round': 0, 'task': 'G'},
        ],
      },
    ]) {
      expect(
        () => ContestDraftCodec.decode(bad),
        throwsFormatException,
        reason: '$bad',
      );
    }
  });
}

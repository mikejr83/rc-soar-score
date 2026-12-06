import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/services/scoring/re_flight_draw_draft.dart';
import 'package:soar_score_core/soar_score_core.dart';

final _ids = [for (var n = 0; n < 4; n++) Id.create()];

List<ReFlightDrawPilot> _pilots({Id? retired}) => [
  for (final id in _ids)
    ReFlightDrawPilot(
      participationId: id,
      group: 1,
      exclusion: id == retired ? ExcludedReason.retired : null,
    ),
];

ReFlightDrawDraft _draft() => ReFlightDrawDraft(
  seed: 7,
  recommendedSize: 3,
  maximumSize: 4,
  pilots: _pilots(),
)..grant(_ids.first, DraftSource.search);

/// Reads the round again with the pilot [id] retired and then back, so the
/// draw that picked them no longer repeated in between.
void _rereadWithout(ReFlightDrawDraft draft, Id id) {
  draft.update(recommended: 3, maximum: 4, pilots: _pilots(retired: id));
  draft.dropStaleDraws();
  draft.update(recommended: 3, maximum: 4, pilots: _pilots());
}

void _expectPlaysThrough(ReFlightDrawDraft draft) => replayReFlightDraw(
  draft.history,
  pilots: draft.pilots,
  seed: draft.seed,
  maximumSize: draft.maximumSize,
  finished: false,
);

void main() {
  test('a pilot who declined stays listed', () {
    final draft = _draft();
    final drawn = draft.addRandom()!;
    draft.choose(drawn, ReFlightDrawChoice.declines);

    draft.remove(drawn);

    expect(draft.listed, contains(drawn));
    expect(draft.candidates, isNot(contains(drawn)));
  });

  for (final removed in [false, true]) {
    test('a corrected decline is remembered when draws are dropped, '
        '${removed ? 'removed' : 'listed'}', () {
      final draft = _draft();
      final drawn = draft.addRandom()!;
      draft
        ..choose(drawn, ReFlightDrawChoice.declines)
        ..choose(drawn, ReFlightDrawChoice.accepts);
      if (removed) draft.remove(drawn);

      _rereadWithout(draft, drawn);

      expect(draft.listed, isNot(contains(drawn)));
      expect(draft.candidates, isNot(contains(drawn)));
      _expectPlaysThrough(draft);
    });
  }
}

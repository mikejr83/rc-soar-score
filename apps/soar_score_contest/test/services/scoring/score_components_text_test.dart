import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/services/scoring/score_components_text.dart';

void main() {
  const reason = 'Overflight by more than one minute (zero score)';

  test('a flagged overflight names the zero score beside the time', () {
    final text = ScoreComponentsText.describe(const {
      'time_flown': 661,
      'overflight_gt_one_min': true,
    });
    expect(text, contains('11:01'));
    expect(text, contains(reason));
  });

  test('an unflagged flight at the one-minute boundary shows no reason', () {
    final text = ScoreComponentsText.describe(const {
      'time_flown': 660,
      'overflight_gt_one_min': false,
    });
    expect(text, contains('11:00'));
    expect(text, isNot(contains(reason)));
  });

  test('a score without the flag shows no reason', () {
    final text = ScoreComponentsText.describe(const {'time_flown': 661});
    expect(text, isNot(contains(reason)));
  });
}

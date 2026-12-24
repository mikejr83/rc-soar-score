import 'package:flutter_test/flutter_test.dart';
import 'package:soar_score_contest/l10n/app_localizations_de.dart';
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

  test('a penalising discipline names the late-landing penalty', () {
    final text = ScoreComponentsText.describe(const {
      'time_flown': 540,
      'late_landing': true,
    }, latePenaltyPoints: 30);
    expect(text, contains('Late landing'));
    expect(text, contains('Late landing penalty 30'));
  });

  test('a discipline without a penalty shows the flag alone', () {
    final text = ScoreComponentsText.describe(const {
      'time_flown': 540,
      'late_landing': true,
    });
    expect(text, contains('Late landing'));
    expect(text, isNot(contains('penalty')));
  });

  test('a penalty the flight did not take is not shown', () {
    final text = ScoreComponentsText.describe(const {
      'time_flown': 540,
    }, latePenaltyPoints: 30);
    expect(text, isNot(contains('penalty')));
  });

  test('a late landing without a time shows no penalty', () {
    final text = ScoreComponentsText.describe(const {
      'late_landing': true,
    }, latePenaltyPoints: 30);
    expect(text, contains('Late landing'));
    expect(text, isNot(contains('penalty')));
  });

  test('an out-of-bounds score with a stale late flag shows no penalty', () {
    final text = ScoreComponentsText.describe(const {
      'out_of_bounds': true,
      'late_landing': true,
      'time_flown': 599,
    }, latePenaltyPoints: 30);
    expect(text, contains('Out of bounds'));
    expect(text, isNot(contains('penalty')));
  });

  test('the F3L and F5L statuses are named', () {
    expect(
      ScoreComponentsText.describe(const {
        'time_flown': 355,
        'no_landing_bonus': true,
      }),
      '5:55 · No landing bonus',
    );
    expect(
      ScoreComponentsText.describe(const {'overflight_gt_30s': true}),
      'Over 30 seconds late',
    );
    expect(
      ScoreComponentsText.describe(const {'limiter_invalid': true}),
      'Launch limiter invalid',
    );
    expect(
      ScoreComponentsText.describe(const {
        'limiter_invalid': true,
      }, words: AppLocalizationsDe()),
      'Startbegrenzer ungültig',
    );
  });

  test('a low late flight still names the penalty the scorer applied', () {
    final text = ScoreComponentsText.describe(const {
      'time_flown': 10,
      'late_landing': true,
    }, latePenaltyPoints: 30);
    expect(text, contains('Late landing penalty 30'));
  });
}

import 'package:soar_score_core/soar_score_core.dart' as core;
import 'package:soar_score_data/seeding/demo/demo_flight.dart';
import 'package:test/test.dart';

void main() {
  test('a seeded zeroing flight holds no time, height or landing', () {
    for (final discipline in [
      core.DisciplineType.f5j,
      core.DisciplineType.f3j,
      core.DisciplineType.ales,
      core.DisciplineType.thermalDuration,
      core.DisciplineType.f3l,
      core.DisciplineType.f5l,
    ]) {
      for (var contest = 1; contest <= 15; contest++) {
        for (var round = 1; round <= 8; round++) {
          for (var index = 0; index < 20; index++) {
            final flight = DemoFlight.of(
              discipline: discipline,
              contest: contest,
              round: round,
              index: index,
            );
            for (final components in [flight.components, flight.mistaken]) {
              if (components == null) continue;
              final zeroing =
                  components['motor_restart'] == true ||
                  components['out_of_bounds'] == true ||
                  components['no_altitude_recorded'] == true ||
                  components['overflight_gt_30s'] == true ||
                  components['limiter_invalid'] == true;
              if (!zeroing) continue;
              expect(components.keys, isNot(contains('time_flown')));
              expect(components.keys, isNot(contains('launch_height')));
              expect(components.keys, isNot(contains('landing')));
              expect(components.keys, isNot(contains('late_landing')));
            }
          }
        }
      }
    }
  });
}

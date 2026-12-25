# GliderScore: F3J, Thermal Duration and ALES scoring

Findings for [#567](https://github.com/mikejr83/rc-soar-score/issues/567), used by [#575](https://github.com/mikejr83/rc-soar-score/issues/575). Measured on 2026-12-24 against the reference GliderScore 6.78 database: every scored flight of the F3J (`F3J`), Thermal Duration (`DurGeneral`) and ALES (`DurALES`) competitions. No personal data is quoted here.

## Raw score

With `t` the flight time in seconds, `T` the competition's `durTargetTime` and `L` the points of the landing value in the competition's `LndgPoints` table:

| Class        | GliderScore `RawScore`                                         |
| ------------ | -------------------------------------------------------------- |
| `F3J`        | `t + L - FlightScoreDeduction`, where the deduction is 0 or 30 |
| `DurGeneral` | `t + L` when `t <= T`, otherwise `T - (t - T) + L`             |
| `DurALES`    | The same as `DurGeneral`                                       |

- `DurPointsPerSecond` is 1 in every competition measured, so no other value is confirmed.
- `Time1Mins` is packed `M:SS`, with a fraction when `durDecimalsForTiming` is above 0 (9:54.5 is stored as `954.5`).
- The F3J deduction of 30 is the late landing. Every such row has a landing value of 0, which is what the Soar Score F3J profile does. A deduction together with a landing was not observed.
- `Penalty` is not taken off `RawScore`. One `DurGeneral` flight has a penalty of 100 and a raw score without it, so it comes off the pilot's total (`cumulative_penalty`), as for F3L and F5L.
- `RawScore` is rounded half up to `GroupScoreDecimals`, even when `RoundOrTruncate` is truncate. This shows only in a competition that times to more decimals than it scores.
- `LandingOver75m`, `F5JMotorReStarted`, `ReFlightNo` and `Laps` are unused in these competitions.
- No flight is more than 60 seconds over the target time, so what GliderScore does there is not known. Soar Score scores it zero in Thermal Duration and ALES.

## Group score

- `GroupScoreOption` 1 (every F3J and two `DurGeneral` competitions): the raw score normalised to 1000 against the group's best.
- `GroupScoreOption` 2 ("Time", used by one `DurGeneral` and the `DurALES` competition): `round(time points / best time points * 1000) + L`. The landing is not normalised. All 196 flights of the two competitions match. Soar Score's `Time` mode does the same.
- GliderScore normalises the rounded raw score, Soar Score the unrounded one. Soar Score's rule stays (decided 2026-12-22).

## Landing tables

| Table (`LndgNames`)  | Values                   | Used by              | Soar Score shipped table with the same entries |
| -------------------- | ------------------------ | -------------------- | ---------------------------------------------- |
| F3J Enter Points (3) | points, 30 to 100        | two F3J, one Thermal | F3J Standard                                   |
| F3J Enter Dist (2)   | metres, 0.2 to 15        | one F3J, one Thermal | F3J Distance                                   |
| ALES Landing (6)     | metres, 1 to 10, 50 to 5 | one Thermal          | none for Thermal or ALES                       |
| F5J Enter Points (9) | points, 5 to 50          | the ALES             | ALES Standard                                  |

The Thermal Standard table is points 0 to 100 in steps of 1, so it covers the points table too.

## What each competition does

Every pilot of competitions 1, 2, 4, 11 and 12 is a GliderScore test user (last name starting with `ZZ`). The import leaves those out, so it blocks all five with no participants, whatever their scores. Only competitions 20 and 23 import from this file. The other columns below are what was found with the test users kept, so the rules could be checked.

| Competition    | Flights | With the file as it is   | With the test users kept                                                                                               |
| -------------- | ------- | ------------------------ | ---------------------------------------------------------------------------------------------------------------------- |
| 1, F3J         | 485     | Blocked: no participants | Refused: one pilot is in two groups of round 1. Round 1 was also scored with a 9:00 working time, so 22 flights differ |
| 11, F3J        | 0       | Blocked: no participants | Refused: no draw                                                                                                       |
| 20, F3J        | 60      | Imports                  | 26 raw scores differ by up to 0.05 unless the comparison allows GliderScore's rounding                                 |
| 2, DurGeneral  | 28      | Blocked: no participants | Imports                                                                                                                |
| 4, DurGeneral  | 882     | Blocked: no participants | Refused: a flight is credited to another round (`credit_moved`)                                                        |
| 12, DurGeneral | 70      | Blocked: no participants | Refused: one raw score is 10 points below its time, with nothing in the file to explain it                             |
| 23, DurALES    | 126     | Imports                  | The same                                                                                                               |

## Open questions

- What GliderScore does with a flight more than 60 seconds over the target time, and with `DurPointsPerSecond` other than 1.
- Whether `LandingOver75m` is set for these classes. No competition uses it.

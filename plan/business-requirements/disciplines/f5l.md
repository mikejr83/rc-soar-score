# RC Soar Score Contest Scoring Rules - F5L

This document describes the FAI class F5L: the [F3L](./f3l.md) task flown with an electric motor instead of a hi-start. It is the official profile when F5L is selected as a contest discipline. Local deviations are allowed by the contest director but are treated as overrides.

**Status: implemented in the contest app; self-scoring and public results are not finished yet.** F5L is a **provisional** FAI class. Source: FAI Sporting Code Section 4, Volume F5, 2026 edition 2 (effective 1 June 2026), section 5.5.12. See the [research findings](../../research/f3l-f5l/findings.md).

**F5L uses the F3L scoring model.** Everything in [f3l.md](./f3l.md) applies except what is listed here.

## Differences from F3L

| Subject              | F3L                               | F5L                                                               |
| -------------------- | --------------------------------- | ----------------------------------------------------------------- |
| Launch               | Hi-start                          | Electric motor, limited to 30 seconds and 90 m by a logger (AMRT) |
| Maximum flight time  | 6:00                              | **6:30**                                                          |
| Working time         | 9:00                              | 9:00                                                              |
| Dropped round        | More than 4 rounds: after round 5 | **More than 5 rounds: after round 6**                             |
| Extra zero           | None                              | **Logger settings differ from the required ones** (5.5.12.7)      |
| Nose stuck in ground | Landing bonus is zero             | Not in the F5L rules, so not a reason for "No landing bonus"      |
| Blocked by a towline | Grounds for a re-flight           | Does not apply                                                    |

## No launch height penalty

F5L is not scored like F5J. The logger cuts the motor at 90 m or 30 seconds, whichever is first, and the height reached does **not** change the score. The application must not ask for a launch height.

## No motor restart flag

Landing and relaunching with the motor is allowed without limit during the working time, after the pilot resets the logger by hand. The last flight counts. This is not an F5J motor restart and is not a zero.

The rules say the motor serves only for the launch, but name no penalty for restarting it in flight. The application does not add one. A director who needs to penalize it uses the flight penalty or a zero score.

## Scoring components

The F3L components, plus:

- Launch limiter invalid: the logger settings differed from the required ones. The whole flight is zero. It excludes the other zero conditions and clears time, landing, late landing and no landing bonus.

The director normally sets this after an inspection. It is available on self-scoring too, as motor restart is for F5J.

## Examples

Default settings, one group:

| Pilot | Time | Counted | Flight points | Landing                | Raw | Group score |
| ----- | ---- | ------- | ------------- | ---------------------- | --- | ----------- |
| A     | 6:30 | 390 s   | 780           | 0.4 m = 99             | 879 | 1000        |
| B     | 6:37 | 383 s   | 766           | 2.0 m = 91             | 857 | 975         |
| C     | 6:12 | 372 s   | 744           | 0.2 m = 100            | 844 | 960         |
| D     | 6:25 | —       | 0             | Launch limiter invalid | 0   | 0           |

# RC Soar Score Contest Scoring Rules - F3L

This document describes the FAI class F3L, also known as F3 RES: thermal duration for 2 m wooden gliders controlled by rudder, elevator and spoilers, launched by a hi-start (bungee). It is the official profile when F3L is selected as a contest discipline. Local deviations are allowed by the contest director but are treated as overrides.

**Status: implemented in the contest app; self-scoring and public results are not finished yet.** F3L is a **provisional** FAI class, so its rules can change from year to year. Source: FAI Sporting Code Section 4, Volume F3, June 2026 edition (effective 1 June 2026), section F3L. See the [research findings](../../research/f3l-f5l/findings.md) for sources, open questions and the comparison with GliderScore. Paragraph numbers below refer to that volume.

F3L and [F5L](./f5l.md) share one scoring model. They differ in the launch method, the maximum flight time, the dropped round and one zero condition.

## The task

A pilot has a 9 minute working time and tries to fly for exactly 6 minutes, then land on a spot. A pilot may relaunch as often as they like within the working time. **Only the last flight counts**, even when an earlier one was better (F3L.8).

F3L therefore needs two separate times, which no current discipline has together:

- **Maximum flight time** (6:00): the time to aim for. Flying longer loses points. This works like the ALES and Thermal Duration target time.
- **Working time** (9:00): the window for the group. A flight cannot be timed past its end. This works like the F3J and F5J working time.

## Scoring options

Defaults when F3L is selected:

| Option         | Default                       | Source                                                                 |
| -------------- | ----------------------------- | ---------------------------------------------------------------------- |
| Group score    | Normalized                    | F3L.11.3: flight and landing points are added, then normalized to 1000 |
| Total score    | Rounded to 0 decimal places   | Not in the rules. Matches GliderScore's default                        |
| Dropped rounds | One, once round 5 is complete | F3L.4 a): "more than four" qualifying rounds                           |

## Scoring rules

| Setting             | Default                    | Notes                                                                                    |
| ------------------- | -------------------------- | ---------------------------------------------------------------------------------------- |
| Maximum flight time | 6:00                       | Must not be longer than the working time                                                 |
| Working time        | 9:00                       | The organiser may shorten both when the field is too small for a full hi-start (F3L.7 d) |
| Points per second   | 2                          |                                                                                          |
| Fractional seconds  | 0                          | Time is recorded in full seconds                                                         |
| Landing bonus       | RES Standard Landing Table | See below                                                                                |

### Landing bonus

| Distance up to (m) | Points | Distance up to (m) | Points |
| ------------------ | ------ | ------------------ | ------ |
| 0.2                | 100    | 5                  | 80     |
| 0.4                | 99     | 6                  | 75     |
| 0.6                | 98     | 7                  | 70     |
| 0.8                | 97     | 8                  | 65     |
| 1.0                | 96     | 9                  | 60     |
| 1.2                | 95     | 10                 | 55     |
| 1.4                | 94     | 11                 | 50     |
| 1.6                | 93     | 12                 | 45     |
| 1.8                | 92     | 13                 | 40     |
| 2.0                | 91     | 14                 | 35     |
| 3.0                | 90     | 15                 | 30     |
| 4.0                | 85     | over 15            | 0      |

The values equal the official F3J table. As with F3J, the default table selects points directly and a second table selects the distance.

## Scoring components

- Time flown, in whole seconds, from release to first touching the ground or to the end of the working time, whichever is first.
- Landing, from the landing table. Left empty when the landing gets no bonus.
- Late landing: the model was still flying when the working time ended, and landed within 30 seconds.
- No landing bonus: the rules take the bonus away for a reason other than distance or a late landing.
- Over 30 seconds late: the model landed more than 30 seconds after the working time ended.
- Out of bounds landing: the model came to rest outside the **landing zone set by the contest director**. This is not the fixed 75 m used by other disciplines, so the text on screen must differ.
- Flight penalty and cumulative penalty, as for every discipline.

Launch height and motor restart do not exist in F3L and must not be shown.

## Computational rules

1. Counted time = time flown, up to the maximum flight time. Each second over it is taken off the maximum: 6:05 counts as 5:55. It never goes below zero.
2. Flight points = counted time × points per second.
3. Raw score = flight points + landing bonus − flight penalty, never below zero.
4. Group score = raw score ÷ best raw score in the group × 1000, then rounded.

**Landing bonus is zero, flight points are kept,** when (F3L.11.2):

- the working time was overflown by 30 seconds or less (late landing);
- the nose is stuck in the ground and the tail is not on the ground;
- the model shed any part on landing;
- the pilot or a helper touched the model during landing, or before it was measured.

The late landing has its own flag. The other three share the flag **No landing bonus** (`no_landing_bonus`). Participants and the director both have it, and it works like the late landing: the time counts, the landing is cleared, and the score keeps the reason. It does not depend on the landing table, which may have no result worth 0, or only one for a distance.

Published flight groups and a participant's group results show the flag in its own column when a flight in the group has it. A landing left empty without a flag also scores zero, but a participant's forms do not accept it, so that a forgotten landing is noticed.

**The whole flight is zero** when:

- the model came to rest outside the landing zone and was not relaunched;
- the working time was overflown by more than 30 seconds;
- a timing check finds the helper's time more than 3 seconds in the pilot's favour (F3L.4 e). The director records this as a zero score; there is no flag for it.

A flight **far past the maximum flight time is not a zero**. The Thermal Duration rule that zeroes a flight more than one minute over the target does not apply to F3L.

## Validation

- Time flown must be zero or more, in whole seconds, and less than the working time. This follows the existing F3J and F5J rule that refuses a time equal to the working time.
- Late landing clears the landing and makes it unavailable. So does no landing bonus.
- Late landing and no landing bonus exclude each other.
- Out of bounds and "over 30 seconds late" exclude each other. Either clears time, landing, late landing and no landing bonus.
- If every pilot in a group has a zero raw score, every group score is zero.
- A configuration with a maximum flight time above the working time is refused.

## Examples

Default settings, one group:

| Pilot | Time | Counted | Flight points | Landing       | Raw | Group score |
| ----- | ---- | ------- | ------------- | ------------- | --- | ----------- |
| A     | 5:55 | 355 s   | 710           | 1.0 m = 96    | 806 | 993         |
| B     | 6:04 | 356 s   | 712           | 0.2 m = 100   | 812 | 1000        |
| C     | 6:00 | 360 s   | 720           | 4.0 m = 85    | 805 | 991         |
| D     | 5:00 | 300 s   | 600           | Late landing  | 600 | 739         |
| E     | 7:30 | 270 s   | 540           | 3.0 m = 90    | 630 | 776         |
| F     | —    | —       | 0             | Out of bounds | 0   | 0           |

Pilot D launched with 5:00 of working time left and was still flying at the end, landing 10 seconds later. Pilot E is 90 seconds over the maximum and still scores.

## Contest format

- At least 4 qualifying rounds. With exactly 4, nothing is dropped.
- While round 5 is being flown, the preliminary standings already apply the drop, as in every duration discipline. A pilot who still has to fly counts a 0 for the round, and that 0 is dropped, so pilots who have flown and pilots who have not stay comparable. The final totals are the same.
- The rules require a fly-off of at least 2 rounds. The final ranking puts fly-off pilots first by fly-off result, then everyone else by qualifying result (F3L.12). The number of fly-off pilots is not stated, other than that the group size equals the qualifying group size.
- The rules define no tie-breaker and no team classification. The platform options apply.

The first release runs a fly-off as every other discipline does today: a second contest copied with the selected pilots. A combined final ranking is out of scope.

## Re-flights

A pilot gets a new working time after a collision, when another pilot's towline blocks theirs, or when an event beyond their control hinders the flight, if the timekeeper noted it and the pilot landed as soon as possible. Continuing or relaunching afterwards waives the claim (F3L.9).

The rules do not say how the re-flight group is made up, or whose score counts for pilots who fill it. The platform's existing re-flight methods apply, with the F3J rule: the re-flight stands for the pilot who was granted it, and the better score stands for the others.

A relaunch within the working time is not a re-flight and is not recorded.

## Not handled by the application

Model construction, hi-start specification, wind limits, number of models and helpers, and World Cup points.

# Field timing and external equipment

**Proposed requirements for review.** A contest director should be able to run a flying window offline on a consumer Windows laptop. If the scoring app freezes or closes, the clock, public address system (PA) and any connected equipment must continue independently. The operator must still be able to stop the run.

Equipment designers can work through the [compatibility questions and example sequence](../research/field-timing/equipment-review.md) without reading the software design. No vendor or physical interface is approved yet. Clubs may run with audio alone. Public display design is outside this proposal.

## What the clock controls

A **group** consists of pilots sharing a flying window. A **round** can contain several groups. A **reflight** is a separately identified repeat authorized by officials. A **run** is one execution of an approved sequence. Arming makes that sequence ready without starting it. Working time is the interval during which the group may fly for credit.

The director identifies one official signal source before arming. For the first trial the laptop owns the clock and horns. External displays follow it. No device may independently sound a second opening or closing horn. If a standalone unit later takes control, the director must confirm the transfer and silence the former source first.

A group signal cannot establish an individual's launch or landing time. The [F5J rules](disciplines/f5j.md) govern scoring. A post-window advisory cannot extend working time. No timer action records a flight, assigns a penalty, creates a reflight, closes scoring or publishes results.

## Configure a contest without programming the timer

The contest director (CD) selects a task, previews the sequence and adjusts three independent sets of choices. The contest app prepares the schedule. The timing engine runs it offline. A vendor adapter decides how to transmit the current state to equipment.

| ID    | CD choice                                                                                                                                                        | Acceptance example                                                                                                                                                                      |
| ----- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| BR-13 | Select a supplied discipline and task profile, duplicate it as a club profile or apply changes only to this contest. Preserve the original and the rule edition. | Choosing two minutes of preparation for a club F5J meeting marks the profile as modified and shows the difference before approval. Another contest still receives the original default. |
| BR-14 | Set extra time between groups and between rounds independently. Choose automatic progression or wait for approval separately for each. Default to manual.        | After the last group, use the round gap **instead of** adding both gaps. A hold or unresolved fault prevents an automatic start. A gap alone does not change the flying task.           |
| BR-15 | Choose announcements independently of durations. Anchor each cue to a phase start or end. Choose a tone, clip, prepared speech or countdown.                     | A turn horn at opening plus three seconds stays there. A warning two minutes before closing moves from minute eight to minute thirteen when a ten-minute window becomes fifteen.        |
| BR-16 | Preview the ordered groups, estimated starts, mandatory signals, optional calls and exceptions before arming.                                                    | A round introduction plays once. An overlong next-group roster yields to the signal. A missing required horn or two incompatible required cues block arming until resolved.             |

**Worked club schedule.** With five minutes of preparation, ten minutes of working time and one extra minute between groups, A prepares at 09:00, flies at 09:05 and closes at 09:15. B prepares at 09:16 and C at 09:32. C closes at 09:47. With a ten-minute round gap and manual approval, the next round is ready at 09:57. Any delay moves subsequent estimates. Measure gaps after the last scheduled phase, including any separate landing interval. Do not add a landing interval merely because the scoring rules describe overflight.

### Required signals and club options

For the supplied F5J profile use [FAI Volume F5, 2026 edition 2, sections 5.5.11.8.2, 5.5.11.13 and 5.5.11.14.1](https://echf5jfrance2026.fr/wp-content/uploads/2026/07/CIAM-F5-Electric-26-June.pdf#page=26). Allow five minutes of preparation after the previous group's working time. The final countdown below belongs to working time. A preparation countdown is a separate club option.

| Profile         | Working time | Required audible cues                                                      |
| --------------- | ------------ | -------------------------------------------------------------------------- |
| F5J preliminary | 10 minutes   | Opening, eight minutes elapsed, final ten seconds counted down, closing    |
| F5J fly-off     | 15 minutes   | Opening, thirteen minutes elapsed, final ten seconds counted down, closing |

Required cues are protected from optional speech. Changing a rule-defined duration or removing a required cue means explicitly approving a local variation before arming. Show which rule changed. Never silently shorten the contest's scoring window. Resolve mismatches with the configured task before arming. Profiles for other disciplines need their own sources. A flight target alone does not define a group deadline. Ask the CD for the window if the task supplies none.

## Director and official responsibilities

Software can detect a missing clip or disconnected endpoint. It cannot know that everyone heard the horn, keep a flat battery running or settle a protest. Officials choose the backup procedure and decide whether a disrupted flight stands.

**Session checklist.** Prompt the CD to check power, pending updates, lid settings, the selected profile, first group, cables and timing authority. Test the actual PA from the flight line and repeat after equipment changes. Agree who will keep independent time and provide a backup signal if needed. Brief pilots on interruptions and emergency instructions. A stopwatch and manual horn are one option. No specific backup device or automated failover is required.

A **required output** is one the CD designates as necessary for the selected mode. A known failure blocks arming until corrected or the mode is deliberately changed. Optional equipment faults and preparation reminders are advisory. A club can run without a display. An official must confirm the PA test for a laptop-signalled run.

| Action           | What happens at the field                                                                                                                                                                                                     |
| ---------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Hold preparation | Freeze remaining preparation and prevent launch. On release, allow at least the profile's restart notice. Recalculate the opening and replay only countdown cues due in the resumed interval. Do not repeat the opening horn. |
| Mute speech      | Suppress optional calls only. Required spoken countdowns and signals continue.                                                                                                                                                |
| Silence PA       | Cancel all automated sound. Keep the clock and deadline visible. The official takes over signals. Reconnection must not restore sound automatically.                                                                          |
| Abort window     | Require a deliberate action, cancel pending cues and mark the run interrupted. Use the briefed club procedure, including a configured abort instruction if available. Officials control emergency instructions.               |
| Delay or abandon | Show the interruption, clear estimates that are no longer reliable and wait for the CD. Show the current group, last action and next approved step for a relief official.                                                     |

If a signal is missed, disputed or inaudible, record the available evidence and leave adjudication to officials. Before manual takeover, isolate the original PA or otherwise confirm it cannot sound again. A lost connection alone does not prove the engine stopped. After a host failure there is no automatic takeover, resumption or replay. A fresh start requires explicit approval.

## Schedule ownership and changes

The contest app supplies [reflight order](flight-group-management/reflights.md) and revisions covering task, order, eligibility, durations, calls and media. Freeze the approved plan when armed. A hold changes execution deadlines without editing the profile. If the active assignment changes before opening, disarm and review. Once flying, leave interruption decisions to the official.

Suppress affected future calls on a revision change. If the link to the local scoring app fails, finish the current window, suppress unconfirmed next-group names and wait for confirmation before advancing. Losing internet alone does not restrict local progression. The [live timing requirements](live-contest-timing.md) describe optional pilot and public updates.

## Functional requirements

Each row describes an outcome and an acceptance example. **First** means proposed for the first operational release after the smaller trial. **Extend** preserves a useful capability for later delivery. These are original requirements. Older timings, file formats, activation mechanisms and screens are not specifications for Soar Score.

| ID    | Outcome                                                                                                                      | Acceptance example                                                                                                                                                                          | Scope  |
| ----- | ---------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------ |
| BR-01 | The director can prepare a run from the contest draw and select a starting task, round, group and reflight.                  | Starting at round 3, group B, reflight 1 omits the original flight and earlier groups. The preview identifies the next eligible group.                                                      | First  |
| BR-02 | The call list represents eligible pilots in the correct order.                                                               | A retired pilot is absent. Reinstating the pilot and refreshing the plan restores the correct assignment. Previewing a run never changes eligibility.                                       | First  |
| BR-03 | The director can select and reuse a named timing profile compatible with the task.                                           | A ten-minute profile paired with a fifteen-minute contest window shows the discrepancy before arming. The director can adopt the contest duration or select a compatible profile.           | First  |
| BR-04 | A plan distinguishes preparation, working time, optional landing or overflight guidance, and gaps between groups and rounds. | The working window opens at its full configured duration. A later landing countdown has a different label and does not extend working time. A round-only introduction plays once.           | First  |
| BR-05 | The director can schedule equipment state changes, warnings, speech and tones relative to phase boundaries.                  | A warning thirty seconds before opening and another thirty seconds before closing are distinguishable. Invalid times and conflicting cues are identified in preview.                        | First  |
| BR-06 | The announcer can choose which group, task, reflight and pilot calls play, and how often.                                    | Names can be disabled while group calls and horns remain audible. A next-group call identifies the actual successor, including across a round change. The last group has no successor call. | First  |
| BR-07 | The announcer can prepare intelligible local audio and audition it before use.                                               | The operator hears the intended pilot pronunciation through the selected output, can replace it with a recording and can identify missing media before leaving for the field.               | Extend |
| BR-08 | Send timing state to supported third-party equipment through an optional adapter.                                            | Unplugging a display cable cannot delay a horn. Unsupported capabilities are flagged before arming.                                                                                         | Extend |
| BR-09 | The director can inspect the remaining sequence and confirm required outputs before starting.                                | A missing required signal blocks arming and identifies the affected window. A missing optional name can be skipped with a visible warning.                                                  | First  |
| BR-10 | Clubs can copy, edit and exchange timing profiles independently of contest rosters.                                          | Importing a profile with a duplicate name offers a new copy. Missing media are listed. The original remains usable.                                                                         | Extend |
| BR-11 | Timing can follow the task's unit of competition.                                                                            | A repeated-window task gives the same group the specified number of attempts before advancing. An individual speed task follows pilot sequence.                                             | Extend |
| BR-12 | A director can prepare a portable run for a supported standalone device.                                                     | Export identifies the contest, revision, starting group and required media. An unsupported reflight or phase is reported before transfer.                                                   | Extend |

## Reliability requirements

These requirements take precedence over the historical feature list. Start with an offline F5J run on a consumer laptop, a wired PA and a simulated external device.

| ID  | Required outcome                                                                                                                                                               | Proof on a target laptop                                                                                                                                                                         |
| --- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| R1  | The timing process accepts a complete local plan, validates all media and acknowledges the revision before arming. It needs no ongoing database, network or scoring UI access. | Kill the scoring app during preparation and again just before closing. The operator can still abort the run. Every required cue sounds once as scheduled.                                        |
| R2  | Only one process owns the PA and field clock. The scoring app reconnects to actual state without starting a second run.                                                        | Reopen the app repeatedly during working time. Reject stale commands and duplicate starts. Future draw changes require review before applying.                                                   |
| R3  | Request system and display wakefulness while armed on the trial setup. Show protection status and release requests at disarm.                                                  | Set short idle timeouts. Run past them on AC and battery, unplug AC mid-run and verify actual behavior. Warn on low battery or lost protection. Never permanently change the user's power plan.  |
| R4  | Route PA audio to a named, tested output independently of Windows defaults.                                                                                                    | Use a USB audio adapter for PA and leave system sounds on laptop speakers. Trigger notifications, calls and default-device changes. Verify no unwanted audio or volume reduction at the PA.      |
| R5  | A stalled peripheral or optional announcement cannot postpone a required cue.                                                                                                  | Simulate a blocked serial write, long speech and unplugged USB audio. Keep time, report detectable output loss promptly and never silently redirect horns. The official provides backup signals. |
| R6  | Distinguish app failure from loss of the timing process or laptop.                                                                                                             | After forced sleep or timing failure, show the interrupted group and require an official decision. Never emit missed horns in a burst or automatically restart a live window.                    |
| R7  | Timing remains separate from scoring.                                                                                                                                          | Abort, rerun or advance without changing any flight, penalty or result. Record planned and dispatched cue times, output failures and operator actions locally.                                   |

While connected, the scoring app warns the operator if the engine stops reporting progress. Show the distinction between lost contact and confirmed failure. The host remains operable without scoring. Log the planned close, opening dispatch, output faults and operator actions when possible without blocking signals. Logs are evidence only and never prefill scores.

## What the first trial must establish

The first field trial follows a smaller technical prototype. The prototype uses a synthetic draw. It cannot establish full contest integration. The [failure tests R8–R16](../research/field-timing/findings.md#failure-scenarios-and-acceptance-tests) extend R1–R7. See the [prototype plan](../research/field-timing/proof-of-concept.md) for proposed tolerances. They apply to the proposed test setup. Ask each manufacturer what its hardware can achieve before agreeing on device limits.

A failed display must leave the PA working. A failed PA must leave the clock working and alert the operator on detected loss to use the backup or stop. If the laptop itself sleeps or loses power, show the interrupted run on recovery and require a decision. Continued operation through host power loss would require a separately powered controller.

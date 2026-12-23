# Field timing architecture review

[Business requirements](../../business-requirements/field-timing.md) · [Research](findings.md) · [Equipment review](equipment-review.md) · [Prototype plan](proof-of-concept.md)

| Item            | Value                                                                                |
| --------------- | ------------------------------------------------------------------------------------ |
| Review date     | 2026-12-23                                                                           |
| Reviewed commit | `cfd7f005d980f03a2c7e41db42b410edf31d6138`                                           |
| Branch          | `codex/field-timing-requirements`                                                    |
| Reviewer        | Claude (AI-assisted review), requested by the repository owner                       |
| Status          | Findings for reconciliation. No existing requirement or research document is changed |
| Recommendation  | **Revise, then prototype**                                                           |

## Executive assessment

**Keep the proposed architecture. Revise the requirements and the prototype's acceptance criteria before collecting acceptance results.** A separate process that owns the clock and the public address (PA) output is the right design, and C#/.NET 10 is a reasonable choice for it.

The weakest parts are operational:

- If the laptop or timing process fails during a window, nobody knows when the closing horn is due (AR-01).
- Only the opening and closing signals are treated as required. F5J appears to require more (AR-02).
- Stop silences the field while models are in the air. No abort signal is defined (AR-03).
- The prototype could pass while missing real failures. The drift measure compares the computer's clock with itself, and no test covers a hidden timing window on battery (AR-05, AR-14).

The packaging and process-survival experiment can start now because it does not depend on these revisions.

## Architecture decision summary

These are recommendations from this review. None is an accepted decision until the owner reconciles it.

| Decision              | Recommendation                                                                               | Main reason                                                                                      | What would change it                                                                |
| --------------------- | -------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------- |
| Process isolation     | **Keep** a separate timing process in the operator's session                                 | Timing survives a scoring app crash or hang                                                      | The installed package cannot keep the process alive on its own                      |
| Language and runtime  | **Keep** C#/.NET 10, self-contained                                                          | It suits Windows audio, power and serial work, and is supported until November 2028              | Late signals still trace to runtime pauses after audio is scheduled ahead           |
| Native C++ or Rust    | **Defer** as a measured fallback                                                             | Buffered audio removes most of the benefit, at a higher maintenance cost                         | The same evidence as above                                                          |
| Timing inside Dart    | **Reject** for this trial                                                                    | Isolation needs a separate process in any language. Dart would still need Windows audio interop  | The team cannot maintain a second toolchain                                         |
| Windows service       | **Reject**                                                                                   | It adds elevation, a restricted capability and a separate controller, and does not prevent sleep | Timing must continue across sign-out                                                |
| Process communication | **Keep** a named pipe limited to the current user                                            | It is local, needs no network and already has a precedent in the Windows runner                  | The Dart client proves unreliable                                                   |
| Audio scheduling      | **Change** to a continuous stream with signals written ahead at calculated sample positions  | A short stall can no longer delay a horn                                                         | Measurements show the device position is unreliable on target hardware              |
| Audio mode            | **Start** with shared mode on a dedicated wired USB adapter. Use exclusive mode if necessary | Exclusive mode depends on device support and a user setting                                      | System sounds reach the PA in shared mode                                           |
| Serial devices        | **Keep** optional. Exclude real devices from the first field trial                           | A stuck driver could prevent the timing process from exiting                                     | Surprise-removal tests pass repeatedly, or writers move to a helper process         |
| Packaging             | **Keep** one MSIX. **Add** a second application entry and a defined update policy            | The current one-step packager gives the timing process no launch entry of its own                | The Store rejects the package or closes an armed run                                |
| Failure recovery      | **Add** an independent stopwatch, a manual horn and operator-confirmed resume                | Software cannot protect against loss of its own host                                             | Directors require automatic continuity, which needs a separately powered controller |
| Supported trial setup | **Limit** to Windows 11 24H2 or later on mains power                                         | It allows the update deferral policy and avoids the battery sleep limits                         | Battery and older-version tests pass                                                |

## How to read this review

**Priorities**

| Priority | Meaning                                          |
| -------- | ------------------------------------------------ |
| P0       | Resolve before any field use                     |
| P1       | Resolve before prototype results count as passes |
| P2       | Resolve before production                        |
| P3       | Cleanup or optional improvement                  |

**Evidence labels**

| Label      | Meaning                                                                                            |
| ---------- | -------------------------------------------------------------------------------------------------- |
| Verified   | Seen in the reviewed documents, the repository, the packaging tool's source or Microsoft documents |
| Risk       | Plausible, supported by the cited evidence, but not reproduced                                     |
| Assumption | The proposal relies on it without evidence                                                         |
| Optional   | Useful, but not needed for reliable operation                                                      |

**Document names.** Line numbers refer to the reviewed commit.

| Short name   | Document                                                             |
| ------------ | -------------------------------------------------------------------- |
| Requirements | [field-timing.md](../../business-requirements/field-timing.md)       |
| Findings     | [findings.md](findings.md)                                           |
| Equipment    | [equipment-review.md](equipment-review.md)                           |
| PoC          | [proof-of-concept.md](proof-of-concept.md)                           |
| Offline      | [offline-usage.md](../../architecture-requirements/offline-usage.md) |

**Limits of this review**

- No code, package or hardware was run. Every timing and driver concern still needs measurement.
- The current FAI F5J rules could not be opened. F5J statements come from search summaries of FAI text. **Confirm them against the current edition before changing a requirement.**
- F3K statements come from a 2020 copy of the rules. Confirm them too.
- How the Microsoft Store client updates an app while it is in use was not established.

## P0 findings

### AR-01: No way to recover the closing time after a host failure

- **Evidence:** Verified omission.
- **References:** R5, R6 (Requirements lines 52–53). PoC lines 87 and 123. Equipment E1.
- **Failure scenario:** The timing process crashes at 6:40 of a ten-minute window. The official has a backup horn but no independent clock. R6 forbids an automatic restart. The PoC persists the armed run before it starts, so the actual opening time may never be saved.
- **Consequence:** The closing signal is late or missing, and the group probably has to fly again.
- **Correction:**
  1. Require an official to start an independent stopwatch at every opening signal.
  1. Require the timing process to save the actual opening time and planned closing time durably at opening.
  1. Allow the operator to confirm "resume to the original deadline" after a crash if Windows has not restarted. Expired signals stay silent. This is a deliberate action, so it does not conflict with R6.
- **Why it is needed:** A manual horn is a backup only if someone knows when to sound it.

### AR-02: Required signals are limited to opening and closing

- **Evidence:** The omission is verified. The F5J rule text needs confirmation.
- **References:** BR-04, BR-05 (Requirements lines 32–33). R10 (Findings line 53). PoC lines 52, 70 and 104. Equipment line 25.
- **Failure scenario:** Search summaries say F5J needs at least five minutes of preparation, an audible countdown over its final ten seconds, and a signal at eight minutes. The documents use two minutes of preparation in their examples and reserve only the opening and closing signals. Under R10, a late countdown could be dropped as optional speech.
- **Consequence:** A trial could pass every test and still break the rules, which invites protests.
- **Correction:** Add a table of required signals for each supported discipline, with a rule reference and edition. Reserve, protect and test every signal in it. Label the two-minute sequence as a test fixture, not an F5J profile.
- **Why it is needed:** The software cannot protect a signal that it does not know is mandatory.

### AR-03: Stop has no defined meaning for pilots in the air

- **Evidence:** Verified omission.
- **References:** Requirements line 19. PoC lines 51 and 108.
- **Failure scenario:** The operator presses Stop by accident at 4:00. All pending signals are cancelled and the closing horn never sounds. In a real airspace emergency the opposite problem occurs, because silence does not tell anyone to land.
- **Consequence:** Pilots keep flying without a valid window, or do not react to an emergency.
- **Correction:** Replace the single Stop with three actions:

  | Action       | Effect                                                                              |
  | ------------ | ----------------------------------------------------------------------------------- |
  | Mute speech  | Optional announcements stop. Required signals continue                              |
  | Abort window | Plays a distinct abort signal, then ends the run. Needs a deliberate gesture        |
  | Silence PA   | All sound stops. The clock and original deadline stay visible for manual signalling |

- **Why it is needed:** "Stop talking", "everyone land" and "the PA is misbehaving" are different situations. One button cannot serve all three safely.

## P1 findings

### AR-04: Horn timing depends on a thread waking on time

- **Evidence:** Risk. The proposed correction is supported by Microsoft documentation.
- **References:** A3 (PoC line 26). PoC lines 68, 71 and 120. R11, R16.
- **Failure scenario:** A garbage collection pause or CPU spike occurs at the deadline. The scheduler wakes late and the horn starts late.
- **Consequence:** An unfair opening or closing, seen only under load.
- **Correction:** Keep one continuous audio stream running. Write each signal at its calculated sample position, several hundred milliseconds ahead. [IAudioClock::GetPosition](https://learn.microsoft.com/en-us/windows/win32/api/audioclient/nf-audioclient-iaudioclock-getposition) returns the device position with a matching performance-counter time. Abort and Silence must be able to discard audio that is already buffered.
- **Why it is needed:** A stall shorter than the buffer can then no longer delay a horn. This also removes most of the case for a C++ component.

### AR-05: Windows 11 may reduce timer precision while the timing window is hidden

- **Evidence:** The platform behavior is verified. Its effect here is untested.
- **References:** A3. PoC lines 71 and 104. R16.
- **Failure scenario:** The director maximizes the scoring app over the timing window, which is the normal working position. Windows 11 [does not guarantee a higher timer resolution](https://learn.microsoft.com/en-us/windows/win32/api/timeapi/nf-timeapi-timebeginperiod) for a process whose windows are fully covered, minimized or otherwise not visible or audible. Continuous audio may exempt the process, but that needs a test.
- **Consequence:** The prototype passes with its window visible and behaves worse in use.
- **Correction:** Explicitly opt out of [timer and execution-speed throttling](https://learn.microsoft.com/en-us/windows/win32/api/processthreadsapi/nf-processthreadsapi-setprocessinformation). Test with the window visible, covered and minimized, and with battery saver on.
- **Why it is needed:** The timing window will be covered for most of a contest day.

### AR-06: Keeping the display awake is optional, but may be what prevents sleep

- **Evidence:** Risk, based on documented behavior.
- **References:** R3 (Requirements line 50). PoC lines 36 and 86.
- **Failure scenario:** On a Modern Standby laptop, standby [begins when the display turns off](https://learn.microsoft.com/en-us/windows-hardware/design/device-experiences/prepare-software-for-modern-standby). On battery, system power requests are honored for at most five minutes after the sleep timeout. Desktop apps are then suspended. Active audio may extend this, but that should not be relied on without a test.
- **Consequence:** The clock and PA stop in the middle of a window.
- **Correction:** Require both the display and system requests while armed. Require mains power for the first trial. Show a warning about lid closure and manual sleep when arming.
- **Why it is needed:** R3 currently lets the operator switch off what may be the only effective protection.

### AR-07: The current packager gives the timing process no launch entry

- **Evidence:** Verified in the source of `msix` 3.18.0, the locked version.
- **References:** A1, A5 (PoC lines 24 and 28). PoC lines 44 and 94. [release-windows.yml](../../../.github/workflows/release-windows.yml) line 189.
- **Failure scenario:** The scoring app hangs and the timing window has been closed. The operator looks for the timing controls in the Start menu and finds nothing. The packager writes exactly one `<Application>` entry, for the scoring app.
- **Consequence:** The independent controls depend on the app they are meant to be independent of.
- **Correction:** Add a second application entry for the timing process. The packager documents a route for this: run `msix:build`, edit the manifest, then run `msix:pack`. The release workflow currently uses the one-step `msix:create`. The extra files themselves can be packaged as proposed.
- **Why it is needed:** A1 calls for independent controls, so the operator needs an independent way to open them.

### AR-08: An update could close an armed run

- **Evidence:** Risk. Store client behavior is unknown.
- **References:** A5. PoC line 94. [client_update_page.dart](../../../apps/soar_score_contest/lib/pages/client_update_page.dart).
- **Failure scenario:** Windows [refuses by default to service a package that is in use](https://devblogs.microsoft.com/insidemsix/msix-servicing-while-in-use/), but an installer can force the shutdown. The scoring app also has its own update page that sends the operator to the Store. Accepting it while a run is armed could close the timing process.
- **Consequence:** Timing stops because of an action that looked harmless.
- **Correction:**
  1. Set `uap17:UpdateWhileInUse` to `defer`. It needs Windows 11 24H2 or later and does not prevent a restart for a Windows update.
  1. Hide update prompts in the scoring app while a run is armed.
  1. On older versions, tell directors to update before the event.
  1. Observe a real Store update during an armed run before production.
- **Why it is needed:** Timing and scoring share one package, so updating either affects both.

### AR-09: A hung scoring app cannot be reopened

- **Evidence:** Verified in [main.cpp](../../../apps/soar_score_contest/windows/runner/main.cpp) from line 217.
- **References:** R1, R2 (Requirements lines 48–49). PoC lines 9 and 64.
- **Failure scenario:** The scoring app freezes. It still holds its single-instance lock, so every new launch finds the lock and exits.
- **Consequence:** Timing continues, but scoring stays unavailable until someone ends the frozen process. R2's reconnection never happens.
- **Correction:** Test "frozen, then relaunched" separately from "killed, then relaunched". Provide a "close the frozen scoring app" action in the timing controls, or written instructions.
- **Why it is needed:** The PoC freezes and kills the app, but its reopening test covers only the killed case.

### AR-10: Nothing announces that the timing process has died

- **Evidence:** Verified omission.
- **References:** R1, R6 (Requirements lines 48 and 53). PoC line 60.
- **Failure scenario:** The timing process dies at 3:00, during a quiet part of the window. Nobody notices until the closing horn does not sound.
- **Consequence:** The time available for a manual recovery is lost.
- **Correction:** Have the scoring app monitor a heartbeat and raise a visible and audible alarm on the laptop speakers. The timing process must not depend on this link. The stopwatch in AR-01 covers the loss of both.
- **Why it is needed:** R6 describes what to show on recovery, but not how anyone learns that recovery is needed.

### AR-11: A stuck serial driver could trap the whole timing process

- **Evidence:** Risk, based on documented process behavior.
- **References:** A4 (PoC line 27). PoC lines 79–82. R5, R8.
- **Failure scenario:** A USB serial driver never completes a write. A terminated process [cannot exit until its pending I/O completes or is cancelled](https://learn.microsoft.com/en-us/windows/win32/api/processthreadsapi/nf-processthreadsapi-terminateprocess). The old process may keep the PA and ownership lock, so a replacement cannot start.
- **Consequence:** An optional display blocks recovery of the clock.
- **Correction:** Exclude real serial hardware from the first field trial. Design the device interface so that writers can move to a helper process. Require that move if any surprise-removal test blocks exit or restart.
- **Why it is needed:** A simulated write that never returns does not reproduce a driver holding the process open.

### AR-12: Hold behavior is contradictory

- **Evidence:** Verified.
- **References:** Requirements line 19. Equipment line 26. A2 (PoC line 25). PoC lines 18 and 61.
- **Failure scenario:** One document resumes "through a deliberate countdown". The other resumes from exactly 00:30. The plan is immutable with absolute deadlines, yet a hold moves every deadline. A hold at 00:03 could resume with three seconds of notice.
- **Consequence:** Pilots are not ready, or a warning plays twice or not at all.
- **Correction:** Keep the plan immutable and record each hold as a separate offset. Set a minimum notice before opening after a resume. State which warnings replay.
- **Why it is needed:** The host, the display and the announcer must all agree on when the window opens.

### AR-13: The plan model does not fit several supported disciplines

- **Evidence:** Verified against the repository. F3K rule details come from the 2020 copy.
- **References:** BR-03, BR-04, BR-11 (Requirements lines 31, 32 and 39). Requirements line 21. [F3K requirements](../../business-requirements/disciplines/f3k.md) line 43.
- **Failure scenario:**

  | Discipline                                            | Mismatch                                                                                                                          |
  | ----------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------- |
  | F3K                                                   | Preparation can ideally start three minutes before the previous group's window ends. The proposed workflow is strictly sequential |
  | F3K                                                   | It also has test-flying time, a no-fly minute and a 30-second landing window                                                      |
  | F3K Task C                                            | Each launch has its own window, so there is no single working time                                                                |
  | ALES and Thermal                                      | Their system profiles store a `target_time` and no working window, so BR-03 has nothing to compare                                |
  | [F3L](../../business-requirements/disciplines/f3l.md) | The nine-minute working time and six-minute maximum flight are separate values. The clock must use the first                      |

- **Consequence:** The plan format needs a breaking change when the second discipline is added.
- **Correction:** Build only F5J now, but let the plan format hold phases that overlap. For ALES and Thermal, require the director to enter a window duration and never derive it from the target time.
- **Why it is needed:** The plan is a versioned contract between two programs, so its shape is expensive to change later.

### AR-14: The acceptance measures can pass incorrectly

- **Evidence:** Verified.
- **References:** PoC lines 104–112.
- **Failure scenario:** The drift target compares two readings from the same computer clock, so it cannot reveal an error in that clock. The horn onset measure can, but it mixes that error with audio delay. Thirty clean runs still allow a failure rate of nearly 10% per run. Only opening and closing are counted.
- **Consequence:** A decision to proceed rests on evidence that does not support it.
- **Correction:** Adopt the changes in [Assessment of the prototype criteria](#assessment-of-the-prototype-criteria).
- **Why it is needed:** The PoC rightly asks for targets to be frozen before data is collected, so they must be right first.

## P2 findings

| ID    | Finding and evidence                                                                                                                                                                              | References                                                                                                          | Failure scenario and consequence                                                                            | Correction and reason                                                                                                                                                                   |
| ----- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| AR-15 | **Verified.** The plan revision does not say which changes it covers. An F3K task can change until the round's first score.                                                                       | BR-01, BR-02. Requirements line 20. [F3K requirements](../../business-requirements/disciplines/f3k.md) line 49      | The task changes after arming but the draw does not. The clock runs the wrong window.                       | Compute the revision from everything the plan uses: task, order, pilot status, reflights and durations. A draw revision alone may miss a change.                                        |
| AR-16 | **Verified.** The next group depends on the reflight type. A full refly follows its source group. A random draw goes last in the round.                                                           | BR-01, BR-06. [Reflight requirements](../../business-requirements/flight-group-management/reflights.md) lines 29–32 | The timing process guesses the order and calls the wrong group to the flight line.                          | Take the group order from the scoring app and never infer it. This keeps one source of truth.                                                                                           |
| AR-17 | **Risk.** A muted, unplugged or sleeping amplifier looks healthy to Windows.                                                                                                                      | R4, R5, BR-09. PoC line 38                                                                                          | The horn plays correctly into an amplifier that is off. Pilots hear nothing.                                | Check the endpoint volume and mute state when arming. Have a person confirm the PA was heard at the start of each session and after any change. Only a listener can confirm audibility. |
| AR-18 | **Risk.** Exclusive audio mode depends on device support and a user setting, and blocks other sound on that device.                                                                               | R4. PoC lines 38 and 69                                                                                             | Exclusive mode is unavailable on a club laptop, so the operator faces an unfamiliar choice on the field.    | Make shared mode on a dedicated USB adapter the baseline. Use exclusive mode only if tests show that other sounds reach the PA. This is the simpler setup to support.                   |
| AR-19 | **Verified.** Timing is for Windows only, but the architecture says the web and native apps should "effectively be the same".                                                                     | Offline lines 9–14                                                                                                  | A director plans an event in the web app and discovers on the day that it has no timing.                    | Record timing as an exception to parity, and say what web users should do. Otherwise the documents conflict.                                                                            |
| AR-20 | **Verified omission.** The timing controls have no chosen UI toolkit, translation plan or outdoor readability requirement. The scoring app ships in English, German, Spanish, French and Italian. | A1. PoC lines 50–51                                                                                                 | An operator who uses the scoring app in German meets English-only controls during an emergency.             | Choose a toolkit and translation approach before production. English is enough for the prototype. The controls matter most when there is no time to translate.                          |
| AR-21 | **Verified.** The release notices are generated from Dart dependencies only, and the release has no .NET build or test step.                                                                      | A5. PoC line 30. [release-windows.yml](../../../.github/workflows/release-windows.yml) lines 138–145 and 189        | A release ships without the .NET notices, or with an untested timing process.                               | Add .NET notices, build and tests to the release workflow. The project also takes on responsibility for runtime security patches.                                                       |
| AR-22 | **Verified omission.** Several contest-day situations have no workflow. They are listed below this table.                                                                                         | Requirements lines 15–21. Findings line 77                                                                          | Staff improvise during a weather delay or a disputed horn, and different directors reach different results. | Add a short requirement for each. These situations are ordinary at a contest, not rare faults.                                                                                          |

**Workflows missing under AR-22**

- A weather or airspace delay with a new start time.
- A missed, late or false horn.
- Handover to a relief operator. Findings line 77 lists this as a later idea. The minimum is a view of the current state and the next approved action.
- PA failure between groups.
- An abandoned round.
- A pilot who reports that a signal could not be heard.

## P3 findings

| ID    | Finding and evidence                                                                                                                             | References                         | Failure scenario and consequence                                         | Correction and reason                                                                                              |
| ----- | ------------------------------------------------------------------------------------------------------------------------------------------------ | ---------------------------------- | ------------------------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------ |
| AR-23 | **Verified.** "Required", "essential" and "optional" are not defined, and "withdrawn" is used where other requirements say "retired".            | BR-02, BR-09. Requirements line 18 | Two implementers block arming for different outputs.                     | Define each term once and use the existing repository term. The arming rule depends on these words.                |
| AR-24 | **Optional.** The scope of the first trial is broad for a reliability trial.                                                                     | BR-04, BR-06                       | Announcement options take time away from failure testing.                | Defer call repetition and introduction options. Keep the group calls and names needed to test overlap with a horn. |
| AR-25 | **Risk.** An ownership lock limited to one Windows session would not see a second signed-in user. The scoring app's current lock has this scope. | R2, A1. PoC line 60                | Two people use fast user switching and two timing processes sound horns. | Test fast user switching and choose the lock scope deliberately. R2 allows only one owner.                         |

**The separation from scoring is sound.** R7 agrees with the F5J scoring requirements. One addition would help: state that timing records may be viewed as evidence but never prefill or change a score.

## Failure mode and effects analysis

Severity and likelihood are the reviewer's estimates from 1 (low) to 5 (high). They are not measured rates.

| Failure                                     | Effect                   | Severity | Likelihood | Control in the proposal                | Additional control needed                  |
| ------------------------------------------- | ------------------------ | -------- | ---------- | -------------------------------------- | ------------------------------------------ |
| Timing process crashes                      | No closing horn          | 5        | 2          | Interruption shown on recovery         | AR-01, AR-10                               |
| Laptop sleeps on battery                    | Clock and PA stop        | 5        | 3          | Power request, status and warning      | AR-06, mains power                         |
| Laptop loses power                          | Timing is lost           | 5        | 2          | Official with a manual signal          | AR-01 stopwatch                            |
| Operator presses Stop by accident           | Silent field             | 5        | 2          | None                                   | AR-03                                      |
| Required countdown is dropped               | Rule breach              | 4        | 3          | None                                   | AR-02                                      |
| Amplifier is off or muted                   | Horn not heard           | 5        | 3          | PA test before arming                  | AR-17, manual horn                         |
| USB audio adapter is removed                | Horn lost                | 5        | 2          | Immediate alert, no silent redirection | Rehearsed manual horn and reconnection     |
| CPU or memory stall                         | Late horn                | 3        | 3          | Dedicated scheduler                    | AR-04, AR-05                               |
| Serial driver hangs                         | Host may not restart     | 4        | 2          | Separate bounded writer                | AR-11                                      |
| Scoring app hangs                           | Scoring unavailable      | 2        | 3          | Timing continues                       | AR-09                                      |
| Update during an armed run                  | Timing process closed    | 5        | 1          | Investigation planned                  | AR-08                                      |
| Plan input changes after arming             | Wrong names or window    | 3        | 3          | Disarm and review                      | AR-15, AR-16                               |
| Two devices sound horns                     | Disputed window          | 4        | 2          | One official signal source             | Bench test of each device                  |
| Two timing processes run                    | Conflicting horns        | 5        | 1          | Single owner                           | AR-25                                      |
| **USB hub fails, taking audio and display** | No horn and no display   | 5        | 2          | Failures considered separately         | Separate ports and a combined failure test |
| **Laptop fails while the operator is away** | Nobody sounds the backup | 5        | 1          | Official with a manual signal          | Name the backup official for each session  |

**Remaining single points of failure:** the laptop, Windows, the timing process, the audio adapter, the amplifier and the operator. Software cannot remove these. The stopwatch and manual horn provide the real redundancy.

## Assessment of the equipment questionnaire

The questionnaire is clear and practical. Two points could exclude usable equipment:

- **A mode is missing.** Some equipment may own the clock and horn while the laptop follows it for speech or display. The three modes in Equipment lines 13–15 do not cover this.
- **The horn rule is strict.** Equipment line 17 requires a following display to disable its automatic horn. It already asks whether such a unit could be the sole signal source. Record those units as candidates for that role, not as incompatible.

**Questions to add**

1. Can your unit send its start, stop and current time to a laptop?
1. Can a contact closure or relay start the unit or trigger its horn?
1. Which signals does it produce automatically, and can each one be disabled separately?
1. Can it show overlapping phases, such as preparation for the next group while the current group flies?
1. Can its remaining time pause or increase during a hold?
1. How long does it run on its own battery, and what happens when the battery is low?
1. If it uses radio or Bluetooth, what are its range, delay and reconnection behavior?
1. Does its audio output sleep, and how much of the first sound is lost when it wakes?
1. How is its firmware updated, and could an update change the protocol?
1. Can you lend a unit or provide a simulator?

For clubs, put E1, E2, E5 and E7 first. Most directors will not be able to answer the serial format questions in E3 and E4.

## Assessment of the prototype criteria

The two opening tests are well chosen, and the measurement setup in PoC line 112 is careful. The criteria need these changes:

| Criterion                       | Problem                                                                                                                                                                                                                                                                                   | Recommended change                                                                                                                                |
| ------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| Scheduler drift under 10 ms     | It compares two readings of the computer's own clock.                                                                                                                                                                                                                                     | Keep it as a diagnostic. Measure the length of the window against the independent reference.                                                      |
| Horn onset within ±50 ms        | It mixes clock error with audio delay. PC clock crystals are [typically accurate to ±30–50 parts per million](https://learn.microsoft.com/en-us/windows/win32/sysinfo/acquiring-high-resolution-time-stamps). At 50, a twelve-minute run is off by 36 ms before any audio delay is added. | Use separate limits. A starting proposal is ±50 ms for each onset after clock correction and ±100 ms for the window length. Directors must agree. |
| At least 30 short runs          | With no failures in 30 runs, the true failure rate could still be 9.5% per run at 95% confidence. For each group of ten it could be 26%.                                                                                                                                                  | Automate at least 300 runs per laptop, which lowers that bound to 1.0%.                                                                           |
| Zero missing boundary signals   | It counts only opening and closing.                                                                                                                                                                                                                                                       | Count every signal in the AR-02 table.                                                                                                            |
| Recording at the PA line output | It cannot show an amplifier or speaker failure.                                                                                                                                                                                                                                           | Add one microphone recording for each PA setup.                                                                                                   |
| Blocked serial writer           | A simulation is easier to survive than a driver fault.                                                                                                                                                                                                                                    | Unplug a real adapter during a write, then confirm the process can exit and restart.                                                              |
| CPU use below 2%                | It does not predict reliability.                                                                                                                                                                                                                                                          | Report it, but do not use it as a pass condition.                                                                                                 |
| Stop latency                    | It is reported without a limit.                                                                                                                                                                                                                                                           | Set a limit. A starting proposal is silence within 250 ms.                                                                                        |

**Stress tests to add**

- The timing window covered or minimized with battery saver on.
- The scoring app frozen, then relaunched.
- The timing process killed 1 second, 30 seconds and 5 minutes before closing, then resumed to the original deadline.
- A USB hub removed, taking audio and display together.
- The CPU saturated on a hot laptop running at reduced speed.
- A full disk and a locked log file.
- A package update attempted while armed.
- Fast user switching, and one process running as administrator.
- A hold at 10, 3 and 1 seconds before opening.

**Evidence required before production**

1. Every P0 and P1 finding is closed, and the signal tables are checked against current rules.
1. Both laptops pass the revised criteria, with failed runs included in the report.
1. The installed package passes, not only the unpackaged build.
1. A Store-delivered update has been observed during an armed run.
1. The 12-hour mains rehearsal and a measured battery trial are complete.
1. At least two club events have run in shadow mode, with the club's existing equipment remaining official.
1. A director who did not write the software completes a failure drill unaided.

## Recommended requirement changes

Suggested starting points for reconciliation. Identifiers are placeholders until the owner accepts them.

| Target               | Proposed text                                                                                                                                                           | Finding         |
| -------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------- |
| New BR               | An official starts an independent stopwatch at each opening signal and can sound the closing signal without the laptop.                                                 | AR-01           |
| New BR               | Each discipline profile lists its required signals with a rule reference. A required signal cannot be disabled or dropped.                                              | AR-02           |
| New BR               | Mute speech, Abort window and Silence PA are separate actions. Abort plays a distinct signal.                                                                           | AR-03           |
| New BR               | Resuming a hold gives a configured minimum notice before opening and states which warnings replay.                                                                      | AR-12           |
| BR-01, BR-02         | The plan revision covers every input the plan uses. The scoring app supplies the group order.                                                                           | AR-15, AR-16    |
| BR-03                | Where a discipline has no working time, the director enters the window duration. It is never derived from the target time.                                              | AR-13           |
| BR-04                | A plan can hold phases that overlap across groups.                                                                                                                      | AR-13           |
| R1                   | If the timing process stops responding, the scoring app raises a visible and audible alarm on the laptop.                                                               | AR-10           |
| R3                   | Keep the display and system awake while armed. The operator cannot turn this off on a configuration that needs it.                                                      | AR-06           |
| R4                   | Arming checks the endpoint volume and mute state. A person confirms that the PA was heard at the start of each session.                                                 | AR-17           |
| R6                   | The actual opening and planned closing times are saved at opening. After a crash without a Windows restart, the operator can confirm a resume to the original deadline. | AR-01           |
| R7                   | Timing records may be viewed as evidence. They never prefill or change a score.                                                                                         | Separation note |
| A1                   | The timing controls have their own launch entry.                                                                                                                        | AR-07           |
| A3                   | Required signals are written ahead into a running audio stream at calculated positions.                                                                                 | AR-04, AR-05    |
| A5                   | The package defers updates while in use where Windows supports it. Update prompts are hidden while armed.                                                               | AR-08           |
| Offline requirements | Field timing is available only in the Windows app.                                                                                                                      | AR-19           |

## Recommendation

**Revise, then proceed.**

1. **Now:** run the packaging and process-survival experiment (PoC work package 1), adding AR-07 and AR-09.
1. **Next:** settle the five decisions below and update the requirements.
1. **Then:** build audio scheduling as in AR-04, freeze the revised criteria and collect acceptance results. Do not count timing results as passes before AR-01 to AR-06 and AR-14 are settled.
1. **Later:** test real serial hardware and Store updates before production.

Reconsider a laptop-based clock only if directors require uninterrupted operation through a power loss. That needs a separately powered controller, as Requirements line 60 already says.

## Decisions to resolve first

| Order | Decision                                                              | Recommendation                                                                                        | Findings                   |
| ----- | --------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------- | -------------------------- |
| 1     | What happens when the laptop or timing process fails during a window? | A mandatory stopwatch, a manual horn and an operator-confirmed resume                                 | AR-01, AR-10               |
| 2     | Which signals are mandatory for each discipline?                      | Take them from the current rulebooks, starting with F5J                                               | AR-02, AR-13               |
| 3     | What do Hold, Mute speech, Abort window and Silence PA do?            | Define each one by what pilots hear and what the clock does                                           | AR-03, AR-12               |
| 4     | How is audio scheduled?                                               | Write signals ahead into a continuous stream in shared mode                                           | AR-04, AR-05, AR-18        |
| 5     | Which configuration is supported for the first trial?                 | Windows 11 24H2 or later, mains power, a dedicated wired USB audio adapter and no real serial devices | AR-06, AR-07, AR-08, AR-11 |

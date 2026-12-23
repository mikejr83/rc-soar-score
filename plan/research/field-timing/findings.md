# Field timing research and failure analysis

[Business requirements](../../business-requirements/field-timing.md) · [Equipment review](equipment-review.md) · [Prototype plan](proof-of-concept.md)

**Main finding.** A clock can measure elapsed time accurately while a horn sounds late. Test the physical signal while scoring, display communication and speech are under load. A separate executable alone cannot isolate those operations from one another.

## What the older application provides

This is a static review of the supplied GliderScore development tree at d468c15 (March 2019). It describes what that version prepares. I did not execute it, inspect live contest records or test hardware. The Digital Timer executable and Big Timer firmware are outside this tree. Actual rendering, operator controls during playback, drift, recovery and device feedback remain unverified. This is not a survey of the current product.

The contest supplies the task, draw and pilot status. An operator selects an output profile and a starting round, group and reflight. The application builds the remaining sequence, with different capabilities depending on the destination.

| Destination   | What the scoring application prepares                                                                                 | Where control passes                                                                                        |
| ------------- | --------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------- |
| Audio only    | Ordered introductions, round and group calls, names, recorded timing tracks and optional silence between groups       | The computer opens a playlist in its associated media player. Timing depends on playback.                   |
| Digital Timer | Timed events with separate schedule offsets and display values, spoken clips or tones, group headers and translations | The application checks for an existing player and launches a separate local program.                        |
| Big Timer     | Contest and round settings, group rosters, pilot and task media, display preferences and signal references            | Files go to a local folder and optionally an SD card. No live acknowledgment is established by this export. |

**The key distinction is when an event happens versus what pilots see.** In one supplied duration schedule, five minutes before opening the display reads 5:00. At opening a horn coincides with 10:00. Five minutes later the display again reads 5:00, this time during flying. The end signal coincides with 0:00. An F3K schedule then has a separate landing countdown. A display showing only digits leaves the phase ambiguous.

Other useful details emerged from the source.

- The operator can maintain named timers, copy them, exchange definitions and preview sounds. Events can apply only on a round change. The editor checks time formats and disallows a tone and announcement in the same event.
- Name calls can use recorded or synthesized speech, alternate pronunciation, adjustable rate and volume, and repetition. A configurable call during working time can introduce the next group. The generator checks whether another group exists.
- Retired pilots are excluded from the call list. Depending on the task, order can follow team, name or flight sequence. Speed timing can be emitted per pilot. F3K uses round-specific tasks and repeated all-up windows with different first and subsequent preparation.
- Big Timer settings include gaps between groups, rounds and repeated flights, a final spoken countdown interval, a cutoff for displaying names and prominent round/group identifiers. These are configuration intentions. Actual hardware presentation needs verification.
- A generated plan can become obsolete after a redraw. The three outputs also express different detail. For example, the digital path identifies reflights while the hardware roster filenames use round and group. Verify each destination before promising parity.

### Follow-up inspection of the separate Windows timer

ILSpy inspection of the locally installed GliderScoreDigitalTimer.exe (file version 1.0.0.0) confirmed two configurable COM outputs with selectable rates from 9,600 to 115,200 baud. The program opens ports and writes timing data. Options include plain minutes and seconds, AerobTec, Embedded-Ability and extended messages carrying round and group information. These are leads for the club survey. COM access alone does not establish RS-232 voltage levels, wiring or hardware compatibility. The installed binary may differ in age from the source tree.

The executable uses a stopwatch, a background worker and Windows multimedia playback. Inspection found no direct calls to SetThreadExecutionState or PowerSetRequest. This does not establish why any particular laptop slept or experienced audio interruption. Test slow or disconnected serial equipment while independently measuring horn timing.

## What the Access databases add

Read-only table exports using the repository's bundled mdbtools show 11 named timers and 402 events in the 2019 development database, compared with 19 timers and 751 events in the installed GliderScoreData.mdb snapshot. Observed counts describe those files only. No MDB, roster or proprietary audio is included.

| Evidence                                                                                                                                                                                                                                   | Product implication                                                                                                                                                                                              |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| TimerNames identifies reusable definitions. TimerSettings links sparse event rows to each definition by TimerNo.                                                                                                                           | Let a CD copy and edit a named profile. Generate the running countdown from phase durations instead of asking for every displayed second.                                                                        |
| Events store TimerTime relative to opening, DisplayTime, TimerState, announcement description and file, tone frequency and duration, and OnRoundChange.                                                                                    | Expose phase-relative anchors and a round-only condition. None of the 751 installed events enabled that condition, although the historical editor supports it.                                                   |
| Of those rows, 300 represent preparation, 320 working and 131 landing. Twenty-nine have a positive tone frequency.                                                                                                                         | Share one scheduler across disciplines. Keep tone and speech choices separate from the window length.                                                                                                            |
| AudioSettings holds media references for pilots, groups, rounds, reflights, tasks and announcements. Comps references digital timer, player and Big Timer profiles through fields named AudioProfileDT, AudioProfileAP and AudioProfileBT. | These are references, not three additional MDB tables. The older source stores selection and presentation preferences separately. Its Big Timer export also distinguishes round, group and repeated-flight gaps. |

### Examples that should drive the design

- The common F3J/F5J definition has 33 rows. Speech begins 303 seconds before opening, a tone follows at five minutes before opening and the working window lasts 600 seconds. A call at 480 seconds means two minutes remain. A separate variant adds just one turn horn three seconds after opening. Allow a lead-in without extending preparation or moving the official opening.
- The same task family has a two-minute preparation variant. F3K examples use different first and subsequent preparation times and separate landing phases. F5K examples include a 15-second landing interval. A task name alone cannot determine the whole schedule.
- In the installed fly-off example the opening row shows nine minutes and a landing state despite a closing event at 900 seconds. This is an inconsistency in stored values. The actual display was not tested. Derive digits from the phase and validate exceptions before arming.

See the [reconciliation](reconciliation.md) for decisions following the independent review.

## Reliability review of the Windows timer

**Evidence.** Static ILSpy 11.3 inspection of the supplied executable, SHA-256 AD202A9B7BA3BD6C74E0ACE0FC7D8DF121EF7869B50D746640ADBBA21FDDBB7B. Method names below identify the evidence. The failure scenarios are predictions to test, not incidents reproduced on hardware.

### How a second becomes a signal

The playlist is expanded into one row per second, either for one timer sequence or for the playlist. Each row can carry a display value, phase, audio and tone settings. A stopwatch worker reports the first row immediately and subsequent rows against total elapsed milliseconds. This avoids adding a little extra time for each previous tick. However, the worker reports row numbers to the form. The form looks up the row, changes colors, updates the clock including serial writes, starts audio or a beep, moves the playlist selection and refreshes the form. Accurate elapsed time alone cannot guarantee an on-time horn.

The critical design decision for Soar Score is to let the timing engine schedule the PA directly. Give each display a separate bounded queue. The operator screen observes the clock and sends commands. Neither display traffic nor screen repainting may be a prerequisite for a signal.

### Failure scenarios and acceptance tests

Must pass before field use unless marked conditional. Each test assumes the operator can still issue an independent stop when the scoring app is unavailable.

| ID  | Evidence and potential consequence                                                                                                                                                                                                                                                       | Requirement and trial                                                                                                                                                                                                                                                           |
| --- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| R8  | bwStopWatch_ProgressChanged calls UpdateUserInterface, which calls updateClock before starting the cue. Synchronous port operations can block the form and the horn together. No explicit write timeout was found.                                                                       | Isolate each port from the scheduler, PA and other ports. Simulate a write that never returns two seconds before closing. Verify the horn, second device and stop control remain responsive. Bound retries and mark the failing output degraded.                                |
| R9  | bwStopWatch_DoWork increments one row at a time. Delayed work can produce a burst of old rows. The form processes each row without checking its age.                                                                                                                                     | Stall the operator UI for five seconds across closing. Record one on-time horn and current state on recovery. Separately suspend the engine across closing. Discard stale speech, flag a missed boundary and require adjudication. Never play several expired signals together. |
| R10 | UpdateUserInterface and bwPlayAudio_DoWork both close, open and play through the same media alias. A warning can replace a name while the name worker polls position or opens the next clip.                                                                                             | A single audio scheduler owns the PA. Reserve boundary slots, drop optional speech that cannot fit and invalidate pending clips when interrupted. Use a roster longer than the available gap. Verify no clipped horn, overlapping beep or resumed stale name.                   |
| R11 | Playback command results are ignored in the inspected paths. ProcessPlayList and the announcement worker poll position against length without a deadline. UpdateUserInterface can spin waiting for a busy announcement worker. A failed clip could disappear silently or stall progress. | Decode and audition required media before arming. Bound all waits. Try a missing horn, corrupt name, frozen playback position and consecutive roster calls. Refuse to arm without the required signal. Skip failed optional clips, log them and keep stop available.            |
| R12 | PlayBeep starts a thread for the Windows beep function while clips use multimedia commands. No common device selection was evident in those paths.                                                                                                                                       | Send speech, tones and horns through one selected endpoint. Record the PA during a default-device change, notification and incoming call. Verify every cue uses the intended output and no notification leaks through.                                                          |
| R13 | The scheduled-start dialog waits for a specific countdown second. The stopwatch worker then matches only the seconds component of the target. A late handoff could wait for the same second in the next minute.                                                                          | Conditional on scheduled starts. Delay the handoff past the target, change the wall clock and cancel while armed. Report a missed start and require confirmation. Never start at the next matching second. Use elapsed time once running.                                       |
| R14 | btnStartCode handles duplicate port selections by closing the second handle. updateClock can still attempt to open that handle before routing data to the first. The second open can fail.                                                                                               | Resolve physical port identity before arming. Reject conflicting selections or share a single writer only when the vendor supports it. Test duplicate selection, occupied port, removal, changed COM number and reconnection. Require confirmation if identity is ambiguous.    |
| R15 | The serial paths write formatted data. No device acknowledgment handling was evident. One binary-style path uses default text encoding. A successful write cannot establish what the device displayed.                                                                                   | Distinguish configured, port open, last write and device-confirmed status. Test exact bytes against vendor examples across Windows language settings. Reconnect with current state only. Never replay one-shot commands without vendor-defined recovery semantics.              |
| R16 | Stopwatch, time-of-day and playback loops repeatedly poll. Some waits process UI events within ongoing playlist actions. These patterns can waste battery and allow control actions during partially completed transitions.                                                              | Use cancellable waits and serialize state changes. Run on battery under load. Measure CPU, temperature, battery drain and signal lateness. Repeatedly stop and rearm during speech. No old command or callback may affect the new run.                                          |

Microsoft documents an [infinite default serial write timeout](https://learn.microsoft.com/en-us/dotnet/api/system.io.ports.serialport.writetimeout?view=netframework-4.8.1) and [failure when a port is already open](https://learn.microsoft.com/en-us/dotnet/api/system.io.ports.serialport.open). Actual driver behavior must be measured.

### What to measure first

Start with a wired recording of the PA output and an independent reference for planned boundaries. Compare a normal run, a frozen scoring app, a stalled serial adapter and an overlong announcement. Log planned deadline, dispatch, physical audio onset, device write completion and any confirmed device response separately. Record worst early and late error, missing and duplicate signals and stop latency. Have directors agree on acceptable timing error before declaring a pass. Require zero missing or duplicate boundary signals during supported uninterrupted operation. A stopped or suspended engine must clearly report uncertainty.

## What to ask clubs before selecting hardware

Use the [equipment review](equipment-review.md) to distinguish a passive display, an autonomous timer and a unit that reports status. A COM port is a software interface. A connector shape cannot establish voltage levels or protocol compatibility. Inventory the actual cable and converter before connecting equipment.

Prioritize equipment by the number of clubs using it, availability of documented interfaces and access to a test unit. Keep a record of model, firmware, adapter, signal owner, supported operations, known limitations, evidence date and remaining tests. Validate disconnection before testing at a live event.

## Additional ideas

- Compare the prepared sequence with the current draw and show the director which names and announcements changed.
- Run a sped-up rehearsal with the PA muted to expose conflicting cues and pronunciation problems before traveling.
- Give a relief operator a handover record with the last completed group, reason for interruption and next approved action.
- See the proposed [personal reminders](../../business-requirements/live-contest-timing.md). Any estimate must be marked stale if updates stop. Assignment of a person to time an individual flight remains a separate workflow.

## Evidence boundaries

The historical project and separately installed binary were reviewed locally. Their versions may differ. These observations do not establish compatibility with any current product. Use original media and vendor documentation for implementation. No external source files, executable, recordings or pilot data are part of this research.

| Area                                         | Local reference                                                                                                                                                                                                  |
| -------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Entry points and output selection            | GliderScore Comps1.vb lines 4763–4783, AudioPlayer.vb lines 879–1215 and 1377–1436                                                                                                                               |
| Start position, roster eligibility and order | AudioPlayer.vb lines 1216–1348 and 1457–1500                                                                                                                                                                     |
| Timer editor and exchange                    | TimerSetup.vb lines 134–265, 312–528, 654–819 and 1099–1376, Timer_AddEvent.vb lines 31–105 and 209–236                                                                                                          |
| Sample schedules                             | UpdateDatabase_MOD.vb lines 76–215. Seed definitions demonstrate intent. Individual installed profiles may differ.                                                                                               |
| Speech and sequence generation               | AudioPlayer_MOD.vb lines 17–117, 169–495 and 495–888, AudioPlayer_RecordAudio.vb lines 26–72                                                                                                                     |
| Standalone output                            | AudioPlayer_MOD.vb from line 889, AudioPlayer.vb BigTimer branch in GeneratePlaylist, English.info lines 942–955                                                                                                 |
| Soar Score requirements                      | plan/architecture-requirements/offline-usage.md, External Timer Integration. plan/business-requirements/disciplines/f5j.md, working time and overflight. plan/roadmaps/long-term-goals.md, pilot timing helpers. |

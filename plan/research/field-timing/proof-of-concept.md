# Soar Score timing engine proof of concept

**Decision to make** — Can a dedicated C#/.NET 10 process run an offline F5J window reliably on a club laptop while the Flutter contest app and peripheral devices fail independently?

**Status** — Planned. The language and runtime are selected for this trial. Production adoption, supported hardware and Store delivery remain open. See the [field timing requirements](../../business-requirements/field-timing.md) for R1–R7 and the [failure analysis](findings.md) for R8–R16. A1–A5 appear below.

## Scope and sequence

Read the [review decisions](reconciliation.md) first. Validate the installed process and the generic scheduler with synthetic data. No contest editor, cloud dependency, autonomous recovery, new Windows service or vendor driver is needed for the first pass. The first two tests can run before field procedures are finalized. Freeze the signal list, control behavior and trial limits before recording acceptance results.

## Start with the two most consequential tests

1. Install the two executables together. Kill only Flutter during a countdown. The independent controls must still work, the closing signal must sound exactly once and reopening Flutter must attach to the same run.
1. Block the serial writer across the closing deadline while playing a long roster announcement. Record the physical PA output. The horn must arrive within tolerance even if the writer never returns.

Run these before building a general profile editor or vendor integration. A failure should narrow the next experiment. For example, if an unpackaged build survives and the installed one exits, investigate packaging and process ownership first.

## Windows deployment and isolation

The contest app prepares the draw and hands off a versioned plan through local communication. The timing executable has its own minimal start, hold, mute, silence, abort and recovery controls. Verify independent process lifetime in the installed package, including when the parent exits. Avoid a parent-owned shutdown rule. Closing scoring must never stop timing.

Use monotonic elapsed time and absolute cue deadlines. Prepare audio before arming. Keep device writes, logging, speech generation and UI work off the clock scheduling path. Give required signals priority over optional speech. After a blocked connection, send current state where supported and discard obsolete cues.

### Architecture under evaluation

| ID  | Requirement                                                                                                                                                                              | Evidence needed                                                                                                                                                                   |
| --- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| A1  | A self-contained C#/.NET 10 Windows executable owns the active run and independent controls. Flutter can request actions or observe state.                                               | Terminate and reopen scoring with the installed build. The same run continues and a second launch cannot acquire the PA.                                                          |
| A2  | Transfer a complete, immutable plan and local media over a versioned handoff. Use a Windows named pipe limited to the operator, with JSON commands, acknowledgments and state snapshots. | Disconnect during transfer and retry a start after a lost acknowledgment. An incomplete plan cannot arm and a repeated command produces only one transition.                      |
| A3  | Use a dedicated monotonic scheduler and a prepared WASAPI audio stream. Separate the UI, device writers and logging from deadline execution.                                             | Compare physical cue onset under ordinary load, managed allocation pressure, stalled output and UI failure. Record the cause of each delay before changing technology.            |
| A4  | Use an independent bounded writer per physical port behind a device interface. Trial System.IO.Ports with simulated equipment and a wired loopback where available.                      | A disconnected device cannot block another port or the PA. Clearly identify which transport and hardware were actually tested.                                                    |
| A5  | Distribute the self-contained timing files with the Windows app as one versioned installation. Trial one MSIX containing both executables.                                               | Prove offline launch without a separately installed .NET 10 runtime, installed process independence, upgrade, data preservation and uninstall. Track Store acceptance separately. |

The prototype targets Windows x64 first. The project owns runtime patching through rebuilt self-contained releases. Keep the timing project outside Melos and run its build and tests separately. Evaluate [self-contained publishing](https://learn.microsoft.com/en-us/dotnet/core/deploying/) and a [Windows Application Packaging Project for multiple executables](https://learn.microsoft.com/en-us/windows/apps/windows-app-sdk/single-project-msix). Preserve sign-in callback registration and local data according to the repository's Windows installer requirements.

### Operating constraints

**Service option.** Windows supports machine-wide [MSIX services](https://learn.microsoft.com/en-us/windows/msix/packaging-tool/know-your-installer) with administrator elevation at installation. The [packagedServices capability](https://learn.microsoft.com/en-us/windows/apps/package-and-deploy/app-capability-declarations) is restricted. Store approval is unconfirmed. A service runs in [Session 0](https://learn.microsoft.com/en-us/windows/win32/services/interactive-services) and needs a separate interactive controller. Consider this split only if operation across sign-out becomes necessary. Service identity alone reserves neither CPU time nor audio hardware.

**Power.** Use [Windows power requests](https://learn.microsoft.com/en-us/windows/win32/api/winbase/nf-winbase-powersetrequest) for system and display separately. On Modern Standby laptops on battery, system requests can expire five minutes after the sleep timeout. [Execution state](https://learn.microsoft.com/en-us/windows/win32/api/winbase/nf-winbase-setthreadexecutionstate) cannot guarantee protection against lid closure, manual sleep or screen savers. Check the host before the contest and recommend external power for long runs.

**Audio.** Offer a tested [WASAPI exclusive mode](https://learn.microsoft.com/en-us/windows/win32/coreaudio/exclusive-mode-streams) on the dedicated PA endpoint where supported. Report when unavailable and require an explicit choice of fallback. Test the actual amplifier output. A successful software call cannot confirm audibility.

### Technology and distribution decision

Use C# on .NET 10 LTS for this experiment. It gives the team access to Windows audio, power and serial interfaces without moving contest management out of Dart. The experiment tests deadline behavior under load. It makes no assumption that Dart cannot keep time or that C++ guarantees deadlines. Keep native code as a measured fallback. See [runtime support](https://dotnet.microsoft.com/en-us/platform/support/policy/dotnet-core) and [Windows audio latency](https://learn.microsoft.com/en-us/windows-hardware/drivers/audio/low-latency-audio).

Start with the [existing release workflow](../../../.github/workflows/release-windows.yml) and [contest package settings](../../../apps/soar_score_contest/pubspec.yaml). Stage the published host and all dependencies in a dedicated subdirectory of the Flutter Windows release before MSIX creation. Inspect package contents and launch the host directly from its installed path. Verify package identity, versioning and callback behavior against the [release process](../../../docs/releasing.md) and [installer requirements](../../../docs/windows-installer-requirements.md). Test process lifetime in the installed package. Try a separate packaging project only if the current tool cannot include or launch the companion correctly.

Bundle ordinary timing in the same install. A separate app would make sense for a dedicated field computer. A [Store durable add-on](https://learn.microsoft.com/en-us/windows/apps/publish/publish-your-app/add-on/what-are-add-ons) could unlock advanced features later. Defer commerce. No active run may rely on an online license refresh.

## Smallest useful prototype

- Build a small C# host under the proposed apps/soar_score_timing directory, with a scheduler testable against a simulated clock. Use a real Windows Flutter build with a development-only control surface. Keep scoring data and the production schema untouched.
- Provide arm, start, hold preparation, mute optional speech, silence the PA, abort, status and explicit rearm in the independent host. Show run ID, group, phase, time, audio endpoint, power status and output faults. No public display design, background service, online dependency, paid entitlement or vendor-specific protocol.
- Use synthetic groups A, B and C and one reflight. Prepare original test signals and optional speech locally. Run a 30-second smoke sequence and a real-time F5J sequence with five minutes of preparation, ten minutes of working time and an optional one-minute advisory. Require operator confirmation between windows. The endurance harness may repeat automatically in test mode only.
- Start on a Windows 11 x64 consumer laptop. Repeat on a second, lower-powered machine with a different audio chipset before generalizing. Record Windows build, sleep model, power plan, CPU, audio driver, endpoint mode, buffer size, USB adapter and build identifiers. Use a clean VM for installation checks only.

## Work packages and exit criteria

### 0. Generate a schedule from data (BR-01–06, BR-11, BR-13–16)

Feed the host an approved sequence of phases, durations, start- or end-relative offsets, action types, priorities and waits. The contest app expands task choices and the ordered draw into this plan. The host only needs to execute it. Generate remaining time from the phase deadline. An adapter controls transmission frequency. No discipline-specific scheduler branches or per-second authoring.

| Fixture                     | Expected result with a simulated clock                                                                                                                                                                                           |
| --------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| F5J preliminary and fly-off | For the same two-minutes-remaining cue, fire at 480 or 780 seconds. Protect opening, that cue, every final working-time count and closing.                                                                                       |
| Local variant               | Change preparation to two minutes and add a turn horn at opening plus three seconds. Show the variation. The original profile and other contests are unchanged.                                                                  |
| Three groups                | Reproduce the [worked schedule](../../business-requirements/field-timing.md#configure-a-contest-without-programming-the-timer). Verify group versus round gaps, round-only announcements and both approval modes.                |
| Changed draw                | Insert a reflight, retire a pilot or change a task without redrawing. Invalidate future calls and estimates, review the revision and retain the current working deadline.                                                        |
| Hold                        | Hold at 10, 3 and 1 seconds before opening with a ten-second minimum restart notice. Resume at ten seconds, replay only applicable countdown cues and open once.                                                                 |
| Other tasks                 | Represent a repeated launch and a separate landing interval. Confirm a target of six minutes can coexist with a nine-minute group window. Sketch concurrent preparation for a different discipline without requiring it for F5J. |
| Invalid plan                | Reject negative durations, impossible offsets, missing required assets and collisions between required cues. A permitted introduction before preparation is a separate lead-in.                                                  |

### 1. Establish independent ownership (A1, A2, A5, R1, R2, R7)

1. Publish a self-contained win-x64 release. Bundle it beside Flutter in a test-signed MSIX using the existing release layout first. Compare the unpackaged release with the installed release on the same machine.
1. Allow one owner of the field clock and PA. A second launch attaches or reports an existing owner. Restrict control to the approved operator and session. A viewer cannot arm, replace the plan or change audio routing. Run direct controls without a Flutter heartbeat. If an owner becomes unresponsive, require deliberate recovery before granting control to another instance.
1. Pass a plan revision, run ID, group identity, durations, cue offsets and media checksums. Stage all media before accepting the revision. Reject an interrupted transfer, incompatible version, missing required clip or stale revision. Freeze the plan when armed.
1. Give each command a unique ID. Return accepted state and revision. Repeating the same start after losing its reply must return the prior outcome. Reject old commands after rearming. On reconnect, fetch current state without replaying past actions.

1. Freeze Flutter and try a second launch before ending the frozen instance. The existing single-instance lock may prevent reopening. Restore the timing controls independently while scoring remains frozen. Test a minimized control window, second Windows session and second launch. Add a separate launch entry only if needed.
1. Distinguish received, accepted and executed commands. Break the pipe during a quiet phase. Show lost contact without assuming a dead process. Stop unverified future calls and require manual approval for the next group. Restore from the current snapshot. Confirm losing internet alone has no such effect.

**Pass when** closing, freezing and killing Flutter during preparation and working time leaves the same engine PID and run active. Repeat at one second before closing. Confirm the independent abort control works in a separate run with Flutter absent. Verify scoring and contest lifecycle remain unchanged.

### 2. Prove timing and audio behavior (A3, R4, R5, R9–R13, R16)

1. Schedule absolute monotonic deadlines on a dedicated thread with cancellable waits. Decode clips and allocate buffers before arming. Keep the audio stream open on the selected wired PA device. Avoid disk reads, UI calls, device writes and synchronous logging in the scheduling path.
1. Test WASAPI shared and exclusive modes separately. Keep laptop sounds on the default endpoint. Trigger notifications, a communications call and a default-device change. Reject unavailable exclusive mode or explicitly confirm a tested alternative. Disconnect the PA and verify an immediate visible fault without routing to laptop speakers.
1. Reserve every required signal in the selected profile. Use optional speech that would cross closing, corrupt media, a frozen playback status and rapid stop/rearm. Verify old cues cannot leak into a new run. Keep silence and abort accessible even when the scoring UI and a device writer are blocked.
1. Compare baseline with heavy scoring work, memory allocation and garbage collection pressure. Freeze the timing host's UI thread separately from its scheduler. Correlate late cues with runtime pauses, scheduling delays and audio buffering.
1. Change wall time during a run. For any future scheduled-start feature, delay handoff past its absolute target and verify it requires a new decision. Mark R13 deferred if the prototype supports manual starts only.

1. Compare deadline submission with writing future samples into the running stream. Vary buffer depth. During a pending horn, hold preparation or silence the PA and measure whether queued sound escapes. Test optional mute independently. Check visible, covered and minimized controls under CPU load and battery saver.
1. Silence the PA for manual takeover. Restore the USB endpoint and reconnect Flutter. Verify silence persists until explicit restoration. Abort a test window using the briefed procedure. No expired signal may play.

**Pass when** the recorded, signal results meet the trial limits below. Separate a disconnected PA test from a healthy PA timing test. During disconnection the pass condition is detection and safe recovery. Never count a missing output as a successful horn.

### 3. Contain external device failure (A4, R5, R8, R14, R15)

1. Feed two independent simulated devices with phase, group, revision and remaining time. Instrument queue depth and last successful write. Keep only the latest replaceable state. Give commands with side effects a separate retry policy.
1. Block one writer indefinitely, delay acknowledgments, reject a duplicate port assignment, occupy a port before launch and disconnect during the last ten seconds. The healthy output and PA must continue. Silence and abort must remain available.
1. Before claiming hardware support, repeat with System.IO.Ports and a USB serial loopback or paired adapters. Check emitted bytes with a separate receiver. Restore connectivity under a different COM number. Reconfirm identity and send current state without replaying old commands. Remove the adapter during a write and check exit and restart. Disconnect a shared USB hub carrying both PA and serial. Only consider another process if the driver prevents recovery.

**Pass when** a failed writer cannot accumulate unlimited work, delay the PA or block shutdown. Record simulated, loopback and vendor-tested results separately. Vendor compatibility awaits club equipment data and protocol documentation.

### 4. Verify power and recovery (R3, R6, R7, R9, R16)

1. Start on Windows 11 on mains with both system and display wake requests while armed. Test display-off separately. Test short idle timeouts on mains, battery and after unplugging. On Modern Standby battery systems run beyond the configured timeout plus five minutes. Verify actual awake behavior and restoration on disarm.
1. Force sleep across a horn, kill the engine, and restart the PC in separate runs. Persist the last armed run before starting. On recovery, identify the interruption, silence expired cues and require the official to choose an action. A stale armed marker must never produce an automatic start. Test a blocked log and a full disk. Records may be incomplete. Check the operator can identify lost contact and conduct a manual backup drill without software resume.
1. Repeat a 12-hour offline rehearsal on external power, including scoring, reports, reconnects and repeated speech. Log power changes, dropped events, CPU, memory, handles and queue growth. Perform a separate realistic battery trial and record the duration actually achieved.

**Pass when** no supported configuration sleeps from inactivity while armed and no interrupted run restarts silently. If battery protection is unreliable, flag that configuration as unsupported pending mitigation. Do not claim immunity to lid closure, power loss or a forced Windows restart.

### 5. Verify distribution (A5)

Install offline on a clean Windows image with no separately installed .NET 10 runtime and an already trusted test certificate. Launch as a standard user. Check the sign-in callback, writable profile storage, local contest data, audio device selection and both process lifetimes. Test an idle upgrade and uninstall. With a synthetic run armed, investigate update behavior in a controlled environment and document any forced termination risk. A local MSIX result cannot establish Store update or certification behavior.

**Pass when** one install delivers compatible versions, an idle upgrade preserves data and no orphaned process or power request remains after shutdown. If packaging fails, retain the unpackaged comparison and test the same binaries in a conventional installer. Record Store results separately from local packaging tests.

Test package updates both while armed and during a between-group break. Evaluate [Windows update deferral](https://learn.microsoft.com/en-us/uwp/schemas/appxpackage/uapmanifestschema/element-uap17-updatewhileinuse) on Windows 11 24H2 or later. Avoid initiating optional updates during the contest session. Preserve mandatory online compatibility checks. Before production verify the chosen distribution channel, including actual Store behavior for Store releases, runtime patching, .NET build and test steps, third-party notices and localized controls readable outdoors.

### 6. Observe timing without controlling it (LIVE-01–07)

**Prototype boundary.** Expose a read-only snapshot to Flutter over the existing local channel. Include timing session, update sequence, plan revision, current phase, remaining time and known successor. Simulate a slow observer, a hold, a stale reply and a disconnected network. The scheduler never waits on the observer. No hosted changes are needed to pass the local architecture trial.

**Later connected trial.** Exercise the [pilot and public views](../../business-requirements/live-contest-timing.md) against the hosted API. Test delayed delivery, a lost connection spanning a group change, a stale browser tab, a replaced session, a hidden score table and revoked public visibility. Confirm current-only recovery, round versus group estimates and private personalization. A public response must never carry a private roster. Test reminder eligibility with a simulated clock before introducing push delivery.

## Measurement and decision rules

These are **proposed engineering targets**, pending review with directors. Freeze them before collecting acceptance data. Report every failure and rerun the same scenario after a fix. Never average away a missed horn.

| Measure                | Provisional target                                                              | Evidence                                                                                                                                                                              |
| ---------------------- | ------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| All required cues      | Zero missing, extra or clipped signals while the engine and PA remain available | Record every expected waveform for at least 30 short runs per laptop, including 10 baseline, 10 Flutter failures and 10 blocked-writer runs, plus full windows and endurance testing. |
| Physical horn onset    | Within ±50 ms of each planned deadline                                          | Compare the PA line output with an independently timed reference. Report worst early and late error and the 95th percentile absolute error by scenario.                               |
| Dispatch diagnostic    | Investigate 10 ms or more change in dispatch error over a ten-minute window     | Compare closing dispatch error with opening dispatch error. Also retain both absolute errors.                                                                                         |
| Healthy serial output  | Under 100 ms from due time to receipt on a healthy wired test receiver          | Timestamp receipt independently of the sender. This measures transport only.                                                                                                          |
| Physical window length | Proposed ±100 ms for each full window                                           | Compare physical opening to closing against the independent reference. Retain raw measurements without correcting away errors.                                                        |
| Stop and recovery      | No new cue from the stopped run after stop acknowledgment, no automatic restart | Record command time, acknowledgment, audible cutoff and subsequent run ID. Test a provisional 250 ms maximum from PA silence request to cutoff, including buffered audio.             |
| Resource use           | Diagnostic target below 2% average total machine CPU for the armed idle host    | Measure a five-minute quiet period and report load separately during playback. Investigate sustained memory, queue or handle growth.                                                  |
| Endurance              | 12 continuous offline hours on mains                                            | Retain expected versus observed counts and the first failure trace.                                                                                                                   |

**Measurement setup.** Use a two-channel recorder with a suitable line-level feed from the PA path on one channel and reference pulses from an independent calibrated clock on the other. Establish a common start marker before the run, record its offset from the engine's planned epoch and account for acquisition latency and drift. Do not align the recording to the first horn being measured. If reference uncertainty could change a pass into a fail, mark absolute onset inconclusive. A software-only run validates dispatch and ordering only.

Check the PA acoustically at least once per setup. Confirm audibility at pilot positions with an official. The 30 short runs are a screening sample only. Report results separately by machine, mode and fault. Expand automated repetitions when investigating rare failures. Resource and dispatch diagnostics do not replace physical acceptance. Apply serial targets only to configurations claiming that capability.

**Diagnostics.** Export a local report with build, driver and endpoint versions, power state, plan revision, event timing, device faults, dropped logs and operator commands. Omit personal details and credentials.

**Deliverables.** Keep the prototype source, repeatable build and install steps, test fixtures, fault controls, package versions, configuration matrix, timestamped logs, recordings and a short decision record. For each case capture requirement ID, machine, build, fault and injection time, expected outcome, actual outcome, evidence link and verdict. Use pass, fail, inconclusive or deferred. No unrun test counts as passed.

| Decision                    | When to choose it                                                                                                                                                                                                                           |
| --------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Proceed to shadow testing   | Both laptops pass independent operation, all required cue timing, output isolation, interruption recovery and endurance for the declared configurations. A tested install path exists. Document remaining Store and device limitations.     |
| Revise and repeat           | A packaging, power, driver or scheduling failure is reproducible. Isolate one change and rerun the failing case plus both initial tests. Limit claims to verified configurations.                                                           |
| Evaluate a native component | Measurements repeatedly connect missed deadlines to managed runtime pauses after allocation and buffering changes. Compare a small C++ audio or scheduling component against the same recording and fault suite before expanding its scope. |
| Reconsider the host         | Directors require uninterrupted operation through laptop sleep, reboot or power loss. Evaluate an independently powered controller. A Windows service alone cannot meet that requirement.                                                   |

First compare against existing club equipment in shadow mode. Keep prototype horns off the official PA and use an isolated recorder. Record differences over two events where practical. Have a CD unfamiliar with the software demonstrate the backup procedure. Before an official trial, review the evidence and declare supported power, audio and equipment configurations. The CD arranges backup timing and signalling appropriate to the event. Production approval remains separate.

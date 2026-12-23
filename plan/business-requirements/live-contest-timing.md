# Live contest timing for pilots and spectators

Proposed companion to [field timing](field-timing.md). The Windows app controls the field. Pilots and spectators receive read-only updates.

A pilot away from the flight line should be able to see who is flying, how long the current window has left and what comes next. A spectator should see the same field status on the public contest page when the director has enabled publication. The official signals at the field govern flying.

## What a pilot sees

> **Round 4 of 8 · Group B of 3 · Working time**
>
> 04:32 remaining in this group
>
> Next up — Group C
>
> Estimated time left in Round 4 — 20 min 32 sec
>
> Your preparation starts in about 5 min 32 sec

In this example, C is the pilot's group and the last group of the round. After B closes, allow one minute between groups, five minutes of preparation and ten minutes of working time. The round estimate ends at C's closing signal. A later break between rounds belongs to the next schedule interval. Only the pilot sees the personalized line.

## First connected release

| ID      | Outcome                                                                                                                                                                                                                                     | Acceptance example                                                                                                                                                                                              |
| ------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| LIVE-01 | The Windows contest app sends current state to the hosted API when connected and authorized. The local timing engine never waits for publication.                                                                                           | Disable connectivity or close the scoring app. The PA, local clock and external equipment continue on schedule.                                                                                                 |
| LIVE-02 | Pilot and public views use the same confirmed field state. Include round, group, reflight or repeated window when applicable, phase and remaining phase time.                                                                               | Preparation and working time both show 02:00 with distinct labels. A hold freezes the countdown. A stopped run cannot appear to be flying.                                                                      |
| LIVE-03 | Show the estimated time remaining in the whole round separately from the current phase. Include scheduled gaps and remaining windows.                                                                                                       | Adding a reflight revises the estimate. An indefinite hold or unconfirmed restart replaces dependent estimates with “Awaiting director”. A manually advanced group can show “Up next” without a promised start. |
| LIVE-04 | A pilot with an identified current assignment can see their next group and estimated start of preparation.                                                                                                                                  | A reassignment drops the old estimate. When the schedule and available draw disagree, withhold personalized guidance until they match.                                                                          |
| LIVE-05 | Respect the contest's audience settings independently of whether scores are hidden. Public timing requires director authorization and an eligible public contest. Timing never publishes scores, private assignments or the contest itself. | A private contest stays private after sync. Ending public sharing removes public timing. Public viewers see group status without personal reminders.                                                            |
| LIVE-06 | Make interruptions visible. Show the last confirmed update and stop presenting stale countdowns as live.                                                                                                                                    | Disconnect during preparation. After the freshness limit, show “Live timing unavailable” and the last known group. At zero, never invent an opening, closing or next group.                                     |
| LIVE-07 | Restore the latest state after reconnecting.                                                                                                                                                                                                | Lose connectivity during B, reconnect during C. Go directly to C. A late B update cannot overwrite C. When timing ends, clear live countdowns without marking the contest complete.                             |

## Smallest practical approach

Use the existing handoff between the timing engine and Flutter. Flutter relays a small snapshot on significant changes and periodically while active. Start with a ten-second refresh and thirty-second expiry as trial values. Show the director the last successful update. Local-only operation requires no hosted setup.

The snapshot identifies the contest, active timing session, ordered update number, plan revision, round, group, phase, remaining time at observation and any confirmed schedule estimates. Include a frozen value for a hold. Use server-referenced time so viewers can count down locally between updates without a request every second. Account for snapshot age. Do not reset a stale observation's age just because Flutter forwards it again.

Only an authorized publisher for this contest may update the active session. Reject older sequence numbers. Enforce visibility on the server even for cached responses. Keep only the current snapshot for live viewing. Discard obsolete updates and reject replaced sessions. On reconnect, obtain fresh local state before announcing that timing is live. Normal score synchronization and public results publication retain their existing behavior. This follows the [separation of synchronization and publication](../architecture-requirements/offline-usage.md#publishing-results).

For the pilot view and public site, start with periodic reads of that snapshot. Refresh immediately when a viewer returns to the page. Test both views together under delay, loss of connectivity, a stale cached response, changed draw, hold, abort and resumption. No remote clock controls or per-second database history are needed.

## Later feature — preparation reminders

A pilot may opt in to a reminder a chosen number of minutes before their own preparation begins. For example, “Round 4, Group C — your preparation is expected to start in 5 minutes.” The trigger is preparation, not launch. Require a confirmed assignment and a fresh schedule. Recalculate pending reminders when a hold, gap, redraw or reflight changes the estimate. Suppress stale, duplicate or already-past reminders. An already delivered reminder is an estimate and may change. Opening it should show current status.

Defer notification delivery and permissions until the live view is reliable. A phone notification is never an official signal.

## Decisions for the first club trial

- Should timing be visible by default on an already published contest, or only after a separate director action?
- When the next transition needs manual approval, is the next group alone sufficient, or would pilots also benefit from a clearly labeled earliest possible start?
- How long can the last confirmed state remain useful on a field connection? Measure both screens against the PA before fixing the refresh and expiry limits.

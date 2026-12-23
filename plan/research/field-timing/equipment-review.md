# Can your timing equipment work with Soar Score?

We want clubs to keep using equipment they already own. We are planning an offline Windows timing system. We would like to learn which parts your current equipment can handle, which require changes and which should remain under the control of an official.

**For club directors.** Skip the protocol details. Focus on E1, E2, E5 and E7. Please give the make, model and firmware of each timer or display, the cables and adapters you use, where the horns come from and what you do today if the laptop stops. Which device or signal settles a disagreement about when working time ended?

**For equipment designers.** Identify the model and firmware for each reply. For each question, mark **supported**, **supported with limits**, **requires a change**, **unsupported** or **unknown**. Describe the limit or workaround. A link to a public manual or a sample exchange with fictitious data is welcome. Partial answers are useful. No source code or private contest data is needed.

## Who keeps time?

| Mode                    | Soar Score's role                                      | Equipment's role                                                  | Key question                                                                    |
| ----------------------- | ------------------------------------------------------ | ----------------------------------------------------------------- | ------------------------------------------------------------------------------- |
| Following display       | Keeps time and sounds the official signals             | Shows updates received from the laptop                            | If updates stop, does the display freeze, blank, flag a fault or count locally? |
| Independent timer       | Prepares a plan and hands it over before the start     | Keeps time and sounds signals after the operator confirms control | Can the timer finish a group if the laptop is disconnected?                     |
| External clock          | Follows the unit for optional calls and online updates | Owns timing and horns                                             | Can the unit report starts, holds, stops and remaining time?                    |
| Equipment with feedback | Sends commands and checks responses                    | Reports what it received or did                                   | Can we distinguish a received command from an executed command?                 |

Feedback can accompany any timing mode. A one-way display can still be useful. In the first laptop trial, any automatic horn on a following display must be disabled. If that is impossible, tell us whether your unit could instead be the sole signal source. No automatic switch of control is planned when communication fails.

## Walk through one flight group

Imagine round 2, group A, with group B next. A group is a set of pilots flying together. The laptop drives the public address system. The times are examples for discussion. They do not define a required message format or update rate.

| Relative to opening                  | What the operator intends                                                    | What a connected unit might receive                                                               |
| ------------------------------------ | ---------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| Five minutes before                  | Begin preparation. Pilots may not launch.                                    | Group A, preparation, 05:00 remaining                                                             |
| Thirty seconds before                | Hold for an obstruction. Release only on the director's instruction.         | Held at 00:30, then resume from 00:30. The opening moves later by the hold duration.              |
| At the revised opening               | Sound one opening horn.                                                      | Group A, working time, 10:00 remaining                                                            |
| Seven minutes after                  | Call group B if the assignment is confirmed.                                 | Group A still flying, 03:00 remaining                                                             |
| Eight minutes after                  | Sound the two-minute warning.                                                | Working time, 02:00 remaining                                                                     |
| Final ten seconds                    | Count down audibly.                                                          | Working time, 00:10 through 00:01                                                                 |
| Ten minutes after                    | Sound one closing horn. Working time has ended.                              | Group A, ended, 00:00                                                                             |
| Immediately afterward, if configured | Give up to one minute of overflight guidance without extending working time. | Separate advisory phase, 01:00 remaining. Omit this countdown if it would look like working time. |
| Before the next start                | The director authorizes a repeat flight for A instead of advancing to B.     | Round 2, group A, reflight 1, waiting for approval                                                |

A digits-only device may need the announcer to identify the phase. Tell us what an operator would need to do manually. In particular, does receiving zero automatically sound a horn, restart a countdown or advance a group?

## Questions to answer

| ID  | Question                                                                                                                                                                                                                 |
| --- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| E1  | Which modes above apply? What starts the clock, and can a local button override the laptop? How can an official stop it if the laptop fails?                                                                             |
| E2  | Which connector, cable, pinout, signal levels and power supply are required? Please distinguish RS-232 from logic-level serial, USB virtual COM and other interfaces. Which Windows drivers or adapters have you tested? |
| E3  | For serial links, what baud rate, data bits, parity, stop bits and flow control apply? For other links, how does the laptop find and identify the unit?                                                                  |
| E4  | Does the unit accept remaining time, an end time, commands or a whole schedule? Give units, rounding, maximum duration, message boundaries, encoding, error checks and any minimum or maximum update interval.           |
| E5  | Can it distinguish preparation, hold, working time, closed and advisory? Can it represent group letters, round numbers, reflights and repeated windows? What happens to unsupported fields?                              |
| E6  | What response, if any, confirms receipt, readiness, execution or a fault? Can we query the actual phase and remaining time? Can we safely repeat a command if a reply is lost?                                           |
| E7  | What happens if the cable is pulled with three seconds left and reconnected five seconds later? Which signal sounds, what time appears and what should the laptop send first?                                            |
| E8  | What happens after power loss, a device reset or connection to another laptop? Could opening the port reset the unit or trigger an output? Can multiple units share a link?                                              |
| E9  | What delays or clock drift have you measured, under what conditions and at which point in the signal path? Does the unit drive speakers, a relay or a separate amplifier? Can individual sounds be disabled?             |
| E10 | Which protocols are documented for third-party use? Are there licensing, firmware or test-equipment constraints? What would you change about this proposed workflow?                                                     |

**Example reply** — E7, supported with limits. The display blanks after two missed updates. It has no horn. Send current time after reconnecting. No earlier messages are needed.

### Optional follow-up for designers

- Can a contact closure start the clock? Can the unit send timing to the laptop without accepting control? Tell us which automatic sounds can be disabled individually.
- Can a hold increase remaining time or replay a warning? Can you represent next-group preparation during a current window where a discipline allows it?
- If battery powered or wireless, what happens at low charge or out of range? What delays occur when reconnecting or waking the audio output?
- Can firmware updates change the protocol? Is a simulator or loan unit available?

## How we will use replies

Record compatibility by model, firmware, adapter and mode. Distinguish a manufacturer's statement from a bench observation and a field trial. Document unsupported functions and required manual steps. A successful cable connection alone cannot establish that a signal sounded. Validate on actual equipment before claiming support.

[Business requirements](../../business-requirements/field-timing.md) · [Research](findings.md) · [Validation plan](proof-of-concept.md)

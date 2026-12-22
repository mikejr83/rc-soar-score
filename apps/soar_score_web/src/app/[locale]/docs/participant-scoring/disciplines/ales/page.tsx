import type { Metadata } from 'next';
import { Link } from '@/i18n/navigation';

import { Callout, DraftNote } from '@/components/docs/bits';
import { pageMetadata } from '@/lib/page-metadata';

export const metadata: Metadata = pageMetadata(
  'ALES score entry quick reference',
);

/** ALES quick reference (`/docs/participant-scoring/disciplines/ales`).
 *  Source: plan/business-requirements/disciplines/ales.md. */
export default function AlesScoringPage() {
  return (
    <>
      <p className="eyebrow">
        <b>ALES</b> · Quick reference
      </p>
      <h1>ALES score entry</h1>
      <p className="lede">Quickly and easily enter your ALES flight scores.</p>

      <h2>The fields</h2>
      <table>
        <thead>
          <tr>
            <th scope="col">Field</th>
            <th scope="col">What to enter</th>
          </tr>
        </thead>
        <tbody>
          <tr>
            <td>Time flown</td>
            <td>
              From launch to landing. Type digits, not a colon: 942 for 9:42.
              The contest sets the precision &mdash; whole seconds by default.
              The entered time may run past the target time (10 minutes by
              default); each second over the target subtracts the
              points per second, so 602 seconds <em>(enter as 1002)</em>&nbsp;
              scores like 598 seconds&nbsp;
              <em>(which would be the same as a 9:58 flight)</em>.
            </td>
          </tr>
          <tr>
            <td>Landing</td>
            <td>
              Pick from the contest&apos;s landing table. Depending on the
              director it reads as distance from the spot or as points.
            </td>
          </tr>
          <tr>
            <td>Motor restart</td>
            <td>
              The motor ran again after launch. Scores zero. ALES always allows
              restarts to be recorded, so the switch is always shown.
            </td>
          </tr>
          <tr>
            <td>Out of bounds</td>
            <td>Landed more than 75 m from your marker. Scores zero.</td>
          </tr>
          <tr>
            <td>Over-flight of more than one minute</td>
            <td>
              The model was still flying more than a minute past the target
              time. Scores zero. The form wants this switch exactly when the
              time is more than a minute over the target, and refuses it
              otherwise.
            </td>
          </tr>
          <tr>
            <td>Flight penalty</td>
            <td>
              Whole points for an infraction on this flight. Deducted before the
              group score and dropped with the round if the round is dropped.
            </td>
          </tr>
        </tbody>
      </table>
      <p>
        ALES has no launch height, no late landing and no altitude toggles —
        those belong to F5J. Motor restart, out of bounds and over-flight each
        score the flight zero and clear the time and landing; only one can be
        selected at a time. The form will not submit empty: it needs a time and
        a landing, or one of those flags.
      </p>

      <h2>How the score is worked out</h2>
      <ol>
        <li>
          <strong>Flight points</strong> = points per second &times; the seconds
          that count. Under the target it is the time flown; over the target
          each second subtracts the points per second, so 602 s on a 600 s target scores like 598
          s.
        </li>
        <li>
          <strong>Raw score</strong> = flight points + landing bonus &minus;
          flight penalty, never below zero.
        </li>
        <li>
          <strong>Group score</strong> (the default, &quot;Time&quot;): the best
          flight score in the group becomes 1000, the others scale to it, and
          the landing bonus is added afterwards. The director can set
          &quot;Normalized&quot; instead: the raw score is normalized to 1000.
        </li>
        <li>
          If every pilot in the group scores zero, everyone is awarded 0 for the
          round.
        </li>
      </ol>
      <Callout label="Worked example">
        <p>
          Target time 8 minutes, 1 point per second, whole seconds, rounded to
          whole points. A pilot flies 7 minutes and 57 seconds and lands for 30:
          477 raw, the best in the group, so 1000 + 30 = 1030. A competitor
          flies 8 minutes and 3 seconds &mdash; 3 s over the target, subtracting the points per second
          &mdash; and lands for 25: 480 &minus; 3 = 477, tied, so 1000 + 25 =
          1025. A third pilot flies 7 minutes and 50 seconds and lands for 50:
          470 &divide; 477 &times; 1000 = 985.3, plus 50 = 1035.3, rounded to 1035.
        </p>
      </Callout>
      <p>
        Re-flights, drop rules and ties are the director&apos;s side of the
        rules; results pages show them as described in{' '}
        <Link href="/docs/contests-and-scores">
          Finding Contests and Results
        </Link>
        .
      </p>
    </>
  );
}

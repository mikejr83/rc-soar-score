import type { Metadata } from 'next';
import { Link } from '@/i18n/navigation';

import { Callout } from '@/components/docs/bits';
import { pageMetadata } from '@/lib/page-metadata';

export const metadata: Metadata = pageMetadata(
  'Thermal duration score entry quick reference',
);

/** Thermal duration quick reference (`/docs/participant-scoring/disciplines/td`).
 *  Source: plan/business-requirements/disciplines/thermal.md. */
export default function TdScoringPage() {
  return (
    <>
      <p className="eyebrow">
        <b>TD</b> · Quick reference
      </p>
      <h1>Thermal duration score entry</h1>
      <p className="lede">
        The fields on the TD form with the default configuration, and how they
        turn into points.
      </p>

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
              The contest sets the precision &mdash; TD counts to whole seconds
              by default. The entered time may run past the target time (10
              minutes by default); each second over the target subtracts the
              points per second, so 602 seconds scores like 598 seconds; an
              entry of <code>1002</code> produces the 598 seconds score.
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
        TD has no launch height, no motor restart, no late landing and no
        altitude switch. Out of bounds and over-flight are the two zero flags:
        each scores the flight zero and clears the time and landing, and only
        one can be selected at a time. The form will not submit empty: it needs
        a time and a landing, or one of those flags.
      </p>

      <h2>How the score is worked out</h2>
      <ol>
        <li>
          <strong>Flight points</strong> = points per second &times; the seconds
          that count. Under the target it is the time flown; over the target
          each second subtracts the points per second, so a 10 minute and 2
          seconds flight on a 600 seconds target scores like 598 seconds.
        </li>
        <li>
          <strong>Raw score</strong> = flight points + landing bonus &minus;
          flight penalty, never below zero.
        </li>
        <li>
          <strong>Group score</strong> (the default, &quot;Normalized&quot;):
          the best raw score in the group becomes 1000 and the others scale to
          it, rounded to whole points.
        </li>
        <li>
          If every pilot in the group scores zero, everyone is awarded 0 for the
          round.
        </li>
      </ol>
      <Callout label="Worked example">
        <p>
          Target time 10 minutes (600 seconds), 1 point per second, whole
          seconds, rounded to whole points. A pilot flies 9 minutes and 40
          seconds and lands for 40: 620 raw. Another pilot flies 9 minutes and
          55 seconds and lands for 50: 645 raw, the best in the group, so 1000.
          The first pilot scores 620 &divide; 645 &times; 1000 = 961.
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

import type { Metadata } from 'next';
import { Link } from '@/i18n/navigation';

import { Callout } from '@/components/docs/bits';
import { pageMetadata } from '@/lib/page-metadata';

export const metadata: Metadata = pageMetadata(
  'F3J score entry quick reference',
);

/** F3J quick reference (`/docs/participant-scoring/disciplines/f3j`).
 *  Source: plan/business-requirements/disciplines/f3j.md. */
export default function F3jScoringPage() {
  return (
    <>
      <p className="eyebrow">
        <b>F3J</b> · Quick reference
      </p>
      <h1>F3J score entry</h1>
      <p className="lede">
        The fields on the F3J form with the default configuration, and how they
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
              The contest sets the precision &mdash; F3J counts to one decimal
              place by default. It must stay under the working time (10 minutes
              by default).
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
            <td>Late landing</td>
            <td>
              You landed after the working time ended. Tick this: the landing
              bonus is forfeited, the landing field is cleared, and a fixed
              30-point penalty is deducted.
            </td>
          </tr>
          <tr>
            <td>Out of bounds</td>
            <td>Landed more than 75 m from your marker. Scores zero.</td>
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
        F3J has no launch height, no motor restart and no altitude switch. Out
        of bounds is the one zero flag: it scores the flight zero and clears the
        time and landing. The form will not submit empty: it needs a time and a
        landing, or Out of bounds.
      </p>

      <h2>How the score is worked out</h2>
      <ol>
        <li>
          <strong>Flight points</strong> = seconds flown &times; points per
          second (1 by default).
        </li>
        <li>
          <strong>Raw score</strong> = flight points + landing bonus (none
          on a late landing) &minus; the 30-point late penalty &minus; flight
          penalty, never below zero.
        </li>
        <li>
          <strong>Group score</strong>: the best raw score in the group becomes
          1000 and the others scale to it, truncated to one decimal.
        </li>
      </ol>
      <Callout label="Worked example">
        <p>
          Working time 10 minutes (600 seconds), 1 point per second, group score truncated to one
          decimal. A pilot flies 9:30 (570 s) and lands for 45: 615 raw, the
          best in the group, so 1000. Another contestant is still up at the horn: they
          enter <code>956</code> with Late landing ticked — no landing bonus, and the fixed
          30-point late penalty: 596 &minus; 30 = 566 raw. 566 &divide; 615
          &times; 1000 = 920.3.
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

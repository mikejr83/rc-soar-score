import type { Metadata } from 'next';
import { Link } from '@/i18n/navigation';

import { Callout } from '@/components/docs/bits';
import { Figure } from '@/components/docs/figure';
import { pageMetadata } from '@/lib/page-metadata';

export const metadata: Metadata = pageMetadata(
  'F5J score entry quick reference',
);

/** F5J quick reference (`/docs/participant-scoring/disciplines/f5j`).
 *  Source: plan/business-requirements/disciplines/f5j.md. */
export default function F5jScoringPage() {
  return (
    <>
      <p className="eyebrow">
        <b>F5J</b> · Quick reference
      </p>
      <h1>F5J score entry</h1>
      <p className="lede">Quickly and easily enter your F5J flight scores.</p>

      <Figure
        caption="F5J score entry, default configuration"
        alt="The empty F5J score entry form."
        src="docs/participant-scoring/f5j/f5j-entry-default.webp"
      />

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
              The contest sets the precision — whole seconds by default. It must
              stay under the working time (10 minutes by default).
            </td>
          </tr>
          <tr>
            <td>Launch height</td>
            <td>
              The altimeter reading at motor cut, in whole metres. Zero is not
              possible.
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
              You landed after the working time ended but within the one-minute
              overfly. Enter the time your timer recorded — max of 959 for a 10
              minute window — and tick this; the landing bonus is forfeited and
              the landing field is cleared.
            </td>
          </tr>
          <tr>
            <td>Motor restart</td>
            <td>
              You saved yourself a walk or the model. Scores zero. Shown only
              when the contest allows restarts to be recorded.
            </td>
          </tr>
          <tr>
            <td>Out of bounds</td>
            <td>Landed more than 75 m from your marker. Scores zero.</td>
          </tr>
          <tr>
            <td>No altitude recorded</td>
            <td>
              The altimeter failed. Scores zero and disables the other flags; it
              only records why.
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
        The form will not submit empty: it needs a time and a landing (or Late
        landing), or one of the zero flags. If the model was still flying more
        than a minute after the working time ended, the flight is a zero; the
        F5J form has no switch for that case, so tell your director.
      </p>

      <h2>How the score is worked out</h2>
      <ol>
        <li>
          <strong>Flight points</strong> = seconds flown &times; points per
          second (1 by default).
        </li>
        <li>
          <strong>Height penalty</strong> = 0.5 points per metre up to the
          reference height, then 3 points per metre above it (defaults; the
          director can change them).
        </li>
        <li>
          <strong>Raw score</strong> = flight points &minus; height penalty
          &minus; flight penalty + landing bonus (none on a late landing), never
          below zero.
        </li>
        <li>
          <strong>Group score</strong>: the best raw score in the group becomes
          1000 and the others scale to it, rounded to one decimal.
        </li>
      </ol>
      <Callout label="Worked example">
        <p>
          Reference height 200 m. A pilot flies 9:30 (570 s), launched to 13 m
          and lands for 45: 570 &minus; 6.5 + 45 = 608.5 raw. A group-mate
          flies 9:55 to 46 m with a 50 landing: 595 &minus; 23 + 50 = 622,
          the best in the group, so 1000 points; the first pilot scores 608.5
          &divide; 622 &times; 1000 = 978.3.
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

import type { Metadata } from 'next';
import { Link } from '@/i18n/navigation';

import { Figure } from '@/components/docs/figure';
import { pageMetadata } from '@/lib/page-metadata';

export const metadata: Metadata = pageMetadata('Help Me Enter My Score');

/** Participant scoring help (`/docs/participant-scoring`). Sources:
 *  plan/business-requirements/contest-self-scoring.md,
 *  score-review-requests.md, contest-configuration.md,
 *  flight-group-management/reflights.md. */
export default function ParticipantScoringPage() {
  return (
    <>
      <p className="eyebrow">
        <b>Pilot</b> · Guide
      </p>
      <h1>Help Me Enter My Score</h1>
      <p className="lede">
        Land, enter the flight details, check your score. The scoring page is
        built for a phone, one hand and bright sun, and it takes about as long
        as a walk back from the landing spot.
      </p>

      <h2>What self-scoring is for</h2>
      <p>
        Instead of carrying cards to the scoring table, each pilot enters their
        own flight from the invitation link the contest director sent. The page
        shows which group and lane you fly in each round, the scores of your
        group as they come in, and where you stand. When teams are on, a helper
        on your team can enter scores for the team&apos;s pilots, and the team
        page tells them who is up now, who is up next, and who has just flown
        and still owes a score.
      </p>
      <p>
        Each discipline has its own quick reference for the fields on its form
        and how the score is worked out:{' '}
        <Link href="/docs/participant-scoring/disciplines/f5j">F5J</Link>,{' '}
        <Link href="/docs/participant-scoring/disciplines/ales">ALES</Link>,{' '}
        <Link href="/docs/participant-scoring/disciplines/f3j">F3J</Link> and{' '}
        <Link href="/docs/participant-scoring/disciplines/td">
          Thermal duration
        </Link>
        .
      </p>

      <h2>Getting in</h2>
      <ol>
        <li>
          Open the <strong>invitation link</strong> from your email or scan the
          QR code on your score card. The link is yours alone — its code cannot
          be guessed, so nobody can enter scores for you. No account is needed,
          and the link is not used up: you can come back through it at any time.
          If you never received a link, the director has not invited you; ask
          them, and until then an official enters every score.
        </li>
        <li>
          Want your scores to survive a new phone, or sit with your other
          contests? Sign in or create an account from that link. The app asks
          you to confirm the named pilot is you before linking, and the entries
          you made as a guest come along. More in{' '}
          <Link href="/docs/user-accounts">I Need An Account?</Link>.
        </li>
        <li>
          Lost the link? Ask the director to send it again. A link can expire or
          be replaced: if the director issued a new one because yours was shared
          by mistake, the old one stops working at once. Once you are in,{' '}
          <strong>Copy invitation link</strong> on your overview puts your link
          on another device.
        </li>
      </ol>
      <p>
        If your account&apos;s verified email matches a pilot a director typed,
        the contests page offers an <strong>Is this you?</strong> card;
        confirming it links that pilot to your account and the contest appears
        in your list. Confirm once and later contests link automatically. Your{' '}
        <strong>Your details</strong> page controls what directors can find:
        your name, club, country, FAI number, and whether they may see your
        email.
      </p>

      <h2>What the director&apos;s settings change</h2>
      <dl>
        <dt>Scores become official</dt>
        <dd>
          When your submitted score stops being preliminary: at the end of the
          round (the default), at the end of your flight group, or only when the
          director confirms it. The note under your scores says which.
        </dd>
        <dt>Review requests</dt>
        <dd>
          When this feature is enabled, a <strong>Request review</strong> button
          lets you correct a flight you entered incorrectly; see below.
        </dd>
        <dt>Scoring locked</dt>
        <dd>
          The director has stopped entry, usually at the end of the day.
          Retirement and new review requests stop with it.
        </dd>
        <dt>Public updates</dt>
        <dd>
          Decides when scores reach this site: as entered, at round completion
          (the default) or only when the director confirms. Your own group page
          always updates as entries arrive, whatever the setting.
        </dd>
        <dt>Hidden overall results</dt>
        <dd>
          Your placing and the team standings freeze at the round the director
          hid results; group scores keep showing. Hiding ends when it is turned
          off, the contest completes, or 24 hours pass.
        </dd>
      </dl>

      <h2>Entering a flight, step by step</h2>
      <p>
        The example is an F5J contest with the default settings: a 600 second
        working time and one point per second. Your contest&apos;s discipline
        decides which fields the form shows.
      </p>
      <ol>
        <li>
          <strong>Open your overview.</strong> It lists every round with your
          group and lane. The first round without a score shows{' '}
          <strong>Enter</strong>; rounds you have scored show{' '}
          <strong>View Results</strong>. Rounds must be scored in order — the
          server will not take round 3 while round 2 is empty.
          <Figure
            caption="Pilot overview with round 2 ready to enter"
            alt="The pilot overview with round 2 ready to enter."
            src="docs/participant-scoring/pilot-overview-round-2.webp"
          />
        </li>
        <li>
          <strong>Enter the time flown</strong> as digits: type 942 for 9:42.
          The contest sets the precision; F5J by default times whole seconds. A
          time at or past the working time is refused. If you landed after the
          horn but within a minute of it, enter the time your timer recorded,
          subject to the configured maximum, and tick <strong>Late landing</strong>: you keep the
          flight time and the landing bonus is forfeited.
        </li>
        <li>
          <strong>Enter the launch height</strong> in whole metres from your
          altimeter; zero is not valid. Tick{' '}
          <strong>No altitude recorded</strong> only if the device failed; that
          flight scores zero and the other fields are cleared.
        </li>
        <li>
          <strong>Pick the landing.</strong> The list is the contest&apos;s own
          landing table, so you choose the distance or the points exactly as the
          director set them up; a long table becomes a search box. A late
          landing has no landing bonus and the field is cleared and disabled.
          <Figure
            caption="F5J score entry with the landing sheet open"
            alt="The F5J score entry form with the landing sheet open."
            src="docs/participant-scoring/score-entry-landing-sheet.webp"
          />
        </li>
        <li>
          <strong>Zero-score cases.</strong> <strong>Motor restart</strong>,{' '}
          <strong>Out of bounds</strong> (more than 75 m from your marker) and{' '}
          <strong>No altitude recorded</strong> each score the flight zero and
          clear time, height and landing; the form says{' '}
          <strong>Zero for the flight</strong> with the reason before you
          submit, and only one can be selected at a time. A{' '}
          <strong>Flight penalty</strong> in points can be added for an
          infraction such as flying outside your group; it is dropped if the
          round is dropped. ALES and Thermal Duration contests also have an{' '}
          <strong>Over-flight of more than one minute</strong> case.
        </li>
        <li>
          <strong>Submit.</strong> The form becomes read-only, and the submitted
          score shows what was entered, the score it earned, and who entered it
          and when. <strong>See group results</strong> opens your group&apos;s
          scores for the round as other pilots enter theirs.
          <Figure
            caption="A submitted flight: the read-only form, the submitted score with who entered it, and See group results"
            alt="A submitted flight shown read-only."
            src="docs/participant-scoring/submitted-group-table.webp"
          />
        </li>
      </ol>
      <p>
        Only the first accepted entry for a flight counts. If a helper and the
        pilot both enter the same flight with different numbers, the second
        person sees the accepted score and can request a review.
      </p>
      <p>
        For what each F5J field means and how the score is worked out, see the{' '}
        <Link href="/docs/participant-scoring/disciplines/f5j">
          F5J quick reference
        </Link>
        .
      </p>

      <h2>When your score becomes official</h2>
      <p>
        A submitted score is preliminary: it reads <strong>Score: …</strong> and
        can still change. When the contest&apos;s rule is met it becomes{' '}
        <strong>Official score: …</strong> and you do nothing — at the end of
        the round when every required score is in (the default), at the end of
        your flight group, or only when the director confirms it. The note under
        your scores says which rule this contest uses.
      </p>
      <p>
        A score with an open review request is held: it stays as entered until
        the director decides. If the director applies a cumulative penalty you
        will see it under the score as <strong>Penalty so far</strong>; you
        cannot change it.
      </p>

      <h2>Your group and the standings</h2>
      <p>
        <strong>See group results</strong> shows your group&apos;s table for the
        round as entries arrive, with a marker for any pilot whose review is
        pending and a chip for each zero-score flight. The results page adds the
        individual and team standings, reloads when you tap{' '}
        <strong>Refresh</strong>, and links to the contest on this site once it
        is published. Viewing an earlier round says so and offers the latest.
        For reading published results, see{' '}
        <Link href="/docs/contests-and-scores">
          Finding Contests and Results
        </Link>
        .
      </p>

      <h2>If you are granted a re-flight</h2>
      <p>
        When the director grants you a re-flight, your overview shows a{' '}
        <strong>Re-Flight granted</strong> card: the group you will fly it in,
        or a note that the group is still being arranged. Enter its score the
        way you would for any round; the flight is marked{' '}
        <strong>Re-Flight</strong> so you can tell them apart. Your original
        flight gets a <strong>Re-Flight granted</strong> chip and no score is
        expected for it.
      </p>
      <p>
        In the results, a <strong>†</strong> marks a round whose score came from
        a re-flight you claimed, and a <strong>‡</strong> marks one the
        re-flight improved. The flight your round score does not use is struck
        through and marked &quot;This flight does not count.&quot;
      </p>

      <h2>Requesting a score review</h2>
      <p>
        Typed 8:42 instead of 9:42? If the director has enabled review requests,
        open the flight and choose <strong>Request review</strong>. It is there
        while the score is submitted — preliminary or official — scoring is
        open, no other request is open, and the director has not already decided
        the score. A locked score can still be requested: the director can
        unlock it to approve it.
      </p>
      <ol>
        <li>The form reopens filled with the score as entered.</li>
        <li>
          Change the values that were wrong; <strong>Send</strong> enables once
          something differs.
        </li>
        <li>
          Add a note explaining why if you like — it is optional — then send.
        </li>
        <li>
          The flight shows the values you asked for, a <strong>Changed</strong>{' '}
          marker beside each one you altered, and a &quot;Review requested&quot;
          note. Your group table keeps the original score, and the score is held
          from becoming official until the director decides.
        </li>
        <li>
          The director approves (your new values become the official score and
          the results recalculate), rejects (the original stands, with their
          message if they left one), or settles it another way and closes the
          request. Only one request can be open per flight, and a helper can
          request on the pilot&apos;s behalf.
        </li>
      </ol>
      <p>
        If the request cannot reach the server it waits on the page and sends
        again when the connection is back, or tap <strong>Try again now</strong>
        .
      </p>

      <h2>When the signal drops</h2>
      <p>
        Entries are drafted on your phone as you type, so closing the form and
        coming back keeps what you entered. If <strong>Submit</strong> cannot
        reach the server the score is not lost: the page says{' '}
        <strong>Not sent yet</strong>, keeps it on your phone, and sends it
        again when the connection is back — or tap{' '}
        <strong>Try again now</strong>. Review requests are not kept on your phone: they retry only while the page stays open, and closing or refreshing while offline loses an unsent request.
      </p>
      <p>
        If the app says your session has ended — it expired, or the director
        replaced your link — open your invitation link again; your draft is
        still there.
      </p>

      <h2>Retiring from the contest</h2>
      <p>
        If you have to leave early, use <strong>Retire pilot</strong> on your
        overview. The confirmation tells you the round your retirement starts
        at: the round after your last entered score, or round 1 if you have
        none. Your scores up to the round before stay and count; from the
        retirement round on, no score is expected, each counts as 0, and entry
        locks. Nobody chases you for missing scores, the director sees that your
        scores are not simply late, and you can still read your results. The
        director can reinstate you if plans change. You cannot retire when
        scoring is closed, before the first draw, or when every round already
        has an entry.
      </p>

      <h2>If something looks wrong</h2>
      <dl>
        <dt>&quot;This flight already has a score.&quot;</dt>
        <dd>
          You or a helper entered it first; the stored score stands. If it is
          wrong, request a review or tell the director.
        </dd>
        <dt>&quot;Score the earlier round first.&quot;</dt>
        <dd>Rounds must be scored in order.</dd>
        <dt>&quot;Scoring is closed for this flight.&quot;</dt>
        <dd>The contest is locked or completed. Ask your contest director.</dd>
        <dt>&quot;The draw changed.&quot;</dt>
        <dd>Go back to your rounds and open the round again.</dd>
        <dt>&quot;The link may have expired or been replaced.&quot;</dt>
        <dd>Ask your contest director to send your link again.</dd>
      </dl>
    </>
  );
}

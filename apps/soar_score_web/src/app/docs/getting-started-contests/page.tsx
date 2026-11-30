import Link from 'next/link';
import type { Metadata } from 'next';

import { Callout, DraftNote, FigurePlaceholder } from '@/components/docs/bits';
import { Figure } from '@/components/docs/figure';
import { contestAppUrl, downloadUrl } from '@/lib/site';
import { pageMetadata } from '@/lib/page-metadata';

export const metadata: Metadata = pageMetadata(
  'Contest Director Getting Started',
);

/** Contest Director Getting Started (`/docs/getting-started-contests`).
 *  Sources: plan/ui/contest-administration new-contest-wizard.md,
 *  main-page.md, participant-data.md; plan/business-requirements
 *  contest-configuration.md; plan/architecture-requirements
 *  matrix-draw.md, offline-usage.md, contest-publishing.md;
 *  docs/install-alpha.md. */
export default function GettingStartedContestsPage() {
  return (
    <>
      <p className="eyebrow">
        <b>Director</b> · Guide
      </p>
      <h1>Contest Director Getting Started</h1>
      <p className="lede">
        Creating a contest is performed through a wizard. This is a guided
        process that takes it from its name and dates to an almost-ready-to-run
        state. Every change auto-saves as a draft on your account, so leaving
        the wizard and coming back keeps your work. The contest is created
        unpublished and becomes usable once the matrix is drawn.
      </p>

      <h2>The main page</h2>
      <p>
        Sign in to the <a href={contestAppUrl}>contest administration app</a>.
        The Contests page lists your contests beside a detail pane. On an empty
        page <strong>Create contest</strong> is the page action; once you have
        contests it is the rail button. The import buttons bring in an existing
        contest from a file.
      </p>
      
      <FigurePlaceholder caption="Contests main page, empty state (main-page.png)" />

      <h2>1. Details &amp; copy source</h2>
      <p>
        Give the contest a name and say where it is held: the start and end
        dates (picking the start date suggests the end), the city, region and
        country, and the time zone, which defaults from the country.
      </p>
      <p>
        Optionally start from an earlier contest — your own, or a published one
        when you are online — in one of four copy modes: don&apos;t copy, copy
        the configuration only, copy the configuration and all pilots, or copy
        the configuration and selected pilots, for example for a fly-off.
      </p>
      <Figure
        src="docs/getting-started-contests/new-contest-wizard-step-1.png"
        alt="New contest wizard step 1"
        caption="Wizard step 1, details and copy source"
      />
      <Figure
        src="docs/getting-started-contests/new-contest-wizard-step-1-completed.png"
        alt="New contest wizard step 1"
        caption="Wizard step 1, details and copy source"
      />
      <Figure
        src="docs/getting-started-contests/new-contest-wizard-step-1-errors.png"
        alt="New contest wizard step 1"
        caption="Wizard step 1, details and copy source"
      />

      <h2>2. Discipline</h2>
      <p>
        Choose one of ALES, F3J, F5J or Thermal Duration (F3B, F3K and F3L are
        listed as not supported yet). The discipline sets the default task,
        working time, landing bonus and scoring rules. Taking F5J as the
        example: a 600 second working time, one point per second, normalised
        group scores rounded to one decimal, and the launch-height penalty.
      </p>
      <p>
        These are starting defaults; you can override them on the contest
        configuration page. Changing the discipline later warns you that the
        scoring settings are reset.
      </p>
      <FigurePlaceholder caption="Wizard step 2, discipline (step-2-discipline.png)" />

      <h2>3. Participant options</h2>
      <p>
        Turn on only what this contest needs. Each option adds columns to the
        Participants step.
      </p>
      <ul>
        <li>
          <strong>Teams.</strong> Group pilots into teams for a team score, and
          set how many pilots are counted per team. Team protection becomes
          available in Draw options.
        </li>
        <li>
          <strong>Contest pilot numbers.</strong> Numbers are assigned at the
          first draw; anything shown before that is provisional.
        </li>
        <li>
          <strong>Classes.</strong> Score pilots in classes such as Open or
          Sportsman.
        </li>
        <li>
          <strong>Contest roles.</strong> Include non-flying people such as
          timers and the CD. Non-flying roles get no score rows.
        </li>
        <li>
          <strong>Pilot models.</strong> Record the models each pilot flies.
        </li>
      </ul>
      <FigurePlaceholder caption="Wizard step 3, participant options (step-3-participant-options.png)" />

      <h2>4. Participants</h2>
      <p>
        Online, search your own pilot directory by name or email, or add someone
        through the participant editor. Rows edit inline, or select several and
        edit them in bulk. The <strong>Needs fixing</strong> filter and the step
        summary point at what blocks you from continuing, and the contest needs
        at least one scoring pilot.
      </p>
      <FigurePlaceholder caption="Wizard step 4, participants (step-4-participants.png)" />

      <h2>5. Scoring &amp; publication</h2>
      <p>
        Review the discipline&apos;s defaults, each row tagged as the default or
        changed from it, with a reset to get it back: the group score mode,
        rounding and precision, and the dropped rounds.
      </p>
      <p>
        Then the choices that affect what pilots see: whether they may enter
        their own scores, whether they may request a score review, when the
        public site updates, and when scores become official. The contest is
        created unpublished.
      </p>
      <FigurePlaceholder caption="Wizard step 5, scoring and publication (step-5-scoring-publication.png)" />

      <h2>6. Draw options</h2>
      <p>
        Choose a man-on-man or a seeded draw — mutually exclusive with team
        protection — and the groups per round, with a live pilots-per-group
        calculation and a minimum of two scoring pilots per group. Set the
        preliminary rounds (more can be added later), the lane mode, team
        protection, and back-to-back flying. The matrix itself is drawn after
        the contest is created.
      </p>
      <FigurePlaceholder caption="Wizard step 6, draw options (step-6-draw-options.png)" />

      <h2>7. Summary &amp; create</h2>
      <p>
        Review every section. Edit links jump back to the step, and problems
        link to what needs fixing. <strong>Create contest</strong> discards the
        draft and opens the contest&apos;s configuration page.
      </p>
      <FigurePlaceholder caption="Wizard step 7, summary and create (step-7-summary-create.png)" />

      <h2>The Windows application</h2>
      <p>
        Many flying fields have no usable signal. The Windows application is the
        same contest app running on your laptop with its own copy of the data,
        so every step above works with no connection at all.
      </p>
      <FigurePlaceholder caption="Windows application install (windows-install.png)" />

      <h3>Install</h3>
      <ol>
        <li>
          Download the latest zip from the{' '}
          <a href={downloadUrl}>releases page</a>. It is a zip, not an
          installer, and it is not signed yet.
        </li>
        <li>Unzip it anywhere except Program Files and run the application.</li>
        <li>
          If Windows SmartScreen warns you, choose <strong>More info</strong>,
          then <strong>Run anyway</strong>.
        </li>
        <li>
          Choose <strong>Continue offline</strong> on the first screen, or sign
          in if you have an account and a connection.
        </li>
      </ol>
      <p>
        Contests live in your Windows user profile, not next to the program, so
        replacing the unzipped folder with a newer build keeps them. Back up by
        copying that folder while the app is closed.
      </p>

      <h3>What is different offline</h3>
      <ul>
        <li>
          <strong>Local first.</strong> Every change is saved on the laptop
          immediately. With a connection the app synchronises to your account
          for backup; without one it queues the changes and sends them next time
          it connects.
        </li>
        <li>
          <strong>Pilot self-scoring needs the internet.</strong> Pilots enter
          scores through the online service, so a fully offline contest is
          scored by the director or an official on the Scoring page.
        </li>
        <li>
          <strong>Publishing needs a connection,</strong> but not an account. A
          director without an account confirms an email address with a code and
          can then publish. Publish from the field when you get a bar of signal,
          or from home afterwards.
        </li>
        <li>
          <strong>Sync page.</strong> A contest&apos;s Sync page lists pending
          changes and any conflicts to decide, and shows the app version.
        </li>
      </ul>
      <Callout label="Coming">
        <p>
          External timer integration (driving the field timer from the app) is
          planned but not built.
        </p>
      </Callout>

      <Callout label="Coming soon">
        <p>
          <Link href="/docs/advanced-contest-configuration">
            <strong>Advanced contest configuration</strong>
          </Link>{' '}
          is the next read: drawing the matrix, scoring, and publishing.
        </p>
      </Callout>
    </>
  );
}

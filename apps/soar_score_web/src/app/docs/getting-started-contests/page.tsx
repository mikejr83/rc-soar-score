import Link from 'next/link';
import type { Metadata } from 'next';

import { Callout } from '@/components/docs/bits';
import { Figure } from '@/components/docs/figure';
import { Figures } from '@/components/docs/figures';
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

      <Figure
        caption="Contests main page"
        alt="The contests list from the landing page."
        src="docs/getting-started-contests/main-page-contests.webp"
      />

      <h2>1. Details &amp; copy source</h2>
      <p>
        Give the contest a name and say where it is held. The venue is important
        as it lets pilots know where the contest takes place. Next, set the
        start and end dates (picking the start date suggests the end). For
        single day contests, set the start and end date the same. Provide the
        city, region and country next. These values are optional, but will help
        spectators find your contest on the public site. Finally, provide the
        time zone, which defaults from the country. This ensures that all
        contest times are correctly interpreted according to the local time.
      </p>
      <p>
        Optionally start from an earlier contest — your own, or a published one
        when you are online — in one of four copy modes: don&apos;t copy, copy
        the configuration only, copy the configuration and all pilots, or copy
        the configuration and selected pilots, for example for a fly-off.
      </p>
      <Figures
        caption="Wizard step 1 &mdash; Contest details and copy source"
        figures={[
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-1.webp',
            alt: 'Empty Details and copy source wizard page.',
            caption: 'Details and copy source.',
          },
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-1-completed.webp',
            alt: 'Completed Details and copy source wizard page.',
            caption: 'Details and copy source - Completed',
          },
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-1-errors.webp',
            alt: 'Details and copy source wizard page with validation errors.',
            caption: 'Details and copy source - Required fields',
          },
        ]}
      />

      <h2>2. Discipline</h2>
      <p>
        Choose one of ALES, F3J, F5J or Thermal Duration. The discipline sets
        the default task, working time, landing bonus and scoring rules. Taking
        F5J as the example: a 600 second working time, one point per second,
        normalised group scores rounded to one decimal, and the launch-height
        penalty.
      </p>
      <p>
        These are starting defaults; you can override them on the contest
        configuration page. Changing the discipline later warns you that the
        scoring settings are reset.
      </p>
      <p>
        <em>
          The current version of the contest software only supports F5J at this
          time.
        </em>
      </p>
      <Figure
        caption="Step 2, select the contest discipline"
        alt="The contest discipline selection page."
        src="docs/getting-started-contests/new-contest-wizard-step-2.webp"
      />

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
          <strong>Contest roles.</strong> Contest directors may include
          non-flying people such as helpers, timers, and officials. Non-flying
          roles are not included in scoring or reports.
        </li>
        <li>
          <strong>Pilot models.</strong> Record the models each pilot flies.
        </li>
      </ul>
      <Figures
        caption="Wizard step 3 &mdash; Participant options"
        figures={[
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-3.webp',
            alt: 'Participant options page.',
            caption:
              'The Participant options page shows additional options to enable for the contest participants.',
          },
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-3-teams.webp',
            alt: 'Teams option enabled in Participant options wizard page.',
            caption:
              'The Teams option is enabled, showing additional fields for team configuration.',
          },
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-3-numbers.webp',
            alt: 'Contest pilot numbers option enabled in Participant options wizard page.',
            caption:
              'The Contest pilot numbers option is enabled. These are display only numbers that will show next to pilots in the software and reports.',
          },
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-3-other.webp',
            alt: 'Additional options in Participant options wizard page.',
            caption:
              'The additional options are tracking pilot classes, enabling roles for non-flying participants, and recording pilot models.',
          },
        ]}
      />

      <h2>4. Participants</h2>
      <p>
        Use a pilot&lsquo;s email, name, national ID (AMA number), or FAI ID to
        search your pilot directory. When offline the application will
        search pilots entered by you. When connected to the Internet, it will
        search the online directory.{' '}
        <em>
          All pilots might not be searchable by email. When pilots create an
          account they may opt out of sharing this information.
        </em>
      </p>
      <p>
        The selections made on the <strong>Participant options</strong> page
        will affect how participants are configured and displayed in the
        contest.
      </p>
      <ul>
        <li>
          <strong>Roles:</strong> Participants will default to the
          &quot;Pilot&quot; role. You can change them to a non-flying role if
          needed.
        </li>
        <li>
          <strong>Classes:</strong> Assign participants to a class if this
          option is enabled. This is required before continuing to the next
          step.
        </li>
        <li>
          <strong>Teams:</strong> You may assign participants to a team if
            desired. Not all participants need to be assigned to a team. This
            would be applicable to officials and timers.
        </li>
      </ul>
      <p>
        Classes and teams are assigned by typing or selecting a value. On the
        first time entering a class or team it will be created and available for
        future selection (only for this contest). When you select the role or
        team box for another pilot a dropdown will appear with a list of
        previously entered values. Continue typing to filter the list or to
        enter a new value. Select the create option to add it to the list.
      </p>
      <Figures
        caption="Wizard step 4 &mdash; Participants"
        figures={[
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-4.webp',
            alt: 'Participants page.',
            caption:
              'The Participants page shows the list of contest participants and allows adding or editing them.',
          },
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-4-errors.webp',
            alt: 'Errors shown in Participants wizard page.',
            caption:
              'Errors are shown for participants that need attention before proceeding.',
          },
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-4-completed.webp',
            alt: 'Completed Participants wizard page.',
            caption:
              'The Participants page, completed and ready to continue to the next step.',
          },
        ]}
      />

      <h2>5. Scoring &amp; publication</h2>
      <p>
        The scoring and publication step allows you to configure how scores are
        calculated and displayed, as well as when they become official. Settings
        on this page are guided by the selected discipline. An icon will
        indicate a value that was changed from a default. In addition, the
        default value is displayed if you wish to revert your change.
      </p>
      <p>
        RC Soar Score calculates scores from the raw values entered by you or
        the participants. Changing the scoring settings only affects how the
        final round score is calculated and displayed.
      </p>
      <p>
        Then the choices that affect what pilots see: whether they may enter
        their own scores, whether they may request a score review, when the
        public site updates, and when scores become official. The contest is
        created unpublished.
      </p>

      <Figures
        caption="Wizard step 5 &mdash; Scoring &amp; publication"
        figures={[
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-5.webp',
            alt: 'Scoring & publication page.',
            caption:
              'The Scoring & publication page allows configuring how scores are calculated and displayed, as well as when they become official.',
          },
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-5-changes.webp',
            alt: 'Changes to discipline defaults.',
            caption:
              'Modifications to scoring settings that differ from the discipline defaults are noted with an icon and the default value is displayed for reference.',
          },
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-5-publication.webp',
            alt: 'The publication settings.',
            caption:
              'Publication settings enable you to configure when scores are considered official and results are published for spectators.',
          },
        ]}
      />
      <p>
        <em>
          The discipline defaults come from either the FAI rules or the
          AMA&apos;s rules. Future versions of the software will enable creating
          custom discipline defaults.
        </em>
      </p>
      <p>
        <em>
          Score-review requests enable pilots to request a review of a score
          they believe is incorrect. This feature is not yet fully implemented.
        </em>
      </p>

      <h2>6. Draw options</h2>
      <p>
        The last page of settings covers the draw options for the contest. The
        matrix isn&apos;t drawn and created yet. These settings determine how
        the draw will be structured once it is generated.
      </p>
      <p>
        Choose a man-on-man or a seeded draw — mutually exclusive with team
        protection — and the groups per round. Changing the number of groups
        updates the pilots-per-group calculation and shows you a real-time
        preview. A minimum of two scoring pilots per group is required. The
        number of preliminary rounds is also specified here. More can be added
        later.
      </p>
      <p>
        The contest may also be configured to provide lane assignments for
        pilots. This can be enabled by selecting the &quot;Random&quot; option.
        Team protection may be enabled if teams are used <strong>and</strong>{' '}
        seeded man-on-man <strong>is not</strong> selected. Back-to-back flying,
        where a pilot flies in the last group of one round and the first group
        of the next, can be disabled here.
      </p>
      <Figures
        caption="Wizard step 6 &mdash; Draw options"
        figures={[
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-6.webp',
            alt: 'Draw options page.',
            caption:
              'The Draw options page allows configuring how the contest draw will be structured once it is generated.',
          },
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-6-team-protection.webp',
            alt: 'Team protection settings.',
            caption:
              'Team protection settings allow you to configure how teams are protected in the draw, ensuring that team members are not placed in the same group when applicable.',
          },
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-6-seeded.webp',
            alt: 'Seeded man-on-man draw settings.',
            caption:
              'Seeded man-on-man draw settings use a number of preliminary rounds, specified here to set up the seeding for the contest draw.',
          },
        ]}
      />

      <h2>7. Summary &amp; create</h2>
      <p>
        The last page enables you to review your contest configuration. Clicking
        the &quot;Edit&quot; links jump back to that specific step to edit it.
        If any errors are present, they are highlighted, and problems link to
        what needs fixing.
      </p>
      <p>
        Once you are satisfied with the configuration, click{' '}
        <strong>Create contest</strong> to finalize and open the contest&apos;s
        configuration page.
      </p>
      <Figure
        caption="Step 7, summary and create"
        alt="The summary and create page."
        src="docs/getting-started-contests/new-contest-wizard-step-7.webp"
      />

      <h2>The Windows application</h2>
      <p>
        RC soaring contests often take place at flying fields with no or poor
        Internet connectivity. The Windows application is the same contest app
        running on your laptop with its own copy of the data. Every step above
        works exactly the same with no connection at all.
      </p>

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
        Contests are saved to a database in your Windows user profile, not next
        to the program, so replacing the unzipped folder with a newer build
        keeps them. Back up by copying that folder while the app is closed.
      </p>

      <h3>Offline contest workflow</h3>
      <p>
        You can use this workflow when there is no reliable internet connection
        at the flying field. Another option is to use a cellular hotspot to
        provide temporary connectivity.
      </p>
      <ol>
        <li>
          Create a contest either online or offline as described above. Make
          sure this syncs to the server.
        </li>
        <li>Finish configuring the contest and create your matrix.</li>
        <li>Print the required reports and pilot score cards.</li>
        <li>Open scoring and send self-scoring invitations to pilots.</li>
        <li>Head to the field and conduct the contest as planned.</li>
        <li>
          After the contest, sync any remaining changes to the server when a
          connection is available.
        </li>
      </ol>
      <p>
        <em>
          Mike here, I generally set up everything and get synced at the field
          on my cell phone&apos;s hotspot. After the invitations are sent and
          the scoring is open, I&apos;ll turn my hotspot off and let the contest
          run. When it comes time to sync, I&apos;ll re-enable the hotspot and
          have the app sync its data so I can present the results.
        </em>
      </p>

      <h3>What is different offline</h3>
      <ul>
        <li>
          <strong>Local first.</strong> Every change is saved on the laptop
          immediately. When a connection becomes available, the app synchronises
          to your account for backup; without one it queues the changes and
          sends them next time it connects.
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
          changes and any conflicts to decide.
        </li>
      </ul>

      <Callout label="Coming soon">
        <p>
            <Link href="/docs/advanced-configuration">
            <strong>Advanced contest configuration</strong>
          </Link>{' '}
          is the next read: drawing the matrix, scoring, and publishing.
        </p>
      </Callout>
    </>
  );
}

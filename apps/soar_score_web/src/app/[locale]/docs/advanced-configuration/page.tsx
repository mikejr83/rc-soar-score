import { Link } from '@/i18n/navigation';
import { pageMetadata } from '@/lib/page-metadata';
import { Metadata } from 'next/dist/lib/metadata/types/metadata-interface';

import { Callout } from '@/components/docs/bits';
import { Figure } from '@/components/docs/figure';
import { Figures } from '@/components/docs/figures';

export const metadata: Metadata = pageMetadata(
  'Advanced Contest Configuration',
  'Reference documentation on how to perform advanced contest configuration.'
);

export default function AdvancedConfigurationPage() {
  return (
    <>
      <p className="eyebrow">
        <b>Director</b> · Reference
      </p>
      <h1>Advanced Contest Configuration</h1>
      <p className="lede">
        The &quot;New Contest Wizard&quot; will help you configure the basics of
        your contest. After it completes you can draw the flight matrix and
        start the contest without any other configuration. The contest
        configuration page enables you to fine-tune a large amount of additional
        settings. On this page you can change discipline-specific options,
        scoring rules, participant configurations, and more.
      </p>

      <h2>The page</h2>
      <p>
        The contest configuration page is broken into 10 sections. A matrix
        readiness widget tracks the status of the flight matrix and will
        indicate if any of your configuration changes will invalidate it or
        prevent it from being drawn.
      </p>

      <Figure
        caption="Advanced configuration page"
        alt="The advanced configuration page."
        src="docs/advanced-configuration/main-page.webp"
      />

      <p>
        Changes are indicated in the interface. The sections that have been
        modified will display an icon or highlight to draw your attention. Some
        of these changes are display only and do not affect scores, the flight
        matrix, or other contest operations. Some changes will have an impact on
        the contest and need to be carefully reviewed. These are marked to show
        what is affected and an indication of its consequence is noted
        accordingly.
      </p>

      <p>
        The editor will help you undo any changes you make on this page. You can
        click the undo button at a specific field to revert it to its previous
        value. If you want to undo all changes, you can use the &quot;Discard
        changes&quot; button at the top of the page.
      </p>

      <Figure
        caption="Changes are highlighted on the page"
        alt="Changes are highlighted on the page."
        src="docs/advanced-configuration/main-page-with-changes.webp"
      />

      <h2>Configuration Sections</h2>
      <p>
        Each section of the contest configuration page focuses on a specific
        aspect of the contest setup. These sections include general settings,
        discipline options, scoring rules, participant management, flight matrix
        controls, and more. By organizing the configuration into sections, it
        becomes easier to navigate and manage the various aspects of the
        contest.
      </p>

      <h3>Details</h3>
      <p>
        The details section allows you to configure the fundamental information
        about the contest, such as its name, location, dates, and other general
        settings. This section ensures that the basic contest information is
        accurately captured and displayed throughout the system.
      </p>
      <p>
        Changes to this section do not affect the flight matrix or scoring
        rules. This will affect only the general contest information displayed
        throughout the system <strong>and</strong> how it is presented in public
        results. Spectators searching for the contest will have their queries
        matched against the updated contest information.
      </p>

      <h3>Discipline</h3>
      <p>
        The discipline section enables you to configure the specific rules and
        settings related to the contest discipline. This includes the
        round&apos;s target time, points allocation, and other
        discipline-specific parameters. The &quot;New Contest Wizard&quot; set
        these based on the typical configuration for the chosen discipline, but
        if you have &quot;house rules&quot; that differ from the typical
        configuration, you can adjust them here.
      </p>
      <p>
        The contest&apos;s base discipline is set during the initial contest
        creation. It cannot be modified once the contest is created. If
        you&apos;ve made a mistake in doing this, you will need to create a new
        contest with the correct base discipline. Use the contest copy
        functionality in the &quot;New Contest Wizard&quot; to create a new
        contest based on an existing one.
      </p>
      <p>
        The following figures show an example F5J contest being configured for a
        special electric 2M F5J event. These settings do not affect the flight
        matrix, as it is shown in the UI. These changes may cause the scores to
        be recalculated if they are changed mid-contest.
      </p>

      <Figures
        caption="Advanced discipline configuration"
        figures={[
          {
            src: 'docs/advanced-configuration/discipline-f5j.webp',
            alt: 'An example of the advanced discipline configuration of a F5J contest.',
            caption: 'Advanced discipline configuration for a F5J contest',
          },
          {
            src: 'docs/advanced-configuration/discipline-f5j-working-time.webp',
            alt: 'The working time or target time can be adjusted as needed.',
            caption:
              "The discipline's working time and points per second are adjustable",
          },
          {
            src: 'docs/advanced-configuration/discipline-f5j-launch-height.webp',
            alt: 'Changes to the launch height reference altitude.',
            caption:
              'The F5J reference launch height can be adjusted as needed',
          },
        ]}
      />
      <p>
        <em>
          Each modified setting in this section carries a &quot;House rule&quot;
          designation, indicating that it deviates from the typical
          configuration for the chosen discipline. Future versions will enable
          you to save this as a custom discipline.
        </em>
      </p>

      <h3>Landing table</h3>
      <p>
        What goes up must eventually come down. The landing table gives you the
        ability to configure how landing scores are calculated based on the
        landing parameters for your discipline. The default selection here is
        based on the standard rules for the chosen discipline.
      </p>
      <p>
        RC Soar Score has been configured by default to enter scores based on
        the points awarded to the pilot for their landing performance. An
        alternative approach to scoring landings is to indicate the distance
        from the target landing point. This does not change the points awarded,
        but presents the selection in a different format for the user. To make
        this change you may select the desired landing table here.
      </p>
      <Figures
        caption="Landing table viewing and selection"
        figures={[
          {
            src: 'docs/advanced-configuration/landing-table-f5j.webp',
            alt: "This shows the landing table's values expanded for the default F5J configuration.",
            caption: 'Landing table for the default F5J configuration',
          },
          {
            src: 'docs/advanced-configuration/landing-table-select-table.webp',
            alt: 'Selecting a different landing table for the F5J discipline.',
            caption:
              'You can select a different landing table for the F5J discipline',
          },
          {
            src: 'docs/advanced-configuration/landing-table-f5j-distance.webp',
            alt: 'Displaying the landing table in distance format for F5J.',
            caption:
              'The landing table can be viewed in distance format for F5J',
          },
        ]}
      />

      <h3>Scoring</h3>
      <p>
        The scoring section provides you with the ability to configure how
        group, round, and final scores are displayed and totaled. Different
        disciplines will set defaults in this section. They may be changed as
        you see fit.
      </p>
      <p>
        Group scores are typically normalized across all pilots flying in the
        same group. This can be disabled by selecting &quot;Raw&quot;. The
        &quot;Normalized&quot; option will use the total raw score awarded to
        the pilot as the basis for calculating the normalized group score. Using
        the &quot;Time&quot; option will normalize the group score based only on
        the time component of the pilot&apos;s performance.
      </p>
      <p>
        The rounding and truncating of scores can produce different outcomes in
        very tight contests. The disciplines included in RC Soar Score have been
        configured per official rules regarding this aspect of scoring.
      </p>
      <p>
        Some soaring disciplines allow for the discarding of a pilot&apos;s
        lowest score in the calculation of their final score. This can be
        configured in the scoring section as well. You may decide for no
        discards, one discard, or at max two discards. The discard becomes part
        of the final score calculation once the round number specified has been
        completed.
      </p>
      <Callout label="Important Note">
        In the examples shown, the first drop occurs after the sixth round. This
        means that the drop will show after all scores are entered for the sixth
        round. In other words, six complete rounds must be flown before the
        first discard is applied.
      </Callout>
      <p>
        Official disciplines may have specific rules regarding how tie-breaking
        is performed. RC Soar Score will attempt to follow these rules where
        applicable.
      </p>
      <p>
        Contests that have team scoring enabled will also provide configuration
        for you to specify how the team scores are calculated. The team&apos;s
        score adds its best pilot scores. A team with fewer pilots than the
        specified number will have all its pilots count in the score.
      </p>

      <Figure
        caption="Advanced scoring configuration"
        alt="Advanced scoring configuration."
        src="docs/advanced-configuration/scoring.webp"
      />

      <h3>Participant options</h3>
      <p>
        The participant options section allows you to configure various settings
        related to the participants in the contest. This includes enabling or
        disabling the following options:
      </p>
      <ul>
        <li>Teams</li>
        <li>Roles</li>
        <li>Classes</li>
        <li>Pilot models</li>
        <li>Participant numbers</li>
      </ul>
      <Figure
        caption="Advanced participant options"
        alt="Advanced participant options."
        src="docs/advanced-configuration/participant-options.webp"
      />

      <h3>Participants</h3>
      <p>
        The participants section shows you a high-level view for the
        participants in the contest. It breaks down the number of participants
        by flying or non-flying role and how many teams have been defined. The
        &quot;Open Participants&quot; button will take you to the participants
        page to manage the participants in the contest.
      </p>

      <h3>Draw options</h3>
      <p>
        The &quot;Draw options&quot; section gives you the ability to change how
        the flight matrix is created from the draw. You can specify if the
        contest will be set up to run as man on man or seeded. Team protection,
        back-to-back flights, and lane assignments are also configured here.
      </p>
      <p>
        Changing these settings will affect how the draw is conducted and how
        the flight matrix is generated. It is <strong>not recommended</strong>{' '}
        to change these settings once the draw has been conducted{' '}
        <strong>and</strong> scores are entered. Those scores become meaningless
        and the contest will effectively be starting over.
      </p>
      <Figures
        caption="Configure the options for drawing the flight matrix"
        figures={[
          {
            src: 'docs/advanced-configuration/draw-options.webp',
            alt: 'Configuring draw options for the flight matrix.',
            caption: 'Draw options for the flight matrix',
          },
          {
            src: 'docs/advanced-configuration/draw-options-invalid-team.webp',
            alt: 'Invalid team protection setting with seeded man-on-man configuration in draw options.',
            caption:
              'Certain configurations are unable to be used together, such as invalid team protection settings with seeded man-on-man configuration in draw options',
          },
        ]}
      />

      <h3>Scoring access</h3>
      <p>
        This section shows the current status of the scoring access for the
        contest, indicating whether scoring is open or restricted.
      </p>
      <Callout label="In-Development Feature">
        This section is currently evolving in how it will display and manage
        scoring access for the contest.
      </Callout>
      <Figure
        caption="Scoring access"
        alt="Shows the scoring access status for the contest."
        src="docs/advanced-configuration/scoring-access.webp"
      />

      <h3>Admin lock</h3>
      <p>
        You are able to lock certain aspects of the contest so that changes are
        not inadvertently made. This helps prevent errors in scoring large
        contests.
      </p>
      <Callout label="In-Development Feature">
        This section is currently evolving in how it will display and manage
        admin lock settings for the contest.
      </Callout>
      <Figure
        caption="Admin lock section"
        alt="Shows the admin lock settings for the contest."
        src="docs/advanced-configuration/scoring-access.webp"
      />

      <h3>Public updates</h3>
      <p>
        RC Soar Score provides updates to spectators regarding the progress and
        results of the contest. This can be done at your discretion, allowing
        you to control when and how updates are shared with the public or you
        can have the system automatically provide updates.
      </p>
      <p>
        Scores entered through the self-scoring application are considered
        preliminary. You may have those scores remain in that state until you
        review and accept them. If you wish, you can also have them become
        official automatically after all scores for the flight group are entered
        or after all the flight groups in a round are entered.
      </p>
      <p>
        Additionally, public updates can be configured to occur automatically
        based on certain events, such as the completion of a round or as soon as
        scores are entered. Using the combination of official score acceptance
        and this setting enables spectators to see up-to-date contest results
        but still gives you the power to control when scores become official.
      </p>
      <p>
        Score review requests are an exclusive feature of RC Soar Score. This
        enables participants to proactively send you any fixes for mistakes or
        discrepancies they notice in their scores. When this feature becomes
        available it will give you the ability to review these requests and take
        appropriate action before finalizing the scores.
      </p>
      <Callout label="In-Development Feature">
        Review requests are an upcoming feature that is currently in
        development.
      </Callout>
      <Figure
        caption="Public updates and score review request settings"
        alt="The options for public updates, official score acceptance, and score review requests."
        src="docs/advanced-configuration/public-updates.webp"
      />

      <h2>Keep reading</h2>
      <p>
        The wizard sets up the basics before you get here, and{' '}
        <Link href="/docs/getting-started-contests">Contest director getting
        started</Link> walks through it. For what your settings do to the
        draw, see <Link href="/docs/matrix">Contest matrix</Link>, for the
        people your participant options apply to, see{' '}
        <Link href="/docs/participants">Participants</Link>, and for entering
        the scores your rules produce, see <Link href="/docs/scoring">Scoring</Link>.
      </p>
    </>
  );
}

import { pageMetadata } from '@/lib/page-metadata';
import { Metadata } from 'next/dist/lib/metadata/types/metadata-interface';

import { Callout } from '@/components/docs/bits';
import { Figure } from '@/components/docs/figure';
import { Figures } from '@/components/docs/figures';

export const metadata: Metadata = pageMetadata(
  'Contest Workspace',
  'Reference documentation on the contest workspace page.',
);

export default function ContestWorkspacePage() {
  return (
    <>
      <p className="eyebrow">
        <b>Director</b> · Reference
      </p>
      <h1>Contest Workspace</h1>
      <p className="lede">
        The contest workspace provides an overview of the contest, including its
        current status, upcoming rounds, and key information for directors. It
        serves as a central hub for managing and monitoring the contest.
      </p>

      <h2>Contest Information in One Spot</h2>
      <p>
        There is a lot going on at a soaring contest. As the contest director
        you need to be in several places at once. The contest workspace
        consolidates key information and tools in one place, allowing you to
        efficiently manage the contest without constantly switching between
        different pages and sections. You&apos;ll be able to see what needs your
        attention before the contest starts, which rounds have been scored, and
        many other important pieces of information.
      </p>
      <p>
        The &quot;New Contest Wizard&quot; will guide you through the initial
        setup, and place you on the configuration page. You will come back to
        this page any time you open this contest in the future.
      </p>

      <Figure
        caption="The contest workspace page"
        alt="The contest workspace page."
        src="docs/contest-workspace/contest-workspace.png"
      />

      <h3>Next Steps</h3>
      <p>
        This card is located right at the top of the contest workspace page. It
        tells you what needs your attention. It&apos;s goal is to get your
        contest up and running without additional fuss.
      </p>
      <p>
        Once your contest is in progress it will have quick links to items
        awaiting your attention, such as rounds that need scoring or tasks that
        require your input.
      </p>

      <Figure
        caption="Multiple items are competing for your attention but the next steps card highlights what requires immediate action"
        alt="Multiple alerts on the contest workspace page."
        src="docs/contest-workspace/ready-to-close.png"
      />

      <h3>Other Important Cards</h3>
      <p>
        The cards that follow the &quot;Next Steps&quot; card provide additional
        information and tools for managing the contest, such as upcoming rounds,
        scoring status, and other important alerts.
      </p>
      <p>
        Key among these is the pilot invitations card. This card provides you
        the ability to send email invites to pilots to access the self-scoring
        application. You can also immediately jump to printing the pilot score
        cards.
      </p>
      <Callout label="Online Access Required">
        The ability to send email invitations or print pilot score cards with a
        QR code link to the self-scoring site requires an Internet connection.
        This option will be unavailable without an Internet connection.
      </Callout>
    </>
  );
}

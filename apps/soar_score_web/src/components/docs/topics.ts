import { contestAppUrl, downloadUrl } from '@/lib/site';

/** One entry of the docs navigation (plan/ui/public-site/docs-help.md). */
export type Topic = {
  href: string;
  label: string;
  description: string;
  /** Message key under `docsNav.topics` for the localized nav label. */
  key?: string;
  /** Who it is for; shown as the card eyebrow. */
  audience: 'Director' | 'Pilot' | 'Everyone';
  external?: boolean;
};

/** The help topics, in sidebar order. */
export const guidesTopics: Topic[] = [
  {
    href: '/docs/getting-started-contests',
    label: 'Contest Director Getting Started',
    description: 'Create, configure, draw, score and publish a contest.',
    key: 'gettingStarted',
    audience: 'Director',
  },
  {
    href: '/docs/participant-scoring',
    label: 'Help Me Enter My Score',
    description: 'Open your invitation, find your round and enter a flight.',
    key: 'participantScoring',
    audience: 'Pilot',
  },
  {
    href: '/docs/user-accounts',
    label: 'I Need An Account?',
    description: 'Who needs one, who does not, and how to sign up.',
    key: 'userAccounts',
    audience: 'Everyone',
  },
  {
    href: '/docs/contests-and-scores',
    label: 'Finding Contests and Results',
    description: 'Search for a contest and read the three results views.',
    key: 'contestsAndScores',
    audience: 'Everyone',
  },
];

export const helpTopics: Topic[] = [
  {
    href: '/docs/advanced-configuration',
    label: 'Advanced Contest Configuration',
    description: 'Advanced configuration options for contests.',
    key: 'advancedConfiguration',
    audience: 'Director',
  },
  {
    href: '/docs/contest-workspace',
    label: 'Contest Workspace',
    description: 'Get a complete contest overview at a glance.',
    key: 'contestWorkspace',
    audience: 'Director',
  },
  {
    href: '/docs/participants',
    label: 'Participants',
    description: 'Manage and review contest participants.',
    key: 'participants',
    audience: 'Director',
  },
  {
    href: '/docs/matrix',
    label: 'Contest Matrix',
    description: 'Draw and review the contest flight matrix.',
    key: 'matrix',
    audience: 'Director',
  },
  {
    href: '/docs/scoring',
    label: 'Scoring',
    description: 'Enter and review scores for the contest.',
    key: 'scoring',
    audience: 'Director',
  },
  {
    href: '/docs/reports',
    label: 'Reports',
    description: 'Generate and review various contest reports.',
    key: 'reports',
    audience: 'Director',
  },
];

/** The landing page navigation: actions first, then the help topics. */
export const landingLinks: Topic[] = [
  {
    href: contestAppUrl,
    label: 'Register for an account',
    description: 'Sign up or sign in through the contest administration app.',
    key: 'register',
    audience: 'Director',
    external: true,
  },
  {
    href: downloadUrl,
    label: 'Download the offline application',
    description: 'The Windows app for running a contest with no signal.',
    key: 'download',
    audience: 'Director',
    external: true,
  },
  {
    href: '/results/contests',
    label: 'Search contests',
    description: 'Live and completed contests, newest first.',
    key: 'searchContests',
    audience: 'Everyone',
  },
  ...guidesTopics,
  {
    href: '/support',
    label: 'Request Support',
    description: 'Questions, errors and feature requests.',
    key: 'requestSupport',
    audience: 'Everyone',
  },
];

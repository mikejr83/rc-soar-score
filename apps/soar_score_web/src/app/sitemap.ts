import type { MetadataRoute } from 'next';

import { siteUrl } from '@/lib/site';
import { routing } from '@/i18n/routing';

/**
 * The static pages. Individual contests are not listed: results are dynamic
 * and a contest only becomes public when its director publishes it, so the
 * listing page is the entry point (#679).
 */
const paths = [
  '/',
  '/results/contests',
  '/docs',
  '/docs/getting-started-contests',
  '/docs/advanced-configuration',
  '/docs/contest-workspace',
  '/docs/contests-and-scores',
  '/docs/participant-scoring',
  '/docs/participant-scoring/disciplines/ales',
  '/docs/participant-scoring/disciplines/f3j',
  '/docs/participant-scoring/disciplines/f5j',
  '/docs/participant-scoring/disciplines/td',
  '/docs/user-accounts',
  '/docs/scoring',
  '/docs/reports',
  '/docs/matrix',
  '/docs/participants',
  '/support',
  '/open-source',
  '/privacy',
  '/terms',
];

export default function sitemap(): MetadataRoute.Sitemap {
  const english = paths.map((path) => ({
    url: path === '/' ? siteUrl : `${siteUrl}${path}`,
  }));
  const languages = Object.fromEntries(
    routing.locales.map((locale) => [
      locale,
      locale === 'en' ? siteUrl : `${siteUrl}/${locale}`,
    ]),
  );
  return [
    { ...english[0], alternates: { languages } },
    ...routing.locales.filter((locale) => locale !== 'en').map((locale) => ({
      url: `${siteUrl}/${locale}`,
      alternates: { languages },
    })),
    ...english.slice(1),
  ];
}

import { Link } from '@/i18n/navigation';
import { getTranslations } from 'next-intl/server';
import { Metadata } from 'next/dist/lib/metadata/types/metadata-interface';

import { Callout } from '@/components/docs/bits';
import { Figure } from '@/components/docs/figure';
import { pageMetadata } from '@/lib/page-metadata';

export const metadata: Metadata = pageMetadata(
  'Scoring',
  'How the contest director enters, checks, and makes official the scores for a group.',
);

export default async function ScoringPage() {
  const t = await getTranslations('scoring');
  const tc = await getTranslations('common');

  return (
    <>
      <p className="eyebrow">
        {tc.rich('eyebrow.directorGuide', {
          b: (chunks) => <b>{chunks}</b>,
        })}
      </p>
      <h1>{tc('docsTopics.scoring')}</h1>
      <p className="lede">{t('lede')}</p>

      <h2>{tc('thePage')}</h2>
      <p>{t('page.p1')}</p>

      <Figure
        wide
        caption={t('page.figure.caption')}
        alt={t('page.figure.alt')}
        src="docs/scoring/scoring-group.webp"
      />

      <p>{t('page.p2')}</p>

      <h2>{t('moving.title')}</h2>
      <p>{t('moving.p1')}</p>

      <Figure
        caption={t('moving.figure.caption')}
        alt={t('moving.figure.alt')}
        src="docs/scoring/round-group-pickers.webp"
      />

      <Callout label={t('moving.callout.label')}>
        {t('moving.callout.text')}
      </Callout>

      <h2>{t('entering.title')}</h2>
      <p>
        {t.rich('entering.p1', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>

      <Figure
        wide
        caption={t('entering.figure.caption')}
        alt={t('entering.figure.alt')}
        src="docs/scoring/entry-band.webp"
      />

      <Callout label={t('entering.callout.label')}>
        {t('entering.callout.text')}
      </Callout>

      <h3>{t('entering.byDiscipline.title')}</h3>
      <p>{t('entering.byDiscipline.intro')}</p>
      <ul>
        <li>{t('entering.byDiscipline.f5j')}</li>
        <li>{t('entering.byDiscipline.f3j')}</li>
        <li>{t('entering.byDiscipline.ales')}</li>
        <li>{t('entering.byDiscipline.thermal')}</li>
      </ul>
      <p>{t('entering.byDiscipline.outro')}</p>

      <h3>{t('entering.timeFlown.title')}</h3>
      <p>
        {t.rich('entering.timeFlown.p', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>

      <h3>{tc('launchHeight')}</h3>
      <p>{t('entering.launchHeight.p')}</p>

      <h3>{tc('landing')}</h3>
      <p>{t('entering.landing.p')}</p>

      <Callout label={t('entering.landing.callout.label')}>
        {t('entering.landing.callout.text')}
      </Callout>

      <h3>{tc('zeroScoreCases')}</h3>
      <p>
        {t.rich('entering.zeroScore.p1', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>
      <p>{t('entering.zeroScore.p2')}</p>
      <Callout label={tc('zeroScoreCases')}>
        {t('entering.zeroScore.callout.text')}
      </Callout>

      <h3>{t('entering.penalties.title')}</h3>
      <p>
        {t.rich('entering.penalties.p', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>
      <Callout label={t('entering.penalties.callout.label')}>
        {t('entering.penalties.callout.text')}
      </Callout>

      <h3>{t('entering.quickEntry.title')}</h3>
      <p>
        {t.rich('entering.quickEntry.p', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>

      <h2>{t('saving.title')}</h2>
      <p>
        {t.rich('saving.p1', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>
      <p>{t('saving.p2')}</p>
      <p>
        {t.rich('saving.p3', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>

      <h2>{t('official.title')}</h2>
      <p>
        {t.rich('official.p1', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>
      <p>{t('official.p2')}</p>

      <Figure
        caption={t('official.figure.caption')}
        alt={t('official.figure.alt')}
        src="docs/scoring/pilot-entry-pending.webp"
      />

      <p>
        {t.rich('official.p3', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>

      <h2>{t('scoreCheck.title')}</h2>
      <p>
        {t.rich('scoreCheck.p', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>

      <Figure
        caption={t('scoreCheck.figure.caption')}
        alt={t('scoreCheck.figure.alt')}
        src="docs/scoring/score-check.webp"
      />

      <h2>{t('status.title')}</h2>
      <p>
        {t.rich('status.p', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>

      <h2>{t('rowActions.title')}</h2>
      <p>
        {t.rich('rowActions.p', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>

      <h2>{t('locking.title')}</h2>
      <p>{t('locking.p')}</p>
      <Callout label={tc('coming')}>
        <p>
          {t.rich('locking.callout.text', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </p>
      </Callout>

      <h2>{t('offline.title')}</h2>
      <p>{t('offline.p')}</p>
      <Callout label={tc('coming')}>
        <p>{t('offline.callout.text')}</p>
      </Callout>

      <h2>{tc('keepReading')}</h2>
      <p>
        {t.rich('keepReading.body', {
          f5j: (chunks) => (
            <Link href="/docs/participant-scoring/disciplines/f5j">{chunks}</Link>
          ),
          participantScoring: (chunks) => (
            <Link href="/docs/participant-scoring">{chunks}</Link>
          ),
          advancedConfiguration: (chunks) => (
            <Link href="/docs/advanced-configuration">{chunks}</Link>
          ),
        })}
      </p>
    </>
  );
}

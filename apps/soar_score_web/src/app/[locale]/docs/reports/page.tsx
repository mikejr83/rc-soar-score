import { Link } from '@/i18n/navigation';
import { getTranslations } from 'next-intl/server';
import { notFound } from 'next/navigation';
import type { Metadata } from 'next';

import { Callout } from '@/components/docs/bits';
import { Figure } from '@/components/docs/figure';
import { isLocale } from '@/i18n/routing';
import { pageMetadata } from '@/lib/page-metadata';

export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string }>;
}): Promise<Metadata> {
  const { locale } = await params;
  if (!isLocale(locale)) notFound();
  const t = await getTranslations({ locale, namespace: 'reports' });
  const tc = await getTranslations({ locale, namespace: 'common' });
  return pageMetadata(tc('docsTopics.reports'), t('description'));
}

export default async function ReportsPage() {
  const t = await getTranslations('reports');
  const tc = await getTranslations('common');
  return (
    <>
      <p className="eyebrow">
        {tc.rich('eyebrow.directorReference', { b: (chunks) => <b>{chunks}</b> })}
      </p>
      <h1>{tc('docsTopics.reports')}</h1>
      <p className="lede">{t('lede')}</p>

      <h2>{tc('thePage')}</h2>
      <p>{t.rich('page.p1', { strong: (chunks) => <strong>{chunks}</strong> })}</p>
      <p>{t.rich('page.p2', { strong: (chunks) => <strong>{chunks}</strong> })}</p>
      <p>{t.rich('page.p3', { strong: (chunks) => <strong>{chunks}</strong> })}</p>
      <Callout label={t('page.callout.label')}>{t('page.callout.text')}</Callout>
      <Figure
        caption={t('page.figure.caption')}
        alt={t('page.figure.alt')}
        src="docs/reports/reports-mid-scoring.webp"
      />

      <h2>{t('opening.title')}</h2>
      <p>{t.rich('opening.p1', { strong: (chunks) => <strong>{chunks}</strong> })}</p>
      <p>{t('opening.p2')}</p>
      <p>{t.rich('opening.p3', { strong: (chunks) => <strong>{chunks}</strong> })}</p>
      <p>{t.rich('opening.p4', { strong: (chunks) => <strong>{chunks}</strong> })}</p>
      <p>{t.rich('opening.p5', { strong: (chunks) => <strong>{chunks}</strong> })}</p>
      <Figure
        caption={t('opening.figure.caption')}
        alt={t('opening.figure.alt')}
        src="docs/reports/report-viewer-options.webp"
      />

      <h2>{t('scoringDocs.title')}</h2>
      <p>{t('scoringDocs.p1')}</p>

      <h3>{t('scoringDocs.drawMatrix.title')}</h3>
      <p>{t('scoringDocs.drawMatrix.p1')}</p>
      <p>
        {t.rich('scoringDocs.drawMatrix.p2', {
          strong: (chunks) => <strong>{chunks}</strong>,
          em: (chunks) => <em>{chunks}</em>,
        })}
      </p>
      <Figure
        caption={t('scoringDocs.drawMatrix.figure.caption')}
        alt={t('scoringDocs.drawMatrix.figure.alt')}
        src="docs/reports/draw-matrix-report.webp"
      />

      <h3>{t('scoringDocs.scoringSheet.title')}</h3>
      <p>{t('scoringDocs.scoringSheet.p1')}</p>
      <p>{t('scoringDocs.scoringSheet.p2')}</p>
      <p>{t('scoringDocs.scoringSheet.p3')}</p>
      <Figure
        caption={t('scoringDocs.scoringSheet.figure.caption')}
        alt={t('scoringDocs.scoringSheet.figure.alt')}
        src="docs/reports/scoring-sheet.webp"
      />

      <h3>{t('scoringDocs.pilotCards.title')}</h3>
      <p>{t.rich('scoringDocs.pilotCards.p1', { em: (chunks) => <em>{chunks}</em> })}</p>
      <p>{t('scoringDocs.pilotCards.p2')}</p>
      <p>{t('scoringDocs.pilotCards.p3')}</p>
      <Figure
        caption={t('scoringDocs.pilotCards.figure.caption')}
        alt={t('scoringDocs.pilotCards.figure.alt')}
        src="docs/reports/pilot-scoring-cards.webp"
      />

      <h2>{t('results.title')}</h2>
      <p>{t.rich('results.p1', { strong: (chunks) => <strong>{chunks}</strong> })}</p>

      <h3>{t('results.overallStandings.title')}</h3>
      <p>{t('results.overallStandings.p1')}</p>
      <p>{t('results.overallStandings.p2')}</p>
      <p>
        {t.rich('results.overallStandings.p3', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>
      <p>{t('results.overallStandings.p4')}</p>
      <Figure
        caption={t('results.overallStandings.figure.caption')}
        alt={t('results.overallStandings.figure.alt')}
        src="docs/reports/overall-standings.webp"
      />

      <h2>{tc('keepReading')}</h2>
      <p>
        {t.rich('keepReading.body', {
          matrix: (chunks) => <Link href="/docs/matrix">{chunks}</Link>,
          scoring: (chunks) => <Link href="/docs/scoring">{chunks}</Link>,
          advancedConfiguration: (chunks) => (
            <Link href="/docs/advanced-configuration">{chunks}</Link>
          ),
          participantScoring: (chunks) => (
            <Link href="/docs/participant-scoring">{chunks}</Link>
          ),
        })}
      </p>
    </>
  );
}

import { Link } from '@/i18n/navigation';
import { getTranslations } from 'next-intl/server';
import { notFound } from 'next/navigation';
import type { Metadata } from 'next';

import { Callout } from '@/components/docs/bits';
import { Figure } from '@/components/docs/figure';
import { Figures } from '@/components/docs/figures';
import { isLocale } from '@/i18n/routing';
import { pageMetadata } from '@/lib/page-metadata';

export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string }>;
}): Promise<Metadata> {
  const { locale } = await params;
  if (!isLocale(locale)) notFound();
  const t = await getTranslations({
    locale,
    namespace: 'contestMatrix',
  });
  const tc = await getTranslations({ locale, namespace: 'common' });
  return pageMetadata(tc('docsTopics.matrix'), t('description'));
}

export default async function ContestMatrixPage() {
  const t = await getTranslations('contestMatrix');
  const tc = await getTranslations('common');
  return (
    <>
      <p className="eyebrow">
        {tc.rich('eyebrow.directorReference', { b: (chunks) => <b>{chunks}</b> })}
      </p>
      <h1>{tc('docsTopics.matrix')}</h1>
      <p className="lede">{t('lede')}</p>

      <h2>{tc('thePage')}</h2>
      <p>{t('page.body')}</p>
      <Figure
        caption={tc('matrixFigure.caption')}
        alt={tc('matrixFigure.alt')}
        src="docs/matrix/matrix-drawn.webp"
      />

      <h2>{t('drawing.title')}</h2>
      <p>{t('drawing.intro')}</p>
      <p>{t('drawing.prefilled')}</p>
      <p>{t('drawing.sizes')}</p>
      <Figures
        caption={t('drawing.figures.caption')}
        figures={[
          {
            src: 'docs/matrix/matrix-not-drawn.webp',
            alt: t('drawing.figures.notDrawn.alt'),
            caption: t('drawing.figures.notDrawn.caption'),
          },
          {
            src: 'docs/matrix/matrix-not-drawn-prefilled.webp',
            alt: t('drawing.figures.prefilled.alt'),
            caption: t('drawing.figures.prefilled.caption'),
          },
        ]}
      />
      <p>{t('drawing.settingsIntro')}</p>
      <ul>
        <li>{t('drawing.settings.teamProtection')}</li>
        <li>{t('drawing.settings.drawMode')}</li>
        <li>{t('drawing.settings.backToBack')}</li>
        <li>{t('drawing.settings.laneMode')}</li>
        <li>{t('drawing.settings.pilotsInDraw')}</li>
        <li>{t('drawing.settings.configRevision')}</li>
      </ul>
      <p>{t('drawing.seeded')}</p>
      <p>
        {t.rich('drawing.advanced', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>
      <p>
        {t.rich('drawing.drawConfirm', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>
      <Figure
        caption={t('drawing.confirmFigure.caption')}
        alt={t('drawing.confirmFigure.alt')}
        src="docs/matrix/draw-matrix-dialog.webp"
      />
      <p>{t('drawing.fail')}</p>
      <p>{t('drawing.notAllowed')}</p>

      <h2>{t('grid.title')}</h2>
      <p>{t('grid.grid')}</p>
      <p>{t('grid.rows')}</p>
      <p>{t('grid.headings')}</p>
      <Figure
        caption={tc('matrixFigure.caption')}
        alt={tc('matrixFigure.alt')}
        src="docs/matrix/matrix-drawn.webp"
      />

      <h2>{t('inspecting.title')}</h2>

      <h3>{t('inspecting.highlight.title')}</h3>
      <p>{t('inspecting.highlight.body')}</p>
      <Figure
        caption={t('inspecting.highlight.figure.caption')}
        alt={t('inspecting.highlight.figure.alt')}
        src="docs/matrix/selected-pilot.webp"
      />

      <h3>{t('inspecting.findFilter.title')}</h3>
      <p>
        {t.rich('inspecting.findFilter.search', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>
      <p>
        {t.rich('inspecting.findFilter.allTeams', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>

      <h3>{t('inspecting.fairness.title')}</h3>
      <p>{t('inspecting.fairness.intro')}</p>
      <p>{t('inspecting.fairness.score')}</p>
      <ul>
        <li>
          {t.rich('inspecting.fairness.figures.unmet', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('inspecting.fairness.figures.maxRepeats', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('inspecting.fairness.figures.laneUniformity', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
      </ul>
      <p>
        {t.rich('inspecting.fairness.histogram', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>
      <Callout label={t('inspecting.fairness.callout.label')}>
        {t('inspecting.fairness.callout.text')}
      </Callout>
      <Figure
        caption={t('inspecting.fairness.figure.caption')}
        alt={t('inspecting.fairness.figure.alt')}
        src="docs/matrix/header-expanded.webp"
      />

      <h2>{t('addingRounds.title')}</h2>
      <p>
        {t.rich('addingRounds.intro', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>

      <h3>{t('addingRounds.addRounds.title')}</h3>
      <p>{t('addingRounds.addRounds.body')}</p>

      <h3>{t('addingRounds.redraw.title')}</h3>
      <p>{t('addingRounds.redraw.body')}</p>
      <p>{t('addingRounds.redraw.seed')}</p>
      <p>{t('addingRounds.redraw.availability')}</p>

      <h2>{t('moving.title')}</h2>
      <p>
        {t.rich('moving.intro', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>
      <p>{t('moving.dialog')}</p>
      <ul>
        <li>
          {t.rich('moving.groups.recommended', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('moving.groups.notIdeal', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>{t('moving.groups.unavailable')}</li>
      </ul>
      <p>
        {t.rich('moving.moved', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>
      <Figures
        caption={t('moving.figures.caption')}
        figures={[
          {
            src: 'docs/matrix/move-pilot-without-score.webp',
            alt: t('moving.figures.withoutScore.alt'),
            caption: t('moving.figures.withoutScore.caption'),
          },
          {
            src: 'docs/matrix/move-pilot-with-score.webp',
            alt: t('moving.figures.withScore.alt'),
            caption: t('moving.figures.withScore.caption'),
          },
        ]}
      />
      <Callout label={t('moving.callout.label')}>
        {t('moving.callout.text')}
      </Callout>

      <h2>{t('configChanged.title')}</h2>
      <p>{t('configChanged.body')}</p>

      <h2>{tc('keepReading')}</h2>
      <p>
        {t.rich('keepReading.body', {
          advancedConfiguration: (chunks) => (
            <Link href="/docs/advanced-configuration">{chunks}</Link>
          ),
          participants: (chunks) => (
            <Link href="/docs/participants">{chunks}</Link>
          ),
          scoring: (chunks) => <Link href="/docs/scoring">{chunks}</Link>,
          reports: (chunks) => <Link href="/docs/reports">{chunks}</Link>,
        })}
      </p>
    </>
  );
}

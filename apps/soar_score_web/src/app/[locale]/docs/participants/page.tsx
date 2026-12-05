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
  const t = await getTranslations({ locale, namespace: 'participants' });
  const tc = await getTranslations({ locale, namespace: 'common' });
  return pageMetadata(tc('docsTopics.participants'), t('description'));
}

export default async function ParticipantsPage() {
  const t = await getTranslations('participants');
  const tc = await getTranslations('common');
  return (
    <>
      <p className="eyebrow">
        {tc.rich('eyebrow.directorReference', { b: (chunks) => <b>{chunks}</b> })}
      </p>
      <h1>{tc('docsTopics.participants')}</h1>
      <p className="lede">{t('lede')}</p>

      <h2>{tc('thePage')}</h2>
      <p>{t('page.p1')}</p>
      <p>{t.rich('page.p2', { strong: (chunks) => <strong>{chunks}</strong> })}</p>
      <p>{t.rich('page.p3', { strong: (chunks) => <strong>{chunks}</strong> })}</p>
      <Figure
        caption={t('page.figure.caption')}
        alt={t('page.figure.alt')}
        src="docs/participants/participants-list.webp"
      />

      <h2>{t('list.title')}</h2>
      <p>{t.rich('list.p1', { strong: (chunks) => <strong>{chunks}</strong> })}</p>
      <ul>
        <li>
          {t.rich('list.pilotNo', { strong: (chunks) => <strong>{chunks}</strong> })}
        </li>
        <li>{t.rich('list.name', { strong: (chunks) => <strong>{chunks}</strong> })}</li>
        <li>{t.rich('list.email', { strong: (chunks) => <strong>{chunks}</strong> })}</li>
        <li>{t.rich('list.role', { strong: (chunks) => <strong>{chunks}</strong> })}</li>
        <li>{t.rich('list.class', { strong: (chunks) => <strong>{chunks}</strong> })}</li>
        <li>{t.rich('list.team', { strong: (chunks) => <strong>{chunks}</strong> })}</li>
        <li>{t.rich('list.models', { strong: (chunks) => <strong>{chunks}</strong> })}</li>
      </ul>
      <p>{t.rich('list.status', { strong: (chunks) => <strong>{chunks}</strong> })}</p>
      <p>{t('list.selection')}</p>

      <h2>{t('adding.title')}</h2>
      <p>{t.rich('adding.p1', { strong: (chunks) => <strong>{chunks}</strong> })}</p>
      <ul>
        <li>
          {t.rich('adding.nameContact', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('adding.identification', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('adding.location', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
      </ul>
      <p>{t.rich('adding.p2', { strong: (chunks) => <strong>{chunks}</strong> })}</p>
      <Figure
        caption={t('adding.editorFigure.caption')}
        alt={t('adding.editorFigure.alt')}
        src="docs/participants/add-participant-editor.webp"
      />
      <p>{t('adding.p3')}</p>
      <h3>{t('adding.afterDrawTitle')}</h3>
      <p>{t('adding.p4')}</p>
      <p>{t('adding.p5')}</p>
      <Figure
        caption={t('adding.lateFigure.caption')}
        alt={t('adding.lateFigure.alt')}
        src="docs/participants/late-add-confirmation.webp"
      />
      <p>{t('adding.p6')}</p>

      <h2>{t('finding.title')}</h2>
      <p>{t('finding.p1')}</p>
      <p>{t.rich('finding.p2', { strong: (chunks) => <strong>{chunks}</strong> })}</p>
      <p>{t('finding.p3')}</p>
      <Figure
        caption={t('finding.figure.caption')}
        alt={t('finding.figure.alt')}
        src="docs/participants/search-results.webp"
      />

      <h2>{t('editing.title')}</h2>
      <p>{t('editing.p1')}</p>
      <p>{t.rich('editing.p2', { strong: (chunks) => <strong>{chunks}</strong> })}</p>
      <p>{t.rich('editing.p3', { strong: (chunks) => <strong>{chunks}</strong> })}</p>
      <Figure
        caption={t('editing.figure.caption')}
        alt={t('editing.figure.alt')}
        src="docs/participants/save-bar-failed-row.webp"
      />
      <p>{t.rich('editing.p4', { strong: (chunks) => <strong>{chunks}</strong> })}</p>

      <h2>{t('teamClassRole.title')}</h2>
      <p>{t('teamClassRole.p1')}</p>
      <ul>
        <li>
          {t.rich('teamClassRole.role', { strong: (chunks) => <strong>{chunks}</strong> })}
        </li>
        <li>
          {t.rich('teamClassRole.class', { strong: (chunks) => <strong>{chunks}</strong> })}
        </li>
        <li>
          {t.rich('teamClassRole.team', { strong: (chunks) => <strong>{chunks}</strong> })}
        </li>
      </ul>
      <h3>{t('teamClassRole.bulkTitle')}</h3>
      <p>{t('teamClassRole.bulk')}</p>
      <Figure
        caption={t('teamClassRole.bulkFigure.caption')}
        alt={t('teamClassRole.bulkFigure.alt')}
        src="docs/participants/bulk-edit-bar.webp"
      />
      <h3>{t('teamClassRole.modelsTitle')}</h3>
      <p>{t('teamClassRole.models')}</p>

      <h2>{t('removing.title')}</h2>
      <p>{t.rich('removing.p1', { strong: (chunks) => <strong>{chunks}</strong> })}</p>
      <p>{t('removing.p2')}</p>
      <Figure
        caption={t('removing.figure.caption')}
        alt={t('removing.figure.alt')}
        src="docs/participants/remove-confirmation.webp"
      />

      <h2>{t('banners.title')}</h2>
      <p>{t('banners.p1')}</p>
      <ul>
        <li>
          {t.rich('banners.completed', { strong: (chunks) => <strong>{chunks}</strong> })}
        </li>
        <li>{t.rich('banners.locked', { strong: (chunks) => <strong>{chunks}</strong> })}</li>
        <li>
          {t.rich('banners.minPilots', { strong: (chunks) => <strong>{chunks}</strong> })}
        </li>
        <li>
          {t.rich('banners.smallContest', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('banners.addFailed', { strong: (chunks) => <strong>{chunks}</strong> })}
        </li>
        <li>{t.rich('banners.redraw', { strong: (chunks) => <strong>{chunks}</strong> })}</li>
        <li>
          {t.rich('banners.recalculated', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('banners.inEveryRound', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>{t('banners.missingClass')}</li>
      </ul>

      <h2>{t('progress.title')}</h2>
      <p>{t('progress.p1')}</p>
      <ul>
        <li>
          {t.rich('progress.beforeDraw', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('progress.running', { strong: (chunks) => <strong>{chunks}</strong> })}
        </li>
        <li>
          {t.rich('progress.locked', { strong: (chunks) => <strong>{chunks}</strong> })}
        </li>
        <li>
          {t.rich('progress.completed', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
      </ul>
      <Figure
        caption={t('progress.lockedFigure.caption')}
        alt={t('progress.lockedFigure.alt')}
        src="docs/participants/admin-locked-banner.webp"
      />
      <Figure
        caption={t('progress.completedFigure.caption')}
        alt={t('progress.completedFigure.alt')}
        src="docs/participants/completed-read-only-banner.webp"
      />

      <h2>{t('invitations.title')}</h2>
      <p>{t.rich('invitations.p1', { strong: (chunks) => <strong>{chunks}</strong> })}</p>
      <p>{t('invitations.p2')}</p>
      <Callout label={t('invitations.callout.label')}>
        {t('invitations.callout.text')}
      </Callout>

      <h2>{tc('keepReading')}</h2>
      <p>
        {t.rich('keepReading.body', {
          advancedConfiguration: (chunks) => (
            <Link href="/docs/advanced-configuration">{chunks}</Link>
          ),
          matrix: (chunks) => <Link href="/docs/matrix">{chunks}</Link>,
          scoring: (chunks) => <Link href="/docs/scoring">{chunks}</Link>,
          participantScoring: (chunks) => (
            <Link href="/docs/participant-scoring">{chunks}</Link>
          ),
          reports: (chunks) => <Link href="/docs/reports">{chunks}</Link>,
        })}
      </p>
    </>
  );
}

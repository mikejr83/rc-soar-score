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
  const t = await getTranslations({
    locale,
    namespace: 'contestWorkspace',
  });
  return pageMetadata(t('title'), t('description'));
}

export default async function ContestWorkspacePage() {
  const t = await getTranslations('contestWorkspace');
  return (
    <>
      <p className="eyebrow">
        {t.rich('eyebrow', { b: (chunks) => <b>{chunks}</b> })}
      </p>
      <h1>{t('title')}</h1>
      <p className="lede">{t('lede')}</p>

      <h2>{t('page.title')}</h2>
      <p>{t('page.intro')}</p>
      <p>{t('page.columns')}</p>
      <p>{t('page.leftRail')}</p>
      <Figure
        wide
        caption={t('page.mainFigure.caption')}
        alt={t('page.mainFigure.alt')}
        src="docs/contest-workspace/workspace-running.webp"
      />
      <p>{t('page.wizard')}</p>

      <h2>{t('sections.title')}</h2>
      <p>{t('sections.intro')}</p>

      <h3>{t('nextStep.title')}</h3>
      <p>{t('nextStep.intro')}</p>
      <p>{t('nextStep.before')}</p>
      <p>{t('nextStep.running')}</p>
      <p>{t('nextStep.complete')}</p>
      <Figure
        caption={t('nextStep.figure.caption')}
        alt={t('nextStep.figure.alt')}
        src="docs/contest-workspace/next-step-running.webp"
      />

      <h3>{t('setupChecklist.title')}</h3>
      <p>{t('setupChecklist.intro')}</p>
      <p>{t('setupChecklist.rows')}</p>
      <Figure
        caption={t('setupChecklist.figure.caption')}
        alt={t('setupChecklist.figure.alt')}
        src="docs/contest-workspace/setup-checklist-mid-setup.webp"
      />

      <h3>{t('pilotInvitations.title')}</h3>
      <p>
        {t.rich('pilotInvitations.send', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>
      <p>
        {t.rich('pilotInvitations.openCards', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>
      <Callout label={t('pilotInvitations.callout.label')}>
        {t('pilotInvitations.callout.text')}
      </Callout>
      <Figure
        caption={t('pilotInvitations.figure.caption')}
        alt={t('pilotInvitations.figure.alt')}
        src="docs/contest-workspace/pilot-invitations.webp"
      />

      <h3>{t('needsAttention.title')}</h3>
      <p>{t('needsAttention.intro')}</p>
      <p>{t('needsAttention.finished')}</p>
      <p>{t('needsAttention.complete')}</p>
      <Figure
        caption={t('needsAttention.figure.caption')}
        alt={t('needsAttention.figure.alt')}
        src="docs/contest-workspace/needs-attention-missing-scores.webp"
      />

      <h3>{t('roundProgress.title')}</h3>
      <p>{t('roundProgress.body')}</p>
      <Figure
        caption={t('roundProgress.figure.caption')}
        alt={t('roundProgress.figure.alt')}
        src="docs/contest-workspace/round-progress.webp"
      />

      <h3>{t('contestControls.title')}</h3>
      <p>{t('contestControls.intro')}</p>
      <p>{t('contestControls.actions')}</p>
      <ul>
        <li>
          {t.rich('contestControls.lifecycle', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('contestControls.participantScoring', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('contestControls.overallResults', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('contestControls.administration', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('contestControls.publication', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('contestControls.archive', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
      </ul>
      <Callout label={t('contestControls.callout.label')}>
        {t('contestControls.callout.text')}
      </Callout>
      <Figure
        caption={t('contestControls.figure.caption')}
        alt={t('contestControls.figure.alt')}
        src="docs/contest-workspace/status-and-controls.webp"
      />

      <h3>{t('contestFacts.title')}</h3>
      <p>{t('contestFacts.body')}</p>

      <h3>{t('recentActivity.title')}</h3>
      <p>{t('recentActivity.body')}</p>

      <Callout label={t('completedCallout.label')}>
        {t('completedCallout.text')}
      </Callout>

      <h2>{t('keepReading.title')}</h2>
      <p>
        {t.rich('keepReading.body', {
          advancedConfiguration: (chunks) => (
            <Link href="/docs/advanced-configuration">{chunks}</Link>
          ),
          matrix: (chunks) => <Link href="/docs/matrix">{chunks}</Link>,
          scoring: (chunks) => <Link href="/docs/scoring">{chunks}</Link>,
          helpScore: (chunks) => (
            <Link href="/docs/participant-scoring">{chunks}</Link>
          ),
        })}
      </p>
    </>
  );
}

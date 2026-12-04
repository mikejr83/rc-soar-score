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
    namespace: 'advancedConfiguration',
  });
  return pageMetadata(t('title'), t('description'));
}

export default async function AdvancedConfigurationPage() {
  const t = await getTranslations('advancedConfiguration');
  return (
    <>
      <p className="eyebrow">
        <b>{t('eyebrow.director')}</b> · {t('eyebrow.reference')}
      </p>
      <h1>{t('title')}</h1>
      <p className="lede">{t('lede')}</p>

      <h2>{t('page.title')}</h2>
      <p>{t('page.intro')}</p>

      <Figure
        caption={t('page.mainFigure.caption')}
        alt={t('page.mainFigure.alt')}
        src="docs/advanced-configuration/main-page.webp"
      />

      <p>{t('page.changes')}</p>

      <p>{t('page.undo')}</p>

      <Figure
        caption={t('page.changesFigure.caption')}
        alt={t('page.changesFigure.alt')}
        src="docs/advanced-configuration/main-page-with-changes.webp"
      />

      <h2>{t('sections.title')}</h2>
      <p>{t('sections.intro')}</p>

      <h3>{t('details.title')}</h3>
      <p>{t('details.intro')}</p>
      <p>
        {t('details.noteBefore')}{' '}
        <strong>{t('details.noteEm')}</strong> {t('details.noteAfter')}
      </p>

      <h3>{t('discipline.title')}</h3>
      <p>{t('discipline.intro')}</p>
      <p>{t('discipline.baseDiscipline')}</p>
      <p>{t('discipline.example')}</p>

      <Figures
        caption={t('discipline.figures.caption')}
        figures={[
          {
            src: 'docs/advanced-configuration/discipline-f5j.webp',
            alt: t('discipline.figures.f5j.alt'),
            caption: t('discipline.figures.f5j.caption'),
          },
          {
            src: 'docs/advanced-configuration/discipline-f5j-working-time.webp',
            alt: t('discipline.figures.workingTime.alt'),
            caption: t('discipline.figures.workingTime.caption'),
          },
          {
            src: 'docs/advanced-configuration/discipline-f5j-launch-height.webp',
            alt: t('discipline.figures.launchHeight.alt'),
            caption: t('discipline.figures.launchHeight.caption'),
          },
        ]}
      />
      <p>
        <em>{t('discipline.houseRule')}</em>
      </p>

      <h3>{t('landingTable.title')}</h3>
      <p>{t('landingTable.intro')}</p>
      <p>{t('landingTable.note')}</p>
      <Figures
        caption={t('landingTable.figures.caption')}
        figures={[
          {
            src: 'docs/advanced-configuration/landing-table-f5j.webp',
            alt: t('landingTable.figures.f5j.alt'),
            caption: t('landingTable.figures.f5j.caption'),
          },
          {
            src: 'docs/advanced-configuration/landing-table-select-table.webp',
            alt: t('landingTable.figures.selectTable.alt'),
            caption: t('landingTable.figures.selectTable.caption'),
          },
          {
            src: 'docs/advanced-configuration/landing-table-f5j-distance.webp',
            alt: t('landingTable.figures.distance.alt'),
            caption: t('landingTable.figures.distance.caption'),
          },
        ]}
      />

      <h3>{t('scoring.title')}</h3>
      <p>{t('scoring.intro')}</p>
      <p>{t('scoring.group')}</p>
      <p>{t('scoring.rounding')}</p>
      <p>{t('scoring.discard')}</p>
      <Callout label={t('scoring.note.label')}>{t('scoring.note.text')}</Callout>
      <p>{t('scoring.ties')}</p>
      <p>{t('scoring.team')}</p>

      <Figure
        caption={t('scoring.figure.caption')}
        alt={t('scoring.figure.alt')}
        src="docs/advanced-configuration/scoring.webp"
      />

      <h3>{t('participantOptions.title')}</h3>
      <p>{t('participantOptions.intro')}</p>
      <ul>
        <li>{t('participantOptions.options.teams')}</li>
        <li>{t('participantOptions.options.roles')}</li>
        <li>{t('participantOptions.options.classes')}</li>
        <li>{t('participantOptions.options.pilotModels')}</li>
        <li>{t('participantOptions.options.participantNumbers')}</li>
      </ul>
      <Figure
        caption={t('participantOptions.figure.caption')}
        alt={t('participantOptions.figure.alt')}
        src="docs/advanced-configuration/participant-options.webp"
      />

      <h3>{t('participants.title')}</h3>
      <p>{t('participants.body')}</p>

      <h3>{t('drawOptions.title')}</h3>
      <p>{t('drawOptions.intro')}</p>
      <p>
        {t('drawOptions.warningBefore')}{' '}
        <strong>{t('drawOptions.warningEm1')}</strong> {t('drawOptions.warningMid')}{' '}
        <strong>{t('drawOptions.warningEm2')}</strong> {t('drawOptions.warningAfter')}
      </p>
      <Figures
        caption={t('drawOptions.figures.caption')}
        figures={[
          {
            src: 'docs/advanced-configuration/draw-options.webp',
            alt: t('drawOptions.figures.options.alt'),
            caption: t('drawOptions.figures.options.caption'),
          },
          {
            src: 'docs/advanced-configuration/draw-options-invalid-team.webp',
            alt: t('drawOptions.figures.invalidTeam.alt'),
            caption: t('drawOptions.figures.invalidTeam.caption'),
          },
        ]}
      />

      <h3>{t('scoringAccess.title')}</h3>
      <p>{t('scoringAccess.body')}</p>
      <Callout label={t('scoringAccess.callout.label')}>
        {t('scoringAccess.callout.text')}
      </Callout>
      <Figure
        caption={t('scoringAccess.figure.caption')}
        alt={t('scoringAccess.figure.alt')}
        src="docs/advanced-configuration/scoring-access.webp"
      />

      <h3>{t('adminLock.title')}</h3>
      <p>{t('adminLock.body')}</p>
      <Callout label={t('adminLock.callout.label')}>
        {t('adminLock.callout.text')}
      </Callout>
      <Figure
        caption={t('adminLock.figure.caption')}
        alt={t('adminLock.figure.alt')}
        src="docs/advanced-configuration/scoring-access.webp"
      />

      <h3>{t('publicUpdates.title')}</h3>
      <p>{t('publicUpdates.intro')}</p>
      <p>{t('publicUpdates.official')}</p>
      <p>{t('publicUpdates.events')}</p>
      <p>{t('publicUpdates.reviewRequests')}</p>
      <Callout label={t('publicUpdates.callout.label')}>
        {t('publicUpdates.callout.text')}
      </Callout>
      <Figure
        caption={t('publicUpdates.figure.caption')}
        alt={t('publicUpdates.figure.alt')}
        src="docs/advanced-configuration/public-updates.webp"
      />

      <h2>{t('keepReading.title')}</h2>
      <p>
        {t('keepReading.before')}{' '}
        <Link href="/docs/getting-started-contests">
          {t('keepReading.linkGettingStarted')}
        </Link>{' '}
        {t('keepReading.afterGettingStarted')}{' '}
        <Link href="/docs/matrix">{t('keepReading.linkMatrix')}</Link>
        {t('keepReading.afterMatrix')}{' '}
        <Link href="/docs/participants">
          {t('keepReading.linkParticipants')}
        </Link>
        {t('keepReading.afterParticipants')}{' '}
        <Link href="/docs/scoring">{t('keepReading.linkScoring')}</Link>.
      </p>
    </>
  );
}

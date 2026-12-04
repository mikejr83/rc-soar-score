import { Link } from '@/i18n/navigation';
import { getTranslations } from 'next-intl/server';
import { notFound } from 'next/navigation';
import type { Metadata } from 'next';

import { Figure } from '@/components/docs/figure';
import { Figures } from '@/components/docs/figures';
import { isLocale } from '@/i18n/routing';
import { contestAppUrl, downloadUrl } from '@/lib/site';
import { pageMetadata } from '@/lib/page-metadata';

export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string }>;
}): Promise<Metadata> {
  const { locale } = await params;
  if (!isLocale(locale)) notFound();
  const tc = await getTranslations({ locale, namespace: 'common' });
  return pageMetadata(tc('docsTopics.gettingStarted'));
}

export default async function GettingStartedContestsPage() {
  const t = await getTranslations('gettingStartedContests');
  const tc = await getTranslations('common');
  return (
    <>
      <p className="eyebrow">
        {tc.rich('eyebrow.directorGuide', { b: (chunks) => <b>{chunks}</b> })}
      </p>
      <h1>{tc('docsTopics.gettingStarted')}</h1>
      <p className="lede">{t('lede')}</p>

      <h2>{t('mainPage.title')}</h2>
      <p>
        {t.rich('mainPage.intro', {
          app: (chunks) => <a href={contestAppUrl}>{chunks}</a>,
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>
      <Figure
        caption={t('mainPage.figure.caption')}
        alt={t('mainPage.figure.alt')}
        src="docs/getting-started-contests/main-page-contests.webp"
      />

      <h2>{t('step1.title')}</h2>
      <p>{t('step1.body1')}</p>
      <p>{t('step1.body2')}</p>
      <Figures
        caption={t('step1.figures.caption')}
        figures={[
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-1.webp',
            alt: t('step1.figures.empty.alt'),
            caption: t('step1.figures.empty.caption'),
          },
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-1-completed.webp',
            alt: t('step1.figures.completed.alt'),
            caption: t('step1.figures.completed.caption'),
          },
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-1-errors.webp',
            alt: t('step1.figures.errors.alt'),
            caption: t('step1.figures.errors.caption'),
          },
        ]}
      />

      <h2>{t('step2.title')}</h2>
      <p>{t('step2.intro')}</p>
      <p>{t('step2.defaults')}</p>
      <p>{t.rich('step2.note', { em: (chunks) => <em>{chunks}</em> })}</p>
      <Figure
        caption={t('step2.figure.caption')}
        alt={t('step2.figure.alt')}
        src="docs/getting-started-contests/new-contest-wizard-step-2.webp"
      />

      <h2>{t('step3.title')}</h2>
      <p>{t('step3.intro')}</p>
      <ul>
        <li>
          {t.rich('step3.options.teams', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('step3.options.numbers', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('step3.options.classes', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('step3.options.roles', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('step3.options.models', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
      </ul>
      <Figures
        caption={t('step3.figures.caption')}
        figures={[
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-3.webp',
            alt: t('step3.figures.options.alt'),
            caption: t('step3.figures.options.caption'),
          },
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-3-teams.webp',
            alt: t('step3.figures.teams.alt'),
            caption: t('step3.figures.teams.caption'),
          },
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-3-numbers.webp',
            alt: t('step3.figures.numbers.alt'),
            caption: t('step3.figures.numbers.caption'),
          },
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-3-other.webp',
            alt: t('step3.figures.other.alt'),
            caption: t('step3.figures.other.caption'),
          },
        ]}
      />

      <h2>{t('step4.title')}</h2>
      <p>{t.rich('step4.search', { em: (chunks) => <em>{chunks}</em> })}</p>
      <p>
        {t.rich('step4.selections', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>
      <ul>
        <li>
          {t.rich('step4.items.roles', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('step4.items.classes', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('step4.items.teams', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
      </ul>
      <p>{t('step4.assign')}</p>
      <Figures
        caption={t('step4.figures.caption')}
        figures={[
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-4.webp',
            alt: t('step4.figures.list.alt'),
            caption: t('step4.figures.list.caption'),
          },
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-4-errors.webp',
            alt: t('step4.figures.errors.alt'),
            caption: t('step4.figures.errors.caption'),
          },
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-4-completed.webp',
            alt: t('step4.figures.completed.alt'),
            caption: t('step4.figures.completed.caption'),
          },
        ]}
      />

      <h2>{t('step5.title')}</h2>
      <p>{t('step5.intro')}</p>
      <p>{t('step5.calculate')}</p>
      <p>{t('step5.choices')}</p>
      <Figures
        caption={t('step5.figures.caption')}
        figures={[
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-5.webp',
            alt: t('step5.figures.scoring.alt'),
            caption: t('step5.figures.scoring.caption'),
          },
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-5-changes.webp',
            alt: t('step5.figures.changes.alt'),
            caption: t('step5.figures.changes.caption'),
          },
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-5-publication.webp',
            alt: t('step5.figures.publication.alt'),
            caption: t('step5.figures.publication.caption'),
          },
        ]}
      />
      <p>{t.rich('step5.defaultsNote', { em: (chunks) => <em>{chunks}</em> })}</p>
      <p>{t.rich('step5.reviewNote', { em: (chunks) => <em>{chunks}</em> })}</p>

      <h2>{t('step6.title')}</h2>
      <p>{t('step6.intro')}</p>
      <p>{t('step6.body')}</p>
      <p>
        {t.rich('step6.lanes', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>
      <Figures
        caption={t('step6.figures.caption')}
        figures={[
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-6.webp',
            alt: t('step6.figures.options.alt'),
            caption: t('step6.figures.options.caption'),
          },
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-6-team-protection.webp',
            alt: t('step6.figures.teamProtection.alt'),
            caption: t('step6.figures.teamProtection.caption'),
          },
          {
            src: 'docs/getting-started-contests/new-contest-wizard-step-6-seeded.webp',
            alt: t('step6.figures.seeded.alt'),
            caption: t('step6.figures.seeded.caption'),
          },
        ]}
      />

      <h2>{t('step7.title')}</h2>
      <p>{t('step7.review')}</p>
      <p>
        {t.rich('step7.create', {
          strong: (chunks) => <strong>{chunks}</strong>,
        })}
      </p>
      <Figure
        caption={t('step7.figure.caption')}
        alt={t('step7.figure.alt')}
        src="docs/getting-started-contests/new-contest-wizard-step-7.webp"
      />

      <h2>{t('windows.title')}</h2>
      <p>{t('windows.intro')}</p>

      <h3>{t('windows.installTitle')}</h3>
      <ol>
        <li>
          {t.rich('windows.install.download', {
            releases: (chunks) => <a href={downloadUrl}>{chunks}</a>,
          })}
        </li>
        <li>{t('windows.install.unzip')}</li>
        <li>
          {t.rich('windows.install.smartScreen', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('windows.install.offline', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
      </ol>
      <p>{t('windows.saveNote')}</p>

      <h3>{t('windows.workflowTitle')}</h3>
      <p>{t('windows.workflowIntro')}</p>
      <ol>
        <li>{t('windows.workflow.one')}</li>
        <li>{t('windows.workflow.two')}</li>
        <li>{t('windows.workflow.three')}</li>
        <li>{t('windows.workflow.four')}</li>
        <li>{t('windows.workflow.five')}</li>
        <li>{t('windows.workflow.six')}</li>
      </ol>
      <p>{t.rich('windows.mikeNote', { em: (chunks) => <em>{chunks}</em> })}</p>

      <h3>{t('windows.differentTitle')}</h3>
      <ul>
        <li>
          {t.rich('windows.different.localFirst', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('windows.different.selfScoring', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('windows.different.publishing', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich('windows.different.syncPage', {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
      </ul>

      <h2>{tc('keepReading')}</h2>
      <p>
        {t.rich('keepReading.body', {
          advancedConfiguration: (chunks) => (
            <Link href="/docs/advanced-configuration">
              <strong>{chunks}</strong>
            </Link>
          ),
        })}
      </p>
    </>
  );
}

import { Link } from '@/i18n/navigation';
import { getTranslations } from 'next-intl/server';

import { ExternalLink } from '@/components/external-link';
import { contestAppUrl } from '@/lib/site';

import styles from './hero.module.css';
import { WorkingTimeDial } from './working-time-dial';

export async function Hero() {
  const t = await getTranslations('hero');
  const tc = await getTranslations('common');
  return (
    <section
      className={`${styles.hero} seams-host`}
      aria-labelledby="hero-title"
    >
      <div className={`seams ${styles.seams}`} aria-hidden="true" />
      <div className={`wrap ${styles.inner}`}>
        <div className={styles.copy}>
          <h1 id="hero-title" className={styles.title}>
            {t('title')}
          </h1>
          <p className={styles.lede}>{t('lede')}</p>
          <div className={styles.actions}>
            <Link href="/results/contests" className="btn btn--primary">
              {tc('findAContest')}
            </Link>
            <ExternalLink
              href={contestAppUrl}
              className="btn btn--ghost btn--on-dark"
              destination={tc('contestApp')}
            >
              {tc('runAContest')}
            </ExternalLink>
          </div>
          <dl className={styles.facts}>
            <div>
              <dt>{t('facts.disciplines.label')}</dt>
              <dd>{t('facts.disciplines.value')}</dd>
            </div>
            <div>
              <dt>{t('facts.runsOn.label')}</dt>
              <dd>{t('facts.runsOn.value')}</dd>
            </div>
            <div>
              <dt>{t('facts.scoring.label')}</dt>
              <dd>{t('facts.scoring.value')}</dd>
            </div>
            <div>
              <dt>{t('facts.results.label')}</dt>
              <dd>{t('facts.results.value')}</dd>
            </div>
          </dl>
        </div>
        <div className={styles.instrument}>
          <WorkingTimeDial />
        </div>
      </div>
    </section>
  );
}

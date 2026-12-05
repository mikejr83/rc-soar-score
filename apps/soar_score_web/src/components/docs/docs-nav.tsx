'use client';

import { Link, usePathname } from '@/i18n/navigation';
import { useTranslations } from 'next-intl';

import { useWide } from '@/components/use-wide';

import styles from './docs.module.css';
import { guidesTopics, helpTopics } from './topics';

/** The docs sub-navigation; a sidebar on desktop, a collapsed menu on a phone. */
export function DocsNav() {
  const pathname = usePathname();
  const wide = useWide();
  const t = useTranslations('docsNav');
  const tc = useTranslations('common');
  const current = (href: string) =>
    pathname === href || (href !== '/docs' && pathname.startsWith(`${href}/`))
      ? 'page'
      : undefined;
  const item = (href: string, label: string) => (
    <li key={href}>
      <Link href={href} aria-current={current(href)}>
        {label}
      </Link>
    </li>
  );
  return (
    <nav aria-label={tc('siteNav.docs')} className={styles.sidebar}>
      <details open={wide || undefined}>
        <summary>{t('summary')}</summary>
        <ul className={styles.navList}>
          {item('/docs', tc('siteNav.docsTitle'))}
        </ul>
        <div className={styles.navGroup}>
          <div className="eyebrow">{t('guides')}</div>
          <ul className={styles.navList}>
            {guidesTopics.map((topic) =>
              item(topic.href, tc(`docsTopics.${topic.key}`)),
            )}
            {item(
              '/docs/participant-scoring/disciplines/f5j',
              t('f5jQuickReference'),
            )}
          </ul>
        </div>
        <div className={styles.navGroup}>
          <div className="eyebrow">{t('reference')}</div>
          <ul className={styles.navList}>
            {helpTopics.map((topic) =>
              item(topic.href, tc(`docsTopics.${topic.key}`)),
            )}
          </ul>
        </div>
        <div className={styles.navGroup}>
          <div className="eyebrow">{t('help')}</div>
          <ul className={styles.navList}>
            {item('/support', tc('requestSupportTitle'))}
          </ul>
        </div>
      </details>
    </nav>
  );
}

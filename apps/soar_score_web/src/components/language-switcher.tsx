'use client';

import { useLocale } from 'next-intl';
import { useSearchParams } from 'next/navigation';

import { getPathname, usePathname } from '@/i18n/navigation';
import { routing, type Locale } from '@/i18n/routing';

import styles from './language-switcher.module.css';

const languageNames: Record<Locale, string> = {
  en: 'English',
  es: 'Español',
  de: 'Deutsch',
  fr: 'Français',
  it: 'Italiano',
};

export function LanguageSwitcher() {
  const locale = useLocale();
  const pathname = usePathname();
  const search = useSearchParams().toString();

  return (
    <details className={styles.switcher}>
      <summary aria-label={`Language / Idioma: ${languageNames[locale as Locale]}`}>
        {locale.toUpperCase()}
      </summary>
      <div className={styles.options} role="group" aria-label="Language / Idioma">
        {routing.locales.map((targetLocale) => (
          <a
            key={targetLocale}
            href={`${getPathname({ href: pathname, locale: targetLocale })}${search ? `?${search}` : ''}`}
            hrefLang={targetLocale}
            lang={targetLocale}
            aria-current={locale === targetLocale ? 'page' : undefined}
            className={styles.language}
          >
            {languageNames[targetLocale]}
          </a>
        ))}
      </div>
    </details>
  );
}

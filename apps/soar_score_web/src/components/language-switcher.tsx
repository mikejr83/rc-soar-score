'use client';

import { useLocale } from 'next-intl';
import { useSearchParams } from 'next/navigation';

import { getPathname, usePathname } from '@/i18n/navigation';

import styles from './language-switcher.module.css';

const languages = [
  { locale: 'en', label: 'EN', name: 'English' },
  { locale: 'es', label: 'ES', name: 'Español' },
] as const;

export function LanguageSwitcher() {
  const locale = useLocale();
  const pathname = usePathname();
  const search = useSearchParams().toString();

  return (
    <div className={styles.switcher} role="group" aria-label="Language / Idioma">
      {languages.map((language) => (
        <a
          key={language.locale}
          href={`${getPathname({ href: pathname, locale: language.locale })}${search ? `?${search}` : ''}`}
          hrefLang={language.locale}
          lang={language.locale}
          aria-label={language.name}
          aria-current={locale === language.locale ? 'page' : undefined}
          className={styles.language}
        >
          {language.label}
        </a>
      ))}
    </div>
  );
}

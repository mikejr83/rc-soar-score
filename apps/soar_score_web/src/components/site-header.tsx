import { Suspense } from "react";

import { Link } from "@/i18n/navigation";
import { getTranslations } from "next-intl/server";

import { contestAppUrl, primaryNav, siteName } from "@/lib/site";

import { ExternalLink } from "./external-link";

import { BrandLockup } from "./brand-logo";
import { LanguageSwitcher } from "./language-switcher";
import { ThemeToggle } from "./theme-toggle";
import styles from "./site-header.module.css";

/**
 * The instrument-panel header shared by every page: the mark and name home
 * link, the primary navigation, the theme switch and the Sign in link out
 * to the contest administration app (the site has no sign-in of its own, #464).
 *
 * On a phone, Contests stays one tap away beside a native `<details>` menu
 * that needs no JavaScript.
 */
export async function SiteHeader() {
  const t = await getTranslations("siteHeader");
  const tc = await getTranslations("common");
  return (
    <header className={styles.header}>
      <a href="#main" className={styles.skip}>
        {t("skipToContent")}
      </a>
      <div className={`wrap ${styles.inner}`}>
        <Link
          href="/"
          className={styles.home}
          aria-label={t("home", { siteName })}
        >
          <BrandLockup height={44} onDark compact priority className={styles.lockup} />
        </Link>

        <nav className={styles.nav} aria-label={t("primaryNavAria")}>
          <ul className={styles.links}>
            {primaryNav.map((item) => (
              <li key={item.href}>
                <Link href={item.href}>{tc(`siteNav.${item.key}`)}</Link>
              </li>
            ))}
          </ul>
          <Suspense fallback={null}>
            <LanguageSwitcher />
          </Suspense>
          <ThemeToggle />
            <ExternalLink
              className={`btn btn--ghost btn--sm btn--on-dark ${styles.login}`}
              href={contestAppUrl}
              destination={tc("contestApp")}
            >
              {t("signIn")}
            </ExternalLink>
        </nav>

        <div className={styles.compact}>
            <Link
              href="/results/contests"
              className={`btn btn--ghost btn--sm btn--on-dark`}
            >
              {tc("siteNav.contests")}
            </Link>
          <ThemeToggle />
          <details className={styles.menu}>
            <summary className={styles.menuButton} aria-label={t("menuAria")}>
              <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" aria-hidden="true">
                <path d="M4 7h16M4 12h16M4 17h16" />
              </svg>
            </summary>
            <nav aria-label={t("compactNavAria")} className={styles.sheet}>
              <ul>
                <li>
                  <Link href="/">{t("homeLink")}</Link>
                </li>
                {primaryNav.map((item) => (
                  <li key={item.href}>
                    <Link href={item.href}>{tc(`siteNav.${item.key}`)}</Link>
                  </li>
                ))}
                <li>
                  <ExternalLink href={contestAppUrl} destination={tc("contestApp")}>
                    {t("signInOrRegister")}
                  </ExternalLink>
                </li>
                <li className={styles.languageItem}>
                  <Suspense fallback={null}>
                    <LanguageSwitcher />
                  </Suspense>
                </li>
              </ul>
            </nav>
          </details>
        </div>
      </div>
    </header>
  );
}

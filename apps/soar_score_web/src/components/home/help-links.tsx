import { Link } from "@/i18n/navigation";
import { getTranslations } from "next-intl/server";

import { Reveal } from "@/components/reveal";

import styles from "./help-links.module.css";

const topics = [
  { id: "director", href: "/docs/getting-started-contests" },
  { id: "pilot", href: "/docs/participant-scoring" },
  { id: "accounts", href: "/docs/user-accounts" },
  { id: "results", href: "/docs/contests-and-scores" },
] as const;

export async function HelpLinks() {
  const t = await getTranslations("help");
  return (
    <section className={`section ${styles.help}`} aria-labelledby="help-title">
      <div className="wrap">
        <Reveal className={styles.head}>
          <p className="eyebrow">
            <b>04</b> · {t("eyebrow")}
          </p>
          <h2 id="help-title">{t("title")}</h2>
          <p className="lede">{t("lede")}</p>
        </Reveal>
        <ul className={styles.grid}>
          {topics.map((topic, i) => (
            <Reveal key={topic.id} as="li" delay={i * 70}>
              <Link href={topic.href} className={`card ${styles.topic}`}>
                <span className="eyebrow">{t(`topics.${topic.id}.who`)}</span>
                <span className={styles.title}>{t(`topics.${topic.id}.title`)}</span>
                <svg className={styles.check} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                  <rect x="3" y="3" width="18" height="18" rx="4" />
                  <path className={styles.tick} pathLength="1" d="M7 12.5l3.5 3.5L17 9" />
                </svg>
                <span className={styles.copy}>{t(`topics.${topic.id}.copy`)}</span>
                <svg className={styles.arrow} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
                  <path d="M4 12h16M13 5l7 7-7 7" />
                </svg>
              </Link>
            </Reveal>
          ))}
        </ul>
        <Reveal className={styles.support} delay={300}>
          <Link href="/support" className="btn btn--ghost">
            {t("support")}
          </Link>
          <Link href="/docs" className="btn btn--ghost">
            {t("allDocs")}
          </Link>
        </Reveal>
      </div>
    </section>
  );
}

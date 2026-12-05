"use client";

import { useTranslations } from "next-intl";
import { Link } from "@/i18n/navigation";
import { useEffect } from "react";

import { resultsPath } from "@/lib/results/paths";

import styles from "./results.module.css";

/** Unknown or delisted contest (plan/ui/public-site/contest-not-found.md). */
export function ContestNotFound() {
  const t = useTranslations("results.contest.notFound");
  const tdc = useTranslations("docsCards");
  const th = useTranslations("siteHeader");
  return (
    <div className={`card ${styles.notice}`}>
      <p className="eyebrow">{t.rich("eyebrow", { b: (chunks) => <b>{chunks}</b> })}</p>
      <h1>{t("title")}</h1>
      <p>{t("intro")}</p>
      <ul>
        <li>{t("reasonAddress")}</li>
        <li>{t("reasonUnpublished")}</li>
        <li>{t("reasonRemoved")}</li>
      </ul>
      <div className={styles.actions}>
        <Link href={resultsPath} className="btn btn--primary">
          {tdc("topics.searchContests.label")}
        </Link>
        <Link href="/" className="btn btn--ghost">
          {th("homeLink")}
        </Link>
      </div>
    </div>
  );
}

const recheckMinutes = 15;

/** Exists but is pending or private; re-checks every 15 minutes. */
export function ContestNotVisible({ onRecheck }: { onRecheck: () => void }) {
  const t = useTranslations("results.contest.notVisible");
  useEffect(() => {
    const timer = setInterval(onRecheck, recheckMinutes * 60_000);
    return () => clearInterval(timer);
  }, [onRecheck]);
  return (
    <div className={`card ${styles.notice}`}>
      <p className="eyebrow">{t.rich("eyebrow", { b: (chunks) => <b>{chunks}</b> })}</p>
      <h1>{t("title")}</h1>
      <p>{t("pending")}</p>
      <p>{t("recheck", { minutes: recheckMinutes })}</p>
      <div className={styles.actions}>
        <button type="button" className="btn btn--ghost" onClick={onRecheck}>
          {t("checkNow")}
        </button>
      </div>
    </div>
  );
}

export function ContestLoadFailed({ message, onRetry }: { message: string; onRetry: () => void }) {
  const t = useTranslations("results.contest.loadFailed");
  return (
    <div className={`card ${styles.failed}`} role="alert">
      <p>{t("message", { message })}</p>
      <button type="button" className="btn btn--primary" onClick={onRetry}>
        {t("tryAgain")}
      </button>
    </div>
  );
}

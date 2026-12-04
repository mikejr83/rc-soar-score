import { Link } from "@/i18n/navigation";
import { getTranslations } from "next-intl/server";
import { notFound } from "next/navigation";
import type { Metadata } from "next";

import { TopicCards } from "@/components/docs/bits";
import styles from "@/components/docs/docs.module.css";
import { landingLinks } from "@/components/docs/topics";
import { isLocale } from "@/i18n/routing";
import { pageMetadata } from "@/lib/page-metadata";

export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string }>;
}): Promise<Metadata> {
  const { locale } = await params;
  if (!isLocale(locale)) notFound();
  const t = await getTranslations({
    locale,
    namespace: "docsLanding",
  });
  const tc = await getTranslations({ locale, namespace: "common" });
  return pageMetadata(tc("siteNav.docsTitle"), t("lede"));
}

export default async function DocsLandingPage() {
  const t = await getTranslations("docsLanding");
  const tc = await getTranslations("common");
  return (
    <>
      <p className="eyebrow">
        {t.rich("eyebrow", { b: (chunks) => <b>{chunks}</b> })}
      </p>
      <h1>{tc("siteNav.docsTitle")}</h1>
      <p className="lede">{t("lede")}</p>

      <h2>{t("gettingStarted")}</h2>
      <ol>
        <li>
          {t.rich("gettingStartedItems.watching", {
            strong: (chunks) => <strong>{chunks}</strong>,
            link: (chunks) => <Link href="/results/contests">{chunks}</Link>,
          })}
        </li>
        <li>
          {t.rich("gettingStartedItems.flying", {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
        <li>
          {t.rich("gettingStartedItems.running", {
            strong: (chunks) => <strong>{chunks}</strong>,
          })}
        </li>
      </ol>

      <h2>{t("whereToGo")}</h2>
      <TopicCards topics={landingLinks} />

      <h2>{t("faq")}</h2>
      <div className={styles.faq}>
        <details>
          <summary>{t("faqItems.account.q")}</summary>
          <p>{t("faqItems.account.a")}</p>
        </details>
        <details>
          <summary>{t("faqItems.notShown.q")}</summary>
          <p>{t("faqItems.notShown.a")}</p>
        </details>
        <details>
          <summary>{t("faqItems.standings.q")}</summary>
          <p>{t("faqItems.standings.a")}</p>
        </details>
        <details>
          <summary>{t("faqItems.struckThrough.q")}</summary>
          <p>{t("faqItems.struckThrough.a")}</p>
        </details>
        <details>
          <summary>{t("faqItems.lostInvitation.q")}</summary>
          <p>{t("faqItems.lostInvitation.a")}</p>
        </details>
      </div>
    </>
  );
}

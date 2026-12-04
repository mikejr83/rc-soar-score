import { getTranslations } from "next-intl/server";
import { notFound } from "next/navigation";
import type { Metadata } from "next";

import { SupportForm } from "@/components/support/support-form";
import { isLocale } from "@/i18n/routing";
import { pageMetadata } from "@/lib/page-metadata";

export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string }>;
}): Promise<Metadata> {
  const { locale } = await params;
  if (!isLocale(locale)) notFound();
  const t = await getTranslations({ locale, namespace: "support" });
  const tc = await getTranslations({ locale, namespace: "common" });
  return pageMetadata(tc("siteNav.support"), t("lede1"));
}

/** Support request page (`/support`, plan/ui/public-site/support.md). */
export default async function SupportPage() {
  const t = await getTranslations("support");
  const tc = await getTranslations("common");
  return (
    <div className="wrap wrap--narrow section--tight" style={{ paddingBlock: 40 }}>
      <p className="eyebrow">
        {t.rich("eyebrow", { b: (chunks) => <b>{chunks}</b> })}
      </p>
      <h1 style={{ marginTop: 8 }}>{tc("requestSupport")}</h1>
      <p className="lede" style={{ marginTop: 16 }}>
        {t("lede1")}
      </p>
      <p className="lede" style={{ marginTop: 12 }}>
        {t("lede2")}
      </p>
      <SupportForm />
    </div>
  );
}

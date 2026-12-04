import type { Metadata } from "next";
import { getTranslations } from "next-intl/server";
import { notFound } from "next/navigation";

import { ClosingCta } from "@/components/home/closing-cta";
import { FlightPlan } from "@/components/home/flight-plan";
import { HelpLinks } from "@/components/home/help-links";
import { Hero } from "@/components/home/hero";
import { ScoreAnatomy } from "@/components/home/score-anatomy";
import { Stations } from "@/components/home/stations";
import { isLocale, routing } from "@/i18n/routing";
import { pageMetadata } from "@/lib/page-metadata";
import { siteUrl } from "@/lib/site";

export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string }>;
}): Promise<Metadata> {
  const { locale } = await params;
  if (!isLocale(locale)) notFound();
  const t = await getTranslations({ locale, namespace: "hero" });
  const languages = Object.fromEntries(
    routing.locales.map((supported) => [
      supported,
      supported === 'en' ? siteUrl : `${siteUrl}/${supported}`,
    ]),
  );
  return {
    ...pageMetadata(t("title"), t("lede")),
    alternates: {
      canonical: locale === "es" ? `${siteUrl}/es` : siteUrl,
      languages,
    },
  };
}

/**
 * Homepage (plan/ui/public-site/homepage.md): what RC Soar Score is, the
 * three navigation elements (Contests, Documentation, Sign in) and the product
 * story, in the order a visitor asks the questions.
 */
export default function HomePage() {
  return (
    <>
      <Hero />
      <Stations />
      <FlightPlan />
      <ScoreAnatomy />
      <HelpLinks />
      <ClosingCta />
    </>
  );
}

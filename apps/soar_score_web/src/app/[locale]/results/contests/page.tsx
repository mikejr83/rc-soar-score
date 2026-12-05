import { getTranslations } from "next-intl/server";
import { notFound } from "next/navigation";
import type { Metadata } from "next";
import { Suspense } from "react";

import { ContestSearch } from "@/components/results/contest-search";
import { Skeleton } from "@/components/results/skeleton";
import { isLocale } from "@/i18n/routing";
import { pageMetadata } from "@/lib/page-metadata";

export async function generateMetadata({
  params,
}: {
  params: Promise<{ locale: string }>;
}): Promise<Metadata> {
  const { locale } = await params;
  if (!isLocale(locale)) notFound();
  const t = await getTranslations({ locale, namespace: "results.search" });
  return pageMetadata(t("meta.title"), t("meta.description"));
}

export default function ContestsPage() {
  return (
    <Suspense
      fallback={
        <div className="wrap section--tight">
          <Skeleton rows={6} />
        </div>
      }
    >
      <ContestSearch />
    </Suspense>
  );
}

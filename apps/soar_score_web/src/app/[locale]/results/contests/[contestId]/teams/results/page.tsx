import { getTranslations } from "next-intl/server";
import type { Metadata } from "next";

import { ContestView } from "@/components/results/contest-view";
import { pageMetadata } from "@/lib/page-metadata";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("results.contest");
  return pageMetadata(t("meta.teams"));
}

/** Team Scores as of the latest round with scores. */
export default function TeamResultsPage() {
  return <ContestView view="teams" />;
}

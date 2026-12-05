import { getTranslations } from "next-intl/server";
import type { Metadata } from "next";

import { ContestView } from "@/components/results/contest-view";
import { parseRound } from "@/lib/results/round-param";
import { pageMetadata } from "@/lib/page-metadata";

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("results.contest");
  return pageMetadata(t("meta.teams"));
}

/** Team Scores as of a round. */
export default async function TeamResultsRoundPage({
  params,
}: {
  params: Promise<{ roundNumber: string }>;
}) {
  const { roundNumber } = await params;
  return <ContestView view="teams" round={parseRound(roundNumber)} />;
}

import { getTranslations } from "next-intl/server";
import type { Metadata } from "next";
import type { ReactNode } from "react";

import { ContestProvider } from "@/components/results/contest-provider";
import { pageMetadata } from "@/lib/page-metadata";

/** Every view and round of one contest shares the loaded publication. */
export default async function ContestLayout({
  params,
  children,
}: {
  params: Promise<{ contestId: string }>;
  children: ReactNode;
}) {
  const { contestId } = await params;
  return <ContestProvider contestId={contestId}>{children}</ContestProvider>;
}

export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("results.contest");
  return pageMetadata(t("meta.title"));
}

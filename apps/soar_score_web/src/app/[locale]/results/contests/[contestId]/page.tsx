import { getTranslations } from "next-intl/server";
import type { Metadata } from "next";

import { ContestView } from "@/components/results/contest-view";
import { pageMetadata } from "@/lib/page-metadata";

// The contest name is only known in the browser (the page reads the API client-side), so previews use a generic title.
export async function generateMetadata(): Promise<Metadata> {
  const t = await getTranslations("results.contest");
  return pageMetadata(t("meta.title"), t("meta.description"));
}

/** Overall Individual Results as of the latest round with scores. */
export default function ContestPage() {
  return <ContestView view="overall" />;
}

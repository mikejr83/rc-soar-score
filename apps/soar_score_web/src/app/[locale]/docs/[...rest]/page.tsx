import { redirect } from "@/i18n/navigation";

/** Anything else under /docs goes to the docs not-found page (docs-help.md). */
export default async function DocsCatchAll({
  params,
}: {
  params: Promise<{ locale: 'en' | 'es' }>;
}) {
  const { locale } = await params;
  redirect({ href: "/docs/not-found", locale });
}

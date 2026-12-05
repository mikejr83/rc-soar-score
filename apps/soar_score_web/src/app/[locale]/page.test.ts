import { describe, expect, it, vi } from "vitest";

import { routing } from "@/i18n/routing";
import { siteUrl } from "@/lib/site";

import { generateMetadata } from "./page";

vi.mock("next-intl/server", () => ({
  getTranslations: async () => (key: string) => key,
}));
vi.mock("next/navigation", () => ({ notFound: () => { throw new Error("not found"); } }));
vi.mock("@/components/home/closing-cta", () => ({ ClosingCta: () => null }));
vi.mock("@/components/home/flight-plan", () => ({ FlightPlan: () => null }));
vi.mock("@/components/home/help-links", () => ({ HelpLinks: () => null }));
vi.mock("@/components/home/hero", () => ({ Hero: () => null }));
vi.mock("@/components/home/score-anatomy", () => ({ ScoreAnatomy: () => null }));
vi.mock("@/components/home/stations", () => ({ Stations: () => null }));

describe("homepage metadata", () => {
  it("uses each locale's homepage URL as its canonical and alternate", async () => {
    for (const locale of routing.locales) {
      const expected = locale === routing.defaultLocale ? siteUrl : `${siteUrl}/${locale}`;
      const metadata = await generateMetadata({ params: Promise.resolve({ locale }) });

      expect(metadata.alternates?.canonical).toBe(expected);
      expect(metadata.alternates?.languages).toMatchObject({ [locale]: expected });
    }
  });
});

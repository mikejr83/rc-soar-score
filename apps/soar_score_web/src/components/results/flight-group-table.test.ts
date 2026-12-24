import { createElement } from "react";
import { renderToStaticMarkup } from "react-dom/server";
import { NextIntlClientProvider } from "next-intl";
import { describe, expect, test } from "vitest";

import { fakeResPublication } from "@/lib/results/__fixtures__/fake-res-publication";
import { disciplineHasLanding } from "@/lib/results/paths";
import { PublishedContest } from "@/lib/results/published-contest";
import en from "@/messages/en.json";

import { FlightGroupTable } from "./flight-group-table";

/** Round 1 of the class as the flight groups view shows it. */
function render(discipline: "F3L" | "F5L"): string {
  const contest = new PublishedContest(fakeResPublication(discipline));
  const [group] = contest.flightGroupsOf(1);
  return renderToStaticMarkup(
    createElement(
      NextIntlClientProvider,
      { locale: "en", messages: en, children: undefined } as never,
      createElement(FlightGroupTable, {
        group,
        hasLanding: disciplineHasLanding(contest.disciplineType),
        fields: contest.scoreFields,
      }),
    ),
  );
}

/** The text between the tags: every second piece of the markup split at its angle brackets. */
const text = (html: string) =>
  html
    .split(/[<>]/)
    .filter((_, i) => i % 2 === 0)
    .join("")
    .trim();
const headings = (html: string) => [...html.matchAll(/<th [^>]*>(.*?)<\/th>/g)].map((m) => text(m[1]));

/** The cells of the row of [name], by column heading. */
function row(html: string, name: string): Record<string, string> {
  const body = html.split("<tbody>")[1];
  const line = body.split("<tr").find((r) => r.includes(name))!;
  const cells = [...line.matchAll(/<td[^>]*>(.*?)<\/td>/g)].map((m) => text(m[1]));
  return Object.fromEntries(headings(html).map((h, i) => [h, cells[i]]));
}

describe("the flight groups of F3L and F5L", () => {
  test("F3L shows time, landing and its flags, and no launch height", () => {
    expect(headings(render("F3L"))).toEqual([
      "Name",
      "Country",
      "Time",
      "Landing",
      "Late Landing",
      "No Landing Bonus",
      "Out of Bounds",
      "Over 30 Seconds Late",
      "Points",
      "Score",
      "Penalty",
    ]);
  });

  test("F5L adds the launch limiter", () => {
    const html = render("F5L");
    expect(headings(html)).toContain("Launch Limiter Invalid");
    expect(html).not.toContain("Launch Height");
    expect(html).not.toContain("Motor Restart");
  });

  test("a normal flight shows its landing score", () => {
    const smith = row(render("F3L"), "Smith");
    expect(smith.Landing).toBe("100");
    expect(smith.Points).toBe("812");
    expect(smith.Score).toBe("1000");
    expect(smith["Late Landing"]).toBe("-");
  });

  test("a late landing keeps its points and scores no landing", () => {
    const adams = row(render("F3L"), "Adams");
    expect(adams.Landing).toBe("0");
    expect(adams.Points).toBe("600");
    expect(adams["Late Landing"]).toBe("✓Late Landing: yes");
  });

  test("no landing bonus has its own column and scores no landing", () => {
    for (const html of [render("F3L"), render("F5L")]) {
      const cooper = row(html, "Cooper");
      expect(cooper.Landing).toBe("0");
      expect(cooper.Points).toBe("590");
      expect(cooper["No Landing Bonus"]).toBe("✓No Landing Bonus: yes");
      expect(cooper["Late Landing"]).toBe("-");
      expect(row(html, "Adams")["No Landing Bonus"]).toBe("-");
    }
  });

  test("each zero condition reads as words", () => {
    const f3l = render("F3L");
    expect(row(f3l, "Baker")["Out of Bounds"]).toBe("✓Out of Bounds: yes");
    expect(row(f3l, "Waters")["Over 30 Seconds Late"]).toBe("✓Over 30 Seconds Late: yes");
    const f5l = render("F5L");
    expect(row(f5l, "Young")["Launch Limiter Invalid"]).toBe("✓Launch Limiter Invalid: yes");
    for (const html of [f3l, f5l]) {
      expect(row(html, "Baker").Score).toBe("0");
      expect(html).not.toContain("overflight_gt_30s");
    }
  });

  test("the contest names its class and has standings", () => {
    for (const discipline of ["F3L", "F5L"] as const) {
      const contest = new PublishedContest(fakeResPublication(discipline));
      expect(contest.header.discipline).toBe(discipline);
      expect(contest.rowsAsOf(1).map((r) => r.lastName).slice(0, 2)).toEqual(["Smith", "Adams"]);
    }
  });
});

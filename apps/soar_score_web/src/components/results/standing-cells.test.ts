import { createElement } from "react";
import { renderToStaticMarkup } from "react-dom/server";
import { NextIntlClientProvider } from "next-intl";
import { expect, test, vi } from "vitest";

import { PublishedContest, type PilotStandingRow } from "@/lib/results/published-contest";
import { fakePublication, fakeContestId } from "@/lib/results/__fixtures__/fake-publication";

import en from "@/messages/en.json";

import { PilotCells } from "./standing-cells";

// The localized router needs the Next.js runtime; a plain anchor is enough here.
vi.mock("@/i18n/navigation", () => ({
  Link: ({ href, className, children }: { href: unknown; className?: string; children?: unknown }) =>
    createElement("a", { href: String(href), className }, children as never),
}));

/** A row for a pilot retired from round 2 with no score in rounds 2 and 3. */
function retiredRow(dropped: number[], withDraw = false): PilotStandingRow {
  const dto = fakePublication();
  const baker = dto.participants!.find((p) => p.pilot_key === "baker")!;
  baker.retired_at_round = 2;
  dto.scores = (dto.scores ?? []).filter((s) => !(s.pilot_key === "baker" && Number(s.round) >= 2));
  if (withDraw) {
    const rounds = dto.matrix!.rounds as Record<string, unknown>[];
    for (let r = 1; r <= 3; r++) {
      let round = rounds.find((x) => x.round === r);
      if (!round) rounds.push((round = { round: r }));
      round.assignments = [{ pilot_key: "baker", group: 1, re_flight: null, flight_kind: "original" }];
    }
  }
  const row = new PublishedContest(dto).rowsAsOf(3).find((r) => r.lastName === "Baker")!;
  return { ...row, droppedRounds: new Set(dropped) };
}

function render(row: PilotStandingRow): string {
  return renderToStaticMarkup(
    createElement(
      NextIntlClientProvider,
      { locale: "en", messages: en, children: undefined } as never,
      createElement("table", null, createElement("tbody", null, createElement("tr", null, createElement(PilotCells, { row, contestId: fakeContestId, round: 3 })))),
    ),
  );
}

const cells = (html: string) => html.split("<td").slice(1);

test("a retired round is a 0 with R, a retirement description and no flight link", () => {
  const [, , , , , r1, r2, r3] = cells(render(retiredRow([])));
  expect(r1).toContain("<a");
  for (const cell of [r2, r3]) {
    expect(cell).toContain(">R<");
    expect(cell).toContain("retired, counts as 0");
    expect(cell).not.toContain("<a");
    expect(cell).not.toContain("dropped round");
  }
});

test("a dropped retired round keeps the dropped star, strike and screen-reader text", () => {
  const [, , , , , , r2, r3] = cells(render(retiredRow([2])));
  expect(r2).toContain(">*<");
  expect(r2).toContain(">R<");
  expect(r2).toContain("retired, counts as 0");
  expect(r2).toContain("(dropped round)");
  expect(r2).not.toContain("<a");
  expect(r3).not.toContain("(dropped round)");
});

test("a missed round before retirement stays a dash", () => {
  const dto = fakePublication();
  const baker = dto.participants!.find((p) => p.pilot_key === "baker")!;
  baker.retired_at_round = 3;
  dto.scores = (dto.scores ?? []).filter((s) => !(s.pilot_key === "baker" && Number(s.round) === 2));
  const row = new PublishedContest(dto).rowsAsOf(3).find((r) => r.lastName === "Baker")!;
  const [, , , , , , r2] = cells(render(row));
  expect(r2).toContain(">-<");
  expect(r2).not.toContain(">R<");
});

test("a retired round links to the group the pilot was drawn into", () => {
  const [, , , , , , r2, r3] = cells(render(retiredRow([], true)));
  for (const [cell, round] of [[r2, 2], [r3, 3]] as const) {
    expect(cell).toContain(`/rounds/${round}/flight-groups?pilot=baker`);
    expect(cell).toContain("retired, counts as 0");
  }
});

test("a round missed without retiring keeps a plain dash that links to the drawn group", () => {
  const dto = fakePublication();
  dto.scores = (dto.scores ?? []).filter((s) => !(s.pilot_key === "baker" && Number(s.round) === 2));
  const round = (dto.matrix!.rounds as Record<string, unknown>[]).find((x) => x.round === 3)!;
  round.assignments = [];
  (dto.matrix!.rounds as Record<string, unknown>[]).push({
    round: 2,
    assignments: [{ pilot_key: "baker", group: 1, re_flight: null, flight_kind: "original" }],
  });
  const row = new PublishedContest(dto).rowsAsOf(3).find((r) => r.lastName === "Baker")!;
  const [, , , , , , r2] = cells(render(row));
  expect(r2).toContain("/rounds/2/flight-groups?pilot=baker");
  expect(r2).toContain(">-<");
  expect(r2).toContain("Baker, Round 2");
  expect(r2).not.toContain(">R<");
  expect(r2).not.toContain("retired");
});

import { createElement } from "react";
import { renderToStaticMarkup } from "react-dom/server";
import { NextIntlClientProvider } from "next-intl";
import { expect, test } from "vitest";

import { PublishedContest } from "@/lib/results/published-contest";
import { fakePublication } from "@/lib/results/__fixtures__/fake-publication";

import en from "@/messages/en.json";
import es from "@/messages/es.json";

import { ReFlightDetail } from "./re-flight-detail";

test("a re-flight is named by the group it re-flies, not the group it was flown in", () => {
  const dto = fakePublication();
  dto.matrix = {
    rounds: [
      {
        round: 1,
        re_flights: [
          { sequence: 1, type: "refly_entire_group", source_group: 1, group: 3, status: "finalized", claimants: [] },
          { sequence: 1, type: "refly_entire_group", source_group: 2, group: 4, status: "finalized", claimants: [] },
        ],
      },
    ],
  };
  const flight = (group: number, sequence: number, reflight?: number) => ({
    round: 1,
    group,
    re_flight: reflight ?? null,
    flight_kind: reflight ? "re_flight" : "original",
    flight_sequence: sequence,
    pilot_key: "baker",
    selected: sequence === 2,
    group_score: 900,
  });
  dto.scores = [flight(1, 1), flight(3, 2, 1)];
  const c = new PublishedContest(dto);
  const render = (locale: string, messages: object) =>
    renderToStaticMarkup(
      createElement(
        NextIntlClientProvider,
        { locale, messages, children: undefined } as never,
        createElement(ReFlightDetail, {
          round: 1,
          pilot: c.pilotRoundDetail(1, "baker"),
          reFlights: c.reFlightsOf(1),
        }),
      ),
    );
  const html = render("en", en);
  expect(render("es", es)).toContain("Grupo 1, revuelo 1 (volado en el grupo 3)");
  expect(html).toContain("Group 1, re-flight 1 (flown in group 3)");
  expect(html).toContain("Group 2, re-flight 1");
  expect(html).not.toContain("Group 3, re-flight 1");
});

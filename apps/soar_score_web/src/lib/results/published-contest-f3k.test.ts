import { describe, expect, test } from "vitest";

import { fakeF3kPublication } from "./__fixtures__/fake-f3k-publication";
import { fakePublication } from "./__fixtures__/fake-publication";
import { PublishedContest } from "./published-contest";

const now = new Date(Date.UTC(2026, 9, 12));
const contest = new PublishedContest(fakeF3kPublication(), now);

const flightOf = (round: number, pilotKey: string) =>
  contest
    .flightGroupsOf(round)
    .flatMap((g) => g.flights)
    .find((f) => f.pilotKey === pilotKey)!;

describe("F3K tasks and attempts (#1329)", () => {
  test("each round names its task, with its variant and values", () => {
    expect(contest.taskOf(1)).toEqual({
      code: "B7",
      name: "B: Last two flights",
      letter: "B",
      variant: 7,
      workingTimeSeconds: 420,
      attemptCount: 2,
      attemptMaxSeconds: [180, 180],
      launches: undefined,
    });
    expect(contest.taskOf(3)).toMatchObject({ workingTimeSeconds: undefined, launches: 3 });
    expect(contest.taskOf(4)).toMatchObject({ attemptCount: 3, attemptMaxSeconds: undefined });
    expect(contest.taskOf(9)).toBeUndefined();
  });

  test("a capped time, a zero and an attempt not flown stay distinct", () => {
    expect(flightOf(1, "smith").attempts![0]).toEqual({ number: 1, entered: 181.4, counted: 180 });
    expect(flightOf(1, "baker").attempts![1]).toEqual({ number: 2, entered: 0, counted: 0 });
    expect(flightOf(1, "waters").attempts![1]).toEqual({ number: 2, entered: undefined, counted: undefined });
  });

  test("a re-flight keeps both flights, and the granted one has no attempts", () => {
    const flights = contest.pilotRoundDetail(3, "waters")!.flights;
    expect(flights.map((f) => f.attempts!.length)).toEqual([0, 3]);
    expect(flights[0].isGranted).toBe(true);
  });

  test("a publication without tasks or attempts still reads", () => {
    const f5j = new PublishedContest(fakePublication(), now);
    expect(f5j.taskOf(1)).toBeUndefined();
    expect(f5j.flightGroupsOf(1)[0].flights[0].attempts).toBeUndefined();
  });
});

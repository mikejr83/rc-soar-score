import { afterEach, describe, expect, it, vi } from "vitest";

import { fakeContestId, fakePublication } from "./__fixtures__/fake-publication";
import { loadContest, loadCurrentContest, type ContestLoadResult } from "./contest-load";
import type { PublicPublication } from "./publication";

function answer(status: number, body: unknown) {
  vi.stubGlobal(
    "fetch",
    vi.fn(async () => new Response(JSON.stringify(body), { status, headers: { "content-type": "application/json" } })),
  );
}

afterEach(() => vi.unstubAllGlobals());

function f3jPublication(corrected = false): PublicPublication {
  // The director entered A, B, C. The server returns C, A, B in the score
  // array and B, C, A in standings, regardless of place.
  const groupScores = {
    a: corrected ? 1000 : 800,
    b: corrected ? 950 : 1000,
    c: corrected ? 855 : 900,
  };
  const rawScores = { a: corrected ? 600 : 456, b: 570, c: 513 };
  const places = { a: corrected ? 1 : 3, b: corrected ? 2 : 1, c: corrected ? 3 : 2 };
  const fixture = fakePublication({ discipline: "F3J", teams: false });
  return {
    publication_id: fakeContestId,
    visibility: fixture.visibility,
    published_at: fixture.published_at,
    contest: { ...fixture.contest, name: "F3J Open" },
    discipline_type: fixture.discipline_type,
    calculation_version: "f3j-1",
    projection_revision: corrected ? 2 : 1,
    participants: [
      { pilot_key: "a", details: { first_name: "Sam", last_name: "Adams" } },
      { pilot_key: "b", details: { first_name: "Sam", last_name: "Baker" } },
      { pilot_key: "c", details: { first_name: "Lee", last_name: "Cole" } },
    ],
    scores: (["c", "a", "b"] as const).map((key) => ({
      pilot_key: key, round: 1, group: 1, raw_points: rawScores[key], group_score: groupScores[key],
    })),
    standings: {
      rounds: [{
        as_of_round: 1,
        pilots: (["b", "c", "a"] as const).map((key) => ({
          pilot_key: key, place: places[key], overall_score: groupScores[key], raw_total: rawScores[key],
        })),
      }],
    },
  };
}

function publishedRows(result: ContestLoadResult | undefined) {
  if (result?.kind !== "loaded") throw new Error("Expected a loaded publication");
  return Object.fromEntries(result.contest.rowsAsOf(1).map((row) => [
    row.pilotKey,
    [row.firstName, row.lastName, row.place, row.overallScore, row.roundScores.get(1), row.rawTotal],
  ]));
}

describe("loadContest", () => {
  it("parses a served publication", async () => {
    answer(200, fakePublication());
    const result = await loadContest(fakeContestId);
    expect(result.kind).toBe("loaded");
    if (result.kind === "loaded") expect(result.contest.latestRound).toBe(3);
  });

  it("joins reordered F3J standings and scores by pilot key", async () => {
    answer(200, f3jPublication());
    expect(publishedRows(await loadContest(fakeContestId))).toEqual({
      a: ["Sam", "Adams", 3, 800, 800, 456],
      b: ["Sam", "Baker", 1, 1000, 1000, 570],
      c: ["Lee", "Cole", 2, 900, 900, 513],
    });
  });

  it("keeps corrected F3J scores and ranks when an older response arrives last", async () => {
    const oldResponse = Promise.withResolvers<Response>();
    vi.stubGlobal("fetch", vi.fn()
      .mockReturnValueOnce(oldResponse.promise)
      .mockResolvedValueOnce(Response.json(f3jPublication(true))));
    const onResult = vi.fn<(result: ContestLoadResult) => void>();
    const oldRequest = new AbortController();
    const first = loadCurrentContest(fakeContestId, oldRequest.signal, onResult);

    // Reload after correcting Adams's score, while the old response is in flight.
    oldRequest.abort();
    const reload = new AbortController();
    await loadCurrentContest(fakeContestId, reload.signal, onResult);
    expect(onResult).toHaveBeenCalledTimes(1);

    // Simulate a response that still completes after cancellation.
    oldResponse.resolve(Response.json(f3jPublication()));
    await first;
    expect(onResult).toHaveBeenCalledTimes(1);
    expect(publishedRows(onResult.mock.lastCall?.[0])).toEqual({
      a: ["Sam", "Adams", 1, 1000, 1000, 600],
      b: ["Sam", "Baker", 2, 950, 950, 570],
      c: ["Lee", "Cole", 3, 855, 855, 513],
    });
  });

  it("treats a malformed id as not found without a request", async () => {
    const fetchSpy = vi.fn();
    vi.stubGlobal("fetch", fetchSpy);
    expect(await loadContest("private")).toEqual({ kind: "notFound" });
    expect(fetchSpy).not.toHaveBeenCalled();
  });

  it("maps 404 to not found and 403 contest_not_visible to not visible", async () => {
    answer(404, { error: { code: "not_found", message: "no such publication" } });
    expect(await loadContest(fakeContestId)).toEqual({ kind: "notFound" });
    answer(403, { error: { code: "contest_not_visible", message: "pending" } });
    expect(await loadContest(fakeContestId)).toEqual({ kind: "notVisible" });
  });

  it("reports any other failure with the server's message", async () => {
    answer(500, { error: { code: "boom", message: "database away" } });
    expect(await loadContest(fakeContestId)).toEqual({ kind: "failed", message: "database away" });
  });
});

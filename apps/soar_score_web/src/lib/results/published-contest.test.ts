import { describe, expect, test } from "vitest";

import { fakePublication } from "./__fixtures__/fake-publication";
import { formatTime } from "./format";
import { contestFlightGroupsPath, contestTeamResultsPath } from "./paths";
import {
  PublishedContest,
  ScoreFields,
  detailKeys,
  groupTitle,
  hasRawComponents,
  isRetiredRound,
  headerStatus,
  selectionKey,
} from "./published-contest";

const contest = new PublishedContest(fakePublication(), new Date(Date.UTC(2026, 9, 12)));

describe("overall results", () => {
  test("rounds come from the standings and the latest is the default", () => {
    expect(contest.rounds).toEqual([1, 2, 3]);
    expect(contest.latestRound).toBe(3);
    expect(contest.rowsAsOf(9)).toEqual([]);
  });

  test("status is the server's, else derives from the end date", () => {
    expect(contest.header.isCompleted).toBe(true);
    const running = new PublishedContest(fakePublication(), new Date(Date.UTC(2026, 9, 10, 15)));
    expect(headerStatus(running.header)).toBe("In progress");
    const stated = new PublishedContest(fakePublication({ contestStatus: "Running" }), new Date(Date.UTC(2027, 0)));
    expect(headerStatus(stated.header)).toBe("In progress");
    const server = (contestStatus: string) =>
      new PublishedContest(fakePublication({ contestStatus }), new Date(Date.UTC(2026, 9, 10, 15)));
    expect(headerStatus(server("completed").header)).toBe("Completed");
    expect(headerStatus(server("in_progress").header)).toBe("In progress");
    expect(headerStatus(server("upcoming").header)).toBe("Upcoming");
    expect(contest.header.venue).toBe("Front Range Soaring, Boulder, CO, USA");
  });

  test("as of round 2 nothing is dropped and ties sort by last name", () => {
    const rows = contest.rowsAsOf(2);
    expect(rows.map((r) => r.lastName)).toEqual(["Smith", "Adams", "Baker", "Waters"]);
    expect(rows.map((r) => r.place)).toEqual([1, 2, 2, 4]);
    expect(rows[1].isTied).toBe(true);
    expect(rows[3].droppedRounds.size).toBe(0);
    expect([...rows[3].roundScores]).toEqual([
      [1, 900],
      [2, 990],
    ]);
    expect(rows[3].percentOfWinner).toBeCloseTo(94.5, 1);
  });

  test("as of round 3 the dropped round and penalty show", () => {
    const rows = contest.rowsAsOf(3);
    expect(rows.map((r) => r.lastName)).toEqual(["Smith", "Baker", "Waters", "Adams"]);
    const waters = rows[2];
    expect([...waters.droppedRounds]).toEqual([1]);
    expect([...waters.roundScores.values()]).toEqual([900, 990, 990]);
    expect(waters.penaltyTotal).toBe(50);
    expect(waters.rawTotal).toBe(2030);
  });
});

describe("team results", () => {
  test("contestTeamResultsPath builds both route shapes", () => {
    expect(contestTeamResultsPath("abc")).toBe("/results/contests/abc/teams/results");
    expect(contestTeamResultsPath("abc", 2)).toBe("/results/contests/abc/teams/results/rounds/2");
  });

  test("team rows rank teams and list their pilots by place", () => {
    expect(contest.hasTeams).toBe(true);
    const teams = contest.teamRowsAsOf(3);
    expect(teams.map((t) => t.name)).toEqual(["Eagles", "Hawks"]);
    expect(teams[0].teamScore).toBe(5846);
    expect(teams[1].percentOfWinner).toBeCloseTo(85.08, 1);
    expect(teams[0].pilots.map((p) => p.lastName)).toEqual(["Smith", "Adams"]);
    expect(teams[1].pilots.map((p) => p.lastName)).toEqual(["Baker", "Waters"]);
    expect(contest.teamRowsAsOf(9)).toEqual([]);
    expect(new PublishedContest(fakePublication({ teams: false })).hasTeams).toBe(false);
  });
});

describe("flight groups", () => {
  test("contestFlightGroupsPath carries the round and the pilot", () => {
    expect(contestFlightGroupsPath("abc", 2)).toBe("/results/contests/abc/rounds/2/flight-groups");
    expect(contestFlightGroupsPath("abc", 2, "waters")).toBe(
      "/results/contests/abc/rounds/2/flight-groups?pilot=waters",
    );
  });

  test("flight groups keep every flight and split out the re-flight", () => {
    const groups = contest.flightGroupsOf(3);
    expect(groups.map(groupTitle)).toEqual(["Group 1", "Group 2", "Group 2, re-flight 1"]);
    // The re-flight's claimant keeps a "Re-Flight granted" row, last, with no score.
    expect(groups[1].flights.map((f) => f.groupScore)).toEqual([850, 0]);
    expect(groups[1].flights[1].isGranted).toBe(true);
    expect(groups[1].flights[1].isSelected).toBe(false);
    expect(groups[2].flights[0].isClaimed).toBe(true);
    expect(groups[2].flights).toHaveLength(1);
    expect(groups[2].flights[0].pilotKey).toBe("waters");
    expect(detailKeys(groups[2])).toEqual(["launch_height"]);
    expect(hasRawComponents(contest.flightGroupsOf(1)[0])).toBe(false);
    expect(contest.flightGroupsOf(9)).toEqual([]);
  });

  test("a re-flight group is placed after and headed by its source group", () => {
    const pub = fakePublication();
    // Group 1 flies again in stored group 3.
    const round = (pub.matrix as unknown as { rounds: { re_flights: Record<string, unknown>[] }[] }).rounds[0];
    Object.assign(round.re_flights[0], { source_group: 1, group: 3 });
    for (const s of pub.scores as Record<string, unknown>[]) {
      if (s.re_flight === 1 && s.round === 3) s.group = 3;
    }
    const groups = new PublishedContest(pub, new Date(Date.UTC(2026, 9, 12))).flightGroupsOf(3);
    expect(groups.map(groupTitle)).toEqual(["Group 1", "Group 1, re-flight 1", "Group 2"]);
  });

  test("a drawn re-flight group follows every other group, a whole-group one stays beside its source", () => {
    const pub = fakePublication();
    const round = (pub.matrix as unknown as { rounds: { re_flights: Record<string, unknown>[] }[] }).rounds[0];
    // Group 1 is re-flown whole (stored group 4) and drawn (stored group 3, from group 1).
    round.re_flights = [
      { sequence: 2, type: "random_draw", source_group: 1, group: 3, status: "finalized", claimants: [] },
      { sequence: 1, type: "refly_entire_group", source_group: 1, group: 4, status: "finalized", claimants: [] },
      { sequence: 3, type: "random_draw", source_group: 1, group: null, status: "cancelled", claimants: ["smith"] },
    ];
    const scores = (pub.scores as Record<string, unknown>[]).filter((s) => s.round === 3 && s.re_flight == null);
    const template = scores[0];
    pub.scores = [
      ...(pub.scores as Record<string, unknown>[]).filter((s) => s.round !== 3),
      ...scores,
      { ...template, pilot_key: "smith", group: 3, re_flight: 2 },
      { ...template, pilot_key: "baker", group: 4, re_flight: 1 },
    ];
    const titles = new PublishedContest(pub, new Date(Date.UTC(2026, 9, 12))).flightGroupsOf(3).map(groupTitle);
    expect(titles).toEqual(["Group 1", "Group 1, re-flight 1", "Group 2", "Group 1, re-flight 2"]);
  });

  test("a chain of re-flights follows the projection's group order", () => {
    const pub = fakePublication();
    const round = (pub.matrix as unknown as { rounds: Record<string, unknown>[] }).rounds[0];
    // A draw of group 1 (stored 3), then a whole-group re-flight of that draw (stored 4).
    round.group_order = [1, 2, 3, 4];
    round.re_flights = [
      { sequence: 1, type: "random_draw", source_group: 1, group: 3, status: "finalized", claimants: [] },
      { sequence: 2, type: "refly_entire_group", source_group: 1, group: 4, status: "finalized", claimants: [] },
    ];
    const scores = (pub.scores as Record<string, unknown>[]).filter((s) => s.round === 3 && s.re_flight == null);
    const template = scores[0];
    pub.scores = [
      ...(pub.scores as Record<string, unknown>[]).filter((s) => s.round !== 3),
      ...scores,
      { ...template, pilot_key: "smith", group: 3, re_flight: 1 },
      { ...template, pilot_key: "baker", group: 4, re_flight: 2 },
    ];
    const titles = new PublishedContest(pub, new Date(Date.UTC(2026, 9, 12))).flightGroupsOf(3).map(groupTitle);
    expect(titles).toEqual(["Group 1", "Group 2", "Group 1, re-flight 1", "Group 1, re-flight 2"]);
  });

  test("score fields label the raw columns and fall back to the key", () => {
    const { scoreFields } = contest;
    expect(scoreFields.label("launch_height")).toBe("Launch Height (m)");
    expect(scoreFields.label("late_landing")).toBe("Late landing");
    expect(scoreFields.format("launch_height", 200)).toBe("200");
    expect(scoreFields.format("launch_height", null)).toBe("-");
    expect(scoreFields.format("late_landing", true)).toBe("true");
  });

  test("a precision outside what toFixed accepts shows the value as is", () => {
    const fields = new ScoreFields(
      new Map([
        ["huge", { name: "Huge", precision: 101 }],
        ["edge", { name: "Edge", precision: 100 }],
      ]),
    );
    expect(fields.format("huge", 1.5)).toBe("1.5");
    expect(fields.format("edge", 1.5)).toHaveLength(102);
  });

  test("times format as minutes and seconds", () => {
    expect(formatTime(600)).toBe("10:00");
    expect(formatTime(598.8)).toBe("9:58.8");
    expect(formatTime(null)).toBe("-");
  });

  test("times round the whole value to thousandths, showing up to three decimals without trailing zeros", () => {
    expect(formatTime(599.96)).toBe("9:59.96");
    expect(formatTime(59.95)).toBe("0:59.95");
    expect(formatTime(583.25)).toBe("9:43.25");
    expect(formatTime(583.123)).toBe("9:43.123");
    expect(formatTime(420.004)).toBe("7:00.004");
    expect(formatTime(419.9996)).toBe("7:00");
    expect(formatTime(0)).toBe("0:00");
    expect(formatTime(0.05)).toBe("0:00.05");
  });
});

describe("re-flights (#1085)", () => {
  test("a claimant's round score carries the claimed mark; others none", () => {
    const rows = contest.rowsAsOf(3);
    const waters = rows.find((r) => r.lastName === "Waters")!;
    expect(waters.roundMarks.get(3)).toBe("claimed");
    expect(waters.roundScores.get(3)).toBe(990);
    expect(rows.filter((r) => r !== waters).every((r) => r.roundMarks.size === 0)).toBe(true);
  });

  test("a non-claimant whose re-flight counted gets the improved mark; no mark when the original was higher", () => {
    const dto = fakePublication();
    dto.scores = [
      { round: 1, group: 1, pilot_key: "baker", selected: false, selection: "lower_score", flight_kind: "original", flight_sequence: 1, group_score: 800 },
      { round: 1, group: 2, re_flight: 1, pilot_key: "baker", selected: true, selection: "higher_score", flight_kind: "re_flight", flight_sequence: 2, group_score: 900 },
      { round: 1, group: 1, pilot_key: "adams", selected: true, selection: "higher_score", flight_kind: "original", flight_sequence: 1, group_score: 950 },
      { round: 1, group: 2, re_flight: 1, pilot_key: "adams", selected: false, selection: "lower_score", flight_kind: "re_flight", flight_sequence: 2, group_score: 700 },
    ];
    const rows = new PublishedContest(dto).rowsAsOf(1);
    expect(rows.find((r) => r.lastName === "Baker")!.roundMarks.get(1)).toBe("improved");
    expect(rows.find((r) => r.lastName === "Adams")!.roundMarks.get(1)).toBeUndefined();
  });

  test("a granted flight with nothing else yet gives no round score and no mark", () => {
    const dto = fakePublication();
    dto.scores = [
      { round: 1, group: 1, pilot_key: "baker", selected: false, selection: "awaiting_claim", granted: true, claimed: false, flight_kind: "original", flight_sequence: 1, group_score: null },
    ];
    const baker = new PublishedContest(dto).rowsAsOf(1).find((r) => r.lastName === "Baker")!;
    expect(baker.roundScores.has(1)).toBe(false);
    expect(baker.roundMarks.size).toBe(0);
  });

  test("the round's re-flights list pending and cancelled ones with claimants named", () => {
    const list = contest.reFlightsOf(3);
    expect(list.map((r) => [r.sourceGroup, r.sequence, r.status])).toEqual([
      [1, 1, "pending"],
      [1, 2, "cancelled"],
      [2, 1, "finalized"],
    ]);
    expect(list[0].claimants).toEqual(["John Smith"]);
    expect(list[0].group).toBeUndefined();
    expect(list[2].group).toBe(2);
    expect(contest.reFlightsOf(1)).toEqual([]);
  });

  test("a pilot's detail lists both flights in order with the one that counted", () => {
    const detail = contest.pilotRoundDetail(3, "waters")!;
    expect(detail.name).toBe("Chuck Waters");
    expect(detail.flights.map((f) => [f.sequence, f.isGranted, f.isSelected, f.selection])).toEqual([
      [1, true, false, "replaced_by_claim"],
      [2, false, true, "claimed_re_flight"],
    ]);
    expect(selectionKey(detail.flights[0])).toBe("replaced_by_claim");
    // A pilot who flew the round once has no detail.
    expect(contest.pilotRoundDetail(3, "smith")).toBeUndefined();
  });

  test("a publication from before re-flights keys still reads", () => {
    const dto = fakePublication();
    dto.matrix = null;
    dto.scores = (dto.scores ?? []).map((s) => {
      const old = { ...s };
      for (const k of ["flight_kind", "flight_sequence", "claimed", "granted", "selection"]) delete old[k];
      return old;
    });
    const old = new PublishedContest(dto);
    expect(old.reFlightsOf(3)).toEqual([]);
    expect(old.flightGroupsOf(3)[1].flights.every((f) => f.kind === "original" && !f.isGranted)).toBe(true);
    expect(old.rowsAsOf(3).every((r) => r.roundMarks.size === 0)).toBe(true);
  });

  test("a pilot's re-flight keeps its source group when flown in another group; the lookup is by source group and number", () => {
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
    const flight = (pilot: string, group: number, sequence: number, reflight?: number) => ({
      round: 1,
      group,
      re_flight: reflight ?? null,
      flight_kind: reflight ? "re_flight" : "original",
      flight_sequence: sequence,
      pilot_key: pilot,
      selected: sequence === 2,
      group_score: 900,
    });
    dto.scores = [flight("baker", 1, 1), flight("baker", 3, 2, 1), flight("adams", 2, 1), flight("adams", 4, 2, 1)];
    const c = new PublishedContest(dto);
    const baker = c.pilotRoundDetail(1, "baker")!.flights[1];
    const adams = c.pilotRoundDetail(1, "adams")!.flights[1];
    expect([baker.group, baker.sourceGroup, baker.reflight]).toEqual([3, 1, 1]);
    expect([adams.group, adams.sourceGroup, adams.reflight]).toEqual([4, 2, 1]);
    expect([baker.sourceGroup, baker.reflight]).toEqual([1, 1]);
  });
});

describe("retired pilots (#1122)", () => {
  test("a pilot's retirement round is carried onto the standing row; a round from it on is retired, earlier ones are not", () => {
    const dto = fakePublication();
    const baker = dto.participants!.find((p) => p.pilot_key === "baker")!;
    baker.retired_at_round = 2;
    const rows = new PublishedContest(dto).rowsAsOf(3);
    const row = rows.find((r) => r.lastName === "Baker")!;
    expect(row.retiredAtRound).toBe(2);
    expect(isRetiredRound(row, 1)).toBe(false);
    expect(isRetiredRound(row, 2)).toBe(true);
    expect(isRetiredRound(row, 3)).toBe(true);
    expect(rows.filter((r) => r !== row).every((r) => r.retiredAtRound === undefined)).toBe(true);
  });

  test("a pilot who has not retired has no retired round", () => {
    const rows = new PublishedContest(fakePublication()).rowsAsOf(3);
    expect(rows.every((r) => !isRetiredRound(r, 3))).toBe(true);
  });
});

describe("retired pilots in the flight groups (#1019)", () => {
  /** Baker retires from round 2: no scores after round 1, drawn into group 1 in rounds 1 to 3. */
  function withRetiredBaker(retiredAt: number | null = 2) {
    const dto = fakePublication();
    const baker = dto.participants!.find((p) => p.pilot_key === "baker")!;
    baker.retired_at_round = retiredAt;
    dto.scores = (dto.scores ?? []).filter((x) => !(x.pilot_key === "baker" && Number(x.round) >= (retiredAt ?? 2)));
    const rounds = dto.matrix!.rounds as Record<string, unknown>[];
    for (let r = 1; r <= 3; r++) {
      let round = rounds.find((x) => x.round === r);
      if (!round) rounds.push((round = { round: r }));
      round.assignments = [{ pilot_key: "baker", group: 1, re_flight: null, flight_kind: "original" }];
    }
    return new PublishedContest(dto, new Date(Date.UTC(2026, 9, 12)));
  }

  test("a retired pilot is listed in their drawn group, from the round they retired", () => {
    const contest = withRetiredBaker();
    expect(contest.flightGroupsOf(1).every((g) => !g.unflown?.length)).toBe(true);
    const round2 = contest.flightGroupsOf(2);
    expect(round2.find((g) => g.group === 1)?.unflown?.map((r) => [r.pilotKey, r.retiredAtRound])).toEqual([["baker", 2]]);
    expect(contest.flightGroupsOf(3).find((g) => g.group === 1)?.unflown?.[0].pilotKey).toBe("baker");
  });

  test("a retired row adds no flight and leaves the flown scores alone", () => {
    const groups = withRetiredBaker().flightGroupsOf(2);
    const group = groups.find((g) => g.group === 1)!;
    expect(group.flights.some((f) => f.pilotKey === "baker")).toBe(false);
  });

  test("a retirement in round 1 lists the pilot in the first round's group", () => {
    const contest = withRetiredBaker(1);
    expect(contest.flightGroupsOf(1).find((g) => g.group === 1)?.unflown?.[0].retiredAtRound).toBe(1);
  });

  test("a drawn pilot without a score who has not retired is listed with no retirement", () => {
    const contest = withRetiredBaker(null);
    const group = contest.flightGroupsOf(2).find((g) => g.group === 1)!;
    expect(group.unflown?.map((r) => [r.pilotKey, r.retiredAtRound])).toEqual([["baker", undefined]]);
  });

  test("overall rows know which rounds the pilot was drawn into", () => {
    const row = withRetiredBaker().rowsAsOf(3).find((r) => r.pilotKey === "baker")!;
    expect([...row.drawnRounds]).toEqual([1, 2, 3]);
  });

  test("a retired pilot with no draw for the round has no group to list or link", () => {
    const dto = fakePublication();
    dto.participants!.find((p) => p.pilot_key === "baker")!.retired_at_round = 2;
    dto.scores = (dto.scores ?? []).filter((x) => !(x.pilot_key === "baker" && Number(x.round) >= 2));
    const contest = new PublishedContest(dto);
    expect(contest.flightGroupsOf(2).every((g) => !g.unflown?.length)).toBe(true);
    expect(contest.rowsAsOf(3).find((r) => r.pilotKey === "baker")!.drawnRounds.size).toBe(0);
  });

  test("a pilot with only a re-flight score still gets a row in their original group; a flown group gets none", () => {
    const dto = fakePublication();
    const round3 = (dto.matrix!.rounds as Record<string, unknown>[]).find((x) => x.round === 3)!;
    round3.assignments = [
      { pilot_key: "waters", group: 2, re_flight: null, flight_kind: "original" },
      { pilot_key: "waters", group: 2, re_flight: 1, flight_kind: "re_flight" },
      { pilot_key: "smith", group: 1, re_flight: null, flight_kind: "original" },
    ];
    dto.scores = (dto.scores ?? []).filter((x) => !(x.pilot_key === "waters" && x.round === 3 && x.granted === true));
    const groups = new PublishedContest(dto).flightGroupsOf(3);
    expect(groups.find((g) => g.group === 2 && g.reflight === undefined)?.unflown?.map((r) => r.pilotKey)).toEqual(["waters"]);
    expect(groups.every((g) => !(g.group === 2 && g.reflight === 1 && g.unflown?.length))).toBe(true);
    expect(groups.find((g) => g.group === 1)?.unflown).toBeUndefined();
  });
});

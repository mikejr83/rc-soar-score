import type { JsonMap, PublicPublication, PublishedAttempt, PublishedTask } from "../publication";

/** The publication id of the F3K sample. */
export const fakeF3kContestId = "019c0000-0000-7000-8000-000000000031";

const tasks: Record<string, PublishedTask> = {
  B7: task("B7", "B: Last two flights", 420, [180, 180]),
  G: task("G", "G: Five longest flights", 600, [120, 120, 120, 120, 120]),
  C3: { ...task("C3", "C: All up, last down", null, [180, 180, 180]), launches: 3 },
  E10: { ...task("E10", "E: Poker", 600, null), attempt_count: 3 },
};

/** A score before its group is normalized; `null` is an attempt not flown. */
interface Flight {
  round: number;
  pilot: string;
  times: (number | null)[];
  group?: number;
  reflight?: number;
  claimed?: boolean;
  granted?: boolean;
  selected?: boolean;
  selection?: string;
}

const none5 = [null, null, null, null, null];

const flights: Flight[] = [
  // Round 1, B7: a capped time, a zero attempt and an attempt not flown.
  { round: 1, pilot: "smith", times: [181.4, 150.2] },
  { round: 1, pilot: "baker", times: [175, 0] },
  { round: 1, pilot: "adams", times: [120.5, 140] },
  { round: 1, pilot: "waters", times: [95.3, null] },
  { round: 1, pilot: "lopez", times: [180, 179.9] },
  // Round 2, G: five attempts, and a pilot who scored a confirmed zero.
  { round: 2, pilot: "smith", times: [121.4, 120.6, 119.2, 118, 117.5] },
  { round: 2, pilot: "baker", times: [120, 98.3, 95.1, 88.8, null] },
  { round: 2, pilot: "adams", times: [110, 105, 0, 90, 80] },
  { round: 2, pilot: "waters", times: [130, 125, 122, 121, 60] },
  { round: 2, pilot: "lopez", times: none5 },
  // Round 3, C3: the group is flown again; Waters claims that re-flight.
  { round: 3, pilot: "smith", times: [45, 50, 35], selected: false, selection: "lower_score" },
  { round: 3, pilot: "baker", times: [50, 50, 60], selection: "higher_score" },
  { round: 3, pilot: "adams", times: [30, 80, 40], selected: false, selection: "lower_score" },
  { round: 3, pilot: "waters", times: [], granted: true, selected: false, selection: "replaced_by_claim" },
  { round: 3, pilot: "lopez", times: [185, 60, 70], selection: "higher_score" },
  { round: 3, pilot: "smith", times: [55, 65, 50], group: 2, reflight: 1, selection: "higher_score" },
  { round: 3, pilot: "baker", times: [40, 45, 50], group: 2, reflight: 1, selected: false, selection: "lower_score" },
  { round: 3, pilot: "adams", times: [60, 70, 80], group: 2, reflight: 1, selection: "higher_score" },
  {
    round: 3,
    pilot: "waters",
    times: [90, 0, 100],
    group: 2,
    reflight: 1,
    claimed: true,
    selection: "claimed_re_flight",
  },
  { round: 3, pilot: "lopez", times: [100, 90, 80], group: 2, reflight: 1, selected: false, selection: "lower_score" },
  // Round 4, E10 (poker): targets not met stay empty.
  { round: 4, pilot: "smith", times: [45, 50, 47] },
  { round: 4, pilot: "baker", times: [200, 180, 150.3] },
  { round: 4, pilot: "adams", times: [120, null, null] },
  { round: 4, pilot: "waters", times: [90, 100, 110] },
  { round: 4, pilot: "lopez", times: [60, 75, null] },
];

const roundTasks = ["B7", "G", "C3", "E10"];
const pilots = [
  ["smith", "John", "Smith"],
  ["baker", "Mike", "Baker"],
  ["adams", "Dave", "Adams"],
  ["waters", "Chuck", "Waters"],
  ["lopez", "Ana", "Lopez"],
];
/** A cumulative penalty: Baker, round 2. */
const penalty = { round: 2, pilot: "baker", points: 100 };

const tenth = (v: number) => Math.round(v * 10) / 10;

function task(code: string, name: string, workingTime: number | null, max: number[] | null): PublishedTask {
  const variant = code.slice(1);
  return {
    code,
    name,
    letter: code.charAt(0),
    variant: variant ? Number(variant) : null,
    working_time_seconds: workingTime,
    attempt_count: max?.length ?? 0,
    attempt_max_seconds: max,
    launches: null,
  };
}

function attemptsOf(f: Flight): PublishedAttempt[] {
  const max = tasks[roundTasks[f.round - 1]].attempt_max_seconds;
  return f.times.map((entered, i) => ({
    number: i + 1,
    entered,
    counted: entered === null ? null : Math.min(entered, max?.[i] ?? entered),
  }));
}

/** The counted times, at most the working time less one second per scoring attempt. */
function rawOf(f: Flight): number {
  const attempts = attemptsOf(f);
  const sum = attempts.reduce((total, a) => total + (a.counted ?? 0), 0);
  const workingTime = tasks[roundTasks[f.round - 1]].working_time_seconds;
  const scoring = attempts.filter((a) => (a.counted ?? 0) > 0).length;
  return tenth(workingTime === null ? sum : Math.min(sum, workingTime - scoring));
}

function groupScoreOf(f: Flight): number {
  const best = Math.max(
    ...flights.filter((o) => o.round === f.round && o.reflight === f.reflight).map(rawOf),
  );
  return best > 0 ? tenth((rawOf(f) / best) * 1000) : 0;
}

function score(f: Flight): JsonMap {
  const raw = rawOf(f);
  const pieces = <T>(v: T) => (f.granted ? null : v);
  return {
    round: f.round,
    group: f.group ?? 1,
    re_flight: f.reflight ?? null,
    flight_kind: f.reflight ? "re_flight" : "original",
    flight_sequence: f.reflight ? 2 : 1,
    claimed: f.claimed === true,
    granted: f.granted === true,
    pilot_key: f.pilot,
    outcome: pieces(raw > 0 ? "scored" : "zero"),
    raw_points: pieces(raw),
    landing_points: pieces(0),
    penalty_points: pieces(0),
    group_score: pieces(groupScoreOf(f)),
    selected: f.selected !== false,
    selection: f.selection ?? "only",
    preliminary: false,
    raw_components: Object.fromEntries(
      f.times.flatMap((t, i) => (t === null ? [] : [[`attempt_${i + 1}_time`, t]])),
    ),
    attempts: attemptsOf(f),
  };
}

/** The standings after `asOf`. Nothing is dropped before round 6 (F3K.10.1). */
function standingsAsOf(asOf: number): JsonMap {
  const rows = pilots.map(([key]) => {
    const total = tenth(
      flights
        .filter((f) => f.pilot === key && f.round <= asOf && f.selected !== false)
        .reduce((sum, f) => sum + groupScoreOf(f), 0),
    );
    const penaltyTotal = key === penalty.pilot && asOf >= penalty.round ? penalty.points : 0;
    return { key, total, penaltyTotal, overall: tenth(total - penaltyTotal) };
  });
  return {
    as_of_round: asOf,
    pilots: rows.map((r) => ({
      pilot_key: r.key,
      place: 1 + rows.filter((o) => o.overall > r.overall).length,
      tied: rows.filter((o) => o.overall === r.overall).length > 1,
      raw_total: r.total,
      dropped_rounds: [],
      penalty_total: r.penaltyTotal,
      overall_score: r.overall,
      preliminary: false,
    })),
    teams: [],
  };
}

function matrixRound(code: string, index: number): JsonMap {
  const round = index + 1;
  const inRound = flights.filter((f) => f.round === round);
  return {
    round,
    task: tasks[code],
    group_count: 1,
    group_order: inRound.some((f) => f.reflight) ? [1, 2] : [1],
    assignments: inRound.map((f) => ({
      pilot_key: f.pilot,
      group: f.group ?? 1,
      lane: pilots.findIndex(([key]) => key === f.pilot) + 1,
      re_flight: f.reflight ?? null,
      flight_kind: f.reflight ? "re_flight" : "original",
      flight_sequence: f.reflight ? 2 : 1,
      claimed: f.claimed === true,
      granted: f.granted === true,
    })),
    re_flights: inRound.some((f) => f.reflight)
      ? [
          {
            sequence: 1,
            type: "refly_entire_group",
            source_group: 1,
            group: 2,
            status: "finalized",
            claimants: ["waters"],
          },
        ]
      : [],
  };
}

/**
 * A sample F3K publication (#1329), in the shape of
 * `GET /public/publications/{id}`: five pilots and four rounds.
 *
 * - Round 1, `B7` (a variant): Smith has a capped time, Baker a zero attempt,
 *   Waters an attempt not flown.
 * - Round 2, `G`: five attempts; Lopez flew none and scores zero. Baker has a
 *   100 point penalty.
 * - Round 3, `C3`: no working time; the group is re-flown and Waters claims it.
 * - Round 4, `E10`: poker, with no attempt maximum and targets not met.
 */
export function fakeF3kPublication(): PublicPublication {
  return {
    publication_id: fakeF3kContestId,
    visibility: "Public",
    projection_revision: 1,
    published_at: "2026-10-17T14:00:00Z",
    contest: {
      name: "Front Range Hand Launch Open",
      start: "2026-10-10T14:00:00Z",
      end: "2026-10-10T23:00:00Z",
      timezone: "America/Denver",
      host: "Front Range Soaring",
      city: "Boulder",
      state: "CO",
      country: "USA",
      discipline: "F3K",
      status: "completed",
    },
    discipline_type: "F3K",
    calculation_version: "f3k-1",
    results_hidden_through_round: null,
    participants: pilots.map(([key, first, last]) => ({
      pilot_key: key,
      classification: null,
      number: null,
      retired_at_round: null,
      team_key: null,
      details: { first_name: first, last_name: last, club: null, city: null, state: null, country: "USA" },
    })),
    teams: [],
    matrix: { rounds: roundTasks.map(matrixRound) },
    scores: flights.map(score),
    standings: { rounds: roundTasks.map((_, i) => standingsAsOf(i + 1)) },
    calculation: {
      as_of_round: roundTasks.length,
      computed_at: "2026-10-10T23:00:00Z",
      score_fields: [1, 2, 3, 4, 5].map((n) => ({
        key: `attempt_${n}_time`,
        name: `Attempt ${n}`,
        type: "time",
        unit: "seconds",
        precision: 1,
      })),
    },
  };
}

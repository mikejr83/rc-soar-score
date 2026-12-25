import type { JsonMap, PublicPublication } from "../publication";

/**
 * One F3L or F5L round, in the shape the server publishes it: a flight carries
 * only the components that were entered, and a zero flight has no landing score.
 *
 * - Smith flies the best flight; Adams lands late, so the landing scores 0.
 * - Cooper loses the landing bonus under the rules, on time.
 * - Baker is out of bounds and Waters lands more than 30 seconds late.
 * - In F5L, Young's launch limiter is invalid.
 */
export function fakeResPublication(discipline: "F3L" | "F5L"): PublicPublication {
  const flights = [
    flight("smith", 812, 1000, 100, { time_flown: discipline === "F3L" ? 364 : 424 }),
    flight("adams", 600, 739, 0, { time_flown: 300, late_landing: true }),
    flight("cooper", 590, 727, 0, { time_flown: 295, no_landing_bonus: true }),
    flight("baker", 0, 0, null, { out_of_bounds: true }),
    flight("waters", 0, 0, null, { overflight_gt_30s: true }),
    ...(discipline === "F5L" ? [flight("young", 0, 0, null, { limiter_invalid: true })] : []),
  ];
  return {
    publication_id: "019c0000-0000-7000-8000-000000000035",
    visibility: "Public",
    projection_revision: 1,
    published_at: "2026-10-17T14:00:00Z",
    contest: {
      name: `${discipline} Open`,
      start: "2026-10-17T14:00:00Z",
      end: "2026-10-18T22:00:00Z",
      timezone: "America/Denver",
      discipline,
    },
    discipline_type: discipline,
    calculation_version: `${discipline.toLowerCase()}-1`,
    results_hidden_through_round: null,
    participants: flights.map((f) => pilot(String(f.pilot_key))),
    teams: [],
    matrix: { rounds: [{ round: 1, re_flights: [] }] },
    scores: flights,
    standings: {
      rounds: [{ as_of_round: 1, pilots: flights.map((f, i) => standing(f, i)), teams: [] }],
    },
    calculation: {
      as_of_round: 1,
      computed_at: "2026-10-17T18:00:00Z",
      score_fields: [
        field("time_flown", "Time Flown", "time"),
        field("late_landing", "Late Landing"),
        field("no_landing_bonus", "No Landing Bonus"),
        field("out_of_bounds", "Out of Bounds"),
        field("overflight_gt_30s", "Over 30 Seconds Late"),
        ...(discipline === "F5L" ? [field("limiter_invalid", "Launch Limiter Invalid")] : []),
        field("flight_penalty", "Flight Penalty", "int"),
        field("cumulative_penalty", "Cumulative Penalty", "int"),
      ],
    },
  };
}

const field = (key: string, name: string, type = "bool"): JsonMap => ({ key, name, type, unit: null, precision: null });

function pilot(key: string): JsonMap {
  return {
    pilot_key: key,
    classification: null,
    number: null,
    retired_at_round: null,
    team_key: null,
    details: {
      first_name: "Pat",
      last_name: key[0].toUpperCase() + key.slice(1),
      club: null,
      city: null,
      state: null,
      country: "USA",
    },
  };
}

function flight(key: string, raw: number, score: number, landing: number | null, components: JsonMap): JsonMap {
  return {
    round: 1,
    group: 1,
    re_flight: null,
    flight_kind: "original",
    flight_sequence: 1,
    claimed: false,
    granted: false,
    pilot_key: key,
    outcome: landing === null ? "zero" : "scored",
    raw_points: raw,
    landing_points: landing,
    penalty_points: 0,
    group_score: score,
    selected: true,
    selection: "only",
    preliminary: false,
    raw_components: components,
  };
}

/** The flights come best first; the zero flights share the place after them. */
function standing(f: JsonMap, index: number): JsonMap {
  return {
    pilot_key: f.pilot_key,
    place: Math.min(index + 1, 4),
    tied: index >= 3,
    raw_total: f.group_score,
    dropped_rounds: [],
    penalty_total: 0,
    overall_score: f.group_score,
    preliminary: false,
  };
}

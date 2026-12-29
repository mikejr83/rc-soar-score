import { statusOf, venueOf } from "./contest-summary";
import type { ContestStatus } from "./contest-summary";
import { label } from "./format";
import type { JsonMap, PublicPublication, PublishedAttempt, PublishedTask } from "./publication";

/** How the projection labels one raw score field (`calculation.score_fields`). */
export interface ScoreFieldInfo {
  name: string;
  unit?: string;
  precision?: number;
}

/** Labels and number formats for the raw score fields; falls back to the key. */
export class ScoreFields {
  constructor(private readonly byKey: Map<string, ScoreFieldInfo> = new Map()) {}

  /** The field's name with its unit, or the key made readable. */
  label(key: string): string {
    const field = this.byKey.get(key);
    if (!field) return label(key);
    return field.unit ? `${field.name} (${field.unit})` : field.name;
  }

  /** A raw value at the field's precision; `-` when the scorer left it out. */
  format(key: string, value: unknown): string {
    if (value == null) return "-";
    const precision = this.byKey.get(key)?.precision;
    // `toFixed` throws outside 0 to 100, and the model only bounds precision below.
    const usable = precision !== undefined && precision >= 0 && precision <= 100;
    return typeof value === "number" && usable ? value.toFixed(precision) : String(value);
  }
}

/** The task a round is flown for (#1329); only F3K publishes one. See `PublishedTask`. */
export interface RoundTask {
  code: string;
  name: string;
  letter: string;
  variant?: number;
  workingTimeSeconds?: number;
  attemptCount: number;
  attemptMaxSeconds?: number[];
  launches?: number;
}

/** One attempt of a flight, in seconds. No `entered` means not flown; 0 is a zero attempt. */
export interface FlightAttempt {
  number: number;
  entered?: number;
  counted?: number;
}

/** The contest identity the page header shows. */
export interface ContestHeader {
  name: string;
  start?: Date;
  end?: Date;
  timeZone: string;
  venue: string;
  discipline: string;
  isCompleted: boolean;
  status: ContestStatus;
}

/** How a re-flight changed a round score (`†` and `‡` on the results). */
export type RoundMark = "claimed" | "improved";

/** What a flight is: the original, a re-flown or drawn group, or a move to a later group. */
export type FlightKind = "original" | "re_flight" | "move_to_group";

/** Why a flight does or does not count as the pilot's round score. */
export type SelectionReason =
  | "only"
  | "claimed_re_flight"
  | "higher_score"
  | "replaced_by_claim"
  | "awaiting_claim"
  | "lower_score";

export type ReFlightStatus = "pending" | "ready" | "finalized" | "cancelled";

/** One re-flight of a round, as the round's `re_flights` list publishes it. */
export interface ReFlightInfo {
  round: number;
  sequence: number;
  /** `refly_entire_group`, `random_draw` or `move_to_group`. */
  type: string;
  sourceGroup: number;
  /** The group it is flown in; absent while it is pending or cancelled. */
  group?: number;
  status: ReFlightStatus;
  /** The pilots awarded the re-flight, by name. */
  claimants: string[];
}

/** One row of the Overall Individual Results as of a selected round. */
export interface PilotStandingRow {
  pilotKey: string;
  place: number;
  isTied: boolean;
  /** Empty for a redacted pilot. */
  firstName: string;
  lastName: string;
  country: string;
  overallScore: number;
  /** 0 to 100; 100 for the winner. */
  percentOfWinner: number;
  rawTotal: number;
  /** Round ordinal to that round's score; a round without a flight is absent. */
  roundScores: Map<number, number>;
  /**
   * A round score that involved a re-flight: `claimed` (†) when the pilot took
   * the re-flight they were awarded, `improved` (‡) when a re-flight the pilot
   * did not claim scored higher and counts.
   */
  roundMarks: Map<number, RoundMark>;
  droppedRounds: Set<number>;
  penaltyTotal: number;
  /**
   * The first round the pilot did not fly because they retired; absent when
   * they have not. From that round on the round counts as 0 and is retired,
   * not missed, so it never makes the standing preliminary.
   */
  retiredAtRound?: number;
  /** The rounds up to the selected one in which the pilot was drawn into an original flight group (#1019). */
  drawnRounds: Set<number>;
}

/** True when `round` is at or after the row's retirement round. */
export const isRetiredRound = (row: Pick<PilotStandingRow, "retiredAtRound">, round: number) =>
  row.retiredAtRound !== undefined && round >= row.retiredAtRound;

export interface TeamStandingRow {
  teamKey: string;
  place: number;
  isTied: boolean;
  name: string;
  teamScore: number;
  percentOfWinner: number;
  /** The team's pilots that have a standing as of the round, by place. */
  pilots: PilotStandingRow[];
}

/** The F5J profile's flight time field; other disciplines use it or none. */
export const timeKey = "time_flown";

export interface FlightScoreRow {
  pilotKey: string;
  name: string;
  country: string;
  outcome: string;
  /** The discipline's raw inputs; empty until the projection carries them (#456). */
  rawComponents: JsonMap;
  landingPoints: number;
  rawPoints: number;
  groupScore: number;
  penaltyPoints: number;
  /** True when this flight is the pilot's round score. */
  isSelected: boolean;
  kind: FlightKind;
  /** The flight's order within the round: the original is 1. */
  sequence: number;
  /** The pilot was awarded the re-flight this flight belongs to. */
  isClaimed: boolean;
  /** The flight a claimed re-flight re-flies: shown as "Re-Flight granted", with no score pieces. */
  isGranted: boolean;
  /** Why the flight does or does not count; absent in a publication that predates re-flights. */
  selection?: SelectionReason;
  /** The attempts, one for each the round's task allows; absent unless the publication has them. */
  attempts?: FlightAttempt[];
}

/** One pilot's flights of a round, for the detail view. */
export interface PilotRoundDetail {
  round: number;
  pilotKey: string;
  name: string;
  /** In flying order: the original first. */
  flights: (FlightScoreRow & { group: number; reflight?: number; sourceGroup?: number })[];
}

export interface FlightGroup {
  round: number;
  group: number;
  /** The re-flight ordinal, or undefined for the group's original flight. */
  reflight?: number;
  /** The group a re-flight group re-flies: it is headed and placed by this, not by its own stored number. */
  sourceGroup?: number;
  /** A drawn re-flight group: it follows every other group of the round, whatever its source. */
  drawn?: boolean;
  flights: FlightScoreRow[];
  /** Pilots drawn into this group who have no flight in it: retired, or without a score for another reason (#1019). */
  unflown?: UnflownGroupRow[];
}

/** A drawn pilot's row in a flight group without a score; `retiredAtRound` is set when they had retired by the round. */
export interface UnflownGroupRow {
  pilotKey: string;
  name: string;
  country: string;
  retiredAtRound?: number;
}

/** The pilot's display name; empty when the director withheld it (the view supplies the translated fallback). */
export const pilotName = (row: { firstName: string; lastName: string }) =>
  `${row.firstName} ${row.lastName}`.trim();

export const groupTitle = (g: FlightGroup) =>
  g.reflight === undefined ? `Group ${g.group}` : `Group ${g.sourceGroup ?? g.group}, re-flight ${g.reflight}`;

export const hasRawComponents = (g: FlightGroup) =>
  g.flights.some((f) => Object.keys(f.rawComponents).length > 0);

/** The raw component keys other than the flight time, in first-seen order. */
export function detailKeys(g: FlightGroup): string[] {
  const keys = new Set<string>();
  for (const f of g.flights) for (const k of Object.keys(f.rawComponents)) if (k !== timeKey) keys.add(k);
  return [...keys];
}

/** The message key (under `results.contest.reflights.selection`) of why a flight does or does not count. */
export function selectionKey(f: Pick<FlightScoreRow, "selection" | "isSelected" | "isGranted">): string {
  switch (f.selection) {
    case "only":
    case "claimed_re_flight":
    case "higher_score":
    case "replaced_by_claim":
    case "awaiting_claim":
    case "lower_score":
      return f.selection;
    default:
      return f.isSelected ? "counts" : "notCounts";
  }
}

/** The message key (under `results.contest.reflights.type`) of a re-flight's type. */
export const reFlightTypeKey = (type: string) =>
  type === "refly_entire_group"
    ? "wholeGroup"
    : type === "random_draw"
      ? "drawn"
      : type === "move_to_group"
        ? "move"
        : "other";

/** The message key (under `results.contest.reflights.status`) of a re-flight's state. */
export const reFlightStatusKey = (status: ReFlightStatus) => status;

/**
 * The footer indicator of the score that counts for a round: `†` for a
 * claimant, `‡` for a pilot who did not claim the re-flight and whose round
 * score improved because it counted (no mark when the original was higher).
 */
function roundMarkOf(counted: JsonMap): RoundMark | undefined {
  if (counted.selected === false) return undefined;
  if (counted.claimed === true) return "claimed";
  if (str(counted.flight_kind, "original") !== "original" && counted.selection === "higher_score") return "improved";
  return undefined;
}

const num = (v: unknown, fallback = 0): number => (typeof v === "number" ? v : fallback);
const str = (v: unknown, fallback = ""): string => (typeof v === "string" ? v : fallback);
const parseDate = (v: unknown): Date | undefined => {
  if (typeof v !== "string") return undefined;
  const d = new Date(v);
  return Number.isNaN(d.getTime()) ? undefined : d;
};

export function contestHeaderFrom(contest: JsonMap, now: Date): ContestHeader {
  const end = parseDate(contest.end);
  const start = parseDate(contest.start);
  const status = statusOf(
    typeof contest.status === "string" ? contest.status : undefined,
    start ?? now,
    end ?? start ?? now,
    now,
  );
  return {
    name: str(contest.name, "Untitled contest"),
    start,
    end,
    timeZone: str(contest.timezone, "UTC"),
    venue: venueOf(contest),
    discipline: str(contest.discipline),
    // The server works the status out when the contest is read (#454);
    // without one, the dates decide.
    isCompleted: status === "completed",
    status,
  };
}

export const headerStatus = (h: ContestHeader) =>
  h.status === "completed" ? "Completed" : h.status === "upcoming" ? "Upcoming" : "In progress";

function scoreFieldsFrom(calculation: JsonMap | null | undefined): ScoreFields {
  const byKey = new Map<string, ScoreFieldInfo>();
  const fields = calculation?.score_fields;
  for (const f of Array.isArray(fields) ? (fields as JsonMap[]) : []) {
    if (typeof f?.key !== "string") continue;
    byKey.set(f.key, {
      name: str(f.name, label(f.key)),
      unit: typeof f.unit === "string" ? f.unit : undefined,
      precision: typeof f.precision === "number" ? f.precision : undefined,
    });
  }
  return new ScoreFields(byKey);
}

/** A published contest parsed once; components read this, never the raw maps. */
export class PublishedContest {
  readonly header: ContestHeader;
  readonly disciplineType: string;
  readonly scoreFields: ScoreFields;
  private readonly participants = new Map<string, JsonMap>();
  private readonly scores = new Map<string, JsonMap>();
  private readonly reFlights = new Map<number, JsonMap[]>();
  private readonly tasks = new Map<number, RoundTask>();
  /** The source group of a re-flight, by round, number and the group it was flown in. */
  private readonly sourceGroups = new Map<string, number>();
  /** Stored groups of drawn re-flights, which fly after every other group of the round. */
  private readonly drawnGroups = new Set<string>();
  /** The group numbers of each round in the order they are listed, where the projection says. */
  private readonly groupOrders = new Map<number, number[]>();
  private readonly flights = new Map<number, JsonMap[]>();
  /** The group of each pilot's original flight in each round, by `round:pilotKey`, from the draw. */
  private readonly drawnGroupOf = new Map<string, number>();
  /** Every live assignment of a round (originals, re-flights, moves), for who is drawn into which group. */
  private readonly assignmentsOf = new Map<number, { pilotKey: string; group: number; reflight?: number }[]>();
  private readonly standings = new Map<number, JsonMap[]>();
  private readonly teams: JsonMap[];
  private readonly teamStandings = new Map<number, JsonMap[]>();

  constructor(dto: PublicPublication, now: Date = new Date()) {
    this.header = contestHeaderFrom(dto.contest, now);
    this.disciplineType = dto.discipline_type;
    this.scoreFields = scoreFieldsFrom(dto.calculation);
    for (const p of dto.participants ?? []) this.participants.set(str(p.pilot_key), p);
    // One flight per pilot per round counts; a reflight replaces it. The
    // flight groups view shows every flight, so those are kept per round too.
    for (const s of dto.scores ?? []) {
      const round = num(s.round);
      const key = `${round}:${str(s.pilot_key)}`;
      if (s.selected !== false || !this.scores.has(key)) this.scores.set(key, s);
      let list = this.flights.get(round);
      if (!list) this.flights.set(round, (list = []));
      list.push(s);
    }
    for (const r of (dto.matrix?.rounds as JsonMap[] | undefined) ?? []) {
      for (const a of (r.assignments as JsonMap[] | undefined) ?? []) {
        if (typeof a.pilot_key !== "string" || typeof a.group !== "number") continue;
        const rf = typeof a.re_flight === "number" && a.re_flight > 0 ? a.re_flight : undefined;
        const list = this.assignmentsOf.get(num(r.round)) ?? [];
        list.push({ pilotKey: a.pilot_key, group: a.group, reflight: rf });
        this.assignmentsOf.set(num(r.round), list);
        // Only the original draw links the overall cell: a re-flight or move is a later flight.
        if (a.flight_kind !== undefined && a.flight_kind !== "original") continue;
        this.drawnGroupOf.set(`${num(r.round)}:${a.pilot_key}`, a.group);
      }
      const task = roundTask(r.task);
      if (task) this.tasks.set(num(r.round), task);
      if (Array.isArray(r.group_order)) this.groupOrders.set(num(r.round), (r.group_order as unknown[]).map(num));
      const list = r.re_flights;
      if (!Array.isArray(list)) continue;
      this.reFlights.set(num(r.round), list as JsonMap[]);
      for (const rf of list as JsonMap[]) {
        if (typeof rf.group === "number") {
          this.sourceGroups.set(`${num(r.round)}:${num(rf.sequence)}:${rf.group}`, num(rf.source_group));
          if (rf.type === "random_draw") this.drawnGroups.add(`${num(r.round)}:${num(rf.sequence)}:${rf.group}`);
        }
      }
    }
    for (const r of dto.standings?.rounds ?? []) {
      const asOf = num(r.as_of_round);
      this.standings.set(asOf, (r.pilots as JsonMap[] | undefined) ?? []);
      this.teamStandings.set(asOf, (r.teams as JsonMap[] | undefined) ?? []);
    }
    this.teams = dto.teams ?? [];
  }

  /** True when the contest has teams; the team view redirects otherwise. */
  get hasTeams(): boolean {
    return this.teams.length > 0;
  }

  /** The task of `round`; undefined when the publication names none. */
  taskOf(round: number): RoundTask | undefined {
    return this.tasks.get(round);
  }

  /** The rounds that have standings, ascending. */
  get rounds(): number[] {
    return [...this.standings.keys()].sort((a, b) => a - b);
  }

  /** The highest-numbered round with standings, or undefined before any scores. */
  get latestRound(): number | undefined {
    return this.rounds.at(-1);
  }

  private details(pilotKey: string): JsonMap {
    return (this.participants.get(pilotKey)?.details as JsonMap | null | undefined) ?? {};
  }

  /** Overall results as of `round`: by place, then last name for ties. */
  rowsAsOf(round: number): PilotStandingRow[] {
    const pilots = this.standings.get(round);
    if (!pilots) return [];
    const winner = Math.max(0, ...pilots.map((p) => num(p.overall_score)));
    return pilots
      .map((p) => this.row(p, round, winner))
      .sort(
        (a, b) =>
          a.place - b.place ||
          a.lastName.localeCompare(b.lastName) ||
          a.firstName.localeCompare(b.firstName),
      );
  }

  private row(p: JsonMap, round: number, winner: number): PilotStandingRow {
    const key = str(p.pilot_key);
    const details = this.details(key);
    const overall = num(p.overall_score);
    const retiredAt = this.participants.get(key)?.retired_at_round;
    const roundScores = new Map<number, number>();
    const roundMarks = new Map<number, RoundMark>();
    const drawnRounds = new Set<number>();
    for (let r = 1; r <= round; r++) {
      if (this.drawnGroupOf.has(`${r}:${key}`)) drawnRounds.add(r);
      const counted = this.scores.get(`${r}:${key}`);
      if (typeof counted?.group_score === "number") roundScores.set(r, counted.group_score);
      const mark = counted && roundMarkOf(counted);
      if (mark) roundMarks.set(r, mark);
    }
    return {
      pilotKey: key,
      place: num(p.place),
      isTied: p.tied === true,
      firstName: str(details.first_name),
      lastName: str(details.last_name),
      country: str(details.country),
      overallScore: overall,
      percentOfWinner: winner > 0 ? (overall / winner) * 100 : 0,
      rawTotal: num(p.raw_total),
      roundScores,
      roundMarks,
      droppedRounds: new Set(((p.dropped_rounds as number[] | undefined) ?? []).map(Number)),
      penaltyTotal: num(p.penalty_total),
      retiredAtRound: typeof retiredAt === "number" ? retiredAt : undefined,
      drawnRounds,
    };
  }

  /** Team Scores as of `round`: teams by place, each with its pilots by place. */
  teamRowsAsOf(round: number): TeamStandingRow[] {
    const standings = this.teamStandings.get(round);
    if (!standings || standings.length === 0) return [];
    const pilots = new Map(this.rowsAsOf(round).map((p) => [p.pilotKey, p]));
    const winner = Math.max(0, ...standings.map((t) => num(t.team_score)));
    return standings
      .map((s) => {
        const key = str(s.team_key);
        const team = this.teams.find((t) => t.team_key === key) ?? {};
        const score = num(s.team_score);
        return {
          teamKey: key,
          place: num(s.place),
          isTied: s.tied === true,
          name: str(team.name, key),
          teamScore: score,
          percentOfWinner: winner > 0 ? (score / winner) * 100 : 0,
          pilots: ((team.pilots as string[] | undefined) ?? [])
            .map((p) => pilots.get(p))
            .filter((p): p is PilotStandingRow => p !== undefined)
            .sort((a, b) => a.place - b.place),
        };
      })
      .sort((a, b) => a.place - b.place || a.name.localeCompare(b.name));
  }

  /** The flight groups of `round` by group number, a re-flight after its group. */
  flightGroupsOf(round: number): FlightGroup[] {
    const groups = new Map<string, FlightGroup>();
    for (const f of this.flights.get(round) ?? []) {
      // `re_flight` is the re-flight's number (#457); null for an original flight.
      const raw = f.re_flight;
      const reflight = typeof raw === "number" && raw > 0 ? raw : undefined;
      const group = num(f.group);
      const id = `${group}:${reflight ?? 0}`;
      let g = groups.get(id);
      if (!g) {
        const sourceGroup = reflight === undefined ? undefined : this.sourceGroups.get(`${round}:${reflight}:${group}`);
        const drawn = reflight !== undefined && this.drawnGroups.has(`${round}:${reflight}:${group}`);
        groups.set(id, (g = { round, group, reflight, sourceGroup, drawn, flights: [] }));
      }
      g.flights.push(this.flight(f));
    }
    this.addUnflownRows(round, groups);
    // Best score first; a flight with no score pieces ("Re-Flight granted") last.
    const order = (f: FlightScoreRow) => (f.isGranted ? -1 : f.groupScore);
    // The projection's own order keeps a chain of re-flights after its
    // predecessors; an older projection without it falls back to source group.
    const listed = this.groupOrders.get(round);
    const place = (g: FlightGroup) => {
      const at = listed?.indexOf(g.group) ?? -1;
      return at < 0 ? Number.MAX_SAFE_INTEGER : at;
    };
    return [...groups.values()]
      .sort((a, b) =>
        listed
          ? place(a) - place(b) || (a.reflight ?? 0) - (b.reflight ?? 0) || a.group - b.group
          : Number(a.drawn ?? false) - Number(b.drawn ?? false) ||
            (a.drawn ? 0 : (a.sourceGroup ?? a.group) - (b.sourceGroup ?? b.group)) ||
            (a.drawn ? 0 : (a.reflight ?? 0) - (b.reflight ?? 0)) ||
            a.group - b.group,
      )
      .map((g) => ({
        ...g,
        flights: g.flights.sort((a, b) => order(b) - order(a)),
        unflown: g.unflown?.sort((a, b) => a.name.localeCompare(b.name)),
      }));
  }

  /**
   * Lists every pilot drawn into a group of `round` who has no flight in it.
   * One who had retired is marked as such; any other missing score could
   * have many reasons, so that row carries no explanation (#1019).
   */
  private addUnflownRows(round: number, groups: Map<string, FlightGroup>): void {
    for (const { pilotKey, group, reflight } of this.assignmentsOf.get(round) ?? []) {
      const flown = (this.flights.get(round) ?? []).some(
        (f) =>
          str(f.pilot_key) === pilotKey &&
          num(f.group) === group &&
          (typeof f.re_flight === "number" && f.re_flight > 0 ? f.re_flight : undefined) === reflight,
      );
      if (flown) continue;
      const retiredAt = this.participants.get(pilotKey)?.retired_at_round;
      const id = `${group}:${reflight ?? 0}`;
      let g = groups.get(id);
      if (!g) {
        const sourceGroup = reflight === undefined ? undefined : this.sourceGroups.get(`${round}:${reflight}:${group}`);
        const drawn = reflight !== undefined && this.drawnGroups.has(`${round}:${reflight}:${group}`);
        groups.set(id, (g = { round, group, reflight, sourceGroup, drawn, flights: [] }));
      }
      (g.unflown ??= []).push({
        pilotKey,
        name: this.pilotLabel(pilotKey),
        country: str(this.details(pilotKey).country),
        retiredAtRound: typeof retiredAt === "number" && round >= retiredAt ? retiredAt : undefined,
      });
    }
  }

  /** The re-flights of `round` in every state, by number: what the detail view lists. */
  reFlightsOf(round: number): ReFlightInfo[] {
    return (this.reFlights.get(round) ?? [])
      .map((r) => ({
        round,
        sequence: num(r.sequence),
        type: str(r.type),
        sourceGroup: num(r.source_group),
        group: typeof r.group === "number" ? r.group : undefined,
        status: reFlightStatus(r.status),
        claimants: ((r.claimants as string[] | undefined) ?? []).map((k) => this.pilotLabel(k)),
      }))
      .sort((a, b) => a.sourceGroup - b.sourceGroup || a.sequence - b.sequence);
  }

  /**
   * A pilot's flights of `round` in flying order, when there is more than one
   * or one was granted a re-flight; undefined for a pilot who flew the round once.
   */
  pilotRoundDetail(round: number, pilotKey: string): PilotRoundDetail | undefined {
    const mine = (this.flights.get(round) ?? []).filter((f) => str(f.pilot_key) === pilotKey);
    if (mine.length < 2 && !mine.some((f) => f.granted === true)) return undefined;
    return {
      round,
      pilotKey,
      name: this.pilotLabel(pilotKey),
      flights: mine
        .map((f) => {
          const raw = f.re_flight;
          const reflight = typeof raw === "number" && raw > 0 ? raw : undefined;
          return {
            ...this.flight(f),
            group: num(f.group),
            reflight,
            sourceGroup: reflight === undefined ? undefined : this.sourceGroups.get(`${round}:${reflight}:${num(f.group)}`),
          };
        })
        .sort((a, b) => a.sequence - b.sequence),
    };
  }

  private pilotLabel(pilotKey: string): string {
    const details = this.details(pilotKey);
    return pilotName({ firstName: str(details.first_name), lastName: str(details.last_name) });
  }

  private flight(f: JsonMap): FlightScoreRow {
    const key = str(f.pilot_key);
    return {
      pilotKey: key,
      name: this.pilotLabel(key),
      country: str(this.details(key).country),
      outcome: str(f.outcome),
      rawComponents: (f.raw_components as JsonMap | null | undefined) ?? {},
      landingPoints: num(f.landing_points),
      rawPoints: num(f.raw_points),
      groupScore: num(f.group_score),
      penaltyPoints: num(f.penalty_points),
      isSelected: f.selected !== false,
      kind: flightKind(f.flight_kind),
      sequence: num(f.flight_sequence, 1),
      isClaimed: f.claimed === true,
      isGranted: f.granted === true,
      selection: typeof f.selection === "string" ? (f.selection as SelectionReason) : undefined,
      attempts: flightAttempts(f.attempts),
    };
  }
}

const optionalNumber = (v: unknown): number | undefined => (typeof v === "number" ? v : undefined);

function roundTask(v: unknown): RoundTask | undefined {
  const task = v as Partial<PublishedTask> | null | undefined;
  if (typeof task?.code !== "string" || typeof task.attempt_count !== "number") return undefined;
  return {
    code: task.code,
    name: str(task.name, task.code),
    letter: str(task.letter, task.code.charAt(0)),
    variant: optionalNumber(task.variant),
    workingTimeSeconds: optionalNumber(task.working_time_seconds),
    attemptCount: task.attempt_count,
    attemptMaxSeconds: Array.isArray(task.attempt_max_seconds) ? task.attempt_max_seconds : undefined,
    launches: optionalNumber(task.launches),
  };
}

const flightAttempts = (v: unknown): FlightAttempt[] | undefined =>
  Array.isArray(v)
    ? (v as PublishedAttempt[]).map((a) => ({
        number: a.number,
        entered: optionalNumber(a.entered),
        counted: optionalNumber(a.counted),
      }))
    : undefined;

const flightKind = (v: unknown): FlightKind => (v === "re_flight" || v === "move_to_group" ? v : "original");

const reFlightStatus = (v: unknown): ReFlightStatus =>
  v === "pending" || v === "ready" || v === "cancelled" ? v : "finalized";

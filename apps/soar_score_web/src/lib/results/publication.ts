/**
 * The two public API shapes, keyed exactly as served (snake_case). The nested
 * contest, participant, team, score and standing maps stay loosely typed, as
 * they did in the Flutter app; `published-contest.ts` shapes them.
 */

export type JsonMap = Record<string, unknown>;

/**
 * `matrix.rounds[].task`: the task a round is flown for. Only disciplines with
 * a task per round (F3K) publish it.
 */
export interface PublishedTask {
  /** The task code, such as `B7`. */
  code: string;
  /** The English name, such as `B: Last two flights`. */
  name: string;
  /** The FAI task letter; with `variant`, what picks the description. */
  letter: string;
  /** The number in the code of a task with variants; null otherwise. */
  variant: number | null;
  /** Null for Task C, where every launch has its own window. */
  working_time_seconds: number | null;
  /** How many attempts a score may hold. */
  attempt_count: number;
  /** The most each attempt can score, by position; null for poker. Task H applies them longest first. */
  attempt_max_seconds: number[] | null;
  /** Group launches in Task C; null for every other task. */
  launches: number | null;
}

/**
 * One of `scores[].attempts`, in seconds. `entered` 0 is an attempt that scored
 * zero; `entered` null was not flown (in poker, a target not met).
 */
export interface PublishedAttempt {
  number: number;
  entered: number | null;
  /** What counts: `entered` up to the attempt's maximum; null when not flown. */
  counted: number | null;
}

/** One line of `GET /public/publications`. */
export interface PublicPublicationSummary {
  publication_id: string;
  published_at: string;
  projection_revision: number;
  /** Name, dates, time zone, place. */
  contest: JsonMap;
  discipline_type: string;
}

/** The answer to `GET /public/publications/{id}`. */
export interface PublicPublication {
  publication_id: string;
  visibility: string;
  projection_revision: number;
  published_at: string;
  contest: JsonMap;
  discipline_type: string;
  calculation_version: string;
  results_hidden_through_round?: number | null;
  participants?: JsonMap[];
  teams?: JsonMap[];
  matrix?: JsonMap | null;
  scores?: JsonMap[];
  /** `{ rounds: [...] }`: the standings after each completed round. */
  standings?: { rounds?: JsonMap[] };
  calculation?: JsonMap | null;
}

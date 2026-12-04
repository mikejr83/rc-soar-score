/**
 * The user-supplied contest search filters, carried as query parameters on
 * `/results/contests` so a filtered list can be bookmarked.
 */
export interface ContestFilters {
  name: string;
  venue: string;
  /** Inclusive start-date bounds, as local calendar days. */
  from?: Date;
  to?: Date;
}

export const emptyFilters: ContestFilters = { name: "", venue: "" };

function parseDay(raw: string | null): Date | undefined {
  if (!raw) return undefined;
  const m = /^(\d{4})-(\d{2})-(\d{2})$/.exec(raw);
  if (!m) return undefined;
  const parsed = new Date(Number(m[1]), Number(m[2]) - 1, Number(m[3]));
  return formatDay(parsed) === raw ? parsed : undefined;
}

/** `yyyy-MM-dd` of a local day. */
export function formatDay(day: Date): string {
  const p = (n: number, w = 2) => String(n).padStart(w, "0");
  return `${p(day.getFullYear(), 4)}-${p(day.getMonth() + 1)}-${p(day.getDate())}`;
}

export function filtersFromQuery(query: URLSearchParams): ContestFilters {
  const from = parseDay(query.get("from"));
  const to = parseDay(query.get("to"));
  return {
    name: query.get("name") ?? "",
    venue: query.get("venue") ?? "",
    from,
    to: from && to && from > to ? undefined : to,
  };
}

export function filtersAreEmpty(f: ContestFilters): boolean {
  return f.name === "" && f.venue === "" && !f.from && !f.to;
}

/** Query parameters, with unset filters left out so the URL stays clean. */
export function filtersToQuery(f: ContestFilters): URLSearchParams {
  const q = new URLSearchParams();
  if (f.name) q.set("name", f.name);
  if (f.venue) q.set("venue", f.venue);
  if (f.from) q.set("from", formatDay(f.from));
  if (f.to) q.set("to", formatDay(f.to));
  return q;
}

/** Number of contests listed when no filter is set. */
export const defaultCount = 10;
/** The server's page cap, used once any filter is set. */
export const maxCount = 100;

/**
 * The `GET /public/publications` query for [f]. The server filters, orders
 * and caps; [today] is the viewer's local day so "through the coming Sunday"
 * follows their calendar.
 */
export function listQuery(f: ContestFilters, today: Date): URLSearchParams {
  const q = filtersToQuery(f);
  q.set("today", formatDay(today));
  q.set("limit", String(filtersAreEmpty(f) ? defaultCount : maxCount));
  return q;
}

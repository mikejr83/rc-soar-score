/** A contest's calendar day is determined by its time zone, not the viewer's. */
export function contestDay(date: Date, timeZone: string): string {
  const parts = new Intl.DateTimeFormat("en", {
    timeZone,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).formatToParts(date);
  const part = (type: string) => parts.find((p) => p.type === type)?.value;
  return `${part("year")}-${part("month")}-${part("day")}`;
}

export function formatContestDay(date: Date, locale: string, timeZone: string): string {
  return new Intl.DateTimeFormat(locale, { dateStyle: "medium", timeZone }).format(date);
}

export function formatContestDates(start: Date | undefined, end: Date | undefined, locale: string, timeZone: string): string {
  if (!start) return end ? formatContestDay(end, locale, timeZone) : "";
  if (!end || contestDay(start, timeZone) === contestDay(end, timeZone)) {
    return formatContestDay(start, locale, timeZone);
  }
  return new Intl.DateTimeFormat(locale, { dateStyle: "medium", timeZone }).formatRange(start, end);
}

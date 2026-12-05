import { describe, expect, test } from "vitest";

import { contestDay, formatContestDates, formatContestDay } from "./contest-date";

describe("contest dates", () => {
  test("uses the contest time zone at a calendar-day boundary", () => {
    const start = new Date("2026-10-11T01:00:00Z");
    expect(contestDay(start, "America/Denver")).toBe("2026-10-10");
    expect(contestDay(start, "Europe/Berlin")).toBe("2026-10-11");
  });

  test("formats the contest day in the selected site locale", () => {
    const start = new Date("2026-10-11T01:00:00Z");
    expect(formatContestDay(start, "en", "America/Denver")).toBe("Oct 10, 2026");
    expect(formatContestDay(start, "de", "America/Denver")).toBe("10.10.2026");
  });

  test("shows one date for a same-day event and a range across days", () => {
    const start = new Date("2026-10-11T01:00:00Z");
    expect(formatContestDates(start, new Date("2026-10-11T03:00:00Z"), "en", "America/Denver"))
      .toBe("Oct 10, 2026");
    expect(formatContestDates(start, new Date("2026-10-11T16:00:00Z"), "en", "America/Denver"))
      .toMatch(/Oct 10.*11, 2026/);
  });
});

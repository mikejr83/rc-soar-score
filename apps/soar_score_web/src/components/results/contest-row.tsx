import { Link } from "@/i18n/navigation";
import { useLocale } from "next-intl";

import { contestDay, formatContestDay } from "@/lib/results/contest-date";
import type { ContestSummary } from "@/lib/results/contest-summary";
import { contestResultsPath } from "@/lib/results/paths";

import styles from "./results.module.css";
import { StatusPill } from "./status-pill";

/** One contest in the search list: start date, name, discipline, venue and status. */
export function ContestRow({ contest }: { contest: ContestSummary }) {
  const locale = useLocale();
  return (
    <Link href={contestResultsPath(contest.publicationId)} className={styles.row}>
      <time className={styles.rowDate} dateTime={contestDay(contest.start, contest.timeZone)}>
        {formatContestDay(contest.start, locale, contest.timeZone)}
      </time>
      <span className={styles.rowName}>{contest.name}</span>
      {contest.discipline && <span className={styles.rowDiscipline}>{contest.discipline}</span>}
      <span className={styles.rowVenue}>{contest.venue}</span>
      <span className={styles.rowStatus}>
        <StatusPill status={contest.status} />
      </span>
    </Link>
  );
}

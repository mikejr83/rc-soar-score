import { useLocale } from "next-intl";

import { formatContestDates } from "@/lib/results/contest-date";
import type { ContestHeader as Header } from "@/lib/results/published-contest";

import styles from "./results.module.css";
import { StatusPill } from "./status-pill";

/** Name, dates, venue, discipline and status of a contest. */
export function ContestHeader({ header }: { header: Header }) {
  const locale = useLocale();
  return (
    <header className={`card ${styles.header}`}>
      <div className={styles.headerTop}>
        <h1>{header.name}</h1>
        <StatusPill status={header.status} />
      </div>
      <div className={styles.headerMeta}>
        <span>
          <b>{formatContestDates(header.start, header.end, locale, header.timeZone)}</b>
        </span>
        {header.venue && <span>{header.venue}</span>}
        {header.discipline && <span>{header.discipline}</span>}
      </div>
    </header>
  );
}

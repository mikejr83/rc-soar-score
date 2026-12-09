import { useTranslations } from 'next-intl';

import { isRetiredRound, type PilotStandingRow } from '@/lib/results/published-contest';

import styles from './results.module.css';
import { markSymbol, retiredSymbol } from './standing-cells';

/**
 * The key under the overall and team results: one line for each indicator in
 * use (dropped round `*`, retired round `R`, claimed re-flight `†`, improved
 * by a re-flight `‡`), nothing when none is.
 */
export function ResultsLegend({ rows, round }: { rows: PilotStandingRow[]; round: number }) {
  const t = useTranslations('results.contest');
  const anyDropped = rows.some((row) => row.droppedRounds.size > 0);
  const marks = new Set(
    [...rows].flatMap((row) => [...row.roundMarks.values()]),
  );
  // A retired round shows only where a retired pilot has no score for it.
  const anyRetired = rows.some((row) =>
    Array.from({ length: round }, (_, i) => i + 1).some(
      (r) => isRetiredRound(row, r) && !row.roundScores.has(r),
    ),
  );
  if (!anyDropped && marks.size === 0 && !anyRetired) return null;
  return (
    <>
      {anyDropped && (
        <p className={styles.tableKey}>
          {t.rich('dropped.key', {
            star: (chunks) => (
              <span aria-hidden="true" className={styles.droppedMark}>
                {chunks}
              </span>
            ),
          })}
        </p>
      )}
      {anyRetired && (
        <p className={styles.tableKey}>
          <span aria-hidden="true" className={styles.droppedMark}>
            {retiredSymbol}
          </span>{" "}
          {t("retired.key")}
        </p>
      )}
      {marks.has("claimed") && (
        <p className={styles.tableKey}>
          <span aria-hidden="true" className={styles.droppedMark}>
            {markSymbol.claimed}
          </span>{" "}
          {t("reflights.legend.claimed")}
        </p>
      )}
      {marks.has("improved") && (
        <p className={styles.tableKey}>
          <span aria-hidden="true" className={styles.droppedMark}>
            {markSymbol.improved}
          </span>{" "}
          {t("reflights.legend.improved")}
        </p>
      )}
    </>
  );
}

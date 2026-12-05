import { useTranslations } from 'next-intl';

import type { PilotStandingRow } from '@/lib/results/published-contest';

import styles from './results.module.css';
import { markSymbol } from './standing-cells';

/**
 * The key under the overall and team results: one line for each indicator in
 * use (dropped round `*`, claimed re-flight `†`, improved by a re-flight
 * `‡`), nothing when none is.
 */
export function ResultsLegend({ rows }: { rows: PilotStandingRow[] }) {
  const t = useTranslations('results.contest');
  const anyDropped = rows.some((row) => row.droppedRounds.size > 0);
  const marks = new Set(
    [...rows].flatMap((row) => [...row.roundMarks.values()]),
  );
  if (!anyDropped && marks.size === 0) return null;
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
      {marks.has('claimed') && (
        <p className={styles.tableKey}>
          <span aria-hidden="true" className={styles.droppedMark}>
            {markSymbol.claimed}
          </span>{' '}
          Claimed re-flight: the pilot&apos;s round score is the score of the
          re-flight they were awarded.
        </p>
      )}
      {marks.has('improved') && (
        <p className={styles.tableKey}>
          <span aria-hidden="true" className={styles.droppedMark}>
            {markSymbol.improved}
          </span>{' '}
          Improved by a re-flight: the pilot did not claim it, and its score was
          higher than the original flight&apos;s.
        </p>
      )}
    </>
  );
}

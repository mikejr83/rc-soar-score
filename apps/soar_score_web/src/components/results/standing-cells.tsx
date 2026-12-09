import type { ReactNode } from "react";
import { useTranslations } from "next-intl";

import { Link } from "@/i18n/navigation";

import { formatPercent, formatScore } from "@/lib/results/format";
import { contestFlightGroupsPath } from "@/lib/results/paths";
import { isRetiredRound, pilotName, type PilotStandingRow } from "@/lib/results/published-contest";

import styles from "./results.module.css";

const placeWidth = 64;

/** The footer indicators of a round score a re-flight changed. */
export const markSymbol = { claimed: "†", improved: "‡" } as const;

/** The indicator of a round the pilot had retired by: it counts as 0. */
export const retiredSymbol = "R";
const num = `${styles.numCol} num`;

/** A place with the tie indicator, spoken as "Place 2, tied". */
export function PlaceCell({ place, tied, sticky = true }: { place: number; tied: boolean; sticky?: boolean }) {
  const t = useTranslations("results.contest");
  return (
    <td
      className={sticky ? styles.sticky : undefined}
      style={sticky ? { left: 0, width: placeWidth, minWidth: placeWidth } : undefined}
      title={tied ? t("place.tied") : undefined}
    >
      <span className={styles.place} aria-hidden="true">
        {place}
        {tied && <span className={styles.tie}>=</span>}
      </span>
      <span className="visually-hidden">{tied ? t("place.tiedSr", { place }) : t("place.sr", { place })}</span>
    </td>
  );
}

/** The pilot columns the overall and team tables share. */
export function PilotHeaderCells({
  contestId,
  round,
  stickyName,
}: {
  contestId: string;
  round: number;
  stickyName?: boolean;
}) {
  const t = useTranslations("results.contest");
  return (
    <>
      <th
        scope="col"
        className={stickyName ? `${styles.sticky} ${styles.stickyEdge}` : undefined}
        style={stickyName ? { left: placeWidth } : undefined}
      >
        {t("columns.name")}
      </th>
      <th scope="col">{t("columns.country")}</th>
      <th scope="col" className={styles.numCol}>
        {t("columns.score")}
      </th>
      <th scope="col" className={styles.numCol}>
        {t("columns.percentage")}
      </th>
      <th scope="col" className={styles.numCol}>
        {t("columns.rawScore")}
      </th>
      {Array.from({ length: round }, (_, i) => i + 1).map((r) => (
        <th key={r} scope="col" className={styles.numCol}>
          <Link href={contestFlightGroupsPath(contestId, r)} className={styles.scoreLink}>
            {t("round.number", { round: r })}
          </Link>
        </th>
      ))}
      <th scope="col" className={styles.numCol}>
        {t("columns.penalty")}
      </th>
    </>
  );
}

/**
 * The cell of a round without a score: a link to the group the pilot was
 * drawn into, like a flown score. Without a draw for the round there is no
 * group, so the content stands alone (#1019).
 */
function GroupLink({
  contestId,
  round,
  row,
  children,
}: {
  contestId: string;
  round: number;
  row: PilotStandingRow;
  children: ReactNode;
}) {
  const t = useTranslations("results.contest");
  if (!row.drawnRounds.has(round)) return <>{children}</>;
  return (
    <Link href={contestFlightGroupsPath(contestId, round, row.pilotKey)} className={styles.scoreLink}>
      {children}
      <span className="visually-hidden">
        {" "}
        {pilotName(row)}, {t("round.number", { round })}
      </span>
    </Link>
  );
}

export function PilotCells({
  row,
  contestId,
  round,
  stickyName,
}: {
  row: PilotStandingRow;
  contestId: string;
  round: number;
  stickyName?: boolean;
}) {
  const t = useTranslations("results.contest");
  return (
    <>
      <td
        className={stickyName ? `${styles.sticky} ${styles.stickyEdge}` : undefined}
        style={stickyName ? { left: placeWidth, fontWeight: 600 } : { fontWeight: 600 }}
      >
        {pilotName(row) || t("pilotWithheld")}
      </td>
      <td>{row.country}</td>
      <td className={num}>{formatScore(row.overallScore)}</td>
      <td className={num}>{formatPercent(row.percentOfWinner)}</td>
      <td className={num}>{formatScore(row.rawTotal)}</td>
      {Array.from({ length: round }, (_, i) => i + 1).map((r) => {
        const score = row.roundScores.get(r);
        const dropped = row.droppedRounds.has(r);
        const mark = row.roundMarks.get(r);
        return (
          <td
            key={r}
            className={dropped ? `${num} ${styles.droppedCell}` : num}
            title={dropped ? t("dropped.title") : undefined}
          >
            {score === undefined ? (
              <GroupLink contestId={contestId} round={r} row={row}>
                {isRetiredRound(row, r) ? (
                  <span title={t("retired.title")} className={dropped ? styles.struck : undefined}>
                    {formatScore(0)}
                    {dropped && (
                      <span aria-hidden="true" className={styles.droppedMark}>
                        *
                      </span>
                    )}
                    <span aria-hidden="true" className={styles.droppedMark}>
                      {retiredSymbol}
                    </span>
                    <span className="visually-hidden"> {t("retired.sr")}</span>
                    {dropped && <span className="visually-hidden"> {t("dropped.sr")}</span>}
                  </span>
                ) : (
                  "-"
                )}
              </GroupLink>
            ) : (
              <Link
                href={contestFlightGroupsPath(contestId, r, row.pilotKey)}
                className={`${styles.scoreLink} ${dropped ? styles.struck : ""}`}
              >
                {formatScore(score)}
                {dropped && (
                  <>
                    <span aria-hidden="true" className={styles.droppedMark}>
                      *
                    </span>
                    <span className="visually-hidden">{t("dropped.sr")}</span>
                  </>
                )}
                {mark && (
                  <>
                    <span aria-hidden="true" className={styles.droppedMark}>
                      {markSymbol[mark]}
                    </span>
                    <span className="visually-hidden"> ({t(`reflights.mark.${mark}`)})</span>
                  </>
                )}
              </Link>
            )}
          </td>
        );
      })}
      <td className={num}>{row.penaltyTotal === 0 ? "-" : formatScore(row.penaltyTotal)}</td>
    </>
  );
}

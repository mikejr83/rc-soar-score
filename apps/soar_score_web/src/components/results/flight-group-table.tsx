import { useTranslations } from "next-intl";

import { formatScore, formatTime } from "@/lib/results/format";
import {
  detailKeys,
  hasRawComponents,
  selectionKey,
  type ScoreFields,
  timeKey,
  type FlightGroup,
} from "@/lib/results/published-contest";

import styles from "./results.module.css";

/** The element id of a pilot's flight, for `?pilot=` scrolling. */
export const flightRowId = (group: FlightGroup, pilotKey: string) =>
  `flight-${group.round}-${group.group}-${group.reflight ?? 0}-${pilotKey}`;

/**
 * A discipline detail. A yes/no flag (motor restart, late landing, no
 * altitude recorded) shows a check mark when it happened and a dash when not,
 * never the word "true" (#722).
 */
function DetailValue({ label, text, value, yes }: { label: string; text: string; value: unknown; yes: string }) {
  if (typeof value !== "boolean") return <>{text}</>;
  if (!value) return <>-</>;
  return (
    <>
      <span aria-hidden="true" className={styles.flagMark} title={label}>
        ✓
      </span>
      <span className="visually-hidden">{label}: {yes}</span>
    </>
  );
}

/**
 * One flight group headed by its number and re-flight label. Time and the
 * discipline details show only when the flights carry raw components
 * (#456), labelled from the projection's score fields; the landing column only when `hasLanding`.
 */
export function FlightGroupTable({
  group,
  hasLanding,
  fields,
  highlightPilotKey,
}: {
  group: FlightGroup;
  hasLanding: boolean;
  fields: ScoreFields;
  highlightPilotKey?: string;
}) {
  const t = useTranslations("results.contest");
  const tc = useTranslations("common");
  const raw = hasRawComponents(group);
  const details = detailKeys(group);
  const num = `${styles.numCol} num`;
  const groupTitle =
    group.reflight === undefined
      ? t("flightGroups.groupTitle", { group: group.group })
      : t("flightGroups.reflightTitle", { group: group.sourceGroup ?? group.group, reflight: group.reflight });
  return (
    <section className={styles.group} aria-label={groupTitle}>
      <div className={styles.groupHead}>
        <span className="eyebrow">{t("round.number", { round: group.round })}</span>
        <h2>
          {t("flightGroups.group")} <span className="stencil">{group.sourceGroup ?? group.group}</span>
        </h2>
        {group.reflight !== undefined && (
          <span className="pill">{t("flightGroups.reflight", { reflight: group.reflight })}</span>
        )}
      </div>
      <div className={styles.scroller}>
        <table className={styles.table}>
          <thead>
            <tr>
              <th scope="col" className={`${styles.sticky} ${styles.stickyEdge}`} style={{ left: 0 }}>
                {t("columns.name")}
              </th>
              <th scope="col">{t("columns.country")}</th>
              {raw && (
                <th scope="col" className={styles.numCol}>
                  {t("columns.time")}
                </th>
              )}
              {hasLanding && (
                <th scope="col" className={styles.numCol}>
                  {tc("landing")}
                </th>
              )}
              {details.map((key) => (
                <th key={key} scope="col" className={styles.numCol}>
                  {fields.label(key)}
                </th>
              ))}
              <th scope="col" className={styles.numCol}>
                {t("columns.points")}
              </th>
              <th scope="col" className={styles.numCol}>
                {t("columns.score")}
              </th>
              <th scope="col" className={styles.numCol}>
                {t("columns.penalty")}
              </th>
            </tr>
          </thead>
          <tbody>
            {group.flights.map((f) => {
              const highlighted = f.pilotKey === highlightPilotKey;
              const rowId = f.isSelected && highlighted ? flightRowId(group, f.pilotKey) : undefined;
              const columns = 2 + (raw ? 1 : 0) + (hasLanding ? 1 : 0) + details.length + 3;
              // The pilot was awarded a re-flight of this flight: no score pieces.
              if (f.isGranted) {
                return (
                  <tr
                    key={`${f.pilotKey}-granted-${f.sequence}`}
                    id={highlighted ? flightRowId(group, f.pilotKey) : undefined}
                    className={highlighted ? styles.highlight : undefined}
                    aria-current={highlighted ? "true" : undefined}
                  >
                    <td className={`${styles.sticky} ${styles.stickyEdge}`} style={{ left: 0, fontWeight: 600 }}>
                      {f.name}
                    </td>
                    <td>{f.country}</td>
                    <td colSpan={columns - 2} className={styles.granted}>
                      {t("reflights.granted")}
                    </td>
                  </tr>
                );
              }
              // A flight that is not the pilot's round score: struck through, row greyed.
              const notCounted = !f.isSelected;
              return (
                <tr
                  key={`${f.pilotKey}-${f.sequence}-${f.isSelected}`}
                  id={rowId}
                  className={[highlighted ? styles.highlight : "", notCounted ? styles.notCounted : ""]
                    .filter(Boolean)
                    .join(" ") || undefined}
                  aria-current={highlighted ? "true" : undefined}
                  title={notCounted ? t(`reflights.selection.${selectionKey(f)}`) : undefined}
                >
                  <td className={`${styles.sticky} ${styles.stickyEdge}`} style={{ left: 0, fontWeight: 600 }}>
                    {f.name || t("pilotWithheld")}
                  </td>
                  <td>{f.country}</td>
                  {raw && <td className={num}>{formatTime(f.rawComponents[timeKey])}</td>}
                  {hasLanding && <td className={num}>{formatScore(f.landingPoints)}</td>}
                  {details.map((key) => (
                    <td key={key} className={num}>
                      <DetailValue
                        label={fields.label(key)}
                        text={fields.format(key, f.rawComponents[key])}
                        value={f.rawComponents[key]}
                        yes={t("flightGroups.flagYes")}
                      />
                    </td>
                  ))}
                  <td className={num}>{formatScore(f.rawPoints)}</td>
                  <td className={num}>
                    <span className={notCounted ? styles.struck : undefined}>{formatScore(f.groupScore)}</span>
                    {notCounted && <span className="visually-hidden"> ({t(`reflights.selection.${selectionKey(f)}`)})</span>}
                  </td>
                  <td className={num}>{f.penaltyPoints === 0 ? "-" : formatScore(f.penaltyPoints)}</td>
                </tr>
              );
            })}
            {group.unflown?.map((r) => {
              const highlighted = r.pilotKey === highlightPilotKey;
              return (
                <tr
                  key={`${r.pilotKey}-unflown`}
                  id={highlighted ? flightRowId(group, r.pilotKey) : undefined}
                  className={highlighted ? styles.highlight : undefined}
                  aria-current={highlighted ? "true" : undefined}
                >
                  <td className={`${styles.sticky} ${styles.stickyEdge}`} style={{ left: 0, fontWeight: 600 }}>
                    {r.name || t("pilotWithheld")}
                  </td>
                  <td>{r.country}</td>
                  <td colSpan={2 + (raw ? 1 : 0) + (hasLanding ? 1 : 0) + details.length + 1} className={styles.granted}>
                    {r.retiredAtRound === undefined ? (
                      "-"
                    ) : (
                      <>
                        <span className="pill">{t("flightGroups.retired")}</span>{" "}
                        {r.retiredAtRound === group.round
                          ? t("flightGroups.retiredThisRound")
                          : t("flightGroups.retiredInRound", { round: r.retiredAtRound })}
                      </>
                    )}
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
    </section>
  );
}

import { useTranslations } from "next-intl";

import { formatScore } from "@/lib/results/format";
import {
  reFlightStatusKey,
  reFlightTypeKey,
  selectionKey,
  type PilotRoundDetail,
  type ReFlightInfo,
} from "@/lib/results/published-contest";

import styles from "./results.module.css";

/**
 * The re-flight detail of a round: for a selected pilot who flew more than
 * once or was granted a re-flight, each flight's normalized score and which
 * one counted; and every re-flight of the round, pending and cancelled
 * ones too (those are not in the list of groups).
 */
export function ReFlightDetail({
  round,
  pilot,
  reFlights,
}: {
  round: number;
  pilot?: PilotRoundDetail;
  reFlights: ReFlightInfo[];
}) {
  const t = useTranslations("results.contest.reflights");
  if (!pilot && reFlights.length === 0) return null;
  const label = (sourceGroup: number, sequence: number) => t("label", { sourceGroup, sequence });
  /** An attempt named by the group it re-flies; the group it was flown in is context. */
  const flightLabel = (f: PilotRoundDetail["flights"][number]) => {
    if (f.reflight !== undefined && f.sourceGroup !== undefined) {
      return t("flownIn", { label: label(f.sourceGroup, f.reflight), group: f.group });
    }
    return f.kind === "move_to_group" ? t("moved", { group: f.group }) : t("group", { group: f.group });
  };
  return (
    <section className={`card ${styles.detail}`} aria-label={t("sectionTitle", { round })}>
      <h2>{t("sectionTitle", { round })}</h2>
      {pilot && (
        <>
          <h3>{pilot.name}</h3>
          <ul className={styles.detailList}>
            {pilot.flights.map((f) => (
              <li key={f.sequence}>
                <strong>{flightLabel(f)}:</strong>{" "}
                {f.isGranted ? t("granted") : t("normalized", { score: formatScore(f.groupScore) })}
                {" · "}
                {t(`selection.${selectionKey(f)}`)}
                {f.isClaimed && !f.isGranted ? ` ${t("claimedMark")}` : ""}
              </li>
            ))}
          </ul>
        </>
      )}
      {reFlights.length > 0 && (
        <>
          <h3>{t("everyTitle")}</h3>
          <ul className={styles.detailList}>
            {reFlights.map((r) => (
              <li key={`${r.sourceGroup}-${r.sequence}`}>
                <strong>{label(r.sourceGroup, r.sequence)}</strong> · {t(`type.${reFlightTypeKey(r.type)}`)}
                {r.group !== undefined ? `, ${t("flownInGroup", { group: r.group })}` : ""} ·{" "}
                {t(`status.${reFlightStatusKey(r.status)}`)}
                {r.claimants.length > 0 ? ` · ${t("claimedBy", { names: r.claimants.join(", ") })}` : ""}
              </li>
            ))}
          </ul>
        </>
      )}
    </section>
  );
}

import { formatScore } from "@/lib/results/format";
import {
  reFlightLabel,
  reFlightStatusText,
  reFlightTypeText,
  selectionText,
  type PilotRoundDetail,
  type ReFlightInfo,
} from "@/lib/results/published-contest";

import styles from "./results.module.css";

/** An attempt named by the group it re-flies; the group it was flown in is context. */
function flightLabel(f: PilotRoundDetail["flights"][number]): string {
  if (f.reflight !== undefined && f.sourceGroup !== undefined) {
    return `${reFlightLabel(f.sourceGroup, f.reflight)} (flown in group ${f.group})`;
  }
  return f.kind === "move_to_group" ? `Group ${f.group} (moved)` : `Group ${f.group}`;
}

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
  if (!pilot && reFlights.length === 0) return null;
  return (
    <section className={`card ${styles.detail}`} aria-label={`Re-flights, round ${round}`}>
      <h2>Re-flights, round {round}</h2>
      {pilot && (
        <>
          <h3>{pilot.name}</h3>
          <ul className={styles.detailList}>
            {pilot.flights.map((f) => (
              <li key={f.sequence}>
                <strong>{flightLabel(f)}:</strong>{" "}
                {f.isGranted ? "Re-Flight granted to pilot" : `${formatScore(f.groupScore)} normalized`}
                {" · "}
                {selectionText(f)}
                {f.isClaimed && !f.isGranted ? " (claimed)" : ""}
              </li>
            ))}
          </ul>
        </>
      )}
      {reFlights.length > 0 && (
        <>
          <h3>Every re-flight of the round</h3>
          <ul className={styles.detailList}>
            {reFlights.map((r) => (
              <li key={`${r.sourceGroup}-${r.sequence}`}>
                <strong>{reFlightLabel(r.sourceGroup, r.sequence)}</strong>{" "}
                · {reFlightTypeText(r.type)}
                {r.group !== undefined ? `, flown in group ${r.group}` : ""} · {reFlightStatusText(r.status)}
                {r.claimants.length > 0 ? ` · Claimed by ${r.claimants.join(", ")}` : ""}
              </li>
            ))}
          </ul>
        </>
      )}
    </section>
  );
}

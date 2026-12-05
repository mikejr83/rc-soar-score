import { useTranslations } from "next-intl";

import { Link } from "@/i18n/navigation";

import {
  contestFlightGroupsPath,
  contestResultsPath,
  contestTeamResultsPath,
} from "@/lib/results/paths";

import styles from "./results.module.css";

export type ContestView = "overall" | "teams" | "flightGroups";

/** Links between the three views, keeping the selected round. */
export function ViewTabs({
  contestId,
  view,
  round,
  hasTeams,
}: {
  contestId: string;
  view: ContestView;
  /** The round in the URL; undefined keeps "latest" in the overall and team links. */
  round?: number;
  hasTeams: boolean;
}) {
  const t = useTranslations("results.contest.tabs");
  const current = (v: ContestView) => (v === view ? "page" : undefined);
  return (
    <ul className={styles.tabs}>
      <li>
        <Link href={contestResultsPath(contestId, round)} aria-current={current("overall")}>
          {t("overall")}
        </Link>
      </li>
      {hasTeams && (
        <li>
          <Link href={contestTeamResultsPath(contestId, round)} aria-current={current("teams")}>
            {t("teams")}
          </Link>
        </li>
      )}
      {round !== undefined && (
        <li>
          <Link href={contestFlightGroupsPath(contestId, round)} aria-current={current("flightGroups")}>
            {t("flightGroups")}
          </Link>
        </li>
      )}
    </ul>
  );
}

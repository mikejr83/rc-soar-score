import { Link } from "@/i18n/navigation";
import { getTranslations } from "next-intl/server";
import type { ReactNode } from "react";

import styles from "./docs.module.css";
import type { Topic } from "./topics";

/** The unreviewed-content marker every help page carries until #165 closes. */
export function DraftNote() {
  return (
    <p className={styles.draft}>
      <span aria-hidden="true">✎</span> Draft, pending review (#165)
    </p>
  );
}

/** A labelled slot for a screenshot that has not been taken yet. */
export function FigurePlaceholder({
  caption,
  wide = false,
}: {
  caption: string;
  wide?: boolean;
}) {
  return (
    <figure className={`${styles.figure} ${wide ? styles["figure--wide"] : ""}`}>
      <div className={styles.figureBox} aria-hidden="true">
        Screenshot to come
      </div>
      <figcaption>Screenshot: {caption}</figcaption>
    </figure>
  );
}

export function Callout({ label, children }: { label: string; children: ReactNode }) {
  return (
    <aside className={styles.callout}>
      <div className="eyebrow">{label}</div>
      {children}
    </aside>
  );
}

/** Labels that live in the `common` namespace instead of `docsCards.topics`. */
const commonLabels: Record<string, string> = {
  gettingStarted: "docsTopics.gettingStarted",
  participantScoring: "docsTopics.participantScoring",
  userAccounts: "docsTopics.userAccounts",
  contestsAndScores: "docsTopics.contestsAndScores",
  requestSupport: "requestSupportTitle",
};

/** The navigation cards shared by the docs landing and docs not-found pages. */
export async function TopicCards({ topics }: { topics: Topic[] }) {
  const t = await getTranslations("docsCards");
  const tc = await getTranslations("common");
  return (
    <ul className={styles.cards}>
      {topics.map((topic) => {
        const commonLabel = topic.key ? commonLabels[topic.key] : undefined;
        const body = (
          <>
            <span className="eyebrow">
              {tc(`audience.${topic.audience.toLowerCase()}`)}
              {topic.external ? ` · ${t("external")}` : ""}
            </span>
            <strong>
              {commonLabel ? tc(commonLabel) : t(`topics.${topic.key}.label`)}
            </strong>
            <span>{t(`topics.${topic.key}.description`)}</span>
          </>
        );
        return (
          <li key={topic.href}>
            {topic.external ? (
              <a className={styles.card} href={topic.href} rel="noopener">
                {body}
              </a>
            ) : (
              <Link className={styles.card} href={topic.href}>
                {body}
              </Link>
            )}
          </li>
        );
      })}
    </ul>
  );
}

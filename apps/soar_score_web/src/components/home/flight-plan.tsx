import { getTranslations } from "next-intl/server";

import { Reveal } from "@/components/reveal";

import styles from "./flight-plan.module.css";

const legs = [
  { id: "configure", n: "01" },
  { id: "register", n: "02" },
  { id: "matrix", n: "03" },
  { id: "fly", n: "04" },
  { id: "publish", n: "05" },
] as const;

/**
 * A contest day as a flight plan. The glider follows the route as the
 * section scrolls through the viewport (CSS scroll-driven animation), bobbing
 * as if in lift while the dashes march like moving air; where scroll
 * timelines are unsupported it rests at the end of the route.
 *
 * Copy lives in the `flightPlan` message namespace; the step numbers stay here.
 */
export async function FlightPlan() {
  const t = await getTranslations("flightPlan");
  return (
    <section className={`${styles.plan} section seams-host`} aria-labelledby="plan-title">
      <div className={`seams ${styles.seams}`} aria-hidden="true" />
      <div className="wrap">
        <Reveal className={styles.head}>
          <p className="eyebrow">
            <b>02</b> · {t("eyebrow")}
          </p>
          <h2 id="plan-title">{t("title")}</h2>
        </Reveal>

        <div className={styles.route}>
          <svg className={styles.path} viewBox="0 0 1000 120" preserveAspectRatio="none" aria-hidden="true">
            <path
              className={styles.track}
              d="M0,100 C150,100 150,20 300,20 S450,100 600,100 S750,20 900,20 L1000,20"
              fill="none"
              stroke="currentColor"
              strokeWidth="2"
              strokeDasharray="6 8"
              pathLength="1000"
            />
            <g className={styles.glider}>
              <g className={styles.lift}>
                <path
                  d="M-30,-2 L-2,-5 L30,-12 L30,-9 L0,-1 L-2,1 L30,5 L30,8 L-2,1 L-30,-1 Z"
                  fill="var(--panel-accent)"
                />
              </g>
            </g>
          </svg>
          <ol className={styles.legs}>
            {legs.map((leg, i) => (
              <Reveal key={leg.n} as="li" className={styles.leg} delay={i * 80}>
                <span className={`stencil ${styles.n}`}>{leg.n}</span>
                <h3>{t(`legs.${leg.id}.title`)}</h3>
                <p>{t(`legs.${leg.id}.copy`)}</p>
              </Reveal>
            ))}
          </ol>
        </div>
      </div>
    </section>
  );
}

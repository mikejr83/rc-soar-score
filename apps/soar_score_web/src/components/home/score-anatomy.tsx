import { Link } from "@/i18n/navigation";
import { getTranslations } from "next-intl/server";

import { Reveal } from "@/components/reveal";

import { CountUp } from "./count-up";
import styles from "./score-anatomy.module.css";

/**
 * What an F5J flight score is made of, with made-up example numbers. The
 * component bars grow in as they scroll into view; the place card's score
 * counts up like an altimeter settling.
 *
 * Copy lives in the `scoreAnatomy` message namespace; the example numbers and
 * units stay here as illustrative data, not translatable text.
 */
export async function ScoreAnatomy() {
  const t = await getTranslations("scoreAnatomy");
  const tc = await getTranslations("common");
  return (
    <section className="section" aria-labelledby="anatomy-title">
      <div className={`wrap ${styles.grid}`}>
        <Reveal className={styles.copy}>
          <p className="eyebrow">
            <b>03</b> · {t("eyebrow")}
          </p>
          <h2 id="anatomy-title">{t("title")}</h2>
          <p className="lede">{t("lede")}</p>
          <dl className={styles.parts}>
            <Reveal as="div" className={styles.part} delay={0}>
              <dt>
                <span>{t("parts.flightTime.label")}</span>
                <span className="num">9:58 of 10:00</span>
              </dt>
              <dd>
                <span className={styles.bar} style={{ "--w": "95%" } as React.CSSProperties} />
                <b className={styles.call}>{t("parts.flightTime.call")}</b>{" "}
                {t("parts.flightTime.copy")}
              </dd>
            </Reveal>
            <Reveal as="div" className={styles.part} delay={100}>
              <dt>
                <span>{tc("landing")}</span>
                <span className="num">35 cm · 50 pts</span>
              </dt>
              <dd>
                <span className={styles.bar} style={{ "--w": "62%" } as React.CSSProperties} />
                <b className={styles.call}>{t("parts.landing.call")}</b>{" "}
                {t("parts.landing.copy")}
              </dd>
            </Reveal>
            <Reveal as="div" className={styles.part} delay={200}>
              <dt>
                <span>{tc("launchHeight")}</span>
                <span className="num">118 m · −59 pts</span>
              </dt>
              <dd>
                <span className={`${styles.bar} ${styles.barPenalty}`} style={{ "--w": "38%" } as React.CSSProperties} />
                <b className={styles.call}>{t("parts.launchHeight.call")}</b>{" "}
                {t("parts.launchHeight.copy")}
              </dd>
            </Reveal>
          </dl>
          <p className={styles.note}>
            {t("note")}
            <Link href="/docs/participant-scoring/disciplines/f5j">{t("readF5j")}</Link>
          </p>
        </Reveal>

        <Reveal className={`panel ${styles.place}`} delay={150}>
          <p className="eyebrow">{t("place.eyebrow")}</p>
          <p className={`stencil ${styles.big}`}>3rd</p>
          <p className={styles.score}>
            <CountUp value={2987.4} decimals={1} className="num" /> pts
          </p>
          <p className={styles.behind}>{t("place.behind")}</p>
          <ul className={styles.rounds} aria-label={t("place.roundsLabel")}>
            {[
              ["R1", "1000"],
              ["R2", "987.4"],
              ["R3", "954.4", "dropped"],
              ["R4", "1000"],
            ].map(([r, s, dropped]) => (
              <li key={r} className={dropped ? styles.dropped : undefined}>
                <span className={styles.roundLabel}>{r}</span>
                <span className="num">
                  {s}
                  {dropped && <span className="visually-hidden"> {t("place.dropped")}</span>}
                </span>
              </li>
            ))}
          </ul>
          <p className={styles.example}>{t("place.example")}</p>
        </Reveal>
      </div>
    </section>
  );
}

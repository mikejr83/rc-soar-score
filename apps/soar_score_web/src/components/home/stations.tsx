import Link from "next/link";
import { getTranslations } from "next-intl/server";

import { ExternalLink } from "@/components/external-link";
import { Reveal } from "@/components/reveal";
import { contestAppUrl, downloadUrl } from "@/lib/site";

import styles from "./stations.module.css";

const stations = [
  {
    code: "CD",
    id: "director",
    status: null,
    links: [
      { id: "runAContest", href: contestAppUrl, external: true },
      { id: "windowsAlpha", href: downloadUrl, external: true },
    ],
  },
  {
    code: "PLT",
    id: "pilot",
    status: null,
    // No link until invitations exist (#589); a pilot reaches it from the invitation, not from here.
    links: [],
  },
  {
    code: "PUB",
    id: "public",
    status: null,
    links: [{ id: "findAContest", href: "/results/contests", external: false }],
  },
] as const;

export async function Stations() {
  const t = await getTranslations("stations");
  return (
    <section className="section" aria-labelledby="stations-title">
      <div className="wrap">
        <Reveal className={styles.head}>
          <p className="eyebrow">
            <b>01</b> · {t("eyebrow")}
          </p>
          <h2 id="stations-title">{t("title")}</h2>
          <p className="lede">{t("lede")}</p>
        </Reveal>
        <div className={styles.grid}>
          {stations.map((s, i) => (
            <Reveal key={s.code} as="article" className={`card ${styles.station}`} delay={i * 90}>
              <div className={styles.bezel}>
                <span className={`stencil ${styles.code}`}>{s.code}</span>
                <span className={styles.role}>{t(`${s.id}.role`)}</span>
              </div>
              <div className={styles.titleRow}>
                <h3>{t(`${s.id}.title`)}</h3>
              </div>
              <p className={styles.copy}>{t(`${s.id}.copy`)}</p>
              {s.links.length > 0 && (
                <div className={styles.links}>
                  {s.links.map((l) =>
                    l.external ? (
                      <ExternalLink
                        key={l.href}
                        href={l.href}
                        className="btn btn--ghost btn--sm"
                        destination={t(`${s.id}.links.${l.id}.external`)}
                      >
                        {t(`${s.id}.links.${l.id}.label`)}
                      </ExternalLink>
                    ) : (
                      <Link key={l.href} href={l.href} className="btn btn--ghost btn--sm">
                        {t(`${s.id}.links.${l.id}.label`)}
                      </Link>
                    ),
                  )}
                </div>
              )}
            </Reveal>
          ))}
        </div>
      </div>
    </section>
  );
}

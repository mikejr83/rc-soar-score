import { Link } from "@/i18n/navigation";
import { getTranslations } from "next-intl/server";

import { ExternalLink } from "@/components/external-link";
import { Reveal } from "@/components/reveal";
import { contestAppUrl, downloadUrl } from "@/lib/site";

import styles from "./stations.module.css";

/** A message reference: [namespace, key]. */
type Ref = readonly [ns: "stations" | "common", key: string];

type StationLink =
  | { href: string; external: true; label: Ref; destination: Ref }
  | { href: string; external: false; label: Ref };

type Station = {
  code: string;
  role: Ref;
  title: Ref;
  copy: Ref;
  status: null | "coming";
  links: StationLink[];
};

const stations: Station[] = [
  {
    code: "CD",
    role: ["stations", "director.role"],
    title: ["common", "contestAdministration"],
    copy: ["stations", "director.copy"],
    status: null,
    links: [
      {
        href: contestAppUrl,
        external: true,
        label: ["common", "runAContest"],
        destination: ["common", "contestApp"],
      },
      {
        href: downloadUrl,
        external: true,
        label: ["stations", "director.links.windowsAlpha.label"],
        destination: ["stations", "director.links.windowsAlpha.external"],
      },
    ],
  },
  {
    code: "PLT",
    role: ["stations", "pilot.role"],
    title: ["stations", "pilot.title"],
    copy: ["stations", "pilot.copy"],
    status: "coming",
    // No link until invitations exist (#589); a pilot reaches it from the invitation, not from here.
    links: [],
  },
  {
    code: "PUB",
    role: ["common", "audience.everyone"],
    title: ["stations", "public.title"],
    copy: ["stations", "public.copy"],
    status: null,
    links: [
      { href: "/results/contests", external: false, label: ["common", "findAContest"] },
    ],
  },
];

export async function Stations() {
  const t = await getTranslations("stations");
  const tc = await getTranslations("common");
  const msg = ([ns, key]: Ref) => (ns === "common" ? tc : t)(key);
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
                <span className={styles.role}>{msg(s.role)}</span>
              </div>
              <div className={styles.titleRow}>
                <h3>{msg(s.title)}</h3>
                {s.status && (
                  <span className={`pill ${styles.status}`}>
                    <svg viewBox="0 0 16 16" fill="none" stroke="currentColor" strokeWidth="1.8" aria-hidden="true">
                      <circle cx="8" cy="8" r="6" />
                      <path d="M8 4.5V8l2.5 1.5" />
                    </svg>
                    {tc("coming")}
                  </span>
                )}
              </div>
              <p className={styles.copy}>{msg(s.copy)}</p>
              {s.links.length > 0 && (
                <div className={styles.links}>
                  {s.links.map((l) =>
                    l.external ? (
                      <ExternalLink
                        key={l.href}
                        href={l.href}
                        className="btn btn--ghost btn--sm"
                        target="_blank"
                        destination={msg(l.destination)}
                        rel="noopener noreferrer"
                      >
                        {msg(l.label)}
                      </ExternalLink>
                    ) : (
                      <Link key={l.href} href={l.href} className="btn btn--ghost btn--sm">
                        {msg(l.label)}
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

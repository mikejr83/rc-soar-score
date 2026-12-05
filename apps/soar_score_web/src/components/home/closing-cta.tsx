import { Link } from "@/i18n/navigation";
import { getTranslations } from "next-intl/server";

import { Reveal } from "@/components/reveal";
import { ExternalLink } from "@/components/external-link";
import { contestAppUrl, repositoryUrl } from "@/lib/site";

import styles from "./closing-cta.module.css";
import { SkyGlider } from "./sky-glider";

export async function ClosingCta() {
  const t = await getTranslations("closingCta");
  const tc = await getTranslations("common");
  return (
    <section className={`${styles.cta} seams-host`} aria-labelledby="cta-title">
      <div className={`seams ${styles.seams}`} aria-hidden="true" />
      <SkyGlider className={styles.glider} />
      <div className="wrap">
        <Reveal className={styles.inner}>
          <p className={`stencil ${styles.round}`}>{t("nextRound")}</p>
          <h2 id="cta-title" className={styles.title}>
            {t("title")}
          </h2>
          <p className={styles.lede}>
            {t("ledeIntro")}
            <ExternalLink href={repositoryUrl} destination={tc("github")}>
              {t("openSource")}
            </ExternalLink>
            {t("ledeOutro")}
          </p>
          <div className={styles.actions}>
            <ExternalLink
              href={contestAppUrl}
              className="btn btn--primary"
              destination={tc("contestApp")}
            >
              {tc("runAContest")}
            </ExternalLink>
            <Link href="/results/contests" className="btn btn--ghost btn--on-dark">
              {tc("findAContest")}
            </Link>
          </div>
        </Reveal>
      </div>
    </section>
  );
}

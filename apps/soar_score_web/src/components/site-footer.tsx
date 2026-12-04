import { Link } from "@/i18n/navigation";
import { getTranslations } from "next-intl/server";

import {
  companyName,
  contestAppUrl,
  repositoryUrl,
} from "@/lib/site";

import { ExternalLink } from "./external-link";
import { BrandLockup } from "./brand-logo";
import styles from "./site-footer.module.css";

export async function SiteFooter() {
  const t = await getTranslations("siteFooter");
  return (
    <footer className={styles.footer}>
      <div className={`wrap ${styles.inner}`}>
        <div className={styles.brand}>
          <BrandLockup height={184} className={styles.lockup} />
        </div>

        <nav aria-label={t("footerAria")} className={styles.cols}>
          <div>
            <div className="eyebrow">{t("site")}</div>
            <ul>
              <li>
                <Link href="/results/contests">{t("siteLinks.contests")}</Link>
              </li>
              <li>
                <Link href="/docs">{t("siteLinks.docs")}</Link>
              </li>
              <li>
                <Link href="/support">{t("siteLinks.support")}</Link>
              </li>
              <li>
                <Link href="/privacy">{t("siteLinks.privacy")}</Link>
              </li>
              <li>
                <Link href="/terms">{t("siteLinks.terms")}</Link>
              </li>
              <li>
                <Link href="/open-source">{t("siteLinks.openSource")}</Link>
              </li>
            </ul>
          </div>
          <div>
            <div className="eyebrow">{t("apps")}</div>
            <ul>
              <li>
                <ExternalLink href={contestAppUrl} destination={t("contestApp")}>
                  {t("contestAppLabel")}
                </ExternalLink>
              </li>
              <li>
                <ExternalLink href={repositoryUrl} destination={t("github")}>
                  {t("sourceOnGithub")}
                </ExternalLink>
              </li>
            </ul>
          </div>
        </nav>

        <p className={styles.legal}>
          {t.rich("legal", {
            year: new Date().getFullYear(),
            companyName,
            link: (chunks) => <Link href="/support">{chunks}</Link>,
          })}
        </p>
      </div>
    </footer>
  );
}

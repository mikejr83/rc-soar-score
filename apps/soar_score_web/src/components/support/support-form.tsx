"use client";

import { useTranslations } from "next-intl";
import { Link } from "@/i18n/navigation";
import { useRef, useState, type FormEvent } from "react";

import styles from "./support-form.module.css";
import { normalizeSupportEmail, postSupport, type SubmitOutcome } from "./submit";
import { Turnstile, type TurnstileHandle } from "./turnstile";

/**
 * The user-type options. `value` is sent to the server (kept in English);
 * `key` selects the translated label in the `support` messages, or `commonKey`
 * a shared label in the `common` messages.
 */
export type UserType = { value: string; key: string; commonKey?: string };

export const userTypes: UserType[] = [
  { value: "Contest Director", key: "contestDirector" },
  { value: "Pilot", key: "pilot", commonKey: "audience.pilot" },
  { value: "Participant", key: "participant" },
];

/**
 * The request-type options. `value` is sent to the server (kept in English);
 * `key` selects the translated label and help text in the `support` messages.
 */
export const requestTypes = [
  { value: "Public site issue", key: "publicSiteIssue" },
  { value: "Contest Management", key: "contestManagement" },
  { value: "Online Score Entry", key: "onlineScoreEntry" },
  { value: "Feature Request", key: "featureRequest" },
  { value: "User Account Inquiry", key: "userAccountInquiry" },
  { value: "General Inquiry", key: "generalInquiry" },
  { value: "Emergency Contest Issue", key: "emergencyContestIssue" },
] as const;

export const messageLimit = 2000;

type Field = "name" | "email" | "requestType" | "message";
type Values = Record<Field, string> & { userType: string };

/** A `support` message key holding a field error. */
type ErrorKey =
  | "errors.name"
  | "errors.email"
  | "errors.emailInvalid"
  | "errors.requestType"
  | "errors.message"
  | "errors.messageTooLong";

/** The errors for the fields (message keys), or an empty object. Exported for the test. */
export function validate(values: Values): Partial<Record<Field, ErrorKey>> {
  const errors: Partial<Record<Field, ErrorKey>> = {};
  if (!values.name.trim()) errors.name = "errors.name";
  if (!values.email.trim()) errors.email = "errors.email";
  else if (normalizeSupportEmail(values.email) === null)
    errors.email = "errors.emailInvalid";
  if (!values.requestType) errors.requestType = "errors.requestType";
  if (!values.message.trim()) errors.message = "errors.message";
  else if (values.message.length > messageLimit)
    errors.message = "errors.messageTooLong";
  return errors;
}

const empty: Values = { name: "", email: "", userType: "", requestType: "", message: "" };

export function SupportForm() {
  const t = useTranslations("support");
  const tc = useTranslations("common");
  const [values, setValues] = useState<Values>(empty);
  const [touched, setTouched] = useState<Partial<Record<Field, boolean>>>({});
  const [attempted, setAttempted] = useState(false);
  const [submitted, setSubmitted] = useState(false);
  const [pending, setPending] = useState(false);
  const inFlight = useRef(false);
  const [token, setToken] = useState<string | null>(null);
  const [serverError, setServerError] = useState<string | null>(null);
  const [retryWait, setRetryWait] = useState<number | null>(null);
  const [unconfirmed, setUnconfirmed] = useState(false);
  const challenge = useRef<TurnstileHandle>(null);
  const serverErrorRef = useRef<HTMLDivElement>(null);
  const siteKey = process.env.NEXT_PUBLIC_TURNSTILE_SITE_KEY;

  const errors = validate(values);
  const shown = (field: Field) => (attempted || touched[field]) && errors[field];
  const errorText = (field: Field) => {
    const key = errors[field];
    return key ? t(key, { limit: messageLimit }) : undefined;
  };
  const set = (field: keyof Values) => (value: string) =>
    setValues((v) => ({ ...v, [field]: value }));
  const touch = (field: Field) => () => setTouched((t) => ({ ...t, [field]: true }));

  function retryMessage(reason: Extract<SubmitOutcome, { kind: "retry" }>["reason"], waitSeconds?: number) {
    if (reason === "rateLimited") {
      return waitSeconds
        ? t("errors.retry.rateLimitedWait", { seconds: waitSeconds })
        : t("errors.retry.rateLimited");
    }
    return t(`errors.retry.${reason}`);
  }

  function fail(outcome: Extract<SubmitOutcome, { kind: "retry" | "unconfirmed" }>) {
    // An unconfirmed send may already have spent the challenge, so a retry
    // always needs a new token, whatever the outcome.
    const resetChallenge = outcome.kind === "unconfirmed" || outcome.resetChallenge;
    if (outcome.kind === "unconfirmed") {
      setUnconfirmed(true);
      setServerError(t("errors.unconfirmed"));
      setRetryWait(null);
    } else {
      setUnconfirmed(false);
      setServerError(retryMessage(outcome.reason, outcome.waitSeconds));
      setRetryWait(outcome.waitSeconds ?? null);
    }
    if (resetChallenge) {
      // A spent token cannot be reused; the widget issues a new one.
      setToken(null);
      challenge.current?.reset();
    }
    requestAnimationFrame(() => serverErrorRef.current?.focus());
  }

  async function submit(event: FormEvent) {
    event.preventDefault();
    if (inFlight.current) return;
    setAttempted(true);
    setServerError(null);
    if (Object.keys(errors).length > 0) {
      document.getElementById("support-errors")?.focus();
      return;
    }
    const email = normalizeSupportEmail(values.email);
    if (!token || email === null) {
      setServerError(t("errors.spamCheckRequired"));
      requestAnimationFrame(() => serverErrorRef.current?.focus());
      return;
    }
    inFlight.current = true;
    setPending(true);
    try {
      const outcome = await postSupport(fetch, {
        name: values.name.trim(),
        email,
        userType: values.userType,
        requestType: values.requestType,
        message: values.message,
        captchaToken: token,
      });
      if (outcome.kind === "accepted") {
        setSubmitted(true);
      } else {
        fail(outcome);
      }
    } finally {
      inFlight.current = false;
      setPending(false);
    }
  }

  if (submitted) {
    return (
      <div className={`card ${styles.thanks}`} role="status">
        <p className="stencil" style={{ fontSize: 40, color: "var(--accent-graphic)" }}>
          {t("received")}
        </p>
        <h2 style={{ fontSize: 24, marginTop: 12 }}>
          {t("thankYou")}
        </h2>
        <p style={{ marginTop: 10, color: "var(--text-muted)" }}>
          {t("lede2")}
        </p>
      </div>
    );
  }

  const errorList = attempted ? (Object.keys(errors) as Field[]) : [];
  const currentRequestType = requestTypes.find((r) => r.value === values.requestType);

  return (
    <form className={styles.form} onSubmit={submit} noValidate>
      {serverError && (
        <div
          ref={serverErrorRef}
          className={styles.summary}
          role="alert"
          tabIndex={-1}
        >
          <strong>{serverError}</strong>
          {retryWait !== null && (
            <p>{t("errors.tryAgainIn", { seconds: retryWait })}</p>
          )}
          {unconfirmed && <p>{t("errors.secondCopy")}</p>}
        </div>
      )}

      {errorList.length > 0 && (
        <div
          id="support-errors"
          className={styles.summary}
          role="alert"
          tabIndex={-1}
        >
          <strong>{t("errors.fixErrors")}</strong>
          <ul>
            {errorList.map((f) => (
              <li key={f}>
                <a href={`#support-${f}`}>
                  {t(`labels.${f}`)}: {errorText(f)}
                </a>
              </li>
            ))}
          </ul>
        </div>
      )}

      <div className="field">
        <label htmlFor="support-name">{t("labels.name")}</label>
        <input
          id="support-name"
          className="input"
          autoComplete="name"
          required
          value={values.name}
          onChange={(e) => set("name")(e.target.value)}
          onBlur={touch("name")}
          aria-invalid={shown("name") ? true : undefined}
          aria-describedby={shown("name") ? "support-name-error" : undefined}
        />
        {shown("name") && (
          <span className="error" id="support-name-error">
            {errorText("name")}
          </span>
        )}
      </div>

      <div className="field">
        <label htmlFor="support-email">{t("labels.email")}</label>
        <input
          id="support-email"
          className="input"
          type="email"
          autoComplete="email"
          required
          value={values.email}
          onChange={(e) => set("email")(e.target.value)}
          onBlur={touch("email")}
          aria-invalid={shown("email") ? true : undefined}
          aria-describedby={shown("email") ? "support-email-error" : undefined}
        />
        {shown("email") && (
          <span className="error" id="support-email-error">
            {errorText("email")}
          </span>
        )}
      </div>

      <div className="field">
        <label htmlFor="support-userType">
          {t("userTypeLead")} <span className="hint">{t("userTypeOptional")}</span>
        </label>
        <select
          id="support-userType"
          className="input"
          value={values.userType}
          onChange={(e) => set("userType")(e.target.value)}
        >
          <option value=""></option>
          {userTypes.map((u) => (
            <option key={u.value} value={u.value}>
              {u.commonKey ? tc(u.commonKey) : t(`userTypes.${u.key}`)}
            </option>
          ))}
        </select>
      </div>

      <div className="field">
        <label htmlFor="support-requestType">{t("labels.requestType")}</label>
        <select
          id="support-requestType"
          className="input"
          required
          value={values.requestType}
          onChange={(e) => set("requestType")(e.target.value)}
          onBlur={touch("requestType")}
          aria-invalid={shown("requestType") ? true : undefined}
          aria-describedby={
            shown("requestType") ? "support-requestType-error" : "support-requestType-hint"
          }
        >
          <option value="">{t("requestTypePlaceholder")}</option>
          {requestTypes.map((r) => (
            <option key={r.value} value={r.value}>
              {t(`requestTypes.${r.key}`)}
            </option>
          ))}
        </select>
        <span className="hint" id="support-requestType-hint">
          {currentRequestType
            ? t(`requestTypeHelp.${currentRequestType.key}`)
            : t("requestTypeHint")}
        </span>
        {shown("requestType") && (
          <span className="error" id="support-requestType-error">
            {errorText("requestType")}
          </span>
        )}
      </div>

      <div className="field">
        <label htmlFor="support-message">{t("labels.message")}</label>
        <textarea
          id="support-message"
          className="input"
          required
          maxLength={messageLimit}
          value={values.message}
          onChange={(e) => set("message")(e.target.value)}
          onBlur={touch("message")}
          aria-invalid={shown("message") ? true : undefined}
          aria-describedby={`support-message-count${shown("message") ? " support-message-error" : ""}`}
        />
        <span className={`hint num ${styles.count}`} id="support-message-count">
          {t("messageCount", { count: values.message.length, limit: messageLimit })}
        </span>
        {shown("message") && (
          <span className="error" id="support-message-error">
            {errorText("message")}
          </span>
        )}
      </div>

      <div className="field">
        <span className="hint">{t("spamCheck")}</span>
        <Turnstile ref={challenge} siteKey={siteKey} onToken={setToken} />
      </div>

      <p className="hint">
        {t.rich("privacyNote", {
          link: (chunks) => <Link href="/privacy">{chunks}</Link>,
        })}
      </p>

      <div>
        <button type="submit" className="btn btn--primary" disabled={pending}>
          {pending ? t("sending") : t("submit")}
        </button>
      </div>
    </form>
  );
}

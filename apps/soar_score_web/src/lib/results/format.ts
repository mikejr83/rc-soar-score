/** Whole numbers plain, otherwise one decimal. */
export const formatScore = (value: number): string =>
  Number.isInteger(value) ? String(value) : value.toFixed(1);

/** `99.8%`, `100%`. */
export function formatPercent(value: number): string {
  const text = value.toFixed(1);
  return `${text.endsWith(".0") ? text.slice(0, -2) : text}%`;
}

/** Seconds as `m:ss`, rounded to thousandths first, with up to three decimals and trailing zeros dropped. */
export function formatTime(value: unknown): string {
  if (typeof value !== "number") return value == null ? "-" : String(value);
  const thousandths = Math.round(value * 1000);
  const minutes = Math.floor(thousandths / 60_000);
  const rest = thousandths % 60_000;
  const seconds = Math.floor(rest / 1000);
  const fraction = rest % 1000;
  const text = `${String(seconds).padStart(2, "0")}${
    fraction === 0 ? "" : `.${String(fraction).padStart(3, "0").replace(/0+$/, "")}`
  }`;
  return `${minutes}:${text}`;
}

/** `launch_height` reads as `Launch height`; the fallback when the projection has no field name. */
export function label(key: string): string {
  const words = key.replaceAll("_", " ");
  return words.charAt(0).toUpperCase() + words.slice(1);
}

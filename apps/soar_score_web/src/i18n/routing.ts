import { defineRouting } from 'next-intl/routing';

// Keep existing English URLs stable; Spanish pages live under /es.
export const routing = defineRouting({
  locales: ['en', 'es', 'de', 'fr', 'it'] as const,
  defaultLocale: 'en',
  localePrefix: 'as-needed',
  // An unprefixed shared link always stays English, regardless of browser settings.
  localeDetection: false,
});

export type Locale = (typeof routing.locales)[number];

export function isLocale(value: string | undefined): value is Locale {
  return value != null && (routing.locales as readonly string[]).includes(value);
}

import { defineRouting } from 'next-intl/routing';

// Base internationalization routing for the public site.
//
// The site currently serves a single locale (English) without a URL prefix.
// To add a locale later:
//   1. append it to `locales` and add `src/messages/<locale>.json`;
//   2. move `src/app/*` under `src/app/[locale]/*`;
//   3. add `createMiddleware(routing)` to `src/proxy.ts` alongside the API proxy.
export const routing = defineRouting({
  locales: ['en', 'es'] as const,
  defaultLocale: 'en',
  // No URL prefix while only the default locale is served.
  localePrefix: 'as-needed',
});

export type Locale = (typeof routing.locales)[number];

export function isLocale(value: string | undefined): value is Locale {
  return value != null && (routing.locales as readonly string[]).includes(value);
}

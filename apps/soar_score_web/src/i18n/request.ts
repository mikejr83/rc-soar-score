import { getRequestConfig } from 'next-intl/server';

import { isLocale, routing } from './routing';

// Loads the messages for the current request.
//
// The site is served without a locale URL prefix today, so `requestLocale` is
// `undefined` and the request falls back to the default locale. When localized
// routing is introduced, the matched `[locale]` segment arrives here instead.
export default getRequestConfig(async ({ requestLocale }) => {
  const requested = await requestLocale;
  const locale = isLocale(requested) ? requested : routing.defaultLocale;

  return {
    locale,
    messages: (await import(`../messages/${locale}.json`)).default,
  };
});

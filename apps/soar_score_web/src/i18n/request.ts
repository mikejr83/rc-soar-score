import { getRequestConfig } from 'next-intl/server';

import { isLocale, routing } from './routing';

// Loads the messages for the current request.
//
// The proxy supplies the matched `[locale]` segment. Requests without a prefix
// use English, and unsupported segments are rejected by the locale layout.
export default getRequestConfig(async ({ requestLocale }) => {
  const requested = await requestLocale;
  const locale = isLocale(requested) ? requested : routing.defaultLocale;

  return {
    locale,
    messages: (await import(`../messages/${locale}.json`)).default,
  };
});

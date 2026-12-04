import { NextResponse, type NextRequest } from 'next/server';
import createMiddleware from 'next-intl/middleware';

import { routing } from '@/i18n/routing';
import { apiRequestHeaders, apiTarget } from '@/lib/api-proxy';

const localeProxy = createMiddleware(routing);

/**
 * Same-origin proxy to the API server (Fly.io): `/api/*` goes to
 * `SOAR_SCORE_API_URL` (set in Vercel for production; docs/deploying.md).
 *
 * It does what a `rewrites()` entry would, and adds the visitor's address and
 * the shared secret (`TRUSTED_PROXY_SECRET`) so the API's rate limits count
 * visitors, not this server (#904).
 */
export function proxy(request: NextRequest) {
  if (!request.nextUrl.pathname.startsWith('/api/')) {
    return localeProxy(request);
  }

  const target = apiTarget(
    request.nextUrl.pathname,
    request.nextUrl.search,
    process.env.SOAR_SCORE_API_URL,
  );
  return NextResponse.rewrite(new URL(target), {
    request: {
      headers: apiRequestHeaders(
        request.headers,
        process.env.TRUSTED_PROXY_SECRET,
      ),
    },
  });
}

export const config = {
  matcher: [
    '/api/:path*',
    // Keep static assets, metadata files, and Vercel telemetry out of locale routing.
    '/((?!api(?:/|$)|_next(?:/|$)|_vercel(?:/|$)|.*\\..*).*)',
  ],
};

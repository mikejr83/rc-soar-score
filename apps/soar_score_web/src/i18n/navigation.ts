import { createNavigation } from 'next-intl/navigation';

import { routing } from './routing';

// Locale-aware navigation helpers. Pages currently use plain `next/link`;
// switch to these when a non-default locale is added so paths get prefixes.
export const { Link, redirect, usePathname, useRouter, getPathname } =
  createNavigation(routing);

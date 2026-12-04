import { createNavigation } from 'next-intl/navigation';

import { routing } from './routing';

// Use these helpers for all internal links and client navigation.
export const { Link, redirect, usePathname, useRouter, getPathname } =
  createNavigation(routing);

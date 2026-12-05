import type { Metadata, Viewport } from 'next';
import type { ReactNode } from 'react';
import { NextIntlClientProvider } from 'next-intl';
import { getLocale } from 'next-intl/server';

import { SiteFooter } from '@/components/site-footer';
import { SiteHeader } from '@/components/site-header';
import {
  shareImage,
  siteDescription as description,
} from '@/lib/page-metadata';
import { siteName, siteUrl, tagline } from '@/lib/site';

import { accent, body, display } from './fonts';
import './globals.css';
import { Analytics } from '@vercel/analytics/next';

export const metadata: Metadata = {
  metadataBase: new URL(siteUrl),
  // Relative to each page, so every route names itself as its canonical URL.
  alternates: { canonical: './' },
  openGraph: {
    type: 'website',
    siteName,
    title: `${siteName} · ${tagline}`,
    description,
    images: [shareImage],
  },
  twitter: {
    card: 'summary_large_image',
    title: `${siteName} · ${tagline}`,
    description,
    images: [shareImage.url],
  },
  title: {
    default: `${siteName} · ${tagline}`,
    template: `%s · ${siteName}`,
  },
  description,
  icons: {
    icon: '/brand/rc-soar-score-mark-tiny.svg',
    apple: '/brand/rc-soar-score-app-icon.svg',
  },
};

export const viewport: Viewport = {
  themeColor: '#1c1b1a',
  width: 'device-width',
  initialScale: 1,
  viewportFit: 'cover',
};

export default async function RootLayout({
  children,
}: {
  children: ReactNode;
}) {
  const locale = await getLocale();

  return (
    <html
      lang={locale}
      className={`no-js ${display.variable} ${body.variable} ${accent.variable}`}
      suppressHydrationWarning
    >
      <body
        style={{
          minHeight: '100dvh',
          display: 'flex',
          flexDirection: 'column',
        }}
      >
        <NextIntlClientProvider locale={locale}>
          {/* Scroll reveals hide content until JavaScript runs; without it, globals.css shows everything.
            The stored theme choice is applied here too, before first paint. */}
          <script
            dangerouslySetInnerHTML={{
              __html:
                "document.documentElement.classList.remove('no-js');try{var t=localStorage.getItem('theme');if(t)document.documentElement.dataset.theme=t}catch(e){}",
            }}
          />
          <SiteHeader />
          <main id="main" style={{ flex: 1 }}>
            {children}
          </main>
          <SiteFooter />
          <Analytics />
        </NextIntlClientProvider>
      </body>
    </html>
  );
}

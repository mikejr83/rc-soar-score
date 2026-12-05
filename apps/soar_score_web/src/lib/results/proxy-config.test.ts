import { type ChildProcess, spawn } from "node:child_process";
import { createServer, type Server } from "node:http";
import { type AddressInfo, createServer as createNetServer } from "node:net";
import { afterAll, beforeAll, describe, expect, it } from "vitest";

import nextConfig from "../../../next.config";
import { siteUrl } from "@/lib/site";

/**
 * The public site reads the API through a same-origin rewrite (`/api/*`). The
 * API sets the cache policy (30-second `public` reads, `no-store` errors,
 * #906) and the rewrite must pass status, headers and body through untouched.
 * These tests run the real Next.js server against a stub upstream and ask it
 * through `/api`, the way a browser does.
 */

const visibleBody = JSON.stringify({ publication_id: "visible", scores: [] });
const forbiddenBody = JSON.stringify({ error: { code: "contest_not_visible", message: "hidden" } });
const notFoundBody = JSON.stringify({ error: { code: "not_found", message: "unknown" } });

const upstreamPaths: string[] = [];

function freePort(): Promise<number> {
  return new Promise((resolve, reject) => {
    const server = createNetServer();
    server.once("error", reject);
    server.listen(0, "127.0.0.1", () => {
      const { port } = server.address() as AddressInfo;
      server.close(() => resolve(port));
    });
  });
}

let upstream: Server;
let next: ChildProcess;
let site: string;

beforeAll(async () => {
  upstream = createServer((request, response) => {
    upstreamPaths.push(request.url ?? "");
    const reply = (status: number, cache: string, body: string) => {
      response.writeHead(status, {
        "content-type": "application/json",
        "cache-control": cache,
        "x-robots-tag": "noindex, nofollow",
      });
      response.end(body);
    };
    if (request.url?.endsWith("/visible")) reply(200, "public, max-age=30", visibleBody);
    else if (request.url?.endsWith("/hidden")) reply(403, "no-store", forbiddenBody);
    else reply(404, "no-store", notFoundBody);
  });
  await new Promise<void>((resolve) => upstream.listen(0, "127.0.0.1", resolve));
  const upstreamPort = (upstream.address() as AddressInfo).port;

  const port = await freePort();
  site = `http://127.0.0.1:${port}`;
  next = spawn(process.execPath, ["node_modules/next/dist/bin/next", "dev", "-p", String(port)], {
    env: { ...process.env, SOAR_SCORE_API_URL: `http://127.0.0.1:${upstreamPort}`, NEXT_TELEMETRY_DISABLED: "1" },
    stdio: "ignore",
  });

  // Ready once the proxy answers; the first request compiles the config.
  const deadline = Date.now() + 90_000;
  for (;;) {
    try {
      await fetch(`${site}/api/public/publications/visible`);
      return;
    } catch {
      if (Date.now() > deadline) throw new Error("next dev did not start");
      await new Promise((resolve) => setTimeout(resolve, 500));
    }
  }
}, 120_000);

afterAll(() => {
  next?.kill();
  upstream?.close();
});

describe("the /api proxy (#906)", () => {
  it("passes a shown publication through: status, cache policy, headers, body", async () => {
    const response = await fetch(`${site}/api/public/publications/visible`);

    expect(response.status).toBe(200);
    expect(response.headers.get("cache-control")).toBe("public, max-age=30");
    expect(response.headers.get("x-robots-tag")).toBe("noindex, nofollow");
    expect(response.headers.get("x-content-type-options")).toBe("nosniff");
    expect(response.headers.get("referrer-policy")).toBe("strict-origin-when-cross-origin");
    expect(response.headers.has("set-cookie")).toBe(false);
    expect(await response.text()).toBe(visibleBody);
    expect(upstreamPaths).toContain("/public/publications/visible");
  });

  it("passes a not-visible 403 through uncached, with the same body", async () => {
    const response = await fetch(`${site}/api/public/publications/hidden`);

    expect(response.status).toBe(403);
    expect(response.headers.get("cache-control")).toBe("no-store");
    expect(response.headers.has("set-cookie")).toBe(false);
    expect(await response.text()).toBe(forbiddenBody);
  });

  it("passes an unknown 404 through uncached, and differs from the 403 only by its body", async () => {
    const response = await fetch(`${site}/api/public/publications/unknown`);

    expect(response.status).toBe(404);
    expect(response.headers.get("cache-control")).toBe("no-store");
    expect(await response.text()).toBe(notFoundBody);
  });

  it("does not override the API's headers on the rewrite", async () => {
    const rules = nextConfig.headers ? await nextConfig.headers() : [];
    const own = rules.flatMap((rule) => rule.headers.map((header) => header.key.toLowerCase()));
    // The API sets these (#906); the site's security headers must not.
    for (const key of ["cache-control", "x-robots-tag", "content-type", "set-cookie"]) {
      expect(own).not.toContain(key);
    }
  });
}, 30_000);

describe("locale routes", () => {
  it("gives every homepage its own canonical and matching language alternate", async () => {
    for (const locale of ["en", "es", "de", "fr", "it"]) {
      const path = locale === "en" ? "/" : `/${locale}`;
      const expected = `${siteUrl}${locale === "en" ? "" : path}`;
      const response = await fetch(`${site}${path}`);
      expect(response.status).toBe(200);

      const html = await response.text();
      const links = [...html.matchAll(/<link\b[^>]*>/g)].map(([tag]) =>
        Object.fromEntries(
          [...tag.matchAll(/([\w-]+)="([^"]*)"/g)].map(([, key, value]) => [key.toLowerCase(), value]),
        ),
      );
      expect(links.find((link) => link.rel === "canonical")?.href).toBe(expected);
      expect(links.find((link) => link.rel === "alternate" && link.hreflang === locale)?.href).toBe(expected);
    }
  });

  it("keeps unprefixed URLs in English and serves Spanish at /es", async () => {
    const english = await fetch(`${site}/`, { headers: { "accept-language": "es" } });
    const englishHtml = await english.text();
    expect(english.status).toBe(200);
    expect(englishHtml).toContain('<html lang="en"');
    expect(englishHtml).toContain("Contest scoring that keeps up with the field.");

    const spanish = await fetch(`${site}/es`);
    const spanishHtml = await spanish.text();
    expect(spanish.status).toBe(200);
    expect(spanishHtml).toContain('<html lang="es"');
    expect(spanishHtml).toContain("Puntuación de competiciones que sigue al grupo.");
    expect(spanishHtml).toContain('href="/es/docs"');
  });

  it("keeps nested routes and query strings in the selected language", async () => {
    const response = await fetch(`${site}/es/results/contests?name=Open`);
    const html = await response.text();
    expect(response.status).toBe(200);
    expect(html).toContain('<html lang="es"');
    expect(html).toContain('href="/results/contests?name=Open"');
    expect(html).toContain('href="/es/results/contests?name=Open"');

    const unsupported = await fetch(`${site}/pt`);
    expect(unsupported.status).toBe(404);
  });

  it("serves the new languages and links to them from the picker", async () => {
    for (const [locale, title, name] of [
      ['de', 'Punktwertung, die mit dem Feld Schritt hält.', 'Deutsch'],
      ['fr', 'Un système de notation qui suit le groupe.', 'Français'],
      ['it', 'Un sistema di punteggio che sta al passo con il gruppo.', 'Italiano'],
    ]) {
      const response = await fetch(`${site}/${locale}`);
      const html = await response.text();
      expect(response.status).toBe(200);
      expect(html).toContain(`<html lang="${locale}"`);
      expect(html).toContain(title);
      expect(html).toContain(name);
      expect(html).toContain(`href="/${locale}"`);
    }
  });

  it("keeps legacy redirects in each language", async () => {
    const help = await fetch(`${site}/es/help`);
    expect(new URL(help.url).pathname).toBe('/es/docs');

    const competitions = await fetch(`${site}/es/docs/competitions`);
    expect(new URL(competitions.url).pathname).toBe('/es/docs/getting-started-contests');

    expect(new URL((await fetch(`${site}/de/help`)).url).pathname).toBe('/de/docs');
    expect(new URL((await fetch(`${site}/fr/results`)).url).pathname).toBe('/fr/results/contests');
    expect(new URL((await fetch(`${site}/it/docs/competitions`)).url).pathname).toBe('/it/docs/getting-started-contests');
  });
}, 30_000);

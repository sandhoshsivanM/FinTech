// The service worker is plain JS loaded into a fake global scope. These tests
// exist because a defect here does not throw — it silently hands respondWith()
// an undefined, and the browser turns that into "This page couldn't load".
import { describe, test, expect, beforeEach, vi } from 'vitest';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';

const SRC = readFileSync(join(process.cwd(), 'public/sw.js'), 'utf8');

interface FakeScope {
  addEventListener: (t: string, fn: (e: unknown) => void) => void;
  location: { origin: string };
  skipWaiting: () => void;
  clients: { claim: () => void };
  handlers: Record<string, (e: unknown) => void>;
}

function loadWorker(origin: string): FakeScope {
  const handlers: Record<string, (e: unknown) => void> = {};
  const scope = {
    addEventListener: (t: string, fn: (e: unknown) => void) => { handlers[t] = fn; },
    location: { origin },
    skipWaiting: () => {},
    clients: { claim: () => {} },
    handlers,
  } as FakeScope;
  // eslint-disable-next-line @typescript-eslint/no-implied-eval
  new Function('self', 'caches', 'fetch', 'Response', 'URL', SRC)(
    scope, globalThis.caches, globalThis.fetch, Response, URL,
  );
  return scope;
}

/** Runs the fetch handler and returns whatever it passed to respondWith. */
async function runFetch(scope: FakeScope, req: Partial<Request> & { url: string }) {
  let responded: unknown;
  let intercepted = false;
  scope.handlers.fetch({
    request: { method: 'GET', mode: 'navigate', ...req },
    respondWith: (v: unknown) => { intercepted = true; responded = v; },
    waitUntil: () => {},
  });
  return { intercepted, value: intercepted ? await responded : undefined };
}

beforeEach(() => {
  vi.stubGlobal('caches', {
    open: async () => ({ put: async () => {}, addAll: async () => {} }),
    match: async () => undefined, // every cache lookup misses
    keys: async () => [],
    delete: async () => true,
  });
});

describe('service worker fetch handler', () => {
  test('a failed fetch with an empty cache still yields a Response', async () => {
    // The exact bug: this used to resolve to undefined, and respondWith(undefined)
    // becomes a network error — the dead "This page couldn't load" screen.
    vi.stubGlobal('fetch', vi.fn().mockRejectedValue(new Error('offline')));
    const scope = loadWorker('https://khazana-app.netlify.app');
    const { intercepted, value } = await runFetch(scope, { url: 'https://khazana-app.netlify.app/dividends/' });

    expect(intercepted).toBe(true);
    expect(value).toBeInstanceOf(Response);
    expect(value).not.toBeUndefined();
  });

  test('the offline fallback page explains itself and is readable HTML', async () => {
    vi.stubGlobal('fetch', vi.fn().mockRejectedValue(new Error('offline')));
    const scope = loadWorker('https://khazana-app.netlify.app');
    const { value } = await runFetch(scope, { url: 'https://khazana-app.netlify.app/import/' });
    const res = value as Response;
    expect(res.status).toBe(200);
    expect(await res.text()).toContain('offline');
  });

  test('a failed sub-resource returns an error Response, not undefined', async () => {
    vi.stubGlobal('fetch', vi.fn().mockRejectedValue(new Error('offline')));
    const scope = loadWorker('https://khazana-app.netlify.app');
    const { value } = await runFetch(scope, {
      url: 'https://khazana-app.netlify.app/_next/static/chunks/x.js', mode: 'no-cors',
    });
    expect(value).toBeInstanceOf(Response);
  });

  test('custom schemes are not intercepted at all', async () => {
    // The desktop wrapper serves tauri://localhost and owns its own assets.
    vi.stubGlobal('fetch', vi.fn());
    const scope = loadWorker('tauri://localhost');
    const { intercepted } = await runFetch(scope, { url: 'tauri://localhost/dividends/' });
    expect(intercepted).toBe(false);
  });

  test('cross-origin requests are not intercepted', async () => {
    vi.stubGlobal('fetch', vi.fn());
    const scope = loadWorker('https://khazana-app.netlify.app');
    const { intercepted } = await runFetch(scope, { url: 'https://example.com/x.png' });
    expect(intercepted).toBe(false);
  });

  test('a successful fetch is passed straight through', async () => {
    const ok = new Response('hi', { status: 200 });
    vi.stubGlobal('fetch', vi.fn().mockResolvedValue(ok));
    const scope = loadWorker('https://khazana-app.netlify.app');
    const { value } = await runFetch(scope, { url: 'https://khazana-app.netlify.app/dividends/' });
    expect(value).toBe(ok);
  });
});

/** A cache stub holding `entries` (path -> body); records puts and deletes. */
function stubCaches(entries: Record<string, string>) {
  const puts: string[] = [];
  const pathOf = (r: string | { url: string }) => new URL(typeof r === 'string' ? r : r.url, 'https://k.app').pathname;
  const match = async (r: string | { url: string }) => {
    const body = entries[pathOf(r)];
    return body === undefined ? undefined : new Response(body, { status: 200 });
  };
  const deleted: string[] = [];
  const cache = {
    match,
    put: async (r: string | { url: string }) => { puts.push(pathOf(r)); },
    keys: async () => Object.keys(entries).map((p) => ({ url: `https://k.app${p}` })),
    delete: async (r: { url: string }) => { deleted.push(pathOf(r)); return true; },
  };
  vi.stubGlobal('caches', { open: async () => cache, match, keys: async () => [], delete: async () => true });
  return { puts, deleted };
}

describe('service worker strategies (v6)', () => {
  const ORIGIN = 'https://k.app';

  test('hashed files come from the cache without touching the network', async () => {
    stubCaches({ '/_next/static/chunks/a.js': 'cached' });
    const net = vi.fn();
    vi.stubGlobal('fetch', net);
    const { value } = await runFetch(loadWorker(ORIGIN), { url: `${ORIGIN}/_next/static/chunks/a.js`, mode: 'no-cors' });
    expect(await (value as Response).text()).toBe('cached');
    expect(net).not.toHaveBeenCalled();
  });

  test('page data within a build comes from the cache with no network at all', async () => {
    stubCaches({ '/analytics/index.txt': 'cached' });
    const net = vi.fn();
    vi.stubGlobal('fetch', net);
    const { value } = await runFetch(loadWorker(ORIGIN), { url: `${ORIGIN}/analytics/index.txt?_rsc=abc`, mode: 'cors' });
    expect(await (value as Response).text()).toBe('cached');
    expect(net).not.toHaveBeenCalled();
  });

  test('opening the app uses the cached page at once', async () => {
    stubCaches({ '/reports/': 'cached page' });
    const net = vi.fn();
    vi.stubGlobal('fetch', net);
    const { value } = await runFetch(loadWorker(ORIGIN), { url: `${ORIGIN}/reports/` });
    expect(await (value as Response).text()).toBe('cached page');
    expect(net).not.toHaveBeenCalled();
  });

  test('an uncached page on a hanging network falls back to the dashboard after the timeout', async () => {
    vi.useFakeTimers();
    try {
      stubCaches({ '/dashboard/': 'cached page' });
      vi.stubGlobal('fetch', vi.fn(() => new Promise(() => {}))); // never answers
      const pending = runFetch(loadWorker(ORIGIN), { url: `${ORIGIN}/reports/` });
      await vi.advanceTimersByTimeAsync(2600);
      const { value } = await pending;
      expect(await (value as Response).text()).toBe('cached page');
    } finally {
      vi.useRealTimers();
    }
  });

  test('the update check, the worker itself and the quote relay are never intercepted', async () => {
    stubCaches({});
    vi.stubGlobal('fetch', vi.fn());
    const scope = loadWorker(ORIGIN);
    for (const path of ['/build.json', '/sw.js', '/precache.json', '/.netlify/functions/quote']) {
      const { intercepted } = await runFetch(scope, { url: `${ORIGIN}${path}`, mode: 'cors' });
      expect(intercepted, path).toBe(false);
    }
  });

  test('install saves the listed files and prunes hashed files the build no longer has', async () => {
    const { puts, deleted } = stubCaches({ '/_next/static/chunks/old.js': 'x', '/_next/static/media/f.woff2': 'y' });
    vi.stubGlobal('fetch', vi.fn(async (u: string) => (u === '/precache.json'
      ? new Response(JSON.stringify({
        files: ['/dashboard/', '/dashboard/index.txt', '/_next/static/chunks/new.js'],
        keep: ['/_next/static/chunks/new.js', '/_next/static/media/f.woff2'],
      }), { status: 200 })
      : new Response('body', { status: 200 }))));
    const scope = loadWorker(ORIGIN);
    let done: Promise<unknown> = Promise.resolve();
    scope.handlers.install({ waitUntil: (p: Promise<unknown>) => { done = p; } });
    await done;
    expect(puts.sort()).toEqual(['/_next/static/chunks/new.js', '/dashboard/', '/dashboard/index.txt']);
    expect(deleted).toEqual(['/_next/static/chunks/old.js']); // the font saved on first use stays
  });
});

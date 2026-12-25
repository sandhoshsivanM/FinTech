// Khazana service worker — cache-first for hashed files, network with a timeout for pages.
// Privacy: caches only the app's own static assets so it works offline; makes
// NO external requests and never touches your encrypted data (that's in
// IndexedDB). A new build still loads fresh: its hashed files have new names,
// and its page data is refreshed behind every read (see v6 below).
//
// v4 fixes a defect that killed whole screens:
//
//   respondWith() must be given a Response. The previous handler ended in
//   `... : undefined`, so a failed fetch plus a cache miss resolved to
//   undefined, which the browser turns into a network error — rendering the
//   platform's "This page couldn't load" page instead of the app. Only `/` and
//   `/dashboard` were ever precached, so every other route (Dividends, Import,
//   Reports…) was one fetch hiccup away from a dead page.
//
//   It also now ignores non-http(s) schemes entirely. Under the desktop
//   wrapper the origin is tauri://localhost, where a service-worker fetch of a
//   custom protocol can fail outright — which turned the bug above from
//   intermittent into reliable.
//
// v5 adds a notificationclick handler. Nothing else about the caching changed
// — the version bump is what makes the new handler take effect, since the
// activate step below deletes every cache that is not the current name and a
// worker with an unchanged body would not be treated as new.
//
// v6 makes it fast. v5 was network-first for every request, so each screen
// change waited for the network even for files already on the phone; on a weak
// mobile signal a request only fell back to the cache once it had failed, which
// took seconds (a tester measured about ten a screen). Now everything of ours
// comes from the cache first, and the network only fills a miss:
//
//   - /_next/static/* is content-hashed. It lives in STATIC, which survives
//     deploys; each install prunes it to the files that build lists.
//   - Everything else (pages, Next's RSC *.txt page data, bank logos, fonts,
//     the instrument list) lives in PAGES, a cache per build. Within one build
//     none of it can change, so there is nothing to revalidate: a deploy ships
//     a new worker (the build id below), which starts a fresh PAGES and deletes
//     the old one when it activates.
//   - Opening the app comes from the cache too, so it starts at once with any
//     signal or none; with no cached copy it waits for the network at most
//     NAV_TIMEOUT_MS before falling back to the cached dashboard.
//   - Install precaches every route and chunk in /precache.json (written by
//     scripts/write-precache.mjs after the build), so after the first visit
//     every screen opens with no network at all.
//   - build.json (the update check), sw.js, precache.json and the quote relay
//     are never intercepted: they must always come from the network. The
//     browser checks sw.js for a new version on its own, and UpdateBanner
//     offers the reload.
//
// write-precache.mjs replaces the build id below, which also makes every deploy
// a byte-different worker, so the browser installs it.
const BUILD = '__KHAZANA_BUILD_ID__';
const STATIC = 'khazana-static-v1';
const PAGES = `khazana-pages-${BUILD}`;
const NAV_TIMEOUT_MS = 2500;

/** Requests that must always reach the network untouched. */
const NEVER = new Set(['/build.json', '/sw.js', '/precache.json']);

/** Fetches the build's file list and caches what is not cached yet. */
async function precache() {
  let list;
  try {
    const res = await fetch('/precache.json', { cache: 'no-store' });
    if (!res.ok) return;
    list = await res.json();
  } catch {
    return; // offline, or a dev server without the manifest: nothing to do
  }
  const statics = await caches.open(STATIC);
  const pages = await caches.open(PAGES);
  // Every hashed file of this build, saved now or on first use.
  const keepStatic = new Set(list.keep || []);
  const want = [];
  for (const path of list.files || []) {
    const isStatic = path.startsWith('/_next/static/');
    const cache = isStatic ? statics : pages;
    if (!(await cache.match(path, { ignoreSearch: true, ignoreVary: true }))) want.push([cache, path]);
  }
  // A few at a time: a phone on mobile data should not open 300 requests at once.
  for (let i = 0; i < want.length; i += 6) {
    await Promise.all(want.slice(i, i + 6).map(([cache, path]) =>
      fetch(path).then((r) => (r && r.ok ? cache.put(path, r) : undefined)).catch(() => {})));
  }
  // Drop hashed files this build no longer lists.
  if (keepStatic.size) {
    for (const req of await statics.keys()) {
      if (!keepStatic.has(new URL(req.url).pathname)) await statics.delete(req);
    }
  }
}

self.addEventListener('install', (event) => {
  self.skipWaiting();
  event.waitUntil(precache());
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys()
      .then((keys) => Promise.all(keys.filter((k) => k !== STATIC && k !== PAGES).map((k) => caches.delete(k))))
      .then(() => self.clients.claim()),
  );
});

/** Last-resort page, so a cache miss while offline still explains itself. */
function offlinePage() {
  return new Response(
    '<!doctype html><meta charset="utf-8">'
    + '<meta name="viewport" content="width=device-width,initial-scale=1">'
    + '<title>Khazana — offline</title>'
    + '<body style="margin:0;background:#07080B;color:#e7e9ee;font:16px/1.6 system-ui,-apple-system,sans-serif">'
    + '<div style="max-width:32rem;margin:20vh auto;padding:0 1.5rem;text-align:center">'
    + '<h1 style="font-size:1.25rem;margin:0 0 .5rem">You appear to be offline</h1>'
    + '<p style="margin:0 0 1.5rem;color:#9aa1ae">This screen has not been saved for offline use yet. '
    + 'Reconnect and reload — your data is untouched and still on this device.</p>'
    + '<button onclick="location.reload()" style="font:inherit;padding:.6rem 1.2rem;border-radius:.75rem;'
    + 'border:1px solid #2a2f3a;background:#12151c;color:inherit;cursor:pointer">Reload</button>'
    + '</div></body>',
    { status: 200, headers: { 'Content-Type': 'text/html; charset=utf-8' } },
  );
}

/** Stores a good same-origin response; never throws. */
function keep(cacheName, req, res) {
  if (res && res.status === 200 && res.type === 'basic') {
    const copy = res.clone();
    caches.open(cacheName).then((c) => c.put(req, copy)).catch(() => {});
  }
  return res;
}

async function cached(req) {
  return (await caches.match(req, { ignoreVary: true }))
    || (await caches.match(req, { ignoreSearch: true, ignoreVary: true }));
}

/** The cache first; the network fills a miss and is saved into `cacheName`. */
async function cacheFirst(req, cacheName) {
  const hit = await cached(req);
  if (hit) return hit;
  try {
    return keep(cacheName, req, await fetch(req));
  } catch {
    // A genuinely missing asset while offline. Response.error() is a real
    // Response, so the page keeps control instead of being torn down.
    return Response.error();
  }
}

/** Opening the app: the cached page at once; else the network, but not forever. */
async function navigation(event, req) {
  const hit = await cached(req);
  if (hit) return hit;
  const fresh = fetch(req).then((res) => keep(PAGES, req, res));
  const timeout = new Promise((resolve) => setTimeout(() => resolve(null), NAV_TIMEOUT_MS));
  try {
    const res = await Promise.race([fresh, timeout]);
    if (res) return res;
    event.waitUntil(fresh.catch(() => {})); // still save it for next time
  } catch {
    /* offline: fall through to the shell */
  }
  const shell = (await caches.match('/dashboard/', { ignoreVary: true })) || (await caches.match('/', { ignoreVary: true }));
  if (shell) return shell;
  // Nothing cached at all (the very first visit): wait for the network after all.
  try {
    return await fresh;
  } catch {
    return offlinePage();
  }
}

self.addEventListener('fetch', (event) => {
  const req = event.request;
  if (req.method !== 'GET') return;

  let url;
  try {
    url = new URL(req.url);
  } catch {
    return; // unparseable — leave it to the browser
  }

  if (url.origin !== self.location.origin) return; // never proxy external
  // Custom schemes (tauri://, capacitor://) are served by the host app itself.
  // Intercepting them buys nothing and can fail the request outright.
  if (url.protocol !== 'http:' && url.protocol !== 'https:') return;
  if (NEVER.has(url.pathname) || url.pathname.startsWith('/.netlify/')) return;

  if (req.mode === 'navigate') event.respondWith(navigation(event, req));
  else event.respondWith(cacheFirst(req, url.pathname.startsWith('/_next/static/') ? STATIC : PAGES));
});

// --- Notifications ----------------------------------------------------------
//
// There is deliberately NO 'push' listener here, and there should not be one.
//
// Web Push would mean a server holding the VAPID private key, storing a
// subscription per device, deciding when to send, and composing the message —
// so "Groceries budget 90% used" would be written by a machine that is not this
// one. The relay (Google's, Mozilla's, Apple's) could not read the payload, but
// the sender necessarily could, and that is the whole claim in THREAT-MODEL.md.
// Khazana therefore shows notifications only from code running in this browser,
// about data already decrypted in this browser.
//
// The cost of that is stated plainly rather than hidden: on the web nothing is
// checked while the app is closed. The Notification Triggers API, which would
// have allowed a locally scheduled notification, never shipped. The mobile apps
// do not have this limitation, because there the OS holds the alarm.
self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  const url = (event.notification.data && event.notification.data.url) || '/dashboard';

  event.waitUntil((async () => {
    const clients = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
    for (const client of clients) {
      let sameOrigin = false;
      try {
        sameOrigin = new URL(client.url).origin === self.location.origin;
      } catch {
        sameOrigin = false;
      }
      if (!sameOrigin) continue;
      await client.focus();
      // postMessage, not client.navigate(): a hard navigate re-mounts the app,
      // which throws away the unlocked vault key and puts the PIN screen in
      // front of someone who was already looking at their data. The client
      // listens for this and routes with the router instead.
      client.postMessage({ type: 'khazana:navigate', url });
      return;
    }
    await self.clients.openWindow(url);
  })());
});

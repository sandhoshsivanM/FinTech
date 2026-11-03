/**
 * Frame-accurate footage of the real Khazana webapp, for the launch film.
 *
 * capture-phone.mjs takes one still per screen. This records the app moving:
 * each shot is a short timeline of real interactions (typing into Quick add,
 * swiping the wallet, editing a recurring rule) captured at a true 60fps.
 *
 * Screen recording runs in real time and drops frames, which is what made the
 * old ad judder. Here time is virtual instead: the context clock is paused,
 * and for every frame we advance it by 1/60s, seek every CSS transition and
 * WAAPI animation (document.getAnimations()) to the same virtual time, then
 * take a screenshot. JS timers, requestAnimationFrame, framer-motion and the
 * charts' CSS draw-ins all step together, however slow the screenshot is.
 *
 * Serves webapp/out on :3211 (rebuild with `cd webapp && npm run build`).
 * Output: public/flows/<device>-<shot>/%04d.jpg, then encoded to
 * public/flows/<device>-<shot>.mp4 with ffmpeg and the frames removed.
 *
 *   node scripts/capture-flows.mjs                 # every shot
 *   node scripts/capture-flows.mjs phone:add desk:board   # just these
 *
 * The .mp4s are not committed (regenerate them with this script); the .json
 * event files are, because the film imports them.
 */
import { chromium } from 'playwright';
import { spawn, spawnSync } from 'node:child_process';
import { mkdir, rm, writeFile } from 'node:fs/promises';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const HERE = dirname(fileURLToPath(import.meta.url));
const OUT_DIR = resolve(HERE, '../../webapp/out');
const FLOWS = resolve(HERE, '../public/flows');
const PORT = 3211;
const BASE = `http://localhost:${PORT}`;
const PIN = '246810'; // throwaway: the vault lives in this headless profile only
const FPS = 60;
// THEME=light captures the app in its light theme (cards go to public/cards-light/).
const THEME = process.env.THEME === 'light' ? 'light' : 'dark';
// Remotion's own ffmpeg: self-contained, so a broken system ffmpeg can't stop us.
const FFDIR = resolve(HERE, '../node_modules/@remotion/compositor-darwin-arm64');
export const ffmpeg = (args) => spawnSync(`${FFDIR}/ffmpeg`, args, { stdio: 'inherit', env: { ...process.env, DYLD_LIBRARY_PATH: FFDIR } });
const DT = 1000 / FPS;

const DEVICES = {
  phone: { viewport: { width: 390, height: 844 }, deviceScaleFactor: 3, isMobile: true, hasTouch: true },
  desk: { viewport: { width: 1440, height: 900 }, deviceScaleFactor: 2 },
  // For stills of single cards, which the film floats in 3D at up to 4K.
  cards: { viewport: { width: 1440, height: 900 }, deviceScaleFactor: 3 },
  // Whole pages in motion: each card's draw-in, cut out per card afterwards.
  anim: { viewport: { width: 1440, height: 900 }, deviceScaleFactor: 2 },
};

const prefs = {
  'khazana-tour-done': '1',
  'khazana-nav-collapsed': '0',
  'khazana-ghost': '0',
  'khazana-demo-market': '1',
  'khazana-theme': THEME,
};

const HIDE_CHROME = `
  * { caret-color: transparent !important; }
  :focus, :focus-visible { outline: none !important; box-shadow: none !important; }
  nextjs-portal, [data-nextjs-toast] { display: none !important; }
  ::-webkit-scrollbar { display: none !important; }
`;

/* ------------------------------------------------------------------ engine */

/**
 * Runs in the page: pauses every animation on first sight and pins it to
 * virtual time, so CSS transitions and WAAPI move only when we say so.
 */
function syncAnimations(now) {
  const seen = (window.__flowAnims ||= new WeakMap());
  for (const a of document.getAnimations()) {
    let s = seen.get(a);
    if (!s) {
      s = { t0: now, base: a.currentTime ?? 0 };
      seen.set(a, s);
      a.pause();
    }
    const t = s.base + (now - s.t0) * (a.playbackRate || 1);
    const end = a.effect?.getComputedTiming().endTime ?? Infinity;
    if (Number.isFinite(end) && t >= end) {
      a.finish(); // resolves .finished, fires transitionend
    } else {
      a.currentTime = t;
    }
  }
}

class Recorder {
  constructor(page, dir) {
    this.page = page;
    this.dir = dir;
    this.n = 0;
    this.now = 0;
    this.events = []; // { frame, kind } — where the film puts its sound effects
  }
  mark(kind) {
    this.events.push({ frame: this.n, kind });
  }
  /** Advance virtual time one frame and save it. */
  async frame() {
    await this.page.clock.runFor(DT);
    this.now += DT;
    await this.page.evaluate(syncAnimations, this.now);
    await this.page.screenshot({ path: `${this.dir}/${String(this.n++).padStart(4, '0')}.jpg`, type: 'jpeg', quality: 94 });
  }
  async hold(ms) {
    for (let i = 0; i < Math.round(ms / DT); i++) await this.frame();
  }
  /** Types one character every `every` frames, the way a person does. */
  async type(text, every = 3) {
    this.mark('type');
    for (const ch of text) {
      await this.page.keyboard.type(ch);
      for (let i = 0; i < every; i++) await this.frame();
    }
  }
  /** A finger moving from a to b with an ease-in-out, one step per frame. */
  async drag(a, b, ms = 380) {
    const m = this.page.mouse;
    this.mark('swipe');
    await m.move(a.x, a.y);
    await m.down();
    const steps = Math.round(ms / DT);
    for (let i = 1; i <= steps; i++) {
      const t = i / steps;
      const e = t < 0.5 ? 4 * t * t * t : 1 - (-2 * t + 2) ** 3 / 2;
      await m.move(a.x + (b.x - a.x) * e, a.y + (b.y - a.y) * e);
      await this.frame();
    }
    await m.up();
  }
  /** Smooth scroll by `dy` over `ms`, eased, one step per frame. */
  async scroll(dy, ms = 900) {
    const start = await this.page.evaluate(() => window.scrollY);
    const steps = Math.round(ms / DT);
    for (let i = 1; i <= steps; i++) {
      const t = i / steps;
      const e = 1 - (1 - t) ** 3;
      await this.page.evaluate((y) => window.scrollTo(0, y), start + dy * e);
      await this.frame();
    }
  }
  /** Click the centre of a locator without Playwright's rAF-based waits. */
  async tap(locator) {
    const box = await locator.boundingBox();
    if (!box) throw new Error(`nothing to tap: ${locator}`);
    this.mark('tap');
    await this.page.mouse.click(box.x + box.width / 2, box.y + box.height / 2);
  }
}

/* ------------------------------------------------------------------- setup */

const server = spawn('python3', ['-m', 'http.server', String(PORT), '--bind', '127.0.0.1', '-d', OUT_DIR], { stdio: 'ignore' });
process.on('exit', () => server.kill());
for (let i = 0; i < 30; i++) {
  try { await fetch(BASE); break; } catch { await new Promise((r) => setTimeout(r, 500)); }
}

const browser = await chromium.launch();

async function openApp(device) {
  const ctx = await browser.newContext({
    ...DEVICES[device],
    colorScheme: THEME,
    locale: 'en-IN',
    timezoneId: 'Asia/Kolkata',
  });
  // Installed before any page script so the app's timers, Date and rAF are
  // ours; it runs in real time until a shot pauses it.
  await ctx.clock.install({ time: new Date('2026-10-26T10:30:00+05:30') });
  const page = await ctx.newPage();
  page.setDefaultTimeout(30000);
  page.setDefaultNavigationTimeout(120000);
  page.on('pageerror', (e) => console.warn('  page error:', e.message));

  await page.goto(BASE + '/dashboard');
  await page.evaluate((p) => { for (const [k, v] of Object.entries(p)) localStorage.setItem(k, v); }, prefs);
  await page.reload();
  await unlock(page);
  await go(page, '/settings');
  await page.getByRole('button', { name: 'Load sample data' }).click();
  await page.getByText('Sample data loaded', { exact: false }).waitFor({ timeout: 90000 });
  await page.addStyleTag({ content: HIDE_CHROME });
  return { ctx, page };
}

/** Handles both first-run setup (PIN twice) and a plain unlock. */
async function unlock(page) {
  const pin = page.getByPlaceholder(/Create PIN|Enter PIN/);
  try { await pin.waitFor({ timeout: 8000 }); } catch { return; }
  await pin.fill(PIN);
  const confirm = page.getByPlaceholder('Confirm PIN');
  if (await confirm.count()) await confirm.fill(PIN);
  await page.getByRole('button', { name: /Create vault|Unlock/ }).click();
  await pin.waitFor({ state: 'detached', timeout: 20000 });
}

/** Client-side navigation keeps the in-memory vault key. */
async function go(page, path) {
  await page.evaluate((p) => window.next.router.push(p), path);
  await page.waitForURL((u) => u.pathname.startsWith(path), { timeout: 20000 });
}

/**
 * Lands on `path` in real time, lets it settle, then pauses the clock so the
 * recording starts from a still frame. With `enter`, the route is pushed
 * after the pause instead, so its entrance animation is recorded.
 */
async function begin(page, path, { enter = false, scrollY = 0 } = {}) {
  if (!enter) {
    await go(page, path);
    await page.waitForTimeout(1800);
    await page.evaluate((y) => window.scrollTo(0, y), scrollY);
    await page.waitForTimeout(300);
  }
  await page.evaluate(() => document.activeElement?.blur?.());
  const t = await page.evaluate(() => Date.now());
  await page.clock.pauseAt(t + 50);
  if (enter) {
    await page.evaluate((p) => window.next.router.push(p), path);
    await page.waitForURL((u) => u.pathname.startsWith(path), { timeout: 20000 });
    await page.evaluate((y) => window.scrollTo(0, y), scrollY);
  }
}

/* ------------------------------------------------------------------- shots */

/** Scrolls so `locator` sits at `at` (0 top … 1 bottom) of the viewport, eased. */
async function scrollTo(r, page, locator, at = 0.3, ms = 900) {
  const box = await locator.boundingBox();
  const vh = page.viewportSize().height;
  await r.scroll(box.y - vh * at, ms);
}

// A broker export with names the sample vault doesn't hold yet, so every row
// is a fresh position. Illustrative, like any demo file.
const HOLDINGS_CSV = [
  'Instrument,Qty.,Avg. cost,LTP',
  'TRENT,14,5120.00,5486.40',
  'DMART,10,3890.00,4122.75',
  'HAL,18,3960.50,4412.20',
  'POLYCAB,8,6240.00,6815.90',
  'PIDILITIND,22,2785.00,2931.60',
  'DIXON,4,13450.00,15212.00',
].join('\n');

const MONTAGE = [
  ['goals', '/goals'], ['budget', '/budget'], ['calendar', '/calendar'], ['investments', '/investments'],
  ['holdings', '/holdings'], ['tax', '/tax'], ['reports', '/reports'], ['forecast', '/forecast'],
  ['insurance', '/insurance'], ['liabilities', '/liabilities'], ['reconcile', '/reconcile'], ['alerts', '/alerts'],
  ['transactions', '/transactions'], ['accounts', '/accounts'], ['markets', '/markets'], ['settings', '/settings'],
];

const SHOTS = {
  // The chart board: every card a different chart, drawn in as it scrolls past.
  'phone:board': async (r, page) => {
    await begin(page, '/dashboard', { enter: true });
    await r.hold(1400);
    const board = page.getByText('Income', { exact: true }).first();
    await scrollTo(r, page, board, 0.15, 1600);
    await r.hold(500);
    await r.scroll(1400, 2600);
    await r.hold(600);
  },
  // Wallet: swipe the front card away, twice.
  'phone:wallet': async (r, page) => {
    await begin(page, '/dashboard');
    const wallet = page.getByRole('region', { name: 'My wallet' });
    await page.evaluate(() => window.scrollTo(0, 0));
    const box0 = await wallet.boundingBox();
    await page.evaluate((y) => window.scrollTo(0, y), box0.y - 180);
    await r.hold(500);
    for (let i = 0; i < 2; i++) {
      const b = await wallet.boundingBox();
      const y = b.y + b.height * 0.45;
      await r.drag({ x: b.x + b.width * 0.7, y }, { x: b.x + b.width * 0.05, y }, 320);
      await r.hold(900);
    }
  },
  // Quick add: type a sentence, Parse fills the form, Save.
  'phone:add': async (r, page) => {
    await begin(page, '/add');
    await r.hold(400);
    await page.getByPlaceholder('e.g. spent 450 on groceries at bigbasket').focus();
    await r.hold(150);
    await r.type('spent 450 on groceries at bigbasket', 3);
    await r.hold(350);
    await r.tap(page.getByRole('button', { name: 'Parse' }));
    await r.hold(1500);
    const save = page.getByRole('button', { name: /^(Save|Add)/ }).last();
    await scrollTo(r, page, save, 0.55, 900);
    await r.hold(250);
    await r.tap(save);
    await r.hold(1300);
  },
  // Recurring: open Netflix, change the amount, save the rule. Desktop, where
  // the list has room for the merchant names.
  'desk:recurring': async (r, page) => {
    await begin(page, '/recurring');
    await r.hold(500);
    const row = page.getByText('Netflix', { exact: true }).first();
    await scrollTo(r, page, row, 0.55, 700);
    await r.hold(250);
    await r.tap(row);
    await r.hold(300);
    const amount = page.getByPlaceholder('0.00').first();
    await scrollTo(r, page, amount, 0.25, 900);
    await amount.focus();
    await page.keyboard.press('ControlOrMeta+a');
    await r.hold(250);
    await r.type('499', 6);
    await r.hold(450);
    await r.tap(page.getByRole('button', { name: /Save|Update/ }).first());
    await r.hold(900);
    await scrollTo(r, page, page.getByText('Netflix', { exact: true }).first(), 0.55, 900);
    await r.hold(900);
  },
  // Import: pick Zerodha, drop the file, review, import.
  'phone:import': async (r, page) => {
    await begin(page, '/import');
    await r.hold(500);
    const z = page.getByRole('button', { name: /Zerodha/ }).first();
    await scrollTo(r, page, z, 0.4, 900);
    await r.tap(z);
    await r.hold(500);
    const input = page.locator('input[type="file"]').first();
    await input.setInputFiles({ name: 'holdings.csv', mimeType: 'text/csv', buffer: Buffer.from(HOLDINGS_CSV) });
    await r.hold(300);
    const go = page.getByRole('button', { name: /^Import \d+ rows?/ });
    await go.waitFor();
    await scrollTo(r, page, go, 0.75, 1300);
    await r.hold(500);
    await r.tap(go);
    await r.hold(1400);
  },
  'phone:score': async (r, page) => {
    await begin(page, '/score', { enter: true });
    await r.hold(2600);
    await r.scroll(700, 1600);
    await r.hold(500);
  },
  'phone:safety': async (r, page) => {
    await begin(page, '/safety-net', { enter: true });
    await r.hold(2400);
    await r.scroll(600, 1400);
    await r.hold(400);
  },
  // Ghost mode: one tap hides every amount, another brings them back.
  'phone:ghost': async (r, page) => {
    await begin(page, '/dashboard');
    await r.hold(600);
    const eye = page.getByRole('button', { name: 'Privacy (Ghost mode)' });
    await r.tap(eye);
    await r.hold(1500);
    await r.tap(eye);
    await r.hold(900);
  },
  // Lock: the vault closes; the PIN opens it again.
  'phone:lock': async (r, page) => {
    await begin(page, '/dashboard');
    await r.hold(400);
    await r.tap(page.getByRole('button', { name: 'Lock vault' }));
    await r.hold(900);
    const pin = page.getByPlaceholder(/Enter PIN/);
    await pin.waitFor();
    await pin.focus();
    await r.type(PIN, 6);
    await r.hold(200);
    r.mark('tap');
    await page.getByRole('button', { name: /Unlock/ }).click({ noWaitAfter: true, force: true });
    // PBKDF2 (600k rounds) runs on real time; keep stepping frames until it opens.
    for (let i = 0; i < 300 && (await pin.count()); i++) await r.frame();
    r.mark('unlocked');
    await r.hold(1200);
  },
  // Every other screen, entering one after another.
  'phone:montage': async (r, page) => {
    await begin(page, '/dashboard');
    for (const [, path] of MONTAGE) {
      await page.evaluate((p) => window.next.router.push(p), path);
      await page.waitForURL((u) => u.pathname.startsWith(path));
      await page.evaluate(() => window.scrollTo(0, 0));
      await r.hold(1000);
    }
  },
  // Desktop: the board on a big screen.
  'desk:board': async (r, page) => {
    await begin(page, '/dashboard', { enter: true });
    await r.hold(1600);
    await r.scroll(900, 3000);
    await r.hold(600);
  },
  // Single UI cards as stills (public/cards/<name>.png), settled, for the 3D
  // scenes that lift the interface out of the screen.
  'cards:cards': async (r, page) => {
    const out = resolve(FLOWS, THEME === 'light' ? '../cards-light' : '../cards');
    await mkdir(out, { recursive: true });
    const card = (title) => page.locator('section.card', { has: page.getByText(title, { exact: true }) }).first();
    const shoot = async (name, loc) => {
      await loc.scrollIntoViewIfNeeded();
      await page.waitForTimeout(1600); // let the draw-in finish
      await loc.screenshot({ path: `${out}/${name}.png` });
      console.log(`    card ${name}`);
    };
    await go(page, '/dashboard');
    await page.waitForTimeout(1500);
    const board = {
      income: 'Income', goalsaved: 'Saved toward goals', week: 'Spent this week', inout: 'Money in and out',
      cashflow: 'Cash flow', category: 'Spending by category', goals: 'Goals', budgets: 'Budgets', daily: 'Daily spending',
    };
    for (const [name, title] of Object.entries(board)) await shoot(name, card(title));
    await shoot('wallet', page.getByRole('region', { name: 'My wallet' }));
    await shoot('balance', page.locator('section.card, div.card', { has: page.getByText('Total balance', { exact: true }) }).first());
    await go(page, '/score');
    await page.waitForTimeout(1500);
    await shoot('score', page.locator('.card', { has: page.getByText('Strong', { exact: true }) }).first());
    await go(page, '/safety-net');
    await page.waitForTimeout(1500);
    await shoot('safety', page.locator('.card', { has: page.getByText('Emergency fund', { exact: true }) }).first());
  },
  // Every card on each feature page, for the explainer film to pick from
  // (public/explainer/<route>-<n>.png), plus the notifications panel.
  'cards:pages': async (r, page) => {
    const out = resolve(FLOWS, `../explainer${THEME === 'light' ? '' : '-dark'}`);
    await mkdir(out, { recursive: true });
    const routes = ['dashboard', 'transactions', 'calendar', 'budget', 'import', 'investments', 'holdings', 'liabilities', 'insurance', 'recurring', 'goals', 'alerts', 'reports', 'score', 'safety-net', 'tax', 'forecast'];
    for (const route of routes) {
      await go(page, `/${route}`);
      await page.waitForTimeout(1800);
      const cards = page.locator('main .card, main section.card');
      const count = Math.min(await cards.count(), 10);
      let n = 0;
      for (let i = 0; i < count; i++) {
        const c = cards.nth(i);
        const box = await c.boundingBox();
        if (!box || box.height < 90 || box.width < 200) continue;
        await c.scrollIntoViewIfNeeded();
        await page.waitForTimeout(900);
        await c.screenshot({ path: `${out}/${route}-${n++}.png` }).catch(() => {});
      }
      await page.evaluate(() => window.scrollTo(0, 0));
      console.log(`    ${route}: ${n} cards`);
    }
    await go(page, '/dashboard');
    await page.waitForTimeout(1200);
    await page.getByRole('button', { name: /^Notifications/ }).click();
    await page.waitForTimeout(900);
    const panel = page.locator('div', { has: page.locator('p.eyebrow', { hasText: 'Notifications' }) }).last();
    await panel.screenshot({ path: `${out}/notifications-panel.png` }).catch((e) => console.warn(e.message));
    await page.screenshot({ path: `${out}/notifications-page.png` });
    await page.keyboard.press('Escape');
  },
  // The pieces that only exist after an action: the open notifications
  // panel, and the import preview and its result.
  'cards:extra': async (r, page) => {
    const out = resolve(FLOWS, `../explainer${THEME === 'light' ? '' : '-dark'}`);
    await go(page, '/dashboard');
    await page.waitForTimeout(1200);
    await page.getByRole('button', { name: /^Notifications/ }).click();
    await page.waitForTimeout(900);
    await page.locator('div.card', { has: page.locator('p.eyebrow', { hasText: 'Notifications' }) }).last().screenshot({ path: `${out}/notifications-list.png` });
    await page.keyboard.press('Escape');
    await page.mouse.click(5, 400);
    await go(page, '/import');
    await page.waitForTimeout(1500);
    await page.getByRole('button', { name: /Zerodha/ }).first().click();
    await page.locator('input[type="file"]').first().setInputFiles({ name: 'holdings.csv', mimeType: 'text/csv', buffer: Buffer.from(HOLDINGS_CSV) });
    const go2 = page.getByRole('button', { name: /^Import \d+ rows?/ });
    await go2.waitFor();
    await page.waitForTimeout(800);
    const preview = page.locator('.card', { has: go2 }).last();
    await preview.scrollIntoViewIfNeeded();
    await preview.screenshot({ path: `${out}/import-preview.png` });
    await go2.click();
    await page.getByText(/Imported/).first().waitFor();
    await page.waitForTimeout(800);
    await page.locator('.card', { has: page.getByText(/Imported/).first() }).last().screenshot({ path: `${out}/import-done.png` });
    console.log('    notifications, import preview, import done');
  },
  // Each feature page entering at 60fps with the viewport as tall as the page,
  // so every card animates on screen at once. Frames go to
  // public/anim/<route>/, card boxes to public/anim/<route>.json; then
  // scripts/cut-cards.py cuts one clip per card.
  'anim:pages': async (r, page) => {
    const out = resolve(FLOWS, '../anim');
    const routes = ['dashboard', 'transactions', 'calendar', 'budget', 'investments', 'holdings', 'liabilities', 'recurring', 'alerts', 'reports'];
    for (const route of routes) {
      await go(page, `/${route}`);
      await page.waitForTimeout(1500);
      const H = await page.evaluate(() => document.documentElement.scrollHeight);
      await page.setViewportSize({ width: 1440, height: Math.min(H, 3600) });
      await go(page, '/settings');
      await page.waitForTimeout(800);
      const dir = `${out}/${route}`;
      await rm(dir, { recursive: true, force: true });
      await mkdir(dir, { recursive: true });
      const rec = new Recorder(page, dir);
      await begin(page, `/${route}`, { enter: true });
      await rec.hold(2000);
      await page.clock.resume();
      const boxes = await page.$$eval('main .card, main section.card', (els) =>
        els.map((e) => { const b = e.getBoundingClientRect(); return { x: b.x, y: b.y + window.scrollY, w: b.width, h: b.height }; }));
      await writeFile(`${out}/${route}.json`, JSON.stringify({ frames: rec.n, boxes }, null, 1));
      await page.setViewportSize({ width: 1440, height: 900 });
      console.log(`    ${route}: ${rec.n} frames, ${boxes.length} cards`);
    }
  },
};

/* --------------------------------------------------------------------- run */

const wanted = process.argv.slice(2);
const names = Object.keys(SHOTS).filter((k) => !wanted.length || wanted.includes(k));
const opened = {};

for (const name of names) {
  const [device, shot] = name.split(':');
  opened[device] ||= await openApp(device);
  const { page } = opened[device];
  const dir = `${FLOWS}/${device}-${shot}${THEME === 'light' ? '-light' : ''}`;
  await rm(dir, { recursive: true, force: true });
  await mkdir(dir, { recursive: true });
  const r = new Recorder(page, dir);
  const t0 = Date.now();
  await SHOTS[name](r, page);
  await page.clock.resume();
  // Undo any page state the shot left behind before the next one.
  await page.evaluate(() => window.scrollTo(0, 0));
  if (r.n === 0) { await rm(dir, { recursive: true, force: true }); console.log(`  ${name}: stills`); continue; }
  const enc = ffmpeg(['-y', '-loglevel', 'error', '-framerate', String(FPS), '-i', `${dir}/%04d.jpg`,
    '-c:v', 'libx264', '-preset', 'slow', '-crf', '12', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', `${dir}.mp4`]);
  if (enc.status !== 0) throw new Error(`ffmpeg failed for ${name}`);
  await writeFile(`${dir}.json`, JSON.stringify({ fps: FPS, frames: r.n, events: r.events }, null, 2) + '\n');
  if (!process.env.KEEP_FRAMES) await rm(dir, { recursive: true, force: true });
  console.log(`  ${name}: ${r.n} frames (${(r.n / FPS).toFixed(2)}s) in ${((Date.now() - t0) / 1000).toFixed(0)}s`);
}

await browser.close();
server.kill();

/**
 * Runs after `next build` (npm `postbuild`). Writes two things into ./out that
 * the service worker (public/sw.js) needs:
 *
 *   - out/precache.json: `files`, what the worker saves at install so every
 *     screen opens with no network after the first visit (each route's HTML and
 *     page data, every script and stylesheet); and `keep`, every content-hashed
 *     file of this build, so a font or chunk saved on first use is not pruned at
 *     the next install. Fonts, bank logos and the share image are left to first
 *     use: most people never see most of them.
 *   - the build id stamped into out/sw.js, which makes each deploy a
 *     byte-different worker, so browsers install it and start a fresh page cache.
 */
import { readFileSync, readdirSync, statSync, writeFileSync } from 'node:fs';
import { dirname, join, relative, sep } from 'node:path';
import { fileURLToPath } from 'node:url';

const WEBAPP = join(dirname(fileURLToPath(import.meta.url)), '..');
const OUT = join(WEBAPP, 'out');

/** Every file under `dir`, as a site path ("/a/b.js"). */
function walk(dir) {
  const out = [];
  for (const name of readdirSync(dir)) {
    const full = join(dir, name);
    if (statSync(full).isDirectory()) out.push(...walk(full));
    else out.push('/' + relative(OUT, full).split(sep).join('/'));
  }
  return out;
}

/** Paths the worker must never cache (they are always fetched fresh). */
const NEVER = new Set(['/build.json', '/sw.js', '/precache.json', '/_headers', '/_redirects']);

export function precacheLists(paths) {
  const files = [];
  const keep = [];
  for (const p of paths.sort()) {
    if (NEVER.has(p) || p.endsWith('.map')) continue;
    if (p.startsWith('/_next/static/')) {
      keep.push(p);
      if (/\.(js|css)$/.test(p)) files.push(p);
      continue;
    }
    if (p.endsWith('/index.html')) files.push(p.slice(0, -'index.html'.length)); // "/x/" as navigated
    else if (p.endsWith('.txt')) files.push(p); // RSC page data for client navigation
    else if (p === '/instrument_master.json' || p === '/manifest.webmanifest') files.push(p);
  }
  return { files, keep };
}

const isMain = process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1];
if (isMain) {
  const { id } = JSON.parse(readFileSync(join(WEBAPP, 'public', 'build.json'), 'utf8'));
  const lists = precacheLists(walk(OUT));
  writeFileSync(join(OUT, 'precache.json'), JSON.stringify({ build: id, ...lists }) + '\n');

  const swPath = join(OUT, 'sw.js');
  const sw = readFileSync(swPath, 'utf8');
  if (!sw.includes('__KHAZANA_BUILD_ID__')) throw new Error('sw.js has no __KHAZANA_BUILD_ID__ placeholder');
  writeFileSync(swPath, sw.replaceAll('__KHAZANA_BUILD_ID__', id));
  console.log(`precache: ${lists.files.length} files, ${lists.keep.length} hashed kept; sw.js stamped ${id}`);
}

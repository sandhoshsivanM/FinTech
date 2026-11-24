/**
 * Render the conceptual posters.
 *
 *   node posters/render.mjs          all posters, post + story, plus carousel PDF
 *   node posters/render.mjs 01       just poster 01 (quick proof)
 *
 * Output: output/posters/khazana-poster-<id>.png (1080×1350 @2x),
 *         output/posters/khazana-story-<id>.png  (1080×1920 @2x),
 *         output/posters/khazana-posters-carousel.pdf
 */
import { chromium } from 'playwright';
import { mkdir, writeFile } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';
import { POSTERS, COMMON } from './posters.config.mjs';
import { poster, heroPath } from './templates/poster.mjs';

const OUT = resolve(import.meta.dirname, '..', 'output', 'posters');
const BUILD = resolve(OUT, '.build');
const only = process.argv[2];
const list = only ? POSTERS.filter((p) => p.id === only) : POSTERS;
if (!list.length) throw new Error(`No poster with id ${only}`);

await mkdir(BUILD, { recursive: true });
const browser = await chromium.launch();
const missing = [];

for (const p of list) {
  if (!existsSync(heroPath(p.id))) missing.push(p.id);
  for (const [format, h] of [['post', 1350], ['story', 1920]]) {
    const file = resolve(BUILD, `${format}-${p.id}.html`);
    await writeFile(file, poster(p, COMMON, format));
    const page = await browser.newPage({ viewport: { width: 1080, height: h }, deviceScaleFactor: 2 });
    await page.goto(pathToFileURL(file).href);
    await page.evaluate(() => document.fonts.ready);
    const name = format === 'post' ? 'poster' : 'story';
    await page.screenshot({ path: resolve(OUT, `khazana-${name}-${p.id}.png`) });
    await page.close();
  }
  console.log(`✓ ${p.id}`);
}

if (!only) {
  // Carousel PDF: one 1080×1350 page per poster.
  const html = POSTERS.map((p) => poster(p, COMMON, 'post')
    .replace(/^[\s\S]*?<body>/, '<section>').replace('</body></html>', '</section>'));
  const head = poster(POSTERS[0], COMMON, 'post').match(/^[\s\S]*?<\/style>/)[0];
  const file = resolve(BUILD, 'carousel.html');
  await writeFile(file, `${head}<style>html,body{height:auto;overflow:visible}section{position:relative;width:1080px;height:1350px;overflow:hidden;page-break-after:always}</style></head><body>${html.join('')}</body></html>`);
  const page = await browser.newPage();
  await page.goto(pathToFileURL(file).href);
  await page.evaluate(() => document.fonts.ready);
  await page.pdf({ path: resolve(OUT, 'khazana-posters-carousel.pdf'), width: '1080px', height: '1350px', printBackground: true });
  await page.close();
  console.log('✓ carousel PDF');
}

await browser.close();
if (missing.length) console.log(`\nPlaceholders used for: ${missing.join(', ')}. Drop the photos in posters/heroes/ (see concepts.md).`);

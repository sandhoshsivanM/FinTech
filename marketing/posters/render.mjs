/**
 * Render the conceptual posters.
 *
 *   node posters/render.mjs          all posters, post + story, plus carousel PDFs
 *   node posters/render.mjs 01       just poster 01 (quick proof)
 *
 * Output: output/posters/khazana-poster-<id>.png (1080×1350 @2x),
 *         output/posters/khazana-story-<id>.png  (1080×1920 @2x),
 *         output/posters/khazana-posters-carousel.pdf (series 1)
 *         output/posters/khazana-lifestyle-carousel.pdf (series 2)
 *         output/posters/khazana-fix-carousel.pdf (series 3)
 *         output/posters/khazana-plain-carousel.pdf (series 4)
 *         output/posters/khazana-reach-carousel.pdf (series 5)
 *         output/posters/khazana-tiny-carousel.pdf (series 6)
 */
import { chromium } from 'playwright';
import { mkdir, writeFile } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';
import { POSTERS, COMMON, LIFESTYLE, FIX, PLAIN, REACH, TINY, CAMPAIGN } from './posters.config.mjs';
import { campaign, hasHero } from './templates/campaign.mjs';
import { lifestyle } from './templates/lifestyle.mjs';
import { reach } from './templates/reach.mjs';
import { poster, heroPath } from './templates/poster.mjs';

const OUT = resolve(import.meta.dirname, '..', 'output', 'posters');
const BUILD = resolve(OUT, '.build');
const only = process.argv[2];
// Each item knows how to render itself, so both series share one loop.
const ALL = [
  ...POSTERS.map((p) => ({ ...p, html: (f) => poster(p, COMMON, f), series: 1 })),
  ...LIFESTYLE.map((p) => ({ ...p, html: (f) => lifestyle(p, f), series: 2 })),
  ...FIX.map((p) => ({ ...p, html: (f) => poster(p, COMMON, f), series: 3 })),
  ...PLAIN.map((p) => ({ ...p, html: (f) => poster(p, COMMON, f), series: 4 })),
  ...REACH.map((p) => ({ ...p, html: (f) => reach(p, f), series: 5 })),
  ...TINY.map((p) => ({ ...p, html: (f) => poster(p, COMMON, f), series: 6 })),
  // Series 7 renders only posters whose photo is in: no placeholders, ever.
  ...CAMPAIGN.filter((p) => hasHero(p.id)).map((p) => ({ ...p, html: (f) => campaign(p, f), series: 7 })),
];
const list = only ? ALL.filter((p) => p.id === only) : ALL;
if (!list.length) throw new Error(`No poster with id ${only}`);

await mkdir(BUILD, { recursive: true });
const browser = await chromium.launch();
const missing = [];

for (const p of list) {
  if (!existsSync(heroPath(p.id))) missing.push(p.id);
  for (const [format, h] of [['post', 1350], ['story', 1920]]) {
    const file = resolve(BUILD, `${format}-${p.id}.html`);
    await writeFile(file, p.html(format));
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
  // Carousel PDFs, one per series, built from the rendered post PNGs.
  for (const series of [1, 2, 3, 4, 5, 6, 7]) {
    const ids = ALL.filter((p) => p.series === series).map((p) => p.id);
    if (!ids.length) continue;
    const imgs = ids.map((id) => `<img src="${pathToFileURL(resolve(OUT, `khazana-poster-${id}.png`)).href}">`).join('');
    const file = resolve(BUILD, `carousel-${series}.html`);
    await writeFile(file, `<!doctype html><style>*{margin:0}img{display:block;width:1080px;height:1350px;page-break-after:always}</style>${imgs}`);
    const page = await browser.newPage();
    await page.goto(pathToFileURL(file).href);
    await page.waitForLoadState('load');
    const name = ['posters', 'lifestyle', 'fix', 'plain', 'reach', 'tiny', 'campaign'][series - 1];
    await page.pdf({ path: resolve(OUT, `khazana-${name}-carousel.pdf`), width: '1080px', height: '1350px', printBackground: true });
    await page.close();
  }
  console.log('✓ carousel PDFs');
}

await browser.close();
if (missing.length) console.log(`\nPlaceholders used for: ${missing.join(', ')}. Drop the photos in posters/heroes/ (prompts: concepts.md, concepts-lifestyle.md, concepts-fix.md, concepts-plain.md, concepts-reach.md, concepts-tiny.md).`);
const waiting = CAMPAIGN.filter((p) => !hasHero(p.id)).map((p) => p.id);
if (waiting.length) console.log(`Campaign posters waiting for photos (not rendered): ${waiting.join(', ')}. Prompts: concepts-campaign.md.`);

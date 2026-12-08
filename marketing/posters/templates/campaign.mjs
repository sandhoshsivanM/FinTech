/**
 * Series 7, the "Tiny world on your phone" campaign (concepts-campaign.md).
 *
 * One owned colour world (the emerald backdrop is in the photo), miniature
 * people on a giant phone, the real app screen mapped onto that phone, and
 * almost nothing else: a small logo top-right, a short headline with one
 * *accent* word in Instrument Serif italic gold, and a one-line sub in
 * Hanken Grotesk. No tag rows, no footer strip, no CTA badge.
 *
 * A poster whose photo is missing is not rendered at all (see render.mjs),
 * so a placeholder can never end up in the pack.
 */
import { existsSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';
import { heroPath } from './poster.mjs';
import { screenFx } from './screen-fx.mjs';

const ROOT = resolve(import.meta.dirname, '../../..');
const url = (p) => pathToFileURL(resolve(ROOT, p)).href;
const own = (f) => pathToFileURL(resolve(import.meta.dirname, '..', 'fonts', f)).href;
const MARK = url('assets/brand/khazana-mark.png');
const esc = (s) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;');
// "Caught *every* spend." → the starred words become the gold serif accent.
const accent = (s) => esc(s).replace(/\*([^*]+)\*/g, '<em>$1</em>').replace(/\n/g, '<br>');

const GOLD = '#EBCB7C';

/**
 * @param {object} p  { id, headline, sub, screen?: {name, theme, corners, light, mask},
 *                      text?: {x, y, w, anchor, size} }  (x, y in % of the 4:5 frame)
 * @param {'post'|'story'} format
 */
export function campaign(p, format = 'post') {
  const w = 1080;
  const h = format === 'story' ? 1920 : 1350;
  const story = format === 'story';
  const top = story ? (1920 - 1350) / 2 : 0;
  const y = (pct) => top + (1350 * pct) / 100;
  const hero = pathToFileURL(heroPath(p.id)).href;
  const fx = p.screen?.corners ? screenFx({ id: p.id, screen: p.screen, hero, w, y, top }) : { html: '', css: '' };

  const t = { x: 6.5, y: 8, w: 760, size: 88, anchor: 'start', ...p.text };
  const align = t.anchor === 'end' ? 'right' : t.anchor === 'center' ? 'center' : 'left';
  const shift = { start: '0', end: '-100%', center: '-50%' }[t.anchor];
  // In the 9:16 story the photo sits in the middle band; the headline moves
  // into the empty backdrop above it.
  const textTop = story ? 180 : y(t.y);

  return `<!doctype html><html><head><meta charset="utf-8"><style>
@font-face{font-family:Hanken;font-weight:100 900;src:url(${own('HankenGrotesk.ttf')});}
@font-face{font-family:ISerif;font-style:italic;src:url(${own('InstrumentSerif-Italic.ttf')});}
*{box-sizing:border-box;margin:0;padding:0}
html,body{width:${w}px;height:${h}px;overflow:hidden;background:#1F5C46}
body{font-family:Hanken,system-ui,sans-serif;color:#F5F5F7;position:relative;-webkit-font-smoothing:antialiased}
.fill{position:absolute;inset:-60px;width:calc(100% + 120px);height:calc(100% + 120px);object-fit:cover;filter:blur(50px)}
.hero{position:absolute;left:0;width:1080px;height:1350px;object-fit:cover}
.fade{-webkit-mask-image:linear-gradient(to bottom, transparent, #000 12%, #000 88%, transparent)}
${fx.css}
.logo{position:absolute;right:64px;top:${story ? 110 : 58}px;display:flex;align-items:center;gap:12px;font-weight:600;font-size:27px;letter-spacing:-.01em}
.logo span.m{width:46px;height:46px;border-radius:11px;background:#F7F0E2;display:grid;place-items:center}
.logo img{width:34px;height:34px}
.txt{position:absolute;left:${(w * t.x) / 100}px;top:${textTop}px;width:${t.w}px;transform:translateX(${shift});text-align:${align}}
.hl{font-weight:600;font-size:${t.size}px;line-height:1;letter-spacing:-.035em;text-wrap:balance}
.hl em{font-family:ISerif;font-style:italic;font-weight:400;font-size:1.14em;letter-spacing:-.01em;color:${GOLD}}
.sub{margin-top:20px;font-size:29px;line-height:1.3;font-weight:400;color:#E3EEE8;text-wrap:balance}
</style></head><body>
${story ? `<img class="fill" src="${hero}">` : ''}<img class="hero${story ? ' fade' : ''}" src="${hero}" style="top:${top}px">
${fx.html}
<div class="logo"><span class="m"><img src="${MARK}" alt=""></span>Khazana</div>
<div class="txt"><div class="hl">${accent(p.headline)}</div><div class="sub">${esc(p.sub)}</div></div>
</body></html>`;
}

export const hasHero = (id) => existsSync(heroPath(id));

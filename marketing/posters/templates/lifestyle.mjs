/**
 * Series 2 "lifestyle" poster: a candid people photo, white logo card
 * top-left, a bold uppercase question bottom-left, a short sub, and a curved
 * emerald band along the bottom carrying the name and a tagline.
 *
 * Colours: brand plate/emerald + gold from the mark, Zentra dark ink. Type:
 * Anek Latin. Same strict-palette rule as poster.mjs.
 */
import { existsSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';
import { heroPath } from './poster.mjs';

const ROOT = resolve(import.meta.dirname, '../../..');
const url = (p) => pathToFileURL(resolve(ROOT, p)).href;
const MARK = url('assets/brand/khazana-mark.png');
const font = (w, f) =>
  `@font-face{font-family:Anek;font-weight:${w};src:url(${url(`assets/fonts/AnekLatin-${f}.ttf`)});}`;
const esc = (s) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;');

const T = { ink: '#F5F5F7', dark: '#111214', plate: '#0D3D2B', emerald: '#1F5C46', gold: '#EBCB7C', canvas: '#0E0E10' };

/**
 * @param {object} p  { id, headline, sub, tagline }
 * @param {'post'|'story'} format
 */
export function lifestyle(p, format = 'post') {
  const w = 1080;
  const h = format === 'story' ? 1920 : 1350;
  const story = format === 'story';
  const hero = existsSync(heroPath(p.id)) ? pathToFileURL(heroPath(p.id)).href : null;
  const top = story ? (1920 - 1350) / 2 : 0;
  const band = 210; // emerald band height at its highest point (right side)

  const img = hero
    ? `${story ? `<img class="fill" src="${hero}">` : ''}<img class="hero${story ? ' fade' : ''}" src="${hero}" style="top:${top}px">`
    : `<div class="hero ph" style="top:${top}px"><div><b>heroes/${p.id}.png</b><br>photo goes here<br>(see concepts-lifestyle.md)</div></div>`;

  return `<!doctype html><html><head><meta charset="utf-8"><style>
${font(400, 'Regular')}${font(500, 'Medium')}${font(600, 'SemiBold')}${font(700, 'Bold')}
*{box-sizing:border-box;margin:0;padding:0}
html,body{width:${w}px;height:${h}px;overflow:hidden;background:${T.canvas}}
body{font-family:Anek,system-ui,sans-serif;color:${T.ink};position:relative;-webkit-font-smoothing:antialiased}
.fill{position:absolute;inset:-60px;width:calc(100% + 120px);height:calc(100% + 120px);object-fit:cover;filter:blur(50px) brightness(.7)}
.hero{position:absolute;left:0;width:1080px;height:1350px;object-fit:cover}
.fade{-webkit-mask-image:linear-gradient(to bottom, transparent, #000 14%, #000 86%, transparent)}
.ph{display:grid;place-items:center;text-align:center;color:#A1A1A8;font-size:20px;line-height:1.5;
  background:radial-gradient(50% 40% at 62% 38%, #2A2A2E, ${T.canvas} 80%)}
.ph div{border:1.5px dashed rgba(245,245,247,.25);border-radius:24px;padding:40px 56px}
.ph b{color:${T.gold};font-weight:500}
/* Darken the lower-left where the headline sits. */
.scrim{position:absolute;inset:0;background:
  radial-gradient(70% 45% at 10% 82%, rgba(14,14,16,.72), transparent 70%),
  linear-gradient(to bottom, rgba(14,14,16,.25), transparent 16%)}
.logo{position:absolute;left:64px;top:${story ? 150 : 64}px;background:#fff;border-radius:6px;padding:14px 20px 14px 16px;
  display:flex;align-items:center;gap:12px;box-shadow:0 10px 30px rgba(0,0,0,.25)}
.logo img{width:46px;height:46px}
.logo span{color:${T.dark};font-weight:700;font-size:24px;letter-spacing:.16em;text-transform:uppercase}
.hl{position:absolute;left:64px;bottom:${(story ? 110 : 0) + band + 118}px;width:620px;font-weight:700;font-size:62px;line-height:1.02;
  letter-spacing:-.01em;text-transform:uppercase;text-shadow:0 2px 3px rgba(0,0,0,.35),0 4px 30px rgba(0,0,0,.55);text-wrap:balance}
.sub{position:absolute;left:66px;bottom:${(story ? 110 : 0) + band + 40}px;width:560px;font-size:28px;line-height:1.25;font-weight:400;text-wrap:balance;
  text-shadow:0 1px 3px rgba(0,0,0,.5),0 2px 18px rgba(0,0,0,.7)}
.band{position:absolute;left:0;bottom:0;width:${w}px;height:${band + (story ? 110 : 0) + 20}px}
.tag{position:absolute;right:64px;bottom:${(story ? 110 : 0) + 46}px;text-align:right}
.tag b{display:block;font-weight:600;font-size:34px;letter-spacing:.01em}
.tag span{display:block;font-size:21px;color:${T.gold};margin-top:2px}
</style></head><body>
${img}
<div class="scrim"></div>
<div class="logo"><img src="${MARK}"><span>Khazana</span></div>
<div class="hl">${esc(p.headline)}</div>
<div class="sub">${esc(p.sub)}</div>
<svg class="band" viewBox="0 0 ${w} ${band + (story ? 110 : 0) + 20}" preserveAspectRatio="none">
  <defs><linearGradient id="g" x1="0" x2="1"><stop offset="0" stop-color="${T.plate}"/><stop offset="1" stop-color="${T.emerald}"/></linearGradient></defs>
  <path d="M0 ${band - 50} C ${w * 0.45} ${band + 10}, ${w * 0.75} ${-10}, ${w} 20 L ${w} ${band + (story ? 110 : 0) + 20} L 0 ${band + (story ? 110 : 0) + 20} Z" fill="url(#g)"/>
  <path d="M0 ${band - 50} C ${w * 0.45} ${band + 10}, ${w * 0.75} ${-10}, ${w} 20" fill="none" stroke="${T.gold}" stroke-opacity=".55" stroke-width="2"/>
</svg>
<div class="tag"><b>Khazana</b><span>${esc(p.tagline)}</span></div>
</body></html>`;
}

/**
 * Conceptual-ad poster: full-bleed hero photo, a headline split either side of
 * the object, a one-line sub, top tags, the Khazana mark and a 4-column footer.
 *
 * Colours are the app's dark Zentra tokens (packages/domain-ts/tokens.css) plus
 * the brand plate/gold of the mark. Nothing else: see the strict-palette rule.
 * Type is Anek Latin, the app font (assets/fonts).
 */
import { existsSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';

const ROOT = resolve(import.meta.dirname, '../../..');
const url = (p) => pathToFileURL(resolve(ROOT, p)).href;

const T = {
  canvas: '#0E0E10',
  ink: '#F5F5F7',
  inkSoft: '#A1A1A8',
  gold: '#D5A94E',
  plate: '#0D3D2B',
};

const MARK = url('assets/brand/khazana-mark.png');
const font = (w, f) =>
  `@font-face{font-family:Anek;font-weight:${w};src:url(${url(`assets/fonts/AnekLatin-${f}.ttf`)});}`;

const esc = (s) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;');

export function heroPath(id) {
  return resolve(import.meta.dirname, '..', 'heroes', `${id}.png`);
}

/** Stand-in until the real photo is dropped in: brand-plate glow + outline. */
function placeholder(id) {
  return `<div class="ph"><div><b>heroes/${id}.png</b><br>photo goes here (see concepts.md)</div></div>`;
}

/**
 * @param {object} p   poster config entry
 * @param {object} c   COMMON config (tags, footer)
 * @param {'post'|'story'} format  post = 1080×1350, story = 1080×1920
 */
export function poster(p, c, format = 'post') {
  const w = 1080;
  const h = format === 'story' ? 1920 : 1350;
  const hero = existsSync(heroPath(p.id)) ? pathToFileURL(heroPath(p.id)).href : null;

  // In the story the 4:5 photo sits in the middle band; a blurred copy fills
  // the rest, so % positions are mapped into that band.
  const band = format === 'story' ? { top: (1920 - 1350) / 2, h: 1350 } : { top: 0, h: 1350 };
  const y = (pct) => band.top + (band.h * pct) / 100;

  const heroImg = hero
    ? `${format === 'story' ? `<img class="fill" src="${hero}">` : ''}
       <img class="hero" src="${hero}" style="top:${band.top}px;height:${band.h}px">`
    : `<div class="hero" style="top:${band.top}px;height:${band.h}px">${placeholder(p.id)}</div>`;

  return `<!doctype html><html><head><meta charset="utf-8"><style>
${font(300, 'Light')}${font(400, 'Regular')}${font(500, 'Medium')}${font(600, 'SemiBold')}
*{box-sizing:border-box;margin:0;padding:0}
html,body{width:${w}px;height:${h}px;overflow:hidden;background:${T.canvas}}
body{font-family:Anek,system-ui,sans-serif;color:${T.ink};position:relative;-webkit-font-smoothing:antialiased}
.fill{position:absolute;inset:-60px;width:calc(100% + 120px);height:calc(100% + 120px);object-fit:cover;filter:blur(40px) brightness(.45)}
.hero{position:absolute;left:0;width:100%;object-fit:cover}
.ph{position:absolute;inset:0;display:grid;place-items:center;text-align:center;color:${T.inkSoft};font-size:22px;line-height:1.5;
  background:radial-gradient(45% 38% at 50% 50%, ${T.plate}, ${T.canvas} 75%)}
.ph div{border:1.5px dashed rgba(245,245,247,.25);border-radius:50%;width:300px;height:300px;display:grid;place-content:center;font-size:17px;padding:30px}
.ph b{color:${T.gold};font-weight:500}
/* Legibility: darken top and bottom edges, and a soft vignette. */
.scrim{position:absolute;inset:0;pointer-events:none;
  background:
    linear-gradient(to bottom, rgba(14,14,16,.70), rgba(14,14,16,0) 18%, rgba(14,14,16,0) 74%, rgba(14,14,16,.82)),
    radial-gradient(120% 90% at 50% 50%, transparent 55%, rgba(14,14,16,.45))}
.top{position:absolute;left:64px;right:64px;top:${format === 'story' ? 150 : 64}px;display:flex;align-items:center;gap:56px;font-size:19px;font-weight:400;letter-spacing:.01em}
.top span:nth-child(3){font-weight:600;font-style:italic}
.top .mark{margin-left:auto;display:flex;align-items:center;gap:12px;font-weight:600;letter-spacing:.22em;text-transform:uppercase;font-size:17px}
.top .mark img{width:38px;height:38px}
.hl{position:absolute;font-weight:300;font-size:${p.size ?? 66}px;letter-spacing:-.035em;line-height:1;white-space:nowrap;
  text-shadow:0 2px 24px rgba(0,0,0,.55)}
.hl.l{transform:translate(-100%,-50%)}
.hl.r{transform:translate(0,-50%)}
.sub{position:absolute;font-size:24px;line-height:1.3;color:${T.gold};font-weight:400;max-width:340px;text-shadow:0 1px 14px rgba(0,0,0,.6)}
.foot{position:absolute;left:64px;right:64px;bottom:${format === 'story' ? 150 : 56}px;display:grid;grid-template-columns:repeat(4,1fr);gap:24px}
.foot b{display:block;font-size:13px;font-weight:600;letter-spacing:.14em;text-transform:uppercase;margin-bottom:4px}
.foot span{display:block;font-size:14px;color:${T.inkSoft};line-height:1.3}

</style></head><body>
${heroImg}
<div class="scrim"></div>
<div class="top">${c.tags.map((t) => `<span>${esc(t)}</span>`).join('')}
  <div class="mark"><img src="${MARK}">Khazana</div></div>
<div class="hl l" style="left:${(w * p.leftAt.x) / 100}px;top:${y(p.leftAt.y)}px">${esc(p.left)}</div>
<div class="hl r" style="left:${(w * p.rightAt.x) / 100}px;top:${y(p.rightAt.y)}px">${esc(p.right)}</div>
<div class="sub" style="left:${(w * p.rightAt.x) / 100 + 3}px;top:${y(p.rightAt.y) + 50}px">${esc(p.sub)}</div>
<div class="foot">${c.footer.map(([k, v]) => `<div><b>${esc(k)}</b><span>${esc(v)}</span></div>`).join('')}</div>
</body></html>`;
}

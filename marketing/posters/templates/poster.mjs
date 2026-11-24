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
// Circular with reach.mjs on purpose: both only call each other's functions at render time.
import { quadMatrix, screenUrl } from './reach.mjs';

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
function placeholder(id, wall) {
  return `<div class="ph"${wall ? ` style="background:${wall}"` : ''}><div><b>heroes/${id}.png</b><br>photo goes here (see concepts.md)</div></div>`;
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

  // Optional p.frame {scale, y}: shrink the photo inside its band (y = top
  // offset in % of the band) to open up empty space for type; the edges are
  // feathered into a blurred copy so no seam shows.
  const fr = p.frame ?? { scale: 1, y: 0 };
  const fw = w * fr.scale;
  const fh = band.h * fr.scale;
  const fx = (w - fw) / 2;
  const fy = band.top + (band.h * fr.y) / 100;
  const framed = fr.scale < 1;
  const heroImg = hero
    ? `${format === 'story' && !framed ? `<img class="fill" src="${hero}">` : ''}
       <img class="hero${framed ? ' feather' : format === 'story' ? ' fade' : ''}" src="${hero}" style="left:${fx}px;top:${fy}px;width:${fw}px;height:${fh}px">`
    : `<div class="hero" style="left:0;width:100%;top:${band.top}px;height:${band.h}px">${placeholder(p.id, p.wall)}</div>`;

  const SHIFT = { start: '0', end: '-100%', center: '-50%' };
  const block = (cls, b, inner) => `<div class="${cls}" style="left:${(w * b.x) / 100}px;top:${y(b.y)}px;` +
    `transform:translate(${SHIFT[b.anchor ?? 'start']},-50%);text-align:${b.anchor === 'end' ? 'right' : b.anchor === 'center' ? 'center' : 'left'};` +
    `${b.w ? `width:${b.w}px;` : ''}${b.size ? `font-size:${b.size}px;` : ''}">${inner}</div>`;
  // `*word*` marks the accent word (series 6); `\n` breaks a line.
  const lines = (t) => esc(t).replace(/\*(.+?)\*/g, '<em>$1</em>').replace(/\n/g, '<br>');

  // Optional real app screen on a phone in the photo (corners in % of the band).
  const screen = p.screen
    ? `<div class="screen" style="transform:${quadMatrix(1170, 2532, p.screen.corners.map(([cx, cy]) => [(w * cx) / 100, y(cy)]))};border-radius:${p.screen.radius ?? 120}px"><img src="${screenUrl(p.screen.theme ?? 'light', p.screen.name)}"><i></i></div>`
    : '';

  return `<!doctype html><html><head><meta charset="utf-8"><style>
${font(300, 'Light')}${font(400, 'Regular')}${font(500, 'Medium')}${font(600, 'SemiBold')}
*{box-sizing:border-box;margin:0;padding:0}
html,body{width:${w}px;height:${h}px;overflow:hidden;background:${T.canvas}}
body{font-family:Anek,system-ui,sans-serif;color:${p.ink ?? T.ink};position:relative;-webkit-font-smoothing:antialiased}
.fill{position:absolute;inset:-60px;width:calc(100% + 120px);height:calc(100% + 120px);object-fit:cover;filter:blur(50px) brightness(.7)}
.hero{position:absolute;object-fit:cover}
.fade{-webkit-mask-image:linear-gradient(to bottom, transparent, #000 14%, #000 86%, transparent)}
.feather{-webkit-mask-image:radial-gradient(ellipse 50% 50% at 50% 50%, #000 80%, transparent 100%)}
.ph{position:absolute;inset:0;display:grid;place-items:center;text-align:center;color:${T.inkSoft};font-size:22px;line-height:1.5;
  background:radial-gradient(45% 38% at 50% 50%, ${T.plate}, ${T.canvas} 75%)}
.ph div{border:1.5px dashed rgba(245,245,247,.25);border-radius:50%;width:300px;height:300px;display:grid;place-content:center;font-size:17px;padding:30px}
.screen{position:absolute;left:0;top:0;width:1170px;height:2532px;transform-origin:0 0;overflow:hidden;background:#000}
.screen img{width:100%;height:100%;display:block}
.screen i{position:absolute;inset:0;background:linear-gradient(125deg, rgba(255,255,255,.16) 0%, rgba(255,255,255,.04) 32%, transparent 33%)}
.badge{position:absolute;display:grid;place-items:center;background:radial-gradient(120% 120% at 35% 25%,#F6EEDB,#E4D6B4);box-shadow:inset 0 0 0 2px #C99A3D,inset 0 -3px 6px rgba(120,90,40,.25)}
.badge img{filter:drop-shadow(0 1px 1px rgba(0,0,0,.25))}
.ph b{color:${T.gold};font-weight:500}
/* Legibility: darken top and bottom edges, and a soft vignette. */
.scrim{position:absolute;inset:0;pointer-events:none;
  background:
    linear-gradient(to bottom, rgba(14,14,16,.70), rgba(14,14,16,0) ${(p.shade ?? [18, 74])[0]}%, rgba(14,14,16,0) ${(p.shade ?? [18, 74])[1]}%, rgba(14,14,16,.88)),
    radial-gradient(120% 90% at 50% 50%, transparent 55%, rgba(14,14,16,.45))}
.top{position:absolute;left:64px;right:64px;top:${format === 'story' ? 150 : 64}px;display:flex;align-items:center;gap:56px;font-size:19px;font-weight:400;letter-spacing:.01em}
.top span:nth-child(3){font-weight:600;font-style:italic}
.top .mark{margin-left:auto;display:flex;align-items:center;gap:12px;font-weight:600;letter-spacing:.22em;text-transform:uppercase;font-size:17px}
.top .mark img{width:38px;height:38px}
.hl{position:absolute;font-weight:${p.weight ?? 300};font-size:${p.size ?? 66}px;letter-spacing:-.035em;line-height:1;white-space:nowrap;
  text-shadow:0 2px 24px rgba(0,0,0,.55)}
.hl em{font-style:normal}
${p.flat ? '.hl,.sub,.top,.foot{text-shadow:none!important}.foot span{color:inherit!important;opacity:.75}' : ''}
.hl em{font-style:normal;color:${p.accent ?? T.gold}}
.sub{position:absolute;font-size:24px;line-height:1.3;color:${p.subColor ?? T.gold};font-weight:400;text-shadow:0 1px 3px rgba(0,0,0,.55),0 2px 18px rgba(0,0,0,.75)}
.foot{position:absolute;left:64px;right:64px;bottom:${format === 'story' ? 150 : 56}px;display:grid;grid-template-columns:repeat(4,1fr);gap:24px}
.foot b{display:block;font-size:13px;font-weight:600;letter-spacing:.14em;text-transform:uppercase;margin-bottom:4px}
.foot span{display:block;font-size:14px;color:${T.inkSoft};line-height:1.3}

</style></head><body>
${heroImg}
${screen}
${(p.badges ?? []).map((b) => `<div class="badge" style="left:${(w * b.x) / 100}px;top:${y(b.y)}px;width:${b.w}px;height:${b.h}px;border-radius:${b.r}px;transform:translate(-50%,-50%) rotate(${b.rot ?? 0}deg)"><img src="${MARK}" style="height:${Math.round(b.h * 0.7)}px"></div>`).join('')}
${p.flat ? '' : '<div class="scrim"></div>'}
<div class="top">${c.tags.map((t) => `<span>${esc(t)}</span>`).join('')}
  <div class="mark"><img src="${MARK}">Khazana</div></div>
${p.text.map((b) => block('hl', b, lines(b.t))).join('')}
${block('sub', p.sub, lines(p.sub.t))}
<div class="foot">${c.footer.map(([k, v]) => `<div><b>${esc(k)}</b><span>${esc(v)}</span></div>`).join('')}</div>
</body></html>`;
}

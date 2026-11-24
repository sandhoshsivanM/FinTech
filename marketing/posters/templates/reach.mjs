/**
 * Series 5 "reach for it" poster: a photo of hands (or the mascot) with a
 * phone whose screen is black, and the REAL app screen warped onto that phone
 * in code. Wordmark top-left, eyebrow + headline + sub, a small CTA badge
 * bottom-left.
 *
 * Screens are real captures with sample data (video/public/screens/<theme>/).
 * Colours: app blue / brand emerald / gold walls come from the photo; type is
 * Zentra ink or dark ink, gold for the eyebrow on dark walls. Font: Anek Latin.
 */
import { existsSync, readFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';
import { heroPath } from './poster.mjs';

const ROOT = resolve(import.meta.dirname, '../../..');
const url = (p) => pathToFileURL(resolve(ROOT, p)).href;
const MARK = url('assets/brand/khazana-mark.png');
const font = (w, f) =>
  `@font-face{font-family:Anek;font-weight:${w};src:url(${url(`assets/fonts/AnekLatin-${f}.ttf`)});}`;
const esc = (s) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;');

const SCREEN_W = 1170;
const SCREEN_H = 2532;
// Prefer the poster kit's own captures (more screens), then the video's.
export const screenUrl = (theme, name) => {
  const own = resolve(import.meta.dirname, '..', 'screens', theme, `${name}.png`);
  return existsSync(own) ? pathToFileURL(own).href : url(`video/public/screens/${theme}/${name}.png`);
};

/**
 * CSS matrix3d that maps a W×H element (transform-origin 0 0) onto the
 * quadrilateral p = [tl, tr, br, bl] (pixels). Projective square-to-quad
 * mapping (Heckbert 1989), scaled from the unit square to W×H.
 */
export function quadMatrix(W, H, [[x0, y0], [x1, y1], [x2, y2], [x3, y3]]) {
  const sx = x0 - x1 + x2 - x3;
  const sy = y0 - y1 + y2 - y3;
  let a, b, c, d, e, f, g, h;
  if (Math.abs(sx) < 1e-9 && Math.abs(sy) < 1e-9) {
    [a, b, c, d, e, f, g, h] = [x1 - x0, x3 - x0, x0, y1 - y0, y3 - y0, y0, 0, 0];
  } else {
    const dx1 = x1 - x2, dx2 = x3 - x2, dy1 = y1 - y2, dy2 = y3 - y2;
    const den = dx1 * dy2 - dx2 * dy1;
    g = (sx * dy2 - dx2 * sy) / den;
    h = (dx1 * sy - sx * dy1) / den;
    a = x1 - x0 + g * x1; b = x3 - x0 + h * x3; c = x0;
    d = y1 - y0 + g * y1; e = y3 - y0 + h * y3; f = y0;
  }
  // Column-major 4×4 for matrix3d, with u = X/W, v = Y/H.
  const m = [a / W, d / W, 0, g / W, b / H, e / H, 0, h / H, 0, 0, 1, 0, c, f, 0, 1];
  return `matrix3d(${m.map((n) => +n.toFixed(10)).join(',')})`;
}

/**
 * @param {object} p  { id, screen: {name, theme, corners:[[x%,y%]×4 tl,tr,br,bl], radius?},
 *                      eyebrow, headline, sub, cta, text:{x,y,anchor,w}, ink?: 'light'|'dark' }
 * @param {'post'|'story'} format
 */
export function reach(p, format = 'post') {
  const w = 1080;
  const h = format === 'story' ? 1920 : 1350;
  const story = format === 'story';
  const top = story ? (1920 - 1350) / 2 : 0;
  const y = (pct) => top + (1350 * pct) / 100;
  const hero = existsSync(heroPath(p.id)) ? pathToFileURL(heroPath(p.id)).href : null;
  const dark = p.ink === 'dark';
  const ink = dark ? '#111214' : '#F5F5F7';
  const accent = dark ? '#0D3D2B' : '#EBCB7C';

  const img = hero
    ? `${story ? `<img class="fill" src="${hero}">` : ''}<img class="hero${story ? ' fade' : ''}" src="${hero}" style="top:${top}px">`
    : `<div class="hero ph" style="top:${top}px"><div><b>heroes/${p.id}.png</b><br>photo goes here<br>(see concepts-reach.md)</div></div>`;

  // Real app screen, warped onto the phone's black screen.
  const px = p.screen.corners.map(([cx, cy]) => [(w * cx) / 100, y(cy)]);
  const mat = quadMatrix(SCREEN_W, SCREEN_H, px);
  // Optional clip (polygon in % of the band) hides the screen where a hand
  // or pocket sits in front of the phone.
  const maskFile = resolve(import.meta.dirname, '..', 'heroes', 'masks', `${p.id}.png`);
  const clip = p.screen.clip
    ? `clip-path:polygon(${p.screen.clip.map(([cx, cy]) => `${(w * cx) / 100}px ${y(cy)}px`).join(',')})`
    : p.screen.mask && hero && existsSync(maskFile)
      ? `-webkit-mask:url(data:image/png;base64,${readFileSync(maskFile).toString('base64')}) 0 ${top}px/1080px 1350px no-repeat`
      : '';
  const screen = `<div style="position:absolute;inset:0;${clip}"><div class="screen" style="transform:${mat};border-radius:${p.screen.radius ?? 120}px">
    <img src="${screenUrl(p.screen.theme ?? 'light', p.screen.name)}"><i></i></div></div>`;

  const t = p.text;
  const shift = { start: '0', end: '-100%', center: '-50%' }[t.anchor ?? 'start'];
  const align = t.anchor === 'end' ? 'right' : t.anchor === 'center' ? 'center' : 'left';

  return `<!doctype html><html><head><meta charset="utf-8"><style>
${font(400, 'Regular')}${font(500, 'Medium')}${font(600, 'SemiBold')}${font(700, 'Bold')}
*{box-sizing:border-box;margin:0;padding:0}
html,body{width:${w}px;height:${h}px;overflow:hidden;background:#0E0E10}
body{font-family:Anek,system-ui,sans-serif;color:${ink};position:relative;-webkit-font-smoothing:antialiased}
.fill{position:absolute;inset:-60px;width:calc(100% + 120px);height:calc(100% + 120px);object-fit:cover;filter:blur(50px) brightness(.85)}
.hero{position:absolute;left:0;width:1080px;height:1350px;object-fit:cover}
.fade{-webkit-mask-image:linear-gradient(to bottom, transparent, #000 10%, #000 90%, transparent)}
.ph{display:grid;place-items:center;text-align:center;color:#ffffffaa;font-size:20px;line-height:1.5;background:#1C6FFB}
.ph div{position:absolute;left:60px;bottom:200px;border:1.5px dashed #ffffff66;border-radius:20px;padding:28px 36px}
.ph b{color:#fff;font-weight:600}
.screen{position:absolute;left:0;top:0;width:${SCREEN_W}px;height:${SCREEN_H}px;transform-origin:0 0;overflow:hidden;background:#000}
.screen img{width:100%;height:100%;display:block}
/* Glass: a soft diagonal sheen so the screen sits behind glass, not on top. */
.screen i{position:absolute;inset:0;background:linear-gradient(125deg, rgba(255,255,255,.16) 0%, rgba(255,255,255,.04) 32%, transparent 33%, transparent 100%)}
.word{position:absolute;left:64px;top:${story ? 150 : 60}px;display:flex;align-items:center;gap:14px;font-weight:700;font-size:40px;letter-spacing:-.01em}
.word img{width:54px;height:54px;filter:drop-shadow(0 3px 8px rgba(0,0,0,.2))}
.txt{position:absolute;transform:translate(${shift},-50%);text-align:${align};width:${t.w ?? 460}px}
.txt .eb{font-weight:500;font-size:30px;color:${accent};margin-bottom:6px}
.txt .hl{font-weight:700;font-size:${t.size ?? 60}px;line-height:1.02;letter-spacing:-.02em;text-wrap:balance}
.txt .sub{font-size:23px;line-height:1.3;margin-top:14px;opacity:.9;text-wrap:balance}
.cta{position:absolute;left:64px;bottom:${story ? 150 : 56}px;display:flex;align-items:center;gap:10px;font-weight:600;font-size:21px}
.cta svg{width:26px;height:26px}
</style></head><body>
${img}
${screen}
<div class="word"><img src="${MARK}">Khazana</div>
<div class="txt" style="left:${(w * t.x) / 100}px;top:${y(t.y)}px">
  <div class="eb">${esc(p.eyebrow)}</div><div class="hl">${esc(p.headline)}</div><div class="sub">${esc(p.sub)}</div></div>
<div class="cta"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3v12M6 10l6 6 6-6M5 21h14"/></svg>${esc(p.cta)}</div>
</body></html>`;
}

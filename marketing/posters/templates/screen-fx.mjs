/**
 * Puts a real app screenshot onto the black phone screen in a photo, so it
 * looks photographed rather than pasted on:
 *
 *  - a phone status bar (9:41, signal, Wi-Fi, battery) with a punch-hole
 *    camera above the app, which is captured 47 pt short for this
 *    and a home indicator below it; the app is captured 81 pt short for these
 *    (screens/light-phone/, VIEW_H=763 in video/scripts/capture-phone.mjs),
 *  - the photo's light: a faint wash of the colour around the phone and a
 *    gentle falloff toward the darker side (the screen still glows: it is
 *    a light source, so it is never dimmed to the scene's level),
 *  - the photo's grain (no CSS blur: Chrome rasterises filtered layers
 *    inside a 3D transform at low resolution, which smears the UI),
 *  - glass: a specular streak from the light side and an inner shadow where
 *    the glass meets the bezel. All layers use normal blending: blend modes
 *    inside a 3D-transformed layer turn into flat grey washes in Chrome,
 *  - soft shadows from fingers or a pocket overlapping the screen.
 *
 * Geometry (corners), the occlusion mask, the shadow map and the light
 * reading come from find-screen.mjs (heroes/masks/).
 *
 * Used by reach.mjs (series 5) and poster.mjs (post 34).
 */
import { existsSync, readFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';

const SW = 1170; // screenshot width (390 pt @3x)
const SH = 2532; // full phone screen height (844 pt @3x)
const BAR = 141; // status bar: 47 pt @3x
const HOME = 102; // home-indicator area: 34 pt @3x
// The app's tab bar floats 12 pt above the bottom; content scrolls under it.
// Trim that gap so the bar sits on the home-indicator area like a native one.
const NAV_GAP = 42;
const MASKS = resolve(import.meta.dirname, '..', 'heroes', 'masks');
const SCREENS = resolve(import.meta.dirname, '..', 'screens');

const GRAIN = `url("data:image/svg+xml,${encodeURIComponent(
  '<svg xmlns="http://www.w3.org/2000/svg" width="240" height="240"><filter id="n"><feTurbulence type="fractalNoise" baseFrequency="0.85" numOctaves="2" stitchTiles="stitch"/><feColorMatrix values="0 0 0 0 0.5  0 0 0 0 0.5  0 0 0 0 0.5  0 0 0 0.55 0"/></filter><rect width="240" height="240" filter="url(#n)"/></svg>',
)}")`;

const dataUrl = (file) => `data:image/png;base64,${readFileSync(file).toString('base64')}`;

/** Projective map of a W×H element (origin 0 0) onto quad tl,tr,br,bl (Heckbert). */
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
  const m = [a / W, d / W, 0, g / W, b / H, e / H, 0, h / H, 0, 0, 1, 0, c, f, 0, 1];
  return `matrix3d(${m.map((n) => +n.toFixed(10)).join(',')})`;
}

/** Status-bar-ready capture if present, else the full-height one (no bar). */
function shot(theme, name) {
  const phone = resolve(SCREENS, `${theme}-phone`, `${name}.png`);
  if (existsSync(phone)) return { src: pathToFileURL(phone).href, bar: true };
  const own = resolve(SCREENS, theme, `${name}.png`);
  const file = existsSync(own) ? own : resolve(import.meta.dirname, '../../../video/public/screens', theme, `${name}.png`);
  return { src: pathToFileURL(file).href, bar: false };
}

function statusBar(ink) {
  // Glyphs at @3x, drawn in the app's ink colour.
  return `<div class="sfx-bar" style="color:${ink}">
  <b>9:41</b><i class="cam"></i>
  <span class="ic">
    <svg viewBox="0 0 54 33" width="54" height="33"><g fill="currentColor">
      <rect x="0" y="21" width="9" height="12" rx="2.5"/><rect x="15" y="15" width="9" height="18" rx="2.5"/>
      <rect x="30" y="8" width="9" height="25" rx="2.5"/><rect x="45" y="0" width="9" height="33" rx="2.5"/></g></svg>
    <svg viewBox="0 0 48 34" width="48" height="34"><g fill="none" stroke="currentColor" stroke-width="5.4" stroke-linecap="round">
      <path d="M4 12a29 29 0 0 1 40 0"/><path d="M12 20a17 17 0 0 1 24 0"/></g><circle cx="24" cy="29" r="4.5" fill="currentColor"/></svg>
    <svg viewBox="0 0 80 36" width="80" height="36"><rect x="1.5" y="1.5" width="68" height="33" rx="10" fill="none" stroke="currentColor" stroke-opacity=".4" stroke-width="3"/>
      <rect x="7" y="7" width="52" height="22" rx="5.5" fill="currentColor"/><rect x="73" y="12" width="5" height="12" rx="2.5" fill="currentColor" fill-opacity=".45"/></svg>
  </span></div>`;
}

/**
 * @param {object} o
 * @param {string} o.id        hero id (finds masks/<id>.png, <id>.shadow.png)
 * @param {object} o.screen    { name, theme, corners:[[x%,y%]×4], light?:{tint,level,dir} }
 * @param {string|null} o.hero hero image URL (null = placeholder, no masks)
 * @param {number} o.w         canvas width (1080)
 * @param {(pct:number)=>number} o.y   % of the photo band → canvas y
 * @param {number} o.top       band top in the canvas (story offset)
 * @returns {{css:string, html:string}}
 */
export function screenFx({ id, screen, hero, w, y, top }) {
  const pts = screen.corners.map(([cx, cy]) => [(w * cx) / 100, y(cy)]);
  const mat = quadMatrix(SW, SH, pts);
  const outW = Math.hypot(pts[1][0] - pts[0][0], pts[1][1] - pts[0][1]);
  const k = SW / outW; // element px per output px
  const L = screen.light ?? {};
  const tint = L.tint ?? [128, 128, 128];
  const level = L.level ?? 0.45;
  const [dx, dy] = L.dir ?? [0, 0];
  // Screens emit light, so they stay near full brightness; only a touch of
  // dimming on darker scenes.
  const bright = Math.min(1, Math.max(0.985, 0.975 + level * 0.05));
  // Falloff toward the darker side; gentle vignette when the light is even.
  const mag = Math.hypot(dx, dy);
  const ang = (Math.atan2(dy, dx) * 180) / Math.PI + 90; // CSS: 0deg = to top
  const falloff = mag > 0.05
    ? `linear-gradient(${ang + 180}deg, transparent 15%, rgba(0,0,0,${Math.min(0.05, 0.02 + mag * 0.08).toFixed(3)}) 100%)`
    : 'radial-gradient(90% 70% at 50% 45%, transparent 60%, rgba(0,0,0,.06))';
  const specFrom = mag > 0.05 ? ang + 180 + 35 : 125;

  const s = shot(screen.theme ?? 'light', screen.name);
  const ink = (screen.theme ?? 'light') === 'light' ? '#111214' : '#F5F5F7';
  const bg = (screen.theme ?? 'light') === 'light' ? '#F2F2F2' : '#0E0E10';
  const mask = existsSync(resolve(MASKS, `${id}.png`)) && hero
    ? `-webkit-mask:url(${dataUrl(resolve(MASKS, `${id}.png`))}) 0 ${top}px/1080px 1350px no-repeat;` : '';
  const shadowMap = existsSync(resolve(MASKS, `${id}.shadow.png`)) && hero
    ? `<div class="sfx-occ" style="-webkit-mask:url(${dataUrl(resolve(MASKS, `${id}.shadow.png`))}) 0 ${top}px/1080px 1350px no-repeat"></div>` : '';

  const css = `
.sfx-wrap{position:absolute;inset:0;pointer-events:none}
.sfx{position:absolute;left:0;top:0;width:${SW}px;height:${SH}px;transform-origin:0 0;overflow:hidden;background:${bg};
  border-radius:${Math.round(SW * 0.11)}px;
  box-shadow:inset 0 0 ${(9 * k).toFixed(0)}px ${(2.5 * k).toFixed(0)}px rgba(0,0,0,.42)}
.sfx-app{position:absolute;left:0;width:${SW}px;display:block;}
.sfx-bar{position:absolute;left:0;top:0;width:${SW}px;height:${BAR}px;background:${bg};display:flex;align-items:center;
  padding:${Math.round(BAR * 0.18)}px 84px 0 120px;font:600 51px/1 -apple-system,'SF Pro Text','Anek',system-ui,sans-serif;letter-spacing:-.01em}
.sfx-bar .cam{position:absolute;left:${SW / 2 - 34}px;top:${Math.round(BAR * 0.2)}px;width:68px;height:68px;border-radius:50%;background:#050505;
  box-shadow:inset 6px 6px 10px rgba(80,90,120,.35)}
.sfx-bar .ic{margin-left:auto;display:flex;align-items:center;gap:18px}
.sfx-crop{position:absolute;left:0;width:${SW}px;overflow:hidden}
.sfx-home{position:absolute;left:${(SW - 400) / 2}px;bottom:24px;width:400px;height:15px;border-radius:8px;background:${ink}}
.sfx-layer{position:absolute;inset:0}
.sfx-dim{background:#000;opacity:${(1 - bright).toFixed(3)}}
.sfx-tint{background:rgb(${tint.join(',')});opacity:.012}
.sfx-fall{background:${falloff}}
.sfx-spec{background:linear-gradient(${specFrom}deg, rgba(255,255,255,.14) 0%, rgba(255,255,255,.05) 24%, transparent 25%, transparent 100%)}
.sfx-grain{background:${GRAIN};background-size:${(240 * k * 0.5).toFixed(0)}px;opacity:.05}
.sfx-occ{position:absolute;inset:0;background:rgba(0,0,0,.38)}`;

  const app = s.bar
    ? `${statusBar(ink)}<div class="sfx-crop" style="top:${BAR}px;height:${SH - BAR - HOME - NAV_GAP}px"><img class="sfx-app" style="top:0;height:${SH - BAR - HOME}px" src="${s.src}"></div><i class="sfx-home"></i>`
    : `<img class="sfx-app" style="top:0;height:${SH}px" src="${s.src}">`;

  const html = `<div class="sfx-wrap" style="${mask}">
  <div class="sfx" style="transform:${mat}">
    ${app}
    <div class="sfx-layer sfx-dim"></div>
    <div class="sfx-layer sfx-tint"></div>
    <div class="sfx-layer sfx-fall"></div>
    <div class="sfx-layer sfx-spec"></div>
    <div class="sfx-layer sfx-grain"></div>
  </div>
  ${shadowMap}
</div>`;
  return { css, html };
}

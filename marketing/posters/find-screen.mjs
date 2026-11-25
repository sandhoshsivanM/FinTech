/**
 * Find the black phone screen in each hero photo.
 *
 *   node posters/find-screen.mjs 21 22 …
 *
 * For each photo:
 *  - takes the largest connected near-black region (screen + black bezel),
 *  - fits a straight line to each of its four edges (ignoring the rounded
 *    corners and anything covering a corner, like a thumb),
 *  - moves each edge inward by the bezel width and intersects the lines,
 *    giving the screen's corners as % of the image (tl, tr, br, bl),
 *  - if the region is too short for a phone (the bottom is in a pocket or
 *    behind a hand), extends the sides to full phone length,
 *  - writes heroes/masks/<id>.png: white where the black screen is visible.
 *    The real screen is drawn through this mask, so fingers, thumbs and
 *    pockets in front of the phone stay in front.
 *  - writes heroes/masks/<id>.shadow.png: a soft shadow those occluders cast
 *    onto the screen, and samples the light around the phone (tint, level,
 *    dir) into corners.json.
 * Prints the corners as JSON for posters.config.mjs.
 */
import { chromium } from 'playwright';
import { mkdir, writeFile } from 'node:fs/promises';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';

const HEROES = resolve(import.meta.dirname, 'heroes');
const PHONE_RATIO = 2532 / 1170; // screen height / width
const BEZEL = 0.035; // bezel width as a share of the dark region's width

await mkdir(resolve(HEROES, 'masks'), { recursive: true });
const b = await chromium.launch();
const p = await b.newPage();
const out = {};

for (const id of process.argv.slice(2)) {
  await p.goto(pathToFileURL(resolve(HEROES, `${id}.png`)).href);
  const r = await p.evaluate(({ PHONE_RATIO, BEZEL }) => {
    const img = document.images[0];
    const W = img.naturalWidth, H = img.naturalHeight;
    const c = document.createElement('canvas'); c.width = W; c.height = H;
    const g = c.getContext('2d'); g.drawImage(img, 0, 0);
    const d = g.getImageData(0, 0, W, H).data;
    const dark = (i) => Math.max(d[i * 4], d[i * 4 + 1], d[i * 4 + 2]) < 24;

    // Largest dark component.
    const seen = new Uint8Array(W * H);
    let best = [];
    for (let s = 0; s < W * H; s++) {
      if (seen[s] || !dark(s)) continue;
      const st = [s]; seen[s] = 1; const px = [];
      while (st.length) {
        const k = st.pop(); px.push(k);
        const x = k % W;
        for (const n of [x > 0 ? k - 1 : -1, x < W - 1 ? k + 1 : -1, k - W, k + W]) {
          if (n >= 0 && n < W * H && !seen[n] && dark(n)) { seen[n] = 1; st.push(n); }
        }
      }
      if (px.length > best.length) best = px;
    }
    const inC = new Uint8Array(W * H);
    for (const k of best) inC[k] = 1;

    // Edge samples: per row the leftmost/rightmost pixel, per column the top/bottom.
    let y0 = H, y1 = 0, x0 = W, x1 = 0;
    for (const k of best) { const x = k % W, y = (k / W) | 0; y0 = Math.min(y0, y); y1 = Math.max(y1, y); x0 = Math.min(x0, x); x1 = Math.max(x1, x); }
    const L = [], R = [], T = [], B = [];
    for (let y = y0; y <= y1; y++) {
      let a = -1, z = -1;
      for (let x = x0; x <= x1; x++) if (inC[y * W + x]) { if (a < 0) a = x; z = x; }
      if (a >= 0) { L.push([y, a]); R.push([y, z]); }
    }
    for (let x = x0; x <= x1; x++) {
      let a = -1, z = -1;
      for (let y = y0; y <= y1; y++) if (inC[y * W + x]) { if (a < 0) a = y; z = y; }
      if (a >= 0) { T.push([x, a]); B.push([x, z]); }
    }
    // Robust line fit v = m*u + q on the middle of the edge, with one
    // outlier-rejection pass (drops fingers/notches along the edge).
    const fit = (pts, lo = 0.25, hi = 0.75) => {
      let s = pts.slice(Math.floor(pts.length * lo), Math.ceil(pts.length * hi));
      const ls = (s) => {
        const n = s.length; let su = 0, sv = 0, suu = 0, suv = 0;
        for (const [u, v] of s) { su += u; sv += v; suu += u * u; suv += u * v; }
        const m = (n * suv - su * sv) / (n * suu - su * su || 1);
        return [m, (sv - m * su) / n];
      };
      let [m, q] = ls(s);
      const res = s.map(([u, v]) => Math.abs(v - (m * u + q))).sort((a, b) => a - b);
      const cut = Math.max(2, res[Math.floor(res.length * 0.7)] * 2);
      s = s.filter(([u, v]) => Math.abs(v - (m * u + q)) <= cut);
      return ls(s);
    };
    const left = fit(L), right = fit(R), top = fit(T), bottom = fit(B);
    const width = (x1 - x0);
    const t = width * BEZEL;
    // Offset each line inward (x = m*y + q for sides, y = m*x + q for top/bottom).
    left[1] += t; right[1] -= t; top[1] += t; bottom[1] -= t;
    const meet = (side, tb) => { // x = a*y + b ; y = c*x + e
      const [a, bb] = side, [cc, e] = tb;
      const y = (cc * bb + e) / (1 - cc * a);
      return [a * y + bb, y];
    };
    let tl = meet(left, top), tr = meet(right, top);
    let br = meet(right, bottom), bl = meet(left, bottom);
    // Too short for a phone? Extend the sides to full length.
    const wTop = Math.hypot(tr[0] - tl[0], tr[1] - tl[1]);
    const hL = Math.hypot(bl[0] - tl[0], bl[1] - tl[1]);
    let extended = false;
    if (hL < wTop * PHONE_RATIO * 0.93) {
      extended = true;
      const len = wTop * PHONE_RATIO;
      const ext = (a, z) => { const dx = z[0] - a[0], dy = z[1] - a[1], n = Math.hypot(dx, dy); return [a[0] + dx / n * len, a[1] + dy / n * len]; };
      bl = ext(tl, bl); br = ext(tr, br);
    }

    // Light around the phone: average colour of a strip just outside each
    // side (skipping dark pixels: bezel, fingers' shadows).
    const strip = (pts) => {
      let r = 0, gg = 0, bb2 = 0, n = 0;
      for (const [x, y] of pts) {
        const xi = Math.round(x), yi = Math.round(y);
        if (xi < 0 || yi < 0 || xi >= W || yi >= H) continue;
        const i = (yi * W + xi) * 4;
        if (Math.max(d[i], d[i + 1], d[i + 2]) < 40) continue;
        r += d[i]; gg += d[i + 1]; bb2 += d[i + 2]; n++;
      }
      return n ? [r / n, gg / n, bb2 / n] : null;
    };
    const along = (a, z, off, nx, ny) => {
      const out = [];
      for (let k = 0.15; k <= 0.85; k += 0.02) for (let o = off; o < off * 2; o += 2)
        out.push([a[0] + (z[0] - a[0]) * k + nx * o, a[1] + (z[1] - a[1]) * k + ny * o]);
      return out;
    };
    const off = width * 0.12;
    const sides = { l: strip(along(tl, bl, off, -1, 0)), r: strip(along(tr, br, off, 1, 0)),
      t: strip(along(tl, tr, off, 0, -1)), b: strip(along(bl, br, off, 0, 1)) };
    const lum = (c) => (c ? 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2] : null);
    const got = Object.values(sides).filter(Boolean);
    const avg = [0, 1, 2].map((j) => got.reduce((s, c) => s + c[j], 0) / got.length);
    const side = (k) => lum(sides[k]) ?? lum(avg);
    const dir = [side('r') - side('l'), side('b') - side('t')]; // points toward the brighter side
    const light = { tint: avg.map(Math.round), level: +(lum(avg) / 255).toFixed(3),
      dir: dir.map((v) => +(v / 255).toFixed(3)) };

    // Mask: the visible dark region, grown 2 px so no dark fringe shows.
    const m = g.createImageData(W, H);
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) {
      let on = 0;
      for (let dy = -2; dy <= 2 && !on; dy++) for (let dx = -2; dx <= 2 && !on; dx++) {
        const xx = x + dx, yy = y + dy;
        if (xx >= 0 && yy >= 0 && xx < W && yy < H && inC[yy * W + xx]) on = 1;
      }
      const i = (y * W + x) * 4;
      m.data[i] = m.data[i + 1] = m.data[i + 2] = 255; m.data[i + 3] = on ? 255 : 0;
    }
    g.putImageData(m, 0, 0);

    // Contact shadow: whatever covers the screen quad (fingers, pocket),
    // blurred, kept only where the screen is visible.
    const mk = () => { const k = document.createElement('canvas'); k.width = W; k.height = H; return k; };
    const occ = mk(), og = occ.getContext('2d');
    og.fillStyle = '#000'; og.beginPath();
    [tl, tr, br, bl].forEach(([x, y], i) => (i ? og.lineTo(x, y) : og.moveTo(x, y)));
    og.closePath(); og.fill();
    og.globalCompositeOperation = 'destination-out'; og.drawImage(c, 0, 0);
    const sh = mk(), sg = sh.getContext('2d');
    sg.filter = `blur(${Math.round(width * 0.05)}px)`; sg.drawImage(occ, 0, 0); sg.filter = 'none';
    sg.globalCompositeOperation = 'destination-in'; sg.drawImage(c, 0, 0);
    const shadow = sh.toDataURL('image/png');
    const pc = ([x, y]) => [+(100 * x / W).toFixed(2), +(100 * y / H).toFixed(2)];
    return { q: [tl, tr, br, bl].map(pc), light, extended, shadow, mask: c.toDataURL('image/png') };
  }, { PHONE_RATIO, BEZEL });
  await writeFile(resolve(HEROES, 'masks', `${id}.png`), Buffer.from(r.mask.split(',')[1], 'base64'));
  await writeFile(resolve(HEROES, 'masks', `${id}.shadow.png`), Buffer.from(r.shadow.split(',')[1], 'base64'));
  out[id] = { q: r.q, light: r.light };
  console.log(id, JSON.stringify(r.q), JSON.stringify(r.light), r.extended ? '(extended)' : '');
}
await b.close();
await writeFile(resolve(HEROES, 'masks', 'corners.json'), JSON.stringify(out, null, 1) + '\n');

'use client';
import { useId } from 'react';
import { mixHex, type CardArtId, type CardTint } from '@khazana/domain/cardArt';

/**
 * The printed surface of a wallet card: one of eight original designs in the
 * card's colours. The lines are generated, not image files, so they stay sharp
 * at any size and add nothing to the download. Mirrors
 * lib/features/home/widgets/card_art.dart.
 *
 * Purely decorative and static: the geometry is computed once per page load,
 * and the card's own transform moves it, so swiping redraws nothing.
 */

// The design space is a 342 × 216 card (ISO 1.586 : 1); SVG scales it.
const W = 342;
const H = 216;

const f = (n: number) => n.toFixed(1);

function polar(cx: number, cy: number, r: (t: number) => number, steps: number): string {
  let d = '';
  for (let i = 0; i <= steps; i++) {
    const t = (i / steps) * Math.PI * 2;
    const rr = r(t);
    d += (i ? 'L' : 'M') + f(cx + rr * Math.cos(t)) + ' ' + f(cy + rr * Math.sin(t));
  }
  return d + 'Z';
}

interface Geometry {
  guiA: string; guiB: string;
  topoMinor: string; topoMajor: string;
  facets: [string, string, string, string, string];
  kolam: string; dots: string;
  waves: string; seal: string;
}

let cached: Geometry | null = null;

/** Every design's paths, built on first use. Deterministic: no Math.random. */
function geometry(): Geometry {
  if (cached) return cached;
  // Guilloché: two bands of interlaced rosettes, alternate loops in opposite phase.
  let guiA = '', guiB = '';
  for (let j = 0; j < 16; j++) {
    const s = j % 2 ? -1 : 1;
    guiA += polar(300, 26, (t) => 84 + j * 2.4 + 10 * Math.sin(10 * t + s * j * 0.5), 360);
  }
  for (let j = 0; j < 12; j++) {
    const s = j % 2 ? -1 : 1;
    guiB += polar(30, 214, (t) => 58 + j * 2.2 + 7 * Math.sin(8 * t + s * j * 0.6), 300);
  }
  // Contour: nested wobbling rings; every fourth is an index line.
  let topoMinor = '', topoMajor = '';
  for (let k = 0; k < 15; k++) {
    const d = polar(250, 150, (t) => 12 + k * 15 + 8 * Math.sin(3 * t + k * 0.6) + 5 * Math.sin(5 * t - k * 0.35) + 3 * Math.cos(7 * t + k * 0.9), 240);
    if (k % 4 === 0) topoMajor += d; else topoMinor += d;
  }
  // Facets: a jittered grid split into triangles, bucketed into five shades,
  // lighter towards the top right. A fixed seed keeps every card identical.
  let seed = 11;
  const rnd = () => (seed = (seed * 16807) % 2147483647) / 2147483647;
  const cols = 7, rows = 5;
  const pts: [number, number][][] = [];
  for (let r = 0; r < rows; r++) {
    pts.push([]);
    for (let c = 0; c < cols; c++) {
      const edgeX = c === 0 || c === cols - 1, edgeY = r === 0 || r === rows - 1;
      pts[r].push([
        -12 + c * (366 / (cols - 1)) + (edgeX ? 0 : (rnd() - 0.5) * 36),
        -12 + r * (240 / (rows - 1)) + (edgeY ? 0 : (rnd() - 0.5) * 34),
      ]);
    }
  }
  const facets: Geometry['facets'] = ['', '', '', '', ''];
  const tri = (p: number[], q: number[], w: number[]) => {
    const cx = (p[0] + q[0] + w[0]) / 3, cy = (p[1] + q[1] + w[1]) / 3;
    const v = (cx / W) * 0.55 + (1 - cy / H) * 0.3 + rnd() * 0.3;
    const i = Math.max(0, Math.min(4, Math.floor(v * 4.2)));
    facets[i] += `M${f(p[0])} ${f(p[1])}L${f(q[0])} ${f(q[1])}L${f(w[0])} ${f(w[1])}Z`;
  };
  for (let r = 0; r < rows - 1; r++) for (let c = 0; c < cols - 1; c++) {
    const A = pts[r][c], B = pts[r][c + 1], C = pts[r + 1][c], D = pts[r + 1][c + 1];
    if ((r + c) % 2) { tri(A, B, D); tri(A, D, C); } else { tri(A, B, C); tri(B, D, C); }
  }
  // Kolam: two families of diagonal lines weaving between a grid of dots.
  const g = 22, amp = 4.2, k = Math.SQRT1_2;
  let kolam = '';
  for (let cc = -340; cc <= 560; cc += g) {
    const c0 = cc + 11;
    let d1 = '', d2 = '';
    for (let x = 80; x <= 350; x += 2) {
      const w = amp * Math.sin((x * Math.PI * 2) / g);
      const p1y = x + c0 - w * k, p2y = -x + c0 + w * k, px = x + w * k;
      if (p1y > -10 && p1y < H + 10) d1 += (d1 ? 'L' : 'M') + f(px) + ' ' + f(p1y);
      if (p2y > -10 && p2y < H + 10) d2 += (d2 ? 'L' : 'M') + f(px) + ' ' + f(p2y);
    }
    kolam += d1 + d2;
  }
  let dots = '';
  for (let x = 99; x < W; x += g) for (let y = 11; y < H; y += g) {
    dots += `M${x - 1.6} ${y}a1.6 1.6 0 1 0 3.2 0a1.6 1.6 0 1 0 -3.2 0`;
  }
  // Banknote: wave lines and a seal.
  let waves = '';
  for (let i = 0; i < 8; i++) {
    for (let x = 14; x <= 328; x += 3) waves += (x === 14 ? 'M' : 'L') + x + ' ' + f(150 + i * 4 + 6 * Math.sin(x / 17 + i * 0.5));
  }
  let seal = polar(266, 96, () => 46, 90) + polar(266, 96, () => 33, 72) + polar(266, 96, () => 22, 60);
  for (let i = 0; i < 72; i++) {
    const t = (i / 72) * Math.PI * 2;
    seal += `M${f(266 + 35 * Math.cos(t))} ${f(96 + 35 * Math.sin(t))}L${f(266 + 44 * Math.cos(t))} ${f(96 + 44 * Math.sin(t))}`;
  }
  seal += polar(266, 96, (t) => 14 + 5 * Math.sin(6 * t), 120);
  cached = { guiA, guiB, topoMinor, topoMajor, facets, kolam, dots, waves, seal };
  return cached;
}

const SVG = 'absolute inset-0 w-full h-full pointer-events-none';

export function CardArt({ art, tint, letter = 'K' }: { art: CardArtId; tint: CardTint; letter?: string }) {
  // Unique per instance: the dashboard mounts its phone and desktop homes
  // together, and a shared gradient id would resolve to the hidden copy.
  const uid = `kz-art-${useId().replace(/[^a-zA-Z0-9_-]/g, '')}`;
  const g = geometry();
  const t = tint;
  switch (art) {
    case 'guilloche':
      return (
        <svg aria-hidden viewBox={`0 0 ${W} ${H}`} preserveAspectRatio="xMidYMid slice" className={SVG}>
          <defs>
            <linearGradient id={uid} x1="0" y1="0" x2="1" y2="1">
              <stop offset="0" stopColor={t.a} /><stop offset="0.55" stopColor={t.b} /><stop offset="1" stopColor={t.c} />
            </linearGradient>
          </defs>
          <rect width={W} height={H} fill={`url(#${uid})`} />
          <path d={g.guiA} fill="none" stroke={t.line} strokeOpacity={0.24} strokeWidth={0.6} />
          <path d={g.guiB} fill="none" stroke={t.line} strokeOpacity={0.17} strokeWidth={0.6} />
        </svg>
      );
    case 'topo':
      return (
        <svg aria-hidden viewBox={`0 0 ${W} ${H}`} preserveAspectRatio="xMidYMid slice" className={SVG}>
          <defs>
            <radialGradient id={uid} cx="0.75" cy="0.7" r="0.9">
              <stop offset="0" stopColor={t.b} /><stop offset="1" stopColor={t.c} />
            </radialGradient>
          </defs>
          <rect width={W} height={H} fill={`url(#${uid})`} />
          <path d={g.topoMinor} fill="none" stroke={t.line} strokeOpacity={0.26} strokeWidth={0.8} />
          <path d={g.topoMajor} fill="none" stroke={t.line} strokeOpacity={0.55} strokeWidth={1.2} />
        </svg>
      );
    case 'aurora':
      return (
        <span aria-hidden className="absolute inset-0 pointer-events-none" style={{
          background: `radial-gradient(60% 85% at 88% 6%, ${t.a}, transparent 62%), radial-gradient(55% 75% at 4% 104%, ${t.glow}A0, transparent 62%), radial-gradient(38% 48% at 62% 78%, rgba(235,203,124,0.28), transparent 65%), linear-gradient(160deg, ${t.b} 0%, ${t.c} 100%)`,
        }} />
      );
    case 'metal':
      return (
        <>
          <span aria-hidden className="absolute inset-0 pointer-events-none" style={{
            background: `repeating-linear-gradient(90deg, rgba(255,255,255,0.035) 0px, rgba(255,255,255,0.035) 1px, transparent 1px, transparent 3px), linear-gradient(135deg, ${mixHex(t.a, '#5A5C63', 0.55)} 0%, ${mixHex(t.c, '#1C1D21', 0.5)} 42%, ${mixHex(t.b, '#2F3136', 0.55)} 68%, ${mixHex(t.c, '#121316', 0.6)} 100%)`,
          }} />
          <span aria-hidden className="absolute inset-0 pointer-events-none" style={{
            background: 'linear-gradient(118deg, transparent 30%, rgba(255,255,255,0.16) 46%, rgba(255,255,255,0.02) 56%, transparent 66%)',
          }} />
        </>
      );
    case 'facets': {
      const shades = [mixHex(t.c, '#000000', 0.2), t.c, mixHex(t.c, t.b, 0.6), t.b, t.a];
      return (
        <svg aria-hidden viewBox={`0 0 ${W} ${H}`} preserveAspectRatio="xMidYMid slice" className={SVG}>
          {g.facets.map((d, i) => (
            <path key={i} d={d} fill={shades[i]} stroke="rgba(255,255,255,0.05)" strokeWidth={0.6} />
          ))}
        </svg>
      );
    }
    case 'kolam':
      return (
        <svg aria-hidden viewBox={`0 0 ${W} ${H}`} preserveAspectRatio="xMidYMid slice" className={SVG}>
          <defs>
            <linearGradient id={`${uid}-f`} x1="0" y1="0" x2="1" y2="0">
              <stop offset="0.28" stopColor="#fff" stopOpacity={0} /><stop offset="0.72" stopColor="#fff" stopOpacity={1} />
            </linearGradient>
            <mask id={`${uid}-m`}><rect width={W} height={H} fill={`url(#${uid}-f)`} /></mask>
            <linearGradient id={uid} x1="0" y1="0" x2="1" y2="1">
              <stop offset="0" stopColor={t.b} /><stop offset="1" stopColor={t.c} />
            </linearGradient>
          </defs>
          <rect width={W} height={H} fill={`url(#${uid})`} />
          <g mask={`url(#${uid}-m)`}>
            <path d={g.kolam} fill="none" stroke={t.line} strokeOpacity={0.5} strokeWidth={1.1} strokeLinecap="round" />
            <path d={g.dots} fill={t.line} fillOpacity={0.7} />
          </g>
        </svg>
      );
    case 'monogram':
      return (
        <span aria-hidden className="absolute inset-0 pointer-events-none overflow-hidden" style={{ background: t.c, containerType: 'size' }}>
          <span className="absolute -left-8 -bottom-16 w-52 h-52 rounded-full opacity-50 blur-[38px]" style={{ background: t.glow }} />
          <span className="absolute -right-5 -top-12 w-44 h-44 rounded-full opacity-85 blur-[36px]" style={{ background: t.a }} />
          <span className="absolute inset-0 bg-white/5" />
          <span
            className="absolute right-[8%] -top-[14%] font-bold leading-none text-transparent"
            // Artwork, not reading text: sized by the card's width (230px on a
            // 342px card), so Text size leaves it alone and a picker thumbnail
            // still shows the whole letter.
            style={{ fontSize: '67cqw', WebkitTextStroke: '1.2px rgba(255,255,255,0.22)' }}
          >
            {letter}
          </span>
        </span>
      );
    case 'note':
      return (
        <svg aria-hidden viewBox={`0 0 ${W} ${H}`} preserveAspectRatio="xMidYMid slice" className={SVG}>
          <defs>
            <linearGradient id={uid} x1="0" y1="0" x2="1" y2="1">
              <stop offset="0" stopColor={t.a} /><stop offset="0.6" stopColor={t.b} /><stop offset="1" stopColor={mixHex(t.c, '#3A3420', 0.5)} />
            </linearGradient>
          </defs>
          <rect width={W} height={H} fill={`url(#${uid})`} />
          <rect x="8" y="8" width="326" height="200" rx="14" fill="none" stroke={t.line} strokeOpacity={0.38} />
          <rect x="13" y="13" width="316" height="190" rx="11" fill="none" stroke={t.line} strokeOpacity={0.22} strokeWidth={0.8} strokeDasharray="1.5 2.5" />
          <path d={g.waves} fill="none" stroke={t.line} strokeOpacity={0.2} strokeWidth={0.7} />
          <path d={g.seal} fill="none" stroke={t.line} strokeOpacity={0.32} strokeWidth={0.8} />
        </svg>
      );
  }
}

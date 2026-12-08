import React, { useMemo } from 'react';
import { ThreeCanvas } from '@remotion/three';
import { AbsoluteFill, Audio, Sequence, interpolate, staticFile, useCurrentFrame, useVideoConfig } from 'remotion';
import * as THREE from 'three';
import { SVGLoader } from 'three/examples/jsm/loaders/SVGLoader.js';
import '../fonts';
import { C, FONT } from '../theme';
import { IN, IN_OUT, MUSIC, OUT, bar, beat, ease, prog } from '../film/time';
import { Aurora, Camera, CardSpec, Glints, Phone3D, Screen, Studio, useImage } from './parts';
import { CARD_FRAG, CARD_VERT } from './shaders';

/*
 * The showcase: one continuous camera move through a world made of the app's
 * own pieces. The structure follows the spec-ad prompt in "Motion Graphics with
 * Claude Code" (real screen first, it breaks apart, a journey where something
 * new lands every second, a turn on the music's drop, the world resolving into
 * the mark, then the end card). Colours come only from the Zentra dark tokens
 * and the brand mark; every figure is the app's own sample data.
 *
 * The music starts at its first sample, so its drop (8.74s) lands on bar 4:
 * the turn, where Ghost mode hides every amount.
 */

/* ------------------------------------------------------------------- timing */

const T = {
  tap: 52, // the finger lands on the real dashboard
  burst: 70, // the screen breaks apart into cards
  travel: 150, // the camera starts its journey down the corridor
  coin: 236, // the balance becomes a coin and counts up
  add: 330, // Quick add, typed like a text
  wallet: 440,
  drop: bar(4), // 524: the turn
  lock: bar(4) + 84, // before Ghost mode's second tap (clip frame 126) shows the amounts again
  desk: bar(6) - 20,
  tags: bar(7) - 10,
  mark: bar(8),
  end: bar(9) + 60,
};
export const SHOWCASE_FRAMES = bar(10) + 66; // ≈ 23s

/* -------------------------------------------------------------------- cards */

const CARD = (name: string, px: [number, number], crop?: [number, number, number, number]): CardSpec => ({ src: `cards/${name}.png`, px, crop });
const CARDS = {
  category: CARD('category', [1098, 1401]),
  budgets: CARD('budgets', [1098, 1401]),
  goals: CARD('goals', [1098, 1401]),
  inout: CARD('inout', [1098, 1383]),
  income: CARD('income', [1098, 975]),
  week: CARD('week', [1098, 975]),
  goalsaved: CARD('goalsaved', [1098, 975]),
  wallet: CARD('wallet', [1098, 852]),
  balance: CARD('balance', [1098, 852]),
};
type CardKey = keyof typeof CARDS;

// The corridor: cards at alternating sides down -z. `side` is scaled by the
// frame's aspect, so the 9:16 reel brings them closer to the centre.
const CORRIDOR: { k: CardKey; side: number; y: number; z: number; w: number }[] = [
  { k: 'category', side: -1, y: 0.25, z: -2.2, w: 1.25 },
  { k: 'income', side: 1, y: -0.35, z: -3.4, w: 1.15 },
  { k: 'week', side: -1, y: -0.5, z: -5.6, w: 1.1 },
  { k: 'goalsaved', side: 1, y: 0.45, z: -6.8, w: 1.15 },
  { k: 'budgets', side: -1, y: 0.2, z: -9.6, w: 1.2 },
  { k: 'inout', side: 1, y: -0.3, z: -11.0, w: 1.15 },
  { k: 'goals', side: -1, y: -0.2, z: -13.2, w: 1.15 },
];

/* ------------------------------------------------------------- slab (card) */

const rounded = (w: number, h: number, r: number) => {
  const s = new THREE.Shape();
  const x = -w / 2;
  const y = -h / 2;
  s.moveTo(x + r, y);
  s.lineTo(x + w - r, y);
  s.quadraticCurveTo(x + w, y, x + w, y + r);
  s.lineTo(x + w, y + h - r);
  s.quadraticCurveTo(x + w, y + h, x + w - r, y + h);
  s.lineTo(x + r, y + h);
  s.quadraticCurveTo(x, y + h, x, y + h - r);
  s.lineTo(x, y + r);
  s.quadraticCurveTo(x, y, x + r, y);
  return s;
};

const SLAB_DEPTH = 0.06;

/**
 * A real app card with thickness: a dark glossy body in the card token, a
 * glass edge that catches the light, and the captured card on its face. Blur
 * by distance from the focus plane gives the depth of field.
 */
const Slab: React.FC<{
  spec: CardSpec;
  width: number;
  position: [number, number, number];
  rotation?: [number, number, number];
  opacity?: number;
  blur?: number;
}> = ({ spec, width, position, rotation = [0, 0, 0], opacity = 1, blur = 0 }) => {
  const tex = useImage(spec.src);
  const crop = spec.crop ?? [0, 0, 1, 1];
  const h = (width * spec.px[1] * crop[3]) / (spec.px[0] * crop[2]);
  const r = (width * 72) / (spec.px[0] * crop[2]); // the app's 24px card radius at 3x
  const body = useMemo(() => {
    const b = 0.014;
    const g = new THREE.ExtrudeGeometry(rounded(width - b * 2, h - b * 2, Math.max(0.01, r - b)), {
      depth: SLAB_DEPTH - b * 2,
      bevelEnabled: true,
      bevelThickness: b,
      bevelSize: b,
      bevelSegments: 6,
      curveSegments: 24,
    });
    g.center();
    return g;
  }, [width, h, r]);
  const face = useMemo(
    () =>
      new THREE.ShaderMaterial({
        vertexShader: CARD_VERT,
        fragmentShader: CARD_FRAG,
        transparent: true,
        uniforms: {
          map: { value: null },
          uSize: { value: new THREE.Vector2(width, h) },
          uCrop: { value: new THREE.Vector4(crop[0], 1 - crop[1] - crop[3], crop[2], crop[3]) },
          uRadius: { value: r },
          uOpacity: { value: 1 },
          uBlur: { value: 0 },
          uRim: { value: 0.22 },
          uLift: { value: 1.04 },
        },
      }),
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [width, h, r],
  );
  face.uniforms.map.value = tex;
  face.uniforms.uOpacity.value = opacity;
  face.uniforms.uBlur.value = blur;
  if (!tex || opacity <= 0.001) return null;
  return (
    <group position={position} rotation={rotation}>
      <mesh geometry={body}>
        <meshPhysicalMaterial color={C.card} roughness={0.2} metalness={0.1} clearcoat={1} clearcoatRoughness={0.06} transparent opacity={opacity} />
      </mesh>
      <mesh position={[0, 0, SLAB_DEPTH / 2 + 0.002]} material={face}>
        <planeGeometry args={[width, h]} />
      </mesh>
    </group>
  );
};

/* --------------------------------------------------------------------- coin */

const rupees = (n: number) => `₹${Math.round(n).toLocaleString('en-IN')}`;
// "Total balance" in the app's sample data (public/cards/balance.png).
const BALANCE = 2839129;

/** The balance as an object: a brand-plate coin with a gold rim, its number rolling up. */
const Coin: React.FC<{ value: number; position: [number, number, number]; rotation: [number, number, number]; scale: number }> = ({ value, position, rotation, scale }) => {
  const { canvas, tex } = useMemo(() => {
    const c = document.createElement('canvas');
    c.width = c.height = 1024;
    const t = new THREE.CanvasTexture(c);
    t.colorSpace = THREE.SRGBColorSpace;
    t.anisotropy = 8;
    return { canvas: c, tex: t };
  }, []);
  const g = canvas.getContext('2d')!;
  g.clearRect(0, 0, 1024, 1024);
  const grad = g.createRadialGradient(420, 380, 40, 512, 512, 520);
  grad.addColorStop(0, C.emerald);
  grad.addColorStop(1, C.plate);
  g.fillStyle = grad;
  g.beginPath();
  g.arc(512, 512, 512, 0, Math.PI * 2);
  g.fill();
  g.textAlign = 'center';
  g.fillStyle = C.markGold;
  g.font = `500 64px ${FONT}`;
  g.fillText('Total balance', 512, 420);
  g.font = `600 ${value >= 1e6 ? 150 : 170}px ${FONT}`;
  g.fillText(rupees(value), 512, 590);
  g.fillStyle = 'rgba(235,203,124,0.65)';
  g.font = `400 56px ${FONT}`;
  g.fillText('Across 4 accounts', 512, 690);
  tex.needsUpdate = true;
  return (
    <group position={position} rotation={rotation} scale={scale}>
      <mesh rotation={[Math.PI / 2, 0, 0]}>
        <cylinderGeometry args={[1, 1, 0.14, 128, 1, true]} />
        <meshPhysicalMaterial color={C.markGoldDeep} metalness={1} roughness={0.26} clearcoat={0.6} side={THREE.DoubleSide} />
      </mesh>
      <mesh position={[0, 0, 0.071]}>
        <circleGeometry args={[1, 128]} />
        <meshPhysicalMaterial map={tex} roughness={0.35} metalness={0.15} clearcoat={1} clearcoatRoughness={0.1} />
      </mesh>
      <mesh position={[0, 0, 0.072]}>
        <ringGeometry args={[0.94, 1.0, 128]} />
        <meshPhysicalMaterial color={C.markGold} metalness={1} roughness={0.22} />
      </mesh>
      <mesh position={[0, 0, -0.071]} rotation={[0, Math.PI, 0]}>
        <circleGeometry args={[1, 128]} />
        <meshPhysicalMaterial color={C.markGoldDeep} metalness={1} roughness={0.3} />
      </mesh>
    </group>
  );
};

/* ------------------------------------------------------------------ monitor */

const DESK_FRAMES = 312;

/** A slim display on a stand; the screen plays the desktop capture frame by frame. */
const Monitor: React.FC<{ position: [number, number, number]; rotation: [number, number, number]; scale: number; from: number }> = ({ position, rotation, scale, from }) => {
  const f = useCurrentFrame();
  const n = Math.min(DESK_FRAMES - 1, Math.max(0, f - from));
  const tex = useImage(`frames/desk-board/${String(n + 1).padStart(4, '0')}.jpg`, false);
  const W = 2.4;
  const H = W * (900 / 1440);
  const body = useMemo(() => {
    const g = new THREE.ExtrudeGeometry(rounded(W + 0.08, H + 0.08, 0.05), { depth: 0.05, bevelEnabled: true, bevelThickness: 0.01, bevelSize: 0.01, bevelSegments: 4 });
    g.center();
    return g;
  }, [W, H]);
  return (
    <group position={position} rotation={rotation} scale={scale}>
      <mesh geometry={body}>
        <meshPhysicalMaterial color="#2a2a30" metalness={1} roughness={0.25} clearcoat={0.6} />
      </mesh>
      {tex && (
        <mesh position={[0, 0, 0.036]}>
          <planeGeometry args={[W, H]} />
          <meshBasicMaterial map={tex} toneMapped={false} />
        </mesh>
      )}
      <mesh position={[0, -H / 2 - 0.35, -0.12]}>
        <boxGeometry args={[0.18, 0.7, 0.04]} />
        <meshPhysicalMaterial color="#2a2a30" metalness={1} roughness={0.3} />
      </mesh>
      <mesh position={[0, -H / 2 - 0.7, 0]}>
        <boxGeometry args={[0.9, 0.03, 0.5]} />
        <meshPhysicalMaterial color="#2a2a30" metalness={1} roughness={0.3} />
      </mesh>
    </group>
  );
};

/* --------------------------------------------------------------------- mark */

// public/brand/khazana-mark-dark.svg, piece by piece. `gold` marks the gold pieces;
// `grow` stands in for the SVG's round-joined stroke as a bevel.
const MARK_PIECES: { d: string; gold: boolean; grow: number }[] = [
  { d: 'M352 66 V814 L78 664 V234 Z', gold: false, grow: 26 },
  { d: 'M456 54 V380 L680 194 Z', gold: true, grow: 9 },
  { d: 'M500 442 L716 270 V626 Z', gold: false, grow: 9 },
  { d: 'M456 512 V826 L680 692 Z', gold: false, grow: 9 },
  { d: 'M296 386 A68 68 0 1 1 160 386 A68 68 0 1 1 296 386 Z', gold: true, grow: 0 },
  { d: 'M204 420 H252 L276 548 Q277 557 268 557 H188 Q179 557 180 548 Z', gold: true, grow: 0 },
];
const MARK_SCALE = 1.45 / 900;

const usePieces = () =>
  useMemo(
    () =>
      MARK_PIECES.map((p) => {
        const svg = `<svg xmlns="http://www.w3.org/2000/svg"><path d="${p.d}"/></svg>`;
        const shapes = new SVGLoader().parse(svg).paths.flatMap((x) => SVGLoader.createShapes(x));
        const g = new THREE.ExtrudeGeometry(shapes, {
          depth: 40,
          bevelEnabled: true,
          bevelThickness: 14,
          bevelSize: Math.max(6, p.grow),
          bevelSegments: 10,
          curveSegments: 48,
        });
        g.computeBoundingBox();
        const c = new THREE.Vector3();
        g.boundingBox!.getCenter(c);
        g.translate(-c.x, -c.y, -c.z);
        // Where this piece's centre sits in the mark, in world units (SVG y is down).
        const home = new THREE.Vector3((c.x - 385) * MARK_SCALE, -(c.y - 445) * MARK_SCALE, 0);
        return { geo: g, gold: p.gold, home };
      }),
    [],
  );

/** The Khazana mark in 3D, assembling from scattered pieces as `t` goes 0→1. */
const Mark3D: React.FC<{ t: number; spin: number; position: [number, number, number] }> = ({ t, spin, position }) => {
  const pieces = usePieces();
  return (
    <group position={position} rotation={[0, spin, 0]}>
      {pieces.map((p, i) => {
        // Each piece arrives a little after the last, from out in the corridor.
        const k = Math.min(1, Math.max(0, t * 1.5 - i * 0.09));
        const e = OUT(k);
        const away = new THREE.Vector3(((i % 3) - 1) * 3.2, (i % 2 ? 1 : -1) * 1.8, -4 - i * 0.6);
        const pos = away.clone().lerp(p.home, e);
        pos.z += i * 0.006; // the keyhole's circle and stem overlap: keep their faces apart
        return (
          <mesh
            key={i}
            geometry={p.geo}
            position={pos}
            rotation={[(1 - e) * 1.4, (1 - e) * (i % 2 ? -2.2 : 2.2), (1 - e) * 0.6]}
            scale={[MARK_SCALE, -MARK_SCALE, MARK_SCALE]}
          >
            {p.gold ? (
              <meshPhysicalMaterial color={C.markGold} metalness={1} roughness={0.24} clearcoat={0.5} transparent opacity={Math.min(1, k * 4)} />
            ) : (
              <meshPhysicalMaterial color={C.emerald} metalness={0.35} roughness={0.32} clearcoat={1} clearcoatRoughness={0.08} transparent opacity={Math.min(1, k * 4)} />
            )}
          </mesh>
        );
      })}
    </group>
  );
};

/* -------------------------------------------------------------------- world */

/**
 * A smooth curve through keyframes (monotone cubic, Fritsch–Carlson): the
 * camera slows near each subject without stopping dead between them.
 */
const spline = (f: number, xs: number[], ys: number[]) => {
  if (f <= xs[0]) return ys[0];
  const n = xs.length - 1;
  if (f >= xs[n]) return ys[n];
  const d = xs.slice(0, n).map((x, i) => (ys[i + 1] - ys[i]) / (xs[i + 1] - x));
  const m = xs.map((_, i) => (i === 0 ? d[0] : i === n ? d[n - 1] : d[i - 1] * d[i] <= 0 ? 0 : (d[i - 1] + d[i]) / 2));
  for (let i = 0; i < n; i++) {
    if (d[i] === 0) { m[i] = 0; m[i + 1] = 0; continue; }
    const a = m[i] / d[i];
    const b = m[i + 1] / d[i];
    const h = a * a + b * b;
    if (h > 9) { const t = 3 / Math.sqrt(h); m[i] = t * a * d[i]; m[i + 1] = t * b * d[i]; }
  }
  let i = 0;
  while (f > xs[i + 1]) i++;
  const h = xs[i + 1] - xs[i];
  const t = (f - xs[i]) / h;
  const t2 = t * t;
  const t3 = t2 * t;
  return (2 * t3 - 3 * t2 + 1) * ys[i] + (t3 - 2 * t2 + t) * h * m[i] + (-2 * t3 + 3 * t2) * ys[i + 1] + (t3 - t2) * h * m[i + 1];
};

// Depths of the subjects met along the way.
const Z = { coin: -4.8, add: -8.6, wallet: -12.0, turn: -16.4, desk: -22.4, mark: -25.4 };

/** Small deterministic shake, strongest at `at` and gone ~20 frames later. */
const shake = (f: number, at: number, amp: number) => {
  const k = Math.max(0, 1 - Math.abs(f - at - 4) / 20) * (f >= at ? 1 : 0);
  return [Math.sin(f * 2.3) * amp * k, Math.cos(f * 3.1) * amp * k * 0.7] as const;
};

const World: React.FC<{ portrait: boolean }> = ({ portrait }) => {
  const f = useCurrentFrame();
  const side = portrait ? 0.95 : 1.75;

  // Camera: one move. Square on the phone, a pull back on the burst, the long
  // dolly down the corridor, a pause at the turn, then out to the mark.
  const keys = [0, T.tap + 6, T.travel, T.coin + 40, T.add + 60, T.wallet + 40, T.drop + 40, T.lock + 90, T.desk + 40, T.tags + 60, T.mark, T.end, SHOWCASE_FRAMES];
  const zs = portrait
    ? [2.35, 2.3, 3.6, Z.coin + 2.6, Z.add + 3.0, Z.wallet + 2.5, Z.turn + 3.0, Z.turn + 2.6, Z.desk + 4.2, Z.desk + 3.8, Z.mark + 4.8, Z.mark + 4.0, Z.mark + 3.8]
    : [3.4, 3.3, 4.2, Z.coin + 2.8, Z.add + 3.2, Z.wallet + 2.8, Z.turn + 3.0, Z.turn + 2.6, Z.desk + 4.6, Z.desk + 4.2, Z.mark + 5.0, Z.mark + 3.8, Z.mark + 3.6];
  const camZ = spline(f, keys, zs);
  const camX = interpolate(f, [T.travel, T.coin + 40, T.add + 60, T.wallet + 40, T.drop], [0, 0.05, -0.04, 0.04, 0], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp', easing: IN_OUT });
  const [sx, sy] = shake(f, T.burst, 0.05);
  const [dx, dy] = shake(f, T.drop, 0.035);
  const roll = Math.sin(f / 140) * 0.01;

  // Light: dim during the screen, opens on the burst, floods on the drop.
  const intensity = ease(f, [T.burst - 10, T.travel], [0.15, 0.85]) + ease(f, [T.drop - 6, T.drop + 24], [0, 0.4]) - ease(f, [T.drop + 60, T.drop + 160], [0, 0.3], IN_OUT);
  const radius = ease(f, [T.burst, T.travel + 60], [0.15, 0.55], IN_OUT) + ease(f, [T.drop - 6, T.drop + 30], [0, 0.25]);
  const gold = ease(f, [T.mark - 40, T.mark + 80], [0.6, 1.1], IN_OUT);

  // The phone: starts filling the frame with the real dashboard, tilts back on
  // the burst, and is left behind as the camera travels.
  const phoneTilt = ease(f, [T.burst, T.burst + 60], [0, 1], OUT);

  // Nothing passes through the camera: as it closes on a subject's depth, the
  // subject is carried out of frame (0 while the camera is 2.4 away, 1 at 0.9).
  const clear = (z: number) => OUT(Math.min(1, Math.max(0, (2.4 - (camZ - z)) / 1.5)));
  const away = portrait ? 2.0 : 3.2;
  // The opening phone holds square to the lens until the journey starts.
  const clear0 = f < T.travel ? 0 : clear(0);

  // Phones met along the way: Quick add, then Ghost mode and the lock at the turn.
  const addIn = prog(f, T.add - 30, T.add + 20);
  const addOut = prog(f, T.wallet - 20, T.wallet + 20, IN);
  const turnIn = prog(f, T.drop - 50, T.drop);
  const turnOut = prog(f, T.lock + 80, T.lock + 112, IN);

  // The corridor dissolves into the mark.
  const toMark = prog(f, T.mark - 30, T.mark + 110, IN_OUT);
  const markT = prog(f, T.mark - 20, T.mark + 120, IN_OUT);
  const look: [number, number, number] = [camX * 0.4, 0, camZ - 4];

  return (
    <>
      <Camera pos={[camX + sx + dx, sy + dy, camZ]} look={look} fov={portrait ? 46 : 34} roll={roll} />
      <Studio />
      <Aurora intensity={intensity} radius={radius} gold={gold} center={[0.5, portrait ? 0.52 : 0.5]} />
      <Glints opacity={ease(f, [T.burst, T.travel + 60], [0, 0.8])} spread={[8, 6, 26]} />

      {/* the opening phone */}
      {f < T.coin + 30 && (
        <Phone3D
          position={[-clear0 * away * 0.6, -clear0 * 2.6, 0]}
          rotation={[-phoneTilt * 0.5 - clear0 * 0.6, phoneTilt * 0.35, 0]}
          scale={1 - phoneTilt * 0.25}
          screen={<Screen src="phone-board" from={0} rate={1} />}
        />
      )}

      {/* the corridor: cards burst from the screen and settle along the path */}
      {CORRIDOR.map((c, i) => {
        const start = T.burst + i * 3;
        const t = prog(f, start, start + 70);
        if (t <= 0) return null;
        const home: [number, number, number] = [c.side * side, c.y, c.z];
        const float = Math.sin(f / 70 + i * 1.3) * 0.04;
        // Toward the mark: each card shrinks and falls back into the light.
        const m = Math.min(1, toMark * 1.4 - i * 0.04);
        const pos: [number, number, number] = [home[0] * t * (1 - m * 0.6) + c.side * clear(c.z) * away * 0.7, home[1] * t + float, home[2] * t + 0.1 * (1 - t) - m * 3];
        const rot: [number, number, number] = [(1 - t) * 0.9, -c.side * 0.42 * t + (1 - t) * (i % 2 ? 1 : -1), (1 - t) * 0.4];
        const dist = Math.abs(camZ - pos[2]);
        return <Slab key={c.k} spec={CARDS[c.k]} width={c.w * (0.3 + 0.7 * t)} position={pos} rotation={rot} opacity={Math.min(prog(f, start, start + 10), 1 - Math.max(0, m))} blur={Math.min(4, Math.max(0, dist - 3.2) * 0.6)} />;
      })}

      {/* the balance, as a coin that counts up and lands with a bounce */}
      {f >= T.coin - 20 && f < T.add + 40 && (
        <Coin
          value={BALANCE * prog(f, T.coin, T.coin + 60, OUT)}
          position={[clear(Z.coin) * away, clear(Z.coin) * 0.8 + ease(f, [T.coin - 20, T.coin + 8], [-1.2, portrait ? -0.05 : -0.1], OUT) + Math.max(0, Math.sin(((f - T.coin - 60) / 18) * Math.PI)) * 0.06 * (f > T.coin + 60 && f < T.coin + 78 ? 1 : 0), Z.coin]}
          rotation={[0.08, ease(f, [T.coin - 20, T.coin + 50], [-Math.PI * 1.5, -0.12], OUT) + Math.sin(f / 50) * 0.04, 0]}
          scale={(portrait ? 0.34 : 0.4) * (1 - prog(f, T.add + 10, T.add + 40, IN))}
        />
      )}

      {/* Quick add */}
      {addIn > 0 && addOut < 1 && (
        <Phone3D
          position={[-clear(Z.add) * away, ease(f, [T.add - 30, T.add + 20], [-1.4, portrait ? -0.26 : -0.24], OUT), Z.add]}
          rotation={[0.05, 0.28 - addIn * 0.2, 0]}
          scale={(portrait ? 0.86 : 0.7) * (1 - addOut * 0.4)}
          screen={<Sequence from={T.add - 30} layout="none"><Screen src="phone-add" from={0} rate={1} /></Sequence>}
        />
      )}

      {/* every account: the wallet, square to the camera */}
      {f > T.wallet - 30 && f < T.drop + 10 && (
        <Slab
          spec={CARDS.wallet}
          width={portrait ? 0.78 : 1.0}
          position={[clear(Z.wallet) * away, ease(f, [T.wallet - 30, T.wallet + 10], [-1.0, portrait ? -0.1 : -0.12], OUT), Z.wallet]}
          rotation={[0.04, ease(f, [T.wallet - 30, T.wallet + 30], [0.9, -0.12], OUT) + Math.sin(f / 60) * 0.03, ease(f, [T.wallet - 30, T.wallet + 10], [0.2, 0], OUT)]}
          opacity={prog(f, T.wallet - 30, T.wallet - 18)}
        />
      )}

      {/* the turn: Ghost mode, then the vault locks */}
      {turnIn > 0 && turnOut < 1 && (
        <Phone3D
          position={[Math.max(turnOut, clear(Z.turn)) * away, ease(f, [T.drop - 50, T.drop], [-1.6, portrait ? -0.36 : -0.26], OUT) - turnOut * 0.6, Z.turn]}
          rotation={[0, -0.3 + turnIn * 0.3 + Math.sin(f / 90) * 0.05, 0]}
          scale={portrait ? 0.72 : 0.6}
          screen={
            f < T.lock ? (
              <Sequence from={T.drop - 36} layout="none"><Screen src="phone-ghost" from={0} rate={1} /></Sequence>
            ) : (
              <Sequence from={T.lock} layout="none"><Screen src="phone-lock" from={18} rate={1} /></Sequence>
            )
          }
        />
      )}

      {/* the big screen */}
      {f > T.desk - 40 && f < T.mark + 20 && (
        <Monitor
          position={[0, ease(f, [T.desk - 40, T.desk + 20], [-1.2, portrait ? -0.18 : -0.22], OUT), Z.desk]}
          rotation={[0, ease(f, [T.desk - 40, T.mark], [0.35, -0.15], IN_OUT), 0]}
          scale={(portrait ? 0.5 : 0.78) * (1 - prog(f, T.mark - 20, T.mark + 20, IN))}
          from={T.desk - 40}
        />
      )}

      {/* the mark */}
      {markT > 0 && <Mark3D t={markT} spin={ease(f, [T.mark, T.end + 120], [0.5, -0.12], OUT)} position={[0, portrait ? 0.32 : 0.28, Z.mark]} />}
    </>
  );
};

/* --------------------------------------------------------------------- type */

/** A short line that settles out of light: blur and wide tracking ease away. */
const Line: React.FC<{ text: string; at: number; out: number; size: number; gold?: boolean; weight?: number }> = ({ text, at, out, size, gold, weight = 600 }) => {
  const f = useCurrentFrame();
  const p = prog(f, at, at + 30);
  const o = prog(f, out, out + 14, IN);
  if (p <= 0 || o >= 1) return null;
  return (
    <div
      style={{
        fontFamily: FONT,
        fontWeight: weight,
        fontSize: size,
        lineHeight: 1.08,
        padding: '0.06em 0.05em 0.16em',
        letterSpacing: `${-0.035 + (1 - p) * 0.14}em`,
        backgroundImage: gold
          ? `linear-gradient(100deg, #FFF6E0 5%, ${C.markGold} 50%, ${C.markGoldDeep} 100%)`
          : `linear-gradient(100deg, #FFFFFF 15%, ${C.ink} 60%, ${C.muted} 130%)`,
        WebkitBackgroundClip: 'text',
        backgroundClip: 'text',
        color: 'transparent',
        opacity: p * (1 - o),
        filter: `blur(${(1 - p) * 16 + o * 10}px)`,
        transform: `translateY(${(1 - p) * 18 - o * 12}px)`,
        textAlign: 'center',
        whiteSpace: 'pre-line',
      }}
    >
      {text}
    </div>
  );
};

/** A glass tag for the three "no" facts. */
const Tag: React.FC<{ text: string; at: number; out: number; size: number }> = ({ text, at, out, size }) => {
  const f = useCurrentFrame();
  const p = prog(f, at, at + 22, (x) => OUT(x) + Math.sin(x * Math.PI) * 0.12);
  const o = prog(f, out, out + 12, IN);
  if (p <= 0 || o >= 1) return null;
  return (
    <div
      style={{
        fontFamily: FONT,
        fontWeight: 500,
        fontSize: size,
        color: C.ink,
        padding: `${size * 0.34}px ${size * 0.8}px`,
        borderRadius: 999,
        background: 'rgba(28,28,32,0.55)',
        border: '1px solid rgba(255,255,255,0.14)',
        boxShadow: 'inset 0 1px 0 rgba(255,255,255,0.12), 0 18px 40px -18px rgba(0,0,0,0.9)',
        backdropFilter: 'blur(18px) saturate(160%)',
        opacity: Math.min(1, p * 1.4) * (1 - o),
        transform: `scale(${0.8 + p * 0.2}) translateY(${(1 - p) * 20}px)`,
        whiteSpace: 'nowrap',
      }}
    >
      <span style={{ color: C.markGold, marginRight: size * 0.4 }}>✕</span>
      {text}
    </div>
  );
};

/** The ring where the finger lands on the opening screen. */
const TapRing: React.FC<{ at: number; x: number; y: number }> = ({ at, x, y }) => {
  const f = useCurrentFrame();
  const p = prog(f, at, at + 22);
  if (f < at || p >= 1) return null;
  return (
    <div style={{ position: 'absolute', left: x - 60, top: y - 60, width: 120, height: 120, borderRadius: '50%', border: '3px solid rgba(255,255,255,0.8)', opacity: 1 - p, transform: `scale(${0.4 + p * 0.9})` }} />
  );
};

/* -------------------------------------------------------------------- sound */

const Sfx: React.FC<{ at: number; src: string; volume: number }> = ({ at, src, volume }) => (
  <Sequence from={Math.max(0, at)} layout="none"><Audio src={staticFile(src)} volume={volume} /></Sequence>
);

/* ------------------------------------------------------------------- canvas */

export const Showcase: React.FC = () => {
  const { width, height } = useVideoConfig();
  const f = useCurrentFrame();
  const portrait = height > width;
  const big = portrait ? 104 : 92;
  // Text lives in a band clear of Reels' chrome: below the top 10%, above the
  // caption area, and off the right-hand buttons in 9:16.
  const band: React.CSSProperties = portrait
    ? { position: 'absolute', left: width * 0.08, right: width * 0.17, top: height * 0.12, display: 'flex', flexDirection: 'column', alignItems: 'center' }
    : { position: 'absolute', left: 0, right: 0, top: height * 0.08, display: 'flex', flexDirection: 'column', alignItems: 'center' };
  const mid: React.CSSProperties = portrait
    ? { position: 'absolute', left: width * 0.08, right: width * 0.17, top: height * 0.2, display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 18 }
    : { position: 'absolute', left: 0, right: 0, top: height * 0.21, display: 'flex', flexDirection: 'row', justifyContent: 'center', gap: 24 };

  const fade = prog(f, SHOWCASE_FRAMES - 40, SHOWCASE_FRAMES, IN);

  return (
    <AbsoluteFill style={{ background: C.canvas }}>
      <ThreeCanvas width={width} height={height} gl={{ antialias: true, alpha: false, preserveDrawingBuffer: true }} dpr={1}>
        <World portrait={portrait} />
      </ThreeCanvas>

      <AbsoluteFill>
        <TapRing at={T.tap} x={width * 0.5} y={height * (portrait ? 0.56 : 0.6)} />
      </AbsoluteFill>

      <AbsoluteFill>
        <div style={band}><Line text="Every rupee." at={T.travel + 10} out={T.coin + 70} size={big} /></div>
        <div style={band}><Line text="Write it like a text." at={T.add} out={T.wallet - 10} size={big * 0.86} /></div>
        <div style={band}><Line text="Every account." at={T.wallet} out={T.drop - 24} size={big} /></div>
        <div style={band}><Line text="One tap hides it all." at={T.drop + 6} out={T.lock - 8} size={big * 0.86} /></div>
        <div style={band}><Line text={'Locked with AES-256.\nOn your device.'} at={T.lock + 4} out={T.desk - 16} size={big * 0.8} gold /></div>
        <div style={band}><Line text="Also on the big screen." at={T.desk + 6} out={T.tags - 4} size={big * 0.8} /></div>
        <div style={band}><Line text="Yours alone." at={T.tags} out={T.mark - 10} size={big} /></div>
        <div style={mid}>
          <Tag text="No account" at={T.tags + 20} out={T.mark - 14} size={portrait ? 40 : 30} />
          <Tag text="No bank login" at={T.tags + 20 + beat(1)} out={T.mark - 12} size={portrait ? 40 : 30} />
          <Tag text="No server" at={T.tags + 20 + beat(2)} out={T.mark - 10} size={portrait ? 40 : 30} />
        </div>
      </AbsoluteFill>

      {/* the end card, under the mark */}
      <AbsoluteFill style={{ alignItems: 'center', justifyContent: 'flex-start', paddingTop: portrait ? height * 0.6 : height * 0.7 }}>
        <Line text="KHAZANA" at={T.mark + 70} out={SHOWCASE_FRAMES + 60} size={portrait ? 64 : 52} weight={600} gold />
        <div style={{ height: portrait ? 18 : 10 }} />
        <Line text="Free. Private. Yours." at={T.end} out={SHOWCASE_FRAMES + 60} size={portrait ? 72 : 58} />
        <div style={{ height: portrait ? 10 : 6 }} />
        <Line text="khazana-app.netlify.app" at={T.end + 24} out={SHOWCASE_FRAMES + 60} size={portrait ? 34 : 26} weight={400} />
      </AbsoluteFill>

      <AbsoluteFill style={{ background: `rgba(14,14,16,${fade})` }} />

      <Audio src={staticFile(MUSIC)} volume={(x) => interpolate(x, [0, 20, SHOWCASE_FRAMES - 50, SHOWCASE_FRAMES], [0, 0.85, 0.85, 0], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' })} />
      <Sfx at={T.tap} src="sfx/tap.wav" volume={0.5} />
      <Sfx at={T.burst} src="sfx/kit/pop.wav" volume={0.35} />
      {CORRIDOR.slice(0, 4).map((_, i) => <Sfx key={i} at={T.burst + 8 + i * 9} src="sfx/swipe.wav" volume={0.12} />)}
      <Sfx at={T.coin} src="sfx/kit/counter.wav" volume={0.3} />
      <Sfx at={T.coin + 60} src="sfx/kit/pop.wav" volume={0.3} />
      <Sfx at={T.add + 50} src="sfx/kit/tick.wav" volume={0.3} />
      <Sfx at={T.drop - 96} src="sfx/riser.wav" volume={0.4} />
      <Sfx at={T.drop} src="sfx/sub.wav" volume={0.55} />
      <Sfx at={T.drop} src="sfx/tap.wav" volume={0.45} />
      <Sfx at={T.lock + 6} src="sfx/latch.wav" volume={0.5} />
      {[0, 1, 2].map((i) => <Sfx key={i} at={T.tags + 20 + beat(i)} src="sfx/kit/tick.wav" volume={0.3} />)}
      <Sfx at={T.mark + 110} src="sfx/kit/chime.wav" volume={0.35} />
      <Sfx at={T.mark + 110} src="sfx/glint.wav" volume={0.3} />
    </AbsoluteFill>
  );
};

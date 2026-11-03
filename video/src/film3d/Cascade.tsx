import React, { useMemo } from 'react';
import { ThreeCanvas } from '@remotion/three';
import { AbsoluteFill, Audio, Sequence, interpolate, staticFile, useCurrentFrame, useVideoConfig } from 'remotion';
import * as THREE from 'three';
import '../fonts';
import { FONT } from '../theme';
import { IN, IN_OUT, MUSIC, MUSIC_FROM, OUT, bar, beat, ease, prog } from '../film/time';
import { Camera, CardSpec, Studio, useImage } from './parts';
import { AURORA_VERT, CARD_FRAG, CARD_VERT, SILK_FRAG } from './shaders';

/*
 * The cascade look: the app's real cards as thick glossy slabs, fanned in
 * space over bright silk, everything sharp. No phone, no blur: the interface
 * is the hero.
 */

const C = (name: string, px: [number, number]): CardSpec => ({ src: `cards-light/${name}.png`, px });
const CARDS = {
  category: C('category', [1098, 1398]),
  wallet: C('wallet', [1098, 870]),
  goalsaved: C('goalsaved', [1098, 975]),
  budgets: C('budgets', [1098, 1398]),
  income: C('income', [1098, 975]),
  week: C('week', [1098, 975]),
  inout: C('inout', [1098, 1383]),
  balance: C('balance', [1098, 870]),
};

/* ------------------------------------------------------------- background */

const Silk: React.FC<{ glow?: number }> = ({ glow = 1 }) => {
  const frame = useCurrentFrame();
  const { width, height, fps } = useVideoConfig();
  const mat = useMemo(
    () =>
      new THREE.ShaderMaterial({
        vertexShader: AURORA_VERT,
        fragmentShader: SILK_FRAG,
        depthWrite: false,
        depthTest: false,
        uniforms: { uTime: { value: 0 }, uRes: { value: new THREE.Vector2(width, height) }, uGlow: { value: 1 } },
      }),
    [width, height],
  );
  mat.uniforms.uTime.value = frame / fps;
  mat.uniforms.uGlow.value = glow;
  return (
    <mesh renderOrder={-10} frustumCulled={false} material={mat}>
      <planeGeometry args={[2, 2]} />
    </mesh>
  );
};

/* ------------------------------------------------------------------- slabs */

const roundedRect = (w: number, h: number, r: number) => {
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

// One soft shadow texture, shared by every slab.
let shadowTex: THREE.Texture | null = null;
const getShadow = () => {
  if (shadowTex) return shadowTex;
  const c = document.createElement('canvas');
  c.width = c.height = 256;
  const g = c.getContext('2d')!;
  const grad = g.createRadialGradient(128, 128, 10, 128, 128, 128);
  grad.addColorStop(0, 'rgba(6,48,36,0.55)');
  grad.addColorStop(0.55, 'rgba(6,48,36,0.22)');
  grad.addColorStop(1, 'rgba(6,48,36,0)');
  g.fillStyle = grad;
  g.fillRect(0, 0, 256, 256);
  shadowTex = new THREE.CanvasTexture(c);
  return shadowTex;
};

const DEPTH = 0.07;

/**
 * A card with real thickness: a bevelled glossy body, the app's card on the
 * front face, and a soft shadow behind it. Always sharp.
 */
const Slab: React.FC<{
  spec: CardSpec;
  width: number;
  position: [number, number, number];
  rotation: [number, number, number];
  opacity?: number;
}> = ({ spec, width, position, rotation, opacity = 1 }) => {
  const tex = useImage(spec.src);
  const h = (width * spec.px[1]) / spec.px[0];
  const r = (width * 72) / spec.px[0]; // the app's 24px radius at 3x
  const body = useMemo(() => {
    const b = 0.018;
    const g = new THREE.ExtrudeGeometry(roundedRect(width - b * 2, h - b * 2, Math.max(0.01, r - b)), {
      depth: DEPTH - b * 2,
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
          uCrop: { value: new THREE.Vector4(0, 0, 1, 1) },
          uRadius: { value: r },
          uOpacity: { value: 1 },
          uBlur: { value: 0 },
          uRim: { value: 0 },
          uLift: { value: 1 },
        },
      }),
    [width, h, r],
  );
  face.uniforms.map.value = tex;
  face.uniforms.uOpacity.value = opacity;
  if (!tex) return null;
  return (
    <group position={position} rotation={rotation}>
      <mesh position={[0.07, -0.12, -0.22]} renderOrder={-1}>
        <planeGeometry args={[width * 1.35, h * 1.35]} />
        <meshBasicMaterial map={getShadow()} transparent opacity={0.55 * opacity} depthWrite={false} />
      </mesh>
      <mesh geometry={body}>
        <meshPhysicalMaterial color="#f4fbf8" roughness={0.18} metalness={0} clearcoat={1} clearcoatRoughness={0.08} transparent opacity={opacity} sheen={0.4} sheenColor="#bff0dd" />
      </mesh>
      <mesh position={[0, 0, DEPTH / 2 + 0.002]} material={face}>
        <planeGeometry args={[width, h]} />
      </mesh>
    </group>
  );
};

/** A clear glass bead, like the reference's sphere. */
const Bead: React.FC<{ position: [number, number, number]; size: number; tint?: string }> = ({ position, size, tint = '#ffffff' }) => (
  <mesh position={position}>
    <sphereGeometry args={[size, 64, 64]} />
    <meshPhysicalMaterial color={tint} transmission={1} thickness={size * 1.6} ior={1.45} roughness={0.04} iridescence={0.7} iridescenceIOR={1.3} clearcoat={1} />
  </mesh>
);

/* -------------------------------------------------------------------- type */

/** A word that settles out of a soft blur. Padding keeps descenders (g, y) inside the gradient box. */
const Word: React.FC<{ text: string; at: number; out: number; size: number }> = ({ text, at, out, size }) => {
  const f = useCurrentFrame();
  const p = prog(f, at, at + 30);
  const o = prog(f, out, out + 14, IN);
  return (
    <div
      style={{
        fontFamily: FONT,
        fontWeight: 600,
        fontSize: size,
        lineHeight: 1.2,
        padding: '0.08em 0.06em 0.18em',
        letterSpacing: `${-0.035 + (1 - p) * 0.12}em`,
        backgroundImage: 'linear-gradient(100deg, #06281F 0%, #0B4A38 55%, #157257 100%)',
        WebkitBackgroundClip: 'text',
        backgroundClip: 'text',
        color: 'transparent',
        opacity: p * (1 - o),
        filter: `blur(${(1 - p) * 12 + o * 8}px)`,
        transform: `translateY(${(1 - p) * 24 - o * 16}px)`,
        whiteSpace: 'nowrap',
      }}
    >
      {text}
    </div>
  );
};

/* ------------------------------------------------------------------- scene */

const DROP = bar(2);
const ORDER: (keyof typeof CARDS)[] = ['category', 'wallet', 'goalsaved', 'budgets', 'inout', 'balance'];

const World: React.FC<{ portrait: boolean }> = ({ portrait }) => {
  const f = useCurrentFrame();
  const n = ORDER.length;

  // The fan: front card low-left, each one further back, up and to the right.
  const slot = (i: number): { p: [number, number, number]; r: [number, number, number] } => ({
    p: portrait ? [-0.42 + i * 0.27, -2.15 + i * 0.74, -i * 0.5] : [-1.9 + i * 0.68, -1.05 + i * 0.36, -i * 0.5],
    r: [-0.18, -0.62 + i * 0.03, 0.06],
  });

  // After the cards land the whole fan turns slowly, so we see its depth.
  const turn = ease(f, [DROP + beat(10), bar(7) + 60], [0, 0.32], IN_OUT);
  const lift = ease(f, [DROP + beat(10), bar(7) + 60], [0, portrait ? 0.15 : 0.2], IN_OUT);

  const camZ = portrait ? 9.4 : 6.8;
  const cam: [number, number, number] = [ease(f, [0, bar(7)], [0.35, -0.25], IN_OUT), ease(f, [0, bar(7)], [-0.2, 0.25], IN_OUT) + lift * 0.6, camZ];

  return (
    <>
      <Camera pos={cam} look={[0.1, lift * 0.6, -1.4]} fov={30} />
      <Studio />
      <Silk glow={ease(f, [0, DROP], [0.4, 1])} />
      <Bead position={[portrait ? 1.05 : 2.3, portrait ? 1.2 : 1.1, 0.9 + Math.sin(f / 80) * 0.08]} size={0.13} tint="#e9fff6" />
      <Bead position={[portrait ? -0.9 : -2.4, portrait ? -2.6 : -1.5, 0.4]} size={0.12} tint="#f6e7c4" />

      <group rotation={[0, turn, 0]}>
        {ORDER.map((k, i) => {
          // Back cards land first so each new one arrives in front, one every half beat.
          const order = n - 1 - i;
          const start = DROP + Math.round(order * beat(0.5));
          const t = prog(f, start, start + 52, OUT);
          if (t <= 0) return null;
          const s = slot(i);
          const float = Math.sin(f / 60 + i * 0.9) * 0.025;
          const p: [number, number, number] = [s.p[0] + (1 - t) * 2.6, s.p[1] - (1 - t) * 2.2 + float, s.p[2] + (1 - t) * 1.2];
          const r: [number, number, number] = [s.r[0] - (1 - t) * 0.5, s.r[1] - (1 - t) * 0.9, s.r[2] + (1 - t) * 0.35];
          return <Slab key={k} spec={CARDS[k]} width={1.5} position={p} rotation={r} opacity={prog(f, start, start + 10)} />;
        })}
      </group>
    </>
  );
};

export const CASCADE_FRAMES = bar(7) + 60;

export const Cascade: React.FC = () => {
  const { width, height } = useVideoConfig();
  const f = useCurrentFrame();
  const portrait = height > width;
  const size = portrait ? 118 : 132;
  const top = portrait ? height * 0.06 : height * 0.1;
  return (
    <AbsoluteFill style={{ background: '#9fdcc6' }}>
      <ThreeCanvas width={width} height={height} gl={{ antialias: true, preserveDrawingBuffer: true }} dpr={1}>
        <World portrait={portrait} />
      </ThreeCanvas>
      <AbsoluteFill style={{ alignItems: 'center', justifyContent: 'center' }}>
        <div style={{ position: 'absolute' }}><Word text="Every rupee." at={24} out={100} size={size} /></div>
        <div style={{ position: 'absolute' }}><Word text="Every account." at={112} out={178} size={size} /></div>
        <div style={{ position: 'absolute' }}><Word text="Every goal." at={190} out={DROP - 16} size={size} /></div>
      </AbsoluteFill>
      <AbsoluteFill style={{ alignItems: portrait ? 'center' : 'flex-start', paddingLeft: portrait ? 0 : width * 0.07, paddingTop: top }}>
        <Word text="All of it." at={bar(5)} out={CASCADE_FRAMES} size={size} />
        <div style={{ marginTop: -size * 0.15 }}>
          <Word text="In one place." at={bar(5) + 26} out={CASCADE_FRAMES} size={size * 0.5} />
        </div>
      </AbsoluteFill>
      <AbsoluteFill style={{ background: `rgba(159,220,198,${prog(f, CASCADE_FRAMES - 30, CASCADE_FRAMES, IN)})` }} />
      <Audio src={staticFile(MUSIC)} startFrom={MUSIC_FROM} volume={(x) => interpolate(x, [0, 12, CASCADE_FRAMES - 40, CASCADE_FRAMES], [0, 0.9, 0.9, 0], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' })} />
      <Sequence from={DROP - 96} layout="none"><Audio src={staticFile('sfx/riser.wav')} volume={0.4} /></Sequence>
      <Sequence from={DROP} layout="none"><Audio src={staticFile('sfx/sub.wav')} volume={0.5} /></Sequence>
      {ORDER.map((_, i) => (
        <Sequence key={i} from={DROP + Math.round(i * beat(0.5))} layout="none"><Audio src={staticFile('sfx/swipe.wav')} volume={0.18} /></Sequence>
      ))}
    </AbsoluteFill>
  );
};

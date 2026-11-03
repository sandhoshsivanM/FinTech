import React from 'react';
import { ThreeCanvas } from '@remotion/three';
import { AbsoluteFill, Audio, Sequence, interpolate, staticFile, useCurrentFrame, useVideoConfig } from 'remotion';
import '../fonts';
import { FONT } from '../theme';
import { IN, IN_OUT, MUSIC, MUSIC_FROM, OUT, bar, ease, prog } from '../film/time';
import { Aurora, Camera, Card, CardSpec, Glints, Phone3D, Screen, Studio } from './parts';

/* ------------------------------------------------------------------- cards */

const CARDS: Record<string, CardSpec> = {
  income: { src: 'cards/income.png', px: [1098, 975] },
  goalsaved: { src: 'cards/goalsaved.png', px: [1098, 975] },
  week: { src: 'cards/week.png', px: [1098, 975] },
  inout: { src: 'cards/inout.png', px: [1098, 1383] },
  cashflow: { src: 'cards/cashflow.png', px: [2241, 1383] },
  category: { src: 'cards/category.png', px: [1098, 1398] },
  goals: { src: 'cards/goals.png', px: [1098, 1398] },
  budgets: { src: 'cards/budgets.png', px: [1098, 1398] },
  daily: { src: 'cards/daily.png', px: [3384, 1179] },
  wallet: { src: 'cards/wallet.png', px: [1098, 870] },
  balance: { src: 'cards/balance.png', px: [1098, 870] },
  score: { src: 'cards/score.png', px: [3384, 669], crop: [0, 0, 0.2, 1] },
};

// Where each card settles in the constellation, and how wide it is.
const SLOTS: { k: keyof typeof CARDS; w: number; p: [number, number, number] }[] = [
  { k: 'category', w: 1.15, p: [1.05, -0.15, -0.9] },
  { k: 'goalsaved', w: 1.25, p: [-1.55, 0.75, -0.4] },
  { k: 'wallet', w: 1.1, p: [2.35, 1.05, -1.6] },
  { k: 'income', w: 1.1, p: [-2.6, -0.85, -1.4] },
  { k: 'cashflow', w: 1.9, p: [-0.55, 1.75, -2.6] },
  { k: 'inout', w: 1.05, p: [2.75, -1.05, -0.6] },
  { k: 'week', w: 1.1, p: [-1.1, -1.55, -2.2] },
  { k: 'score', w: 0.85, p: [1.95, 1.55, -0.7] },
  { k: 'budgets', w: 1.05, p: [3.6, 0.15, -3.2] },
  { k: 'goals', w: 1.05, p: [-3.5, 0.4, -3.0] },
  { k: 'daily', w: 2.4, p: [0.6, -2.15, -3.4] },
  { k: 'balance', w: 1.1, p: [-2.95, 1.75, -1.9] },
];

/* -------------------------------------------------------------------- type */

/** A word that condenses out of light: blur and wide tracking settle, a soft glow behind. */
const Word: React.FC<{ text: string; at: number; out: number; size: number; gold?: boolean }> = ({ text, at, out, size, gold }) => {
  const f = useCurrentFrame();
  const p = prog(f, at, at + 34);
  const o = prog(f, out, out + 16, IN);
  return (
    <div
      style={{
        fontFamily: FONT,
        fontWeight: 600,
        fontSize: size,
        letterSpacing: `${-0.04 + (1 - p) * 0.18}em`,
        lineHeight: 1,
        backgroundImage: gold
          ? 'linear-gradient(100deg, #FFF6E0 10%, #EBCB7C 55%, #CFA552 95%)'
          : 'linear-gradient(100deg, #FFFFFF 20%, #DCE8E2 70%, #B9CFC5 100%)',
        WebkitBackgroundClip: 'text',
        backgroundClip: 'text',
        color: 'transparent',
        opacity: p * (1 - o),
        filter: `blur(${(1 - p) * 18 + o * 10}px)`,
        transform: `scale(${0.96 + p * 0.04 + o * 0.03})`,
        textShadow: 'none',
      }}
    >
      {text}
    </div>
  );
};

/* ------------------------------------------------------------------- scene */

const DROP = bar(2);

const World: React.FC = () => {
  const f = useCurrentFrame();

  // Light: a point that breathes open during the quiet intro, then pulls behind the phone.
  const light = ease(f, [0, DROP - 10], [0.04, 0.55], IN_OUT);
  const pull = prog(f, DROP - 8, DROP + 30);
  const intensity = ease(f, [0, 60], [0, 1]) * (1 - pull * 0.35);
  const radius = light * (1 - pull * 0.45) + ease(f, [DROP + 30, bar(6)], [0, 0.35], IN_OUT);

  // Phone: flies in from depth on the drop, spinning to rest; later recedes behind the cards.
  const arrive = prog(f, DROP, DROP + 70);
  const recede = prog(f, bar(4), bar(5) + 40, IN_OUT);
  const phonePos: [number, number, number] = [0, ease(f, [DROP, DROP + 70], [-0.4, 0]), -9 + arrive * 9 - recede * 4.2];
  const phoneRot: [number, number, number] = [
    0.12 * (1 - arrive) + Math.sin(f / 90) * 0.03,
    (1 - arrive) * Math.PI * 1.5 - 0.22 + ease(f, [DROP + 70, bar(5)], [0, 0.5], IN_OUT),
    (1 - arrive) * -0.3,
  ];

  // Camera: one continuous move. Holds, drifts round the phone, then dollies into the cards.
  const k = [DROP, DROP + 90, bar(4), bar(6) + 30];
  const cx = interpolate(f, k, [0, 0.9, -0.5, 0.35], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp', easing: IN_OUT });
  const cy = interpolate(f, k, [0, 0.15, 0.25, 0.05], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp', easing: IN_OUT });
  const cz = interpolate(f, k, [4.6, 3.9, 4.8, 2.5], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp', easing: IN_OUT });
  const lookZ = ease(f, [bar(4), bar(6)], [0, -1.2], IN_OUT);
  const focus = interpolate(f, [DROP, bar(4), bar(5) + 60, bar(6) + 30], [4.6, 4.8, 3.9, 3.4], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' });

  return (
    <>
      <Camera pos={[cx, cy, cz]} look={[cx * 0.35, 0, lookZ]} fov={32} roll={Math.sin(f / 120) * 0.012} />
      <Studio />
      <Aurora intensity={intensity} radius={radius} gold={1 - pull * 0.5} center={[0.5, 0.5]} />
      <Glints opacity={ease(f, [20, 120], [0, 0.9]) * (1 - pull * 0.4)} />

      {f >= DROP - 1 && (
        <Phone3D
          position={phonePos}
          rotation={phoneRot}
          screen={
            <Sequence from={DROP - 60} layout="none">
              <Screen src="phone-board" from={180} rate={0.9} />
            </Sequence>
          }
        />
      )}

      {SLOTS.map((s, i) => {
        const start = bar(3) + 20 + i * 6;
        const t = prog(f, start, start + 64, OUT);
        if (t <= 0) return null;
        // Born on the phone's screen, flung to its slot.
        const from: [number, number, number] = [phonePos[0], phonePos[1], phonePos[2] + 0.06];
        const drift = Math.sin(f / 70 + i) * 0.04;
        const pos: [number, number, number] = [
          from[0] + (s.p[0] - from[0]) * t,
          from[1] + (s.p[1] - from[1]) * t + drift,
          from[2] + (s.p[2] - from[2]) * t,
        ];
        const rot: [number, number, number] = [(1 - t) * 0.6 - s.p[1] * 0.05, -s.p[0] * 0.09 + (1 - t) * 0.8, (1 - t) * (i % 2 ? 0.3 : -0.3)];
        return <Card key={s.k} spec={CARDS[s.k]} width={s.w * (0.25 + t * 0.75)} position={pos} rotation={rot} opacity={prog(f, start, start + 14)} focus={focus} dof={1.1} />;
      })}
    </>
  );
};

export const PROOF_FRAMES = bar(7) + 60;

export const Proof: React.FC = () => {
  const { width, height } = useVideoConfig();
  const f = useCurrentFrame();
  const size = width > height ? 150 : 130;
  return (
    <AbsoluteFill style={{ background: '#040405' }}>
      <ThreeCanvas width={width} height={height} gl={{ antialias: true, alpha: false, preserveDrawingBuffer: true }} dpr={1}>
        <World />
      </ThreeCanvas>
      <AbsoluteFill style={{ alignItems: 'center', justifyContent: 'center' }}>
        <div style={{ position: 'absolute' }}><Word text="Every rupee." at={24} out={100} size={size} /></div>
        <div style={{ position: 'absolute' }}><Word text="Every account." at={112} out={178} size={size} /></div>
        <div style={{ position: 'absolute' }}><Word text="Every goal." at={190} out={DROP - 16} size={size} /></div>
        <div style={{ position: 'absolute', left: width * 0.07, top: height * 0.56 }}><Word text="All of it." at={bar(5) + 20} out={bar(7)} size={size * 0.8} gold /></div>
      </AbsoluteFill>
      <AbsoluteFill style={{ background: `rgba(4,4,5,${prog(f, PROOF_FRAMES - 30, PROOF_FRAMES, IN)})` }} />
      <Audio src={staticFile(MUSIC)} startFrom={MUSIC_FROM} volume={(x) => interpolate(x, [0, 12, PROOF_FRAMES - 40, PROOF_FRAMES], [0, 0.9, 0.9, 0], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' })} />
      <Sequence from={DROP - 96} layout="none"><Audio src={staticFile('sfx/riser.wav')} volume={0.45} /></Sequence>
      <Sequence from={DROP} layout="none"><Audio src={staticFile('sfx/sub.wav')} volume={0.6} /></Sequence>
      <Sequence from={bar(3) + 20} layout="none"><Audio src={staticFile('sfx/swipe.wav')} volume={0.4} /></Sequence>
    </AbsoluteFill>
  );
};

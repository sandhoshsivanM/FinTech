import React from 'react';
import { AbsoluteFill, OffthreadVideo, staticFile, useCurrentFrame, useVideoConfig } from 'remotion';
import { C, FONT } from '../theme';
import { Clip, FloorShadow, Phone, PHONE_ASPECT, Stage, Window } from './Device';
import { Headline, Kicker, Run, Sub } from './Type';
import { IN, IN_OUT, OUT, beat, ease, prog } from './time';

/** Every scene is laid out for 1920x1080 or 1080x1920 and scaled on render. */
const usePortrait = () => {
  const { width, height } = useVideoConfig();
  return height > width;
};

/** Frames from the end of the scene where text starts to leave. */
const exitAt = (d: number) => d - 18;

/* ===================================================================== hook */

export const Hook: React.FC<{ d: number }> = ({ d }) => {
  const f = useCurrentFrame();
  const portrait = usePortrait();
  const size = portrait ? 96 : 112;
  const second = Math.round(d / 2); // the answer arrives on the second bar
  const dim = prog(f, second - 6, second + 14, IN_OUT);
  return (
    <Stage>
      <AbsoluteFill style={{ alignItems: 'center', justifyContent: 'center', padding: portrait ? '0 90px' : '0 240px' }}>
        <div style={{ opacity: 1 - dim * 0.72, transform: `translateY(${-dim * size * 0.55}px) scale(${1 - dim * 0.06})` }}>
          <Headline align="center" size={size} at={6} stagger={4} lines={portrait ? [[['Most finance apps', 'ink']], [['want your', 'ink']], [['bank login.', 'ink']]] : [[['Most finance apps want', 'ink']], [['your bank login.', 'ink']]]} />
        </div>
        <div style={{ position: 'absolute', top: '50%', marginTop: portrait ? size * 2.1 : size * 1.25 }}>
          <Headline align="center" size={size} at={second} stagger={5} out={exitAt(d)} lines={[[['This one never asks.', 'ink']]]} />
        </div>
      </AbsoluteFill>
    </Stage>
  );
};

/* =================================================================== reveal */

/** The Khazana mark, assembled piece by piece: slab, wedges, then the keyhole. */
const Mark: React.FC<{ size: number; at?: number }> = ({ size, at = 0 }) => {
  const f = useCurrentFrame() - at;
  const slab = prog(f, 0, 30);
  const w = [0, 1, 2].map((i) => prog(f, 8 + i * 6, 40 + i * 6));
  const key = prog(f, 26, 50);
  const sheen = ease(f, [34, 80], [-40, 140], IN_OUT);
  return (
    <svg viewBox="-65 -5 900 900" width={size} height={size} style={{ overflow: 'visible' }}>
      <defs>
        <linearGradient id="fg" gradientUnits="userSpaceOnUse" x1="0" y1="45" x2="0" y2="835">
          <stop offset="0" stopColor="#2E7A5E" />
          <stop offset="1" stopColor="#1F5C46" />
        </linearGradient>
        <linearGradient id="fau" gradientUnits="userSpaceOnUse" x1="160" y1="45" x2="690" y2="560">
          <stop offset="0" stopColor="#EBCB7C" />
          <stop offset="1" stopColor="#CFA552" />
        </linearGradient>
        <linearGradient id="sheen" x1="0" x2="1" y1="0" y2="0">
          <stop offset={`${sheen - 20}%`} stopColor="#fff" stopOpacity="0" />
          <stop offset={`${sheen}%`} stopColor="#fff" stopOpacity="0.55" />
          <stop offset={`${sheen + 20}%`} stopColor="#fff" stopOpacity="0" />
        </linearGradient>
        <mask id="markMask">
          <path d="M352 66 V814 L78 664 V234 Z" fill="#fff" stroke="#fff" strokeWidth="52" strokeLinejoin="round" />
          <path d="M456 54 V380 L680 194 Z M500 442 L716 270 V626 Z M456 512 V826 L680 692 Z" fill="#fff" stroke="#fff" strokeWidth="18" strokeLinejoin="round" />
        </mask>
      </defs>
      <g style={{ opacity: slab, transform: `translateX(${(1 - slab) * -120}px)` }}>
        <path d="M352 66 V814 L78 664 V234 Z" fill="url(#fg)" stroke="url(#fg)" strokeWidth="52" strokeLinejoin="round" />
      </g>
      <g strokeLinejoin="round" strokeWidth="18">
        {[
          ['M456 54 V380 L680 194 Z', 'url(#fau)'],
          ['M500 442 L716 270 V626 Z', 'url(#fg)'],
          ['M456 512 V826 L680 692 Z', 'url(#fg)'],
        ].map(([dPath, fill], i) => (
          <path
            key={i}
            d={dPath}
            fill={fill}
            stroke={fill}
            style={{ opacity: w[i], transformOrigin: '456px 440px', transform: `translateX(${(1 - w[i]) * 90}px) scaleX(${0.4 + w[i] * 0.6})` }}
          />
        ))}
      </g>
      <g fill="url(#fau)" style={{ opacity: key, transformOrigin: '228px 470px', transform: `scale(${0.6 + key * 0.4})` }}>
        <circle cx="228" cy="386" r="68" />
        <path d="M204 420 H252 L276 548 Q277 557 268 557 H188 Q179 557 180 548 Z" />
      </g>
      <rect x="-65" y="-5" width="900" height="900" fill="url(#sheen)" mask="url(#markMask)" />
    </svg>
  );
};

const Wordmark: React.FC<{ size: number; at: number }> = ({ size, at }) => {
  const f = useCurrentFrame();
  const p = prog(f, at, at + 50);
  return (
    <div
      style={{
        fontFamily: FONT,
        fontWeight: 600,
        fontSize: size,
        color: C.ink,
        letterSpacing: `${0.62 - p * 0.3}em`,
        marginRight: `-${0.62 - p * 0.3}em`,
        opacity: p,
        filter: `blur(${(1 - p) * 10}px)`,
      }}
    >
      KHAZANA
    </div>
  );
};

export const Reveal: React.FC<{ d: number }> = ({ d }) => {
  const f = useCurrentFrame();
  const portrait = usePortrait();
  const mark = portrait ? 300 : 260;
  const out = prog(f, exitAt(d), d, IN);
  const tagline = d > 200 ? beat(4) : beat(2);
  return (
    <Stage>
      <AbsoluteFill style={{ alignItems: 'center', justifyContent: 'center', gap: 44, opacity: 1 - out, transform: `scale(${1 + out * 0.04})` }}>
        <div style={{ transform: `scale(${ease(f, [0, d], [0.94, 1.02], IN_OUT)})` }}>
          <Mark size={mark} />
        </div>
        <Wordmark size={portrait ? 64 : 58} at={18} />
        <div style={{ display: 'flex', alignItems: 'center', gap: 22, opacity: prog(f, tagline, tagline + 30) }}>
          <span style={{ width: ease(f, [tagline, tagline + 40], [0, 70]), height: 1.5, background: 'rgba(213,169,78,0.6)' }} />
          <span style={{ fontFamily: FONT, fontWeight: 500, fontSize: portrait ? 40 : 34, color: C.gold, letterSpacing: '-0.01em' }}>Your wealth. Your vault.</span>
          <span style={{ width: ease(f, [tagline, tagline + 40], [0, 70]), height: 1.5, background: 'rgba(213,169,78,0.6)' }} />
        </div>
      </AbsoluteFill>
    </Stage>
  );
};

/* ===================================================================== free */

export const Free: React.FC<{ d: number }> = ({ d }) => {
  const f = useCurrentFrame();
  const portrait = usePortrait();
  const chips = ['No Pro tier', 'No ads', 'No account'];
  const out = exitAt(d);
  return (
    <Stage>
      <AbsoluteFill style={{ alignItems: 'center', justifyContent: 'center', gap: 34 }}>
        <Headline align="center" size={portrait ? 230 : 250} weight={600} at={2} out={out} lines={[[['Free.', 'ink']]]} />
        <Sub align="center" size={portrait ? 46 : 44} at={beat(1)} out={out} text="Every feature. For everyone." />
        <div style={{ display: 'flex', gap: 16, marginTop: 10 }}>
          {chips.map((c, i) => {
            const p = prog(f, beat(2) + i * 5, beat(2) + i * 5 + 24);
            const lift = prog(f, out, out + 14, IN);
            return (
              <span
                key={c}
                style={{
                  fontFamily: FONT,
                  fontSize: portrait ? 30 : 26,
                  fontWeight: 500,
                  color: C.ink,
                  padding: '12px 26px',
                  borderRadius: 999,
                  border: '1.5px solid rgba(255,255,255,0.14)',
                  background: 'rgba(255,255,255,0.04)',
                  opacity: p * (1 - lift),
                  transform: `translateY(${(1 - p) * 20}px)`,
                }}
              >
                {c}
              </span>
            );
          })}
        </div>
      </AbsoluteFill>
    </Stage>
  );
};

/* ============================================================ phone scenes */

export type Camera = {
  /** rotateY at start and end of the scene, degrees */
  ry?: [number, number];
  rx?: [number, number];
  /** scale at start and end */
  s?: [number, number];
  /** vertical offset as a fraction of phone height, start and end */
  y?: [number, number];
};

export type Copy = { kicker?: string; lines: Run[][]; sub?: string; subAt?: number };

/** Text column + phone, the film's main shot. Copy can change mid-scene. */
export const PhoneScene: React.FC<{
  d: number;
  copy: Copy | { at: number; copy: Copy }[];
  clips: Clip[];
  cam?: Camera;
  size?: number;
  /** fade the bottom of the frame to black, to end the shot on a clean edge */
  fadeBottom?: boolean;
}> = ({ d, copy, clips, cam = {}, size = 1, fadeBottom = false }) => {
  const f = useCurrentFrame();
  const portrait = usePortrait();
  const { ry = [-14, -6], rx = [4, 2], s = [0.97, 1.03], y = [0, 0] } = cam;
  const enter = prog(f, 0, 40);
  const h = (portrait ? 1180 : 930) * size;
  const t = ease(f, [0, d], [0, 1], IN_OUT);
  const lerp = ([a, b]: [number, number]) => a + (b - a) * t;
  const phone = (
    <div style={{ perspective: 2400, display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
      <div
        style={{
          transform: [
            `translateY(${(1 - enter) * 90 + lerp(y) * h}px)`,
            `rotateY(${lerp(ry) * (portrait ? 0.5 : 1)}deg)`,
            `rotateX(${lerp(rx)}deg)`,
            `scale(${lerp(s)})`,
          ].join(' '),
          opacity: enter,
        }}
      >
        <Phone height={h} clips={clips} />
      </div>
      <div style={{ marginTop: -h * 0.03, opacity: enter * 0.8 }}>
        <FloorShadow width={h * PHONE_ASPECT * 1.3} />
      </div>
    </div>
  );
  const blocks = Array.isArray(copy) ? copy : [{ at: 0, copy }];
  const text = (
    <div style={{ position: 'relative', width: portrait ? 900 : 700, height: portrait ? 420 : 520 }}>
      {blocks.map((b, i) => {
        const end = blocks[i + 1]?.at ?? d;
        if (f < b.at - 1 || f > end) return null;
        const out = end - 16;
        return (
          <div key={i} style={{ position: 'absolute', inset: 0, display: 'flex', flexDirection: 'column', justifyContent: 'center', gap: portrait ? 26 : 30, alignItems: portrait ? 'center' : 'flex-start' }}>
            {b.copy.kicker && <Kicker text={b.copy.kicker} size={portrait ? 28 : 24} at={b.at + 4} out={out} />}
            <Headline size={portrait ? 92 : 84} at={b.at + 8} out={out} align={portrait ? 'center' : 'left'} lines={b.copy.lines} />
            {b.copy.sub && <Sub size={portrait ? 38 : 32} at={b.at + (b.copy.subAt ?? 24)} out={out} align={portrait ? 'center' : 'left'} width={portrait ? 860 : 700} text={b.copy.sub} />}
          </div>
        );
      })}
    </div>
  );
  return (
    <Stage>
      {portrait ? (
        <AbsoluteFill style={{ alignItems: 'center', paddingTop: 120, gap: 20 }}>
          {text}
          {phone}
        </AbsoluteFill>
      ) : (
        <AbsoluteFill style={{ flexDirection: 'row', alignItems: 'center', justifyContent: 'center', gap: 150, paddingTop: 30 }}>
          {text}
          {phone}
        </AbsoluteFill>
      )}
      {fadeBottom && <AbsoluteFill style={{ background: 'linear-gradient(to top, #09090B 0%, #09090B 14%, rgba(9,9,11,0) 40%)' }} />}
    </Stage>
  );
};

/** Two phones side by side, the second arriving a beat later. */
export const PairScene: React.FC<{ d: number; copy: Copy; left: Clip[]; right: Clip[] }> = ({ d, copy, left, right }) => {
  const f = useCurrentFrame();
  const portrait = usePortrait();
  const h = portrait ? 980 : 860;
  const t = ease(f, [0, d], [0, 1], IN_OUT);
  const a = prog(f, 0, 40);
  const b = prog(f, beat(1), beat(1) + 40);
  const out = exitAt(d);
  const phone = (clips: Clip[], p: number, ry: number, dy: number) => (
    <div style={{ perspective: 2400 }}>
      <div style={{ opacity: p, transform: `translateY(${(1 - p) * 90 + dy}px) rotateY(${ry}deg) scale(${0.98 + t * 0.04})` }}>
        <Phone height={h} clips={clips} />
      </div>
    </div>
  );
  return (
    <Stage>
      <AbsoluteFill style={{ flexDirection: portrait ? 'column' : 'row', alignItems: 'center', justifyContent: 'center', gap: portrait ? 60 : 110, paddingTop: portrait ? 120 : 0 }}>
        <div style={{ display: 'flex', flexDirection: 'column', gap: 28, width: portrait ? 900 : 620, alignItems: portrait ? 'center' : 'flex-start' }}>
          {copy.kicker && <Kicker text={copy.kicker} size={portrait ? 28 : 24} at={4} out={out} />}
          <Headline size={portrait ? 92 : 84} at={8} out={out} align={portrait ? 'center' : 'left'} lines={copy.lines} />
          {copy.sub && <Sub size={portrait ? 38 : 32} at={30} out={out} align={portrait ? 'center' : 'left'} width={portrait ? 860 : 600} text={copy.sub} />}
        </div>
        <div style={{ display: 'flex', gap: portrait ? 30 : 46, transform: portrait ? 'scale(0.86)' : undefined }}>
          {phone(left, a, 10 - t * 6, 0)}
          {phone(right, b, -10 + t * 6, 50)}
        </div>
      </AbsoluteFill>
    </Stage>
  );
};

/** The desktop app in a window, tipped back slightly, text above. */
export const WindowScene: React.FC<{ d: number; copy: Copy; clips: Clip[] }> = ({ d, copy, clips }) => {
  const f = useCurrentFrame();
  const enter = prog(f, 0, 44);
  const t = ease(f, [0, d], [0, 1], IN_OUT);
  const out = exitAt(d);
  return (
    <Stage>
      <AbsoluteFill style={{ alignItems: 'center', paddingTop: 92, gap: 54 }}>
        <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', gap: 20 }}>
          {copy.kicker && <Kicker text={copy.kicker} size={24} at={4} out={out} />}
          <Headline size={76} at={8} out={out} align="center" lines={copy.lines} />
          {copy.sub && <Sub size={30} at={28} out={out} align="center" width={1100} text={copy.sub} />}
        </div>
        <div style={{ perspective: 2600 }}>
          <div style={{ opacity: enter, transformOrigin: '50% 0%', transform: `translateY(${(1 - enter) * 120}px) rotateX(${14 - t * 8}deg) scale(${0.98 + t * 0.03})` }}>
            <Window width={1420} clips={clips} />
          </div>
        </div>
      </AbsoluteFill>
    </Stage>
  );
};

/* =============================================================== everything */

const MONTAGE = 16; // screens in phone-montage, 60 frames each

/** A wall of every other screen; the camera pulls back from one of them. */
export const Everything: React.FC<{ d: number }> = ({ d }) => {
  const f = useCurrentFrame();
  const { width, height } = useVideoConfig();
  const cols = 7;
  const rows = 3;
  const tileH = 620;
  const tileW = tileH * (390 / 844);
  const gap = 34;
  const pull = ease(f, [0, beat(5)], [2.9, 1], IN_OUT);
  const out = exitAt(d);
  const words = ['Goals', 'Budgets', 'Calendar', 'Holdings', 'Tax', 'Reports', 'Forecasts', 'Insurance', 'Loans', 'Reconcile', 'Alerts'];
  const wordAt = beat(4);
  const step = Math.max(1, Math.floor((out - wordAt) / words.length));
  const wi = Math.min(words.length - 1, Math.max(0, Math.floor((f - wordAt) / step)));
  const scrim = prog(f, beat(3), beat(5));
  return (
    <Stage>
      <AbsoluteFill style={{ alignItems: 'center', justifyContent: 'center', overflow: 'hidden' }}>
        <div style={{ display: 'flex', gap, transform: `scale(${pull})` }}>
          {Array.from({ length: cols }, (_, c) => (
            <div key={c} style={{ display: 'flex', flexDirection: 'column', gap, transform: `translateY(${(c % 2 ? 1 : -1) * (40 - f * 0.25)}px)` }}>
              {Array.from({ length: rows }, (_, r) => {
                const i = (c * rows + r * 5 + 3) % MONTAGE;
                return (
                  <div key={r} style={{ width: tileW, height: tileH, borderRadius: 34, overflow: 'hidden', background: '#0E0E10', boxShadow: '0 0 0 1.5px rgba(255,255,255,0.08), 0 30px 60px rgba(0,0,0,0.5)' }}>
                    <OffthreadVideo
                      src={staticFile('flows/phone-montage.mp4')}
                      startFrom={i * 60 + 22}
                      playbackRate={0.14}
                      muted
                      style={{ width: '100%', height: '100%', objectFit: 'cover' }}
                    />
                  </div>
                );
              })}
            </div>
          ))}
        </div>
      </AbsoluteFill>
      <AbsoluteFill style={{ background: `radial-gradient(50% 60% at 50% 50%, rgba(9,9,11,${0.92 * scrim}), rgba(9,9,11,${0.55 * scrim}))` }} />
      <AbsoluteFill style={{ alignItems: 'center', justifyContent: 'center', gap: 30, width, height }}>
        <Headline align="center" size={110} at={beat(3)} out={out} lines={[[['And everything else.', 'ink']]]} />
        <div
          style={{
            fontFamily: FONT,
            fontSize: 44,
            fontWeight: 500,
            color: C.gold,
            letterSpacing: '-0.01em',
            opacity: prog(f, wordAt, wordAt + 12) * (1 - prog(f, out, out + 14, IN)),
            height: 56,
          }}
        >
          {words[wi]}
        </div>
      </AbsoluteFill>
    </Stage>
  );
};

/* ====================================================================== cta */

export const Cta: React.FC<{ d: number }> = ({ d }) => {
  const f = useCurrentFrame();
  const portrait = usePortrait();
  const url = prog(f, beat(2), beat(2) + 30);
  const fadeOut = prog(f, d - 30, d, IN);
  return (
    <Stage>
      <AbsoluteFill style={{ alignItems: 'center', justifyContent: 'center', gap: portrait ? 46 : 38, opacity: 1 - fadeOut }}>
        <div style={{ display: 'flex', alignItems: 'center', gap: 26, opacity: prog(f, 0, 30) }}>
          <Mark size={portrait ? 120 : 96} at={-60} />
          <span style={{ fontFamily: FONT, fontWeight: 600, fontSize: portrait ? 64 : 54, color: C.ink, letterSpacing: '0.3em', marginRight: '-0.3em' }}>KHAZANA</span>
        </div>
        <Headline align="center" size={portrait ? 104 : 108} at={10} stagger={6} lines={[[['Free.', 'ink'], ['Private.', 'ink'], ['Yours.', 'muted']]]} />
        <div
          style={{
            fontFamily: FONT,
            fontWeight: 500,
            fontSize: portrait ? 40 : 34,
            color: '#0E0E10',
            background: C.ink,
            padding: portrait ? '20px 44px' : '16px 38px',
            borderRadius: 999,
            opacity: url,
            transform: `translateY(${(1 - url) * 24}px) scale(${0.96 + url * 0.04})`,
          }}
        >
          khazana-app.netlify.app
        </div>
        <Sub align="center" size={portrait ? 34 : 28} at={beat(3)} text="No signup. No install. Your data never leaves your device." width={portrait ? 900 : 1200} />
      </AbsoluteFill>
    </Stage>
  );
};

export { OUT };

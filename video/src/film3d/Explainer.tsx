import React from 'react';
import { AbsoluteFill, Audio, Img, Sequence, interpolate, staticFile, useCurrentFrame } from 'remotion';
import '../fonts';
import { FONT } from '../theme';
import { IN, MUSIC, MUSIC_FROM, bar, beat, prog } from '../film/time';

/**
 * The explainer film: Blender renders the 3D route (blender/explainer.py ->
 * public/blender/explainer-16x9/NNNN.png); this adds the words, the music and
 * the sound. One feature per two bars; the type sits in the left third while
 * the cards play on the right. Zentra light tokens only.
 */
const INK = '#111214';
const MUTED = '#6E6E73';
const ACCENT = '#1C6FFB';
const CANVAS = '#F2F2F2';

export const EXPLAINER_FRAMES = bar(23) + 61;

type Feature = { from: number; to: number; kicker: string; title: string; line: string };

// Bars match SPANS in blender/explainer.py.
const FEATURES: Feature[] = [
  { from: 3, to: 5, kicker: 'Dashboard', title: 'Everything at a glance.', line: 'Balance, spending, goals and budgets on one board.' },
  { from: 5, to: 7, kicker: 'Daily transactions', title: 'Add it like a message.', line: 'Type “spent 450 on groceries”. Khazana fills in the rest.' },
  { from: 7, to: 9, kicker: 'Expenses & budgets', title: 'Know where it goes.', line: 'Every category and every limit, tracked through the month.' },
  { from: 9, to: 11, kicker: 'Import', title: 'Bring your history in.', line: 'Zerodha, Groww and more, your bank, or any CSV.' },
  { from: 11, to: 13, kicker: 'Portfolio', title: 'Your investments, valued.', line: 'Allocation, profit and every holding in one view.' },
  { from: 13, to: 15, kicker: 'Liabilities', title: 'Loans, under control.', line: 'Every EMI, rate and balance, so net worth is real.' },
  { from: 15, to: 17, kicker: 'Recurring', title: 'Bills without surprises.', line: 'Rent, EMIs and subscriptions, scheduled and editable.' },
  { from: 17, to: 19, kicker: 'Notifications', title: 'Nudges, not noise.', line: 'Due dates, renewals and portfolio alerts, on time.' },
  { from: 19, to: 21, kicker: 'Reports', title: 'Your money, on paper.', line: 'Income, spending and savings rate, as PDF or Excel.' },
];

const Rise: React.FC<{ at: number; out: number; children: React.ReactNode; dy?: number }> = ({ at, out, children, dy = 26 }) => {
  const f = useCurrentFrame();
  const p = prog(f, at, at + 28);
  const o = prog(f, out, out + 14, IN);
  return (
    <div style={{ opacity: p * (1 - o), transform: `translateY(${(1 - p) * dy - o * 12}px)`, filter: `blur(${(1 - p) * 8 + o * 6}px)` }}>{children}</div>
  );
};

const FeatureText: React.FC<{ f: Feature; n: number }> = ({ f, n }) => {
  const s = bar(f.from);
  const out = bar(f.to) - 34;
  return (
    <AbsoluteFill style={{ justifyContent: 'center', paddingLeft: 128, paddingBottom: 30 }}>
      <div style={{ width: 600, display: 'flex', flexDirection: 'column', gap: 18, fontFamily: FONT }}>
        <Rise at={s + 24} out={out}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 14, fontSize: 22, fontWeight: 600, letterSpacing: '0.14em', textTransform: 'uppercase' }}>
            <span style={{ color: MUTED }}>{String(n).padStart(2, '0')}</span>
            <span style={{ width: 28, height: 2, background: ACCENT, borderRadius: 2 }} />
            <span style={{ color: ACCENT }}>{f.kicker}</span>
          </div>
        </Rise>
        <Rise at={s + 30} out={out}>
          <div style={{ fontSize: 76, fontWeight: 600, lineHeight: 1.08, letterSpacing: '-0.035em', color: INK }}>{f.title}</div>
        </Rise>
        <Rise at={s + 44} out={out}>
          <div style={{ fontSize: 30, fontWeight: 400, lineHeight: 1.35, color: MUTED, maxWidth: 540 }}>{f.line}</div>
        </Rise>
      </div>
    </AbsoluteFill>
  );
};

export const Explainer: React.FC = () => {
  const frame = useCurrentFrame();
  const n = Math.min(frame, EXPLAINER_FRAMES - 1);
  return (
    <AbsoluteFill style={{ background: CANVAS }}>
      <Img src={staticFile(`blender/explainer-16x9/${String(n).padStart(4, '0')}.png`)} style={{ width: '100%', height: '100%' }} />

      {/* Hook */}
      <AbsoluteFill style={{ alignItems: 'center', justifyContent: 'center', fontFamily: FONT, gap: 8 }}>
        <Rise at={24} out={bar(2) - 20}>
          <div style={{ fontSize: 104, fontWeight: 600, letterSpacing: '-0.04em', color: INK }}>Every rupee you own.</div>
        </Rise>
        <Rise at={beat(4)} out={bar(2) - 20}>
          <div style={{ fontSize: 56, fontWeight: 500, letterSpacing: '-0.02em', color: MUTED, textAlign: 'center' }}>In one private place.</div>
        </Rise>
      </AbsoluteFill>

      {/* Logo */}
      <AbsoluteFill style={{ alignItems: 'center', justifyContent: 'flex-end', paddingBottom: 120, fontFamily: FONT }}>
        <Rise at={bar(2) + 50} out={bar(3) - 16}>
          <div style={{ fontSize: 34, fontWeight: 500, color: MUTED, letterSpacing: '0.01em' }}>Khazana · Your wealth. Your vault.</div>
        </Rise>
      </AbsoluteFill>

      {FEATURES.map((f, i) => (
        <FeatureText key={f.kicker} f={f} n={i + 1} />
      ))}

      {/* End card */}
      <AbsoluteFill style={{ alignItems: 'center', justifyContent: 'flex-end', paddingBottom: 150, fontFamily: FONT, gap: 26 }}>
        <Rise at={bar(21) + 40} out={EXPLAINER_FRAMES}>
          <div style={{ fontSize: 92, fontWeight: 600, letterSpacing: '-0.04em', color: INK }}>
            Free. Private. <span style={{ color: MUTED }}>Yours.</span>
          </div>
        </Rise>
        <Rise at={bar(21) + 70} out={EXPLAINER_FRAMES}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 24 }}>
            <span style={{ fontSize: 32, fontWeight: 500, color: '#FFFFFF', background: INK, padding: '14px 34px', borderRadius: 999 }}>khazana-app.netlify.app</span>
            <span style={{ fontSize: 26, color: MUTED }}>No signup. No install. Your data stays on your device.</span>
          </div>
        </Rise>
      </AbsoluteFill>

      <AbsoluteFill style={{ background: CANVAS, opacity: prog(frame, EXPLAINER_FRAMES - 30, EXPLAINER_FRAMES, IN) }} />

      <Audio
        src={staticFile(MUSIC)}
        startFrom={MUSIC_FROM}
        volume={(x) => interpolate(x, [0, 12, EXPLAINER_FRAMES - 90, EXPLAINER_FRAMES], [0, 0.85, 0.85, 0], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' })}
      />
      <Sequence from={bar(2) - 96} layout="none"><Audio src={staticFile('sfx/riser.wav')} volume={0.4} /></Sequence>
      <Sequence from={bar(2)} layout="none"><Audio src={staticFile('sfx/sub.wav')} volume={0.55} /></Sequence>
      {FEATURES.map((f) => (
        <Sequence key={f.kicker} from={bar(f.from) - 24} layout="none"><Audio src={staticFile('sfx/swipe.wav')} volume={0.22} /></Sequence>
      ))}
      {[0, 1, 2, 3, 4].map((i) => (
        <Sequence key={`n${i}`} from={bar(17) - 10 + beat(0.75 * i) + 30} layout="none"><Audio src={staticFile('sfx/tap.wav')} volume={0.3} /></Sequence>
      ))}
      <Sequence from={bar(21)} layout="none"><Audio src={staticFile('sfx/glint.wav')} volume={0.5} /></Sequence>
    </AbsoluteFill>
  );
};

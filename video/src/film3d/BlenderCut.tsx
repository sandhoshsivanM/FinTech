import React from 'react';
import { AbsoluteFill, Audio, Img, Sequence, interpolate, staticFile, useCurrentFrame, useVideoConfig } from 'remotion';
import '../fonts';
import { FONT } from '../theme';
import { IN, MUSIC, MUSIC_FROM, bar, beat, prog } from '../film/time';

/**
 * The Blender cascade with type and sound on top. Blender renders the 3D
 * (public/blender/cascade-<format>/NNNN.png, see blender/cascade.py); type is
 * set here so it stays razor sharp. Colours: Zentra light tokens only.
 */
const INK = '#111214';
const MUTED = '#6E6E73';
const CANVAS = '#F2F2F2';

const DROP = bar(2);
export const BLENDER_FRAMES = bar(7) + 61;

const Line: React.FC<{ text: string; at: number; out: number; size: number; tone?: string; weight?: number }> = ({ text, at, out, size, tone = INK, weight = 600 }) => {
  const f = useCurrentFrame();
  const p = prog(f, at, at + 30);
  const o = prog(f, out, out + 14, IN);
  return (
    <div
      style={{
        fontFamily: FONT,
        fontWeight: weight,
        fontSize: size,
        lineHeight: 1.15,
        letterSpacing: `${-0.035 + (1 - p) * 0.1}em`,
        color: tone,
        opacity: p * (1 - o),
        filter: `blur(${(1 - p) * 10 + o * 6}px)`,
        transform: `translateY(${(1 - p) * 22 - o * 14}px)`,
        whiteSpace: 'nowrap',
      }}
    >
      {text}
    </div>
  );
};

export const BlenderCut: React.FC = () => {
  const f = useCurrentFrame();
  const { width, height } = useVideoConfig();
  const portrait = height > width;
  const dir = portrait ? 'cascade-9x16' : 'cascade-16x9';
  const size = portrait ? 112 : 128;
  const n = Math.min(f, BLENDER_FRAMES - 1);
  return (
    <AbsoluteFill style={{ background: CANVAS }}>
      <Img src={staticFile(`blender/${dir}/${String(n).padStart(4, '0')}.png`)} style={{ width: '100%', height: '100%' }} />
      <AbsoluteFill style={{ alignItems: 'center', justifyContent: 'center' }}>
        <div style={{ position: 'absolute' }}><Line text="Every rupee." at={24} out={100} size={size} /></div>
        <div style={{ position: 'absolute' }}><Line text="Every account." at={112} out={178} size={size} /></div>
        <div style={{ position: 'absolute' }}><Line text="Every goal." at={190} out={DROP - 16} size={size} /></div>
      </AbsoluteFill>
      <AbsoluteFill style={{ alignItems: portrait ? 'center' : 'flex-start', paddingLeft: portrait ? 0 : width * 0.07, paddingTop: portrait ? height * 0.055 : height * 0.1 }}>
        <Line text="All of it." at={bar(5) + 40} out={BLENDER_FRAMES} size={size} />
        <Line text="In one place." at={bar(5) + 64} out={BLENDER_FRAMES} size={size * 0.46} tone={MUTED} weight={500} />
      </AbsoluteFill>
      <AbsoluteFill style={{ background: CANVAS, opacity: prog(f, BLENDER_FRAMES - 30, BLENDER_FRAMES, IN) }} />
      <Audio src={staticFile(MUSIC)} startFrom={MUSIC_FROM} volume={(x) => interpolate(x, [0, 12, BLENDER_FRAMES - 40, BLENDER_FRAMES], [0, 0.9, 0.9, 0], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' })} />
      <Sequence from={DROP - 96} layout="none"><Audio src={staticFile('sfx/riser.wav')} volume={0.4} /></Sequence>
      <Sequence from={DROP} layout="none"><Audio src={staticFile('sfx/sub.wav')} volume={0.5} /></Sequence>
      {Array.from({ length: 6 }, (_, i) => (
        <Sequence key={i} from={DROP + Math.round(i * beat(0.5))} layout="none"><Audio src={staticFile('sfx/swipe.wav')} volume={0.16} /></Sequence>
      ))}
    </AbsoluteFill>
  );
};

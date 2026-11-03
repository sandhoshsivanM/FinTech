import React from 'react';
import { AbsoluteFill, OffthreadVideo, Sequence, staticFile } from 'remotion';
import { FONT } from '../theme';

/**
 * A piece of captured app footage: plays `src` from source frame `from` at
 * `rate`, starting `at` frames into the parent sequence.
 */
export type Clip = { src: string; from: number; rate?: number; at?: number; frames?: number };

/** Plays clips back to back inside a device screen. */
export const Footage: React.FC<{ clips: Clip[] }> = ({ clips }) => (
  <>
    {clips.map((c, i) => (
      <Sequence key={i} from={c.at ?? 0} durationInFrames={c.frames} layout="none">
        <OffthreadVideo
          src={staticFile(`flows/${c.src}.mp4`)}
          startFrom={c.from}
          playbackRate={c.rate ?? 1}
          muted
          style={{ position: 'absolute', inset: 0, width: '100%', height: '100%', objectFit: 'cover' }}
        />
      </Sequence>
    ))}
  </>
);

// The captures are 390x844 points. The phone adds a 40-point status bar above.
const SCREEN_W = 390;
const STATUS = 40;
const SCREEN_H = 844 + STATUS;
export const PHONE_ASPECT = (SCREEN_W + 2 * 13) / (SCREEN_H + 2 * 13);

/**
 * A slim, generic phone: graphite edge, thin black bezel, punch-hole camera.
 * `height` is the outer height in px. Transform it from outside for camera moves.
 */
export const Phone: React.FC<{ height: number; clips: Clip[]; style?: React.CSSProperties }> = ({ height, clips, style }) => {
  const u = height / (SCREEN_H + 26); // px per point
  const w = (SCREEN_W + 26) * u;
  return (
    <div
      style={{
        position: 'relative',
        width: w,
        height,
        borderRadius: 62 * u,
        padding: 13 * u,
        background: 'linear-gradient(145deg, #3a3a40 0%, #1a1a1e 38%, #0c0c0e 62%, #2a2a2f 100%)',
        boxShadow: [
          `0 0 0 ${1.2 * u}px rgba(255,255,255,0.10) inset`,
          `0 ${60 * u}px ${120 * u}px rgba(0,0,0,0.55)`,
          `0 ${18 * u}px ${40 * u}px rgba(0,0,0,0.45)`,
        ].join(','),
        ...style,
      }}
    >
      <div style={{ position: 'absolute', inset: 4 * u, borderRadius: 58 * u, background: '#000' }} />
      <div
        style={{
          position: 'relative',
          width: '100%',
          height: '100%',
          borderRadius: 50 * u,
          overflow: 'hidden',
          background: '#0E0E10',
        }}
      >
        <StatusBar u={u} />
        <div style={{ position: 'absolute', left: 0, right: 0, top: STATUS * u, bottom: 0 }}>
          <Footage clips={clips} />
        </div>
        {/* glass: a faint diagonal sheen over the screen */}
        <div
          style={{
            position: 'absolute',
            inset: 0,
            background: 'linear-gradient(115deg, rgba(255,255,255,0.07) 0%, rgba(255,255,255,0) 32%)',
            pointerEvents: 'none',
          }}
        />
      </div>
    </div>
  );
};

const StatusBar: React.FC<{ u: number }> = ({ u }) => (
  <div
    style={{
      position: 'absolute',
      left: 0,
      right: 0,
      top: 0,
      height: STATUS * u,
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'space-between',
      padding: `0 ${30 * u}px`,
      fontFamily: FONT,
      fontWeight: 600,
      fontSize: 15 * u,
      color: '#F5F5F7',
      background: '#0E0E10',
    }}
  >
    <span>9:41</span>
    <div style={{ position: 'absolute', left: '50%', top: 12 * u, width: 18 * u, height: 18 * u, marginLeft: -9 * u, borderRadius: '50%', background: '#000', boxShadow: `0 0 0 ${1.5 * u}px #151517` }} />
    <span style={{ display: 'flex', gap: 5 * u, alignItems: 'center' }}>
      {[5, 8, 11, 14].map((h, i) => (
        <span key={i} style={{ width: 3 * u, height: h * u, borderRadius: u, background: '#F5F5F7', alignSelf: 'flex-end' }} />
      ))}
      <span style={{ marginLeft: 4 * u, width: 24 * u, height: 12 * u, borderRadius: 3.5 * u, border: `${1.2 * u}px solid rgba(245,245,247,0.5)`, padding: 1.5 * u, display: 'flex' }}>
        <span style={{ flex: 0.8, borderRadius: 2 * u, background: '#F5F5F7' }} />
      </span>
    </span>
  </div>
);

/** A desktop window: neutral title bar, the web app below. 1440x900 capture. */
export const Window: React.FC<{ width: number; clips: Clip[]; style?: React.CSSProperties }> = ({ width, clips, style }) => {
  const u = width / 1440;
  const bar = 40 * u;
  return (
    <div
      style={{
        width,
        height: 900 * u + bar,
        borderRadius: 18 * u,
        overflow: 'hidden',
        background: '#0E0E10',
        boxShadow: [
          `0 0 0 ${1.5 * u}px rgba(255,255,255,0.12)`,
          `0 ${70 * u}px ${140 * u}px rgba(0,0,0,0.6)`,
        ].join(','),
        ...style,
      }}
    >
      <div style={{ height: bar, display: 'flex', alignItems: 'center', gap: 9 * u, padding: `0 ${18 * u}px`, background: '#18181B', borderBottom: `${u}px solid rgba(255,255,255,0.06)` }}>
        {[0, 1, 2].map((i) => (
          <span key={i} style={{ width: 13 * u, height: 13 * u, borderRadius: '50%', background: '#3A3A40' }} />
        ))}
        <span style={{ flex: 1, textAlign: 'center', fontFamily: FONT, fontSize: 15 * u, color: '#8E8E93', marginRight: 60 * u }}>Khazana</span>
      </div>
      <div style={{ position: 'relative', height: 900 * u }}>
        <Footage clips={clips} />
      </div>
    </div>
  );
};

/** Soft floor shadow under a floating device. */
export const FloorShadow: React.FC<{ width: number; opacity?: number }> = ({ width, opacity = 1 }) => (
  <div
    style={{
      width,
      height: width * 0.12,
      borderRadius: '50%',
      background: 'radial-gradient(closest-side, rgba(0,0,0,0.7), rgba(0,0,0,0))',
      filter: `blur(${width * 0.03}px)`,
      opacity,
    }}
  />
);

export const Stage: React.FC<{ children: React.ReactNode }> = ({ children }) => (
  <AbsoluteFill style={{ background: '#09090B' }}>
    {/* one quiet pool of light behind the subject, nothing more */}
    <AbsoluteFill style={{ background: 'radial-gradient(60% 55% at 62% 48%, rgba(255,255,255,0.055), rgba(255,255,255,0) 70%)' }} />
    {children}
  </AbsoluteFill>
);

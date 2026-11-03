import React from 'react';
import { useCurrentFrame } from 'remotion';
import { C, FONT } from '../theme';
import { IN, ease, prog } from './time';

/**
 * Headline whose words rise out of a mask one after another, then the whole
 * block lifts away at `out`. Lines are arrays of [text, tone] runs, so one
 * line can be two-tone, Apple style: "Free. <muted>Every feature.</muted>"
 */
export type Run = [string, 'ink' | 'muted' | 'accent'];
const TONE = { ink: C.ink, muted: C.muted, accent: '#3D86FF' };

export const Headline: React.FC<{
  lines: Run[][];
  size: number;
  at?: number;
  out?: number;
  stagger?: number;
  align?: 'left' | 'center';
  weight?: number;
}> = ({ lines, size, at = 0, out, stagger = 3, align = 'left', weight = 600 }) => {
  const f = useCurrentFrame();
  let i = 0;
  const lift = out === undefined ? 0 : prog(f, out, out + 14, IN);
  return (
    <div
      style={{
        fontFamily: FONT,
        fontWeight: weight,
        fontSize: size,
        lineHeight: 1.04,
        letterSpacing: '-0.035em',
        textAlign: align,
        opacity: 1 - lift,
        transform: `translateY(${-lift * size * 0.3}px)`,
      }}
    >
      {lines.map((runs, li) => (
        <div key={li} style={{ display: 'flex', flexWrap: 'wrap', justifyContent: align === 'center' ? 'center' : 'flex-start', columnGap: size * 0.24 }}>
          {runs.flatMap(([text, tone]) =>
            text.split(' ').map((word) => {
              const start = at + i++ * stagger;
              const p = prog(f, start, start + 26);
              return (
                <span key={`${li}-${i}`} style={{ display: 'inline-block', overflow: 'hidden', paddingBottom: size * 0.12, marginBottom: -size * 0.12 }}>
                  <span
                    style={{
                      display: 'inline-block',
                      color: TONE[tone],
                      transform: `translateY(${(1 - p) * 105}%)`,
                      filter: `blur(${(1 - p) * size * 0.04}px)`,
                    }}
                  >
                    {word}
                  </span>
                </span>
              );
            }),
          )}
        </div>
      ))}
    </div>
  );
};

/** Supporting line: fades up as one piece, a beat after the headline. */
export const Sub: React.FC<{ text: string; size: number; at?: number; out?: number; align?: 'left' | 'center'; width?: number }> = ({
  text,
  size,
  at = 0,
  out,
  align = 'left',
  width,
}) => {
  const f = useCurrentFrame();
  const p = prog(f, at, at + 30);
  const lift = out === undefined ? 0 : prog(f, out, out + 14, IN);
  return (
    <div
      style={{
        fontFamily: FONT,
        fontWeight: 400,
        fontSize: size,
        lineHeight: 1.3,
        letterSpacing: '-0.01em',
        color: C.muted,
        textAlign: align,
        maxWidth: width,
        opacity: p * (1 - lift),
        transform: `translateY(${(1 - p) * size * 0.6 - lift * size * 0.3}px)`,
      }}
    >
      {text}
    </div>
  );
};

/** Small label above a headline, e.g. "New". */
export const Kicker: React.FC<{ text: string; size: number; at?: number; out?: number; tone?: string }> = ({ text, size, at = 0, out, tone = '#3D86FF' }) => {
  const f = useCurrentFrame();
  const p = prog(f, at, at + 22);
  const lift = out === undefined ? 0 : prog(f, out, out + 14, IN);
  return (
    <div
      style={{
        fontFamily: FONT,
        fontWeight: 600,
        fontSize: size,
        letterSpacing: '0.16em',
        textTransform: 'uppercase',
        color: tone,
        opacity: p * (1 - lift),
        transform: `translateX(${ease(f, [at, at + 22], [-size, 0])}px)`,
      }}
    >
      {text}
    </div>
  );
};

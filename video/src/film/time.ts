import { Easing, interpolate } from 'remotion';

/**
 * Timing for the launch film. Everything is counted in bars of the music
 * (Sascha Ende, "Happy Beats / Business Moves Vol. 12", 110 BPM), so every
 * cut lands on a downbeat.
 */
export const FPS = 60;

// Beat 0.54546s, measured across the track's first minute (brag's cue file).
export const BEAT = 0.54546;
export const BAR_F = BEAT * 4 * FPS; // 130.9 frames

/** First frame of bar `n`. */
export const bar = (n: number) => Math.round(n * BAR_F);
/** Frame of beat `n` within a scene that starts on a downbeat. */
export const beat = (n: number) => Math.round(n * BEAT * FPS);

// The track opens quietly and drops at 8.74s. Starting it 2 bars before the
// drop puts the drop on bar 2, where the logo lands.
export const MUSIC = 'music/ende-business-moves-12.mp3';
export const MUSIC_FROM = Math.round((8.742 - 2 * BEAT * 4) * FPS);

/* ------------------------------------------------------------------ easing */

// Apple-style curves: quick to start, a long soft landing. No linear motion.
export const OUT = Easing.bezier(0.22, 1, 0.36, 1);
export const IN_OUT = Easing.bezier(0.65, 0, 0.35, 1);
export const IN = Easing.bezier(0.55, 0, 0.75, 0.2);

const clamp = { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' } as const;

/** interpolate() that always clamps, with an ease (OUT by default). */
export const ease = (f: number, [a, b]: [number, number], [x, y]: [number, number], easing = OUT) =>
  interpolate(f, [a, b], [x, y], { ...clamp, easing });

/** 0→1 progress between two frames. */
export const prog = (f: number, a: number, b: number, easing = OUT) => ease(f, [a, b], [0, 1], easing);

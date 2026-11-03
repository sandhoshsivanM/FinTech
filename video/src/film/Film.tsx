import React from 'react';
import { AbsoluteFill, Audio, Freeze, Sequence, interpolate, staticFile, useCurrentFrame } from 'remotion';
import '../fonts';
import { Clip } from './Device';
import { Cta, Everything, Free, Hook, PairScene, PhoneScene, Reveal, WindowScene } from './scenes';
import { FPS, MUSIC, MUSIC_FROM, bar } from './time';
import add from '../../public/flows/phone-add.json';
import ghost from '../../public/flows/phone-ghost.json';
import imp from '../../public/flows/phone-import.json';
import lock from '../../public/flows/phone-lock.json';
import recurring from '../../public/flows/desk-recurring.json';
import wallet from '../../public/flows/phone-wallet.json';

type Events = { events: { frame: number; kind: string }[] };
type Sfx = { at: number; name: string; volume?: number };
type Scene = { bars: number; el: (d: number) => React.ReactNode; sfx?: (d: number) => Sfx[] };

const SOUND: Record<string, string | null> = { tap: 'tap', swipe: 'swipe', unlocked: 'glint', type: null };

/**
 * Sound effects for a clip, placed where its recorded interactions land in
 * the scene once `from` and `rate` are applied.
 */
const fxFor = (ev: Events, clip: Clip, d: number, extra: Record<string, string> = {}): Sfx[] =>
  ev.events.flatMap(({ frame, kind }) => {
    const at = (clip.at ?? 0) + Math.round((frame - clip.from) / (clip.rate ?? 1));
    const name = extra[kind] ?? SOUND[kind];
    return name && at >= 0 && at < Math.min(d, (clip.at ?? 0) + (clip.frames ?? d)) ? [{ at, name }] : [];
  });

/* ------------------------------------------------------------------- clips */

const C = {
  board: { src: 'phone-board', from: 176, rate: 0.85 },
  boardReel: { src: 'phone-board', from: 200, rate: 1.1 },
  wallet: { src: 'phone-wallet', from: 10, rate: 0.72 }, // one swipe: ends on the emergency fund,
  add: { src: 'phone-add', from: 8, rate: 1.45 },
  recurring: { src: 'desk-recurring', from: 10, rate: 1.4 },
  import: { src: 'phone-import', from: 12, rate: 1.18 },
  score: { src: 'phone-score', from: 20, rate: 0.99 },
  safety: { src: 'phone-safety', from: 10, rate: 0.85 },
  ghost: { src: 'phone-ghost', from: 10, rate: 1.05, frames: bar(1) },
  lock: { src: 'phone-lock', from: 0, rate: 1.5, at: bar(1) },
  lockReel: { src: 'phone-lock', from: 6, rate: 1.45 },
  desk: { src: 'desk-board', from: 160, rate: 1.0 }, // past the insight card,
} satisfies Record<string, Clip>;

/* ------------------------------------------------------------------ scenes */

const hook: Scene = { bars: 2, el: (d) => <Hook d={d} />, sfx: (d) => [{ at: d - 96, name: 'riser', volume: 0.8 }] };
const reveal = (bars: number): Scene => ({ bars, el: (d) => <Reveal d={d} />, sfx: () => [{ at: 0, name: 'sub' }, { at: 44, name: 'glint' }] });

const board = (clip: Clip, bars: number): Scene => ({
  bars,
  el: (d) => (
    <PhoneScene
      d={d}
      clips={[clip]}
      cam={{ ry: [-16, -6] }}
      copy={{ kicker: 'New · Chart board', lines: [[['A different chart', 'ink']], [['for every card.', 'ink']]], sub: 'Nine charts on one dashboard. Arrange it your way.' }}
    />
  ),
});

const walletScene: Scene = {
  bars: 1,
  el: (d) => (
    <PhoneScene
      d={d}
      clips={[C.wallet]}
      size={1.3}
      fadeBottom
      cam={{ ry: [12, 5], rx: [2, 0], s: [1, 1.04], y: [0.2, 0.17] }}
      copy={{ kicker: 'New · Wallet', lines: [[['Your accounts,', 'ink']], [['stacked like cards.', 'ink']]], subAt: 18 }}
    />
  ),
  sfx: (d) => fxFor(wallet, C.wallet, d),
};

const addScene: Scene = {
  bars: 2,
  el: (d) => (
    <PhoneScene
      d={d}
      clips={[C.add]}
      cam={{ ry: [-12, -4] }}
      copy={{ lines: [[['Write it', 'ink']], [['like a text.', 'ink']]], sub: 'Quick add turns a sentence into a saved expense.' }}
    />
  ),
  sfx: (d) => fxFor(add, C.add, d),
};

const recurringScene: Scene = {
  bars: 2,
  el: (d) => (
    <WindowScene d={d} clips={[C.recurring]} copy={{ kicker: 'New · Recurring', lines: [[['Bills that repeat.', 'ink'], ['Now editable.', 'muted']]] }} />
  ),
  sfx: (d) => fxFor(recurring, C.recurring, d),
};

const importScene: Scene = {
  bars: 2,
  el: (d) => (
    <PhoneScene
      d={d}
      clips={[C.import]}
      cam={{ ry: [14, 5] }}
      copy={{ lines: [[['Bring your', 'ink']], [['history.', 'ink']]], sub: 'Zerodha, Groww, your bank, any CSV. Read on your device, never uploaded.' }}
    />
  ),
  sfx: (d) => fxFor(imp, C.import, d),
};

const scoreScene: Scene = {
  bars: 2,
  el: (d) => (
    <PairScene
      d={d}
      left={[C.score]}
      right={[C.safety]}
      copy={{ lines: [[['Know where', 'ink']], [['you stand.', 'ink']]], sub: 'A health score out of 100, and how many months your savings would last.' }}
    />
  ),
  sfx: () => [{ at: 40, name: 'glint' }],
};

const scoreReel: Scene = {
  bars: 1,
  el: (d) => <PhoneScene d={d} clips={[C.score]} cam={{ ry: [10, 4] }} copy={{ lines: [[['Know where', 'ink']], [['you stand.', 'ink']]] }} />,
  sfx: () => [{ at: 40, name: 'glint' }],
};

const privacy: Scene = {
  bars: 2,
  el: (d) => (
    <PhoneScene
      d={d}
      clips={[C.ghost, C.lock]}
      cam={{ ry: [-14, -5] }}
      copy={[
        { at: 0, copy: { kicker: 'Private by design', lines: [[['One tap hides', 'ink']], [['every amount.', 'ink']]] } },
        { at: bar(1), copy: { kicker: 'Private by design', lines: [[['Locked with', 'ink']], [['AES-256.', 'ink']]], sub: 'Your PIN never leaves the phone. No account. No server.', subAt: 16 } },
      ]}
    />
  ),
  sfx: (d) => [...fxFor(ghost, C.ghost, d), ...fxFor(lock, C.lock, d, { tap: 'latch' })],
};

const privacyReel: Scene = {
  bars: 1,
  el: (d) => (
    <PhoneScene d={d} clips={[C.lockReel]} cam={{ ry: [-12, -5] }} copy={{ kicker: 'Private by design', lines: [[['Locked with', 'ink']], [['AES-256.', 'ink']]] }} />
  ),
  sfx: (d) => fxFor(lock, C.lockReel, d, { tap: 'latch' }),
};

const desk: Scene = {
  bars: 1,
  el: (d) => <WindowScene d={d} clips={[C.desk]} copy={{ lines: [[['Also on the big screen.', 'ink']]] }} />,
};

const everything: Scene = { bars: 2, el: (d) => <Everything d={d} /> };
const free: Scene = { bars: 1, el: (d) => <Free d={d} />, sfx: () => [{ at: 2, name: 'glint' }] };
const cta = (bars: number): Scene => ({ bars, el: (d) => <Cta d={d} /> });

export const FILM: Scene[] = [hook, reveal(2), free, board(C.board, 2), walletScene, addScene, recurringScene, importScene, scoreScene, privacy, desk, everything, cta(2)];
export const REEL: Scene[] = [hook, reveal(1), board(C.boardReel, 1), walletScene, addScene, scoreReel, privacyReel, cta(1)];

const barsOf = (s: Scene[]) => s.reduce((n, x) => n + x.bars, 0);
// The last scene holds a second past its final downbeat so the music can ring out.
const TAIL = FPS;
export const FILM_FRAMES = bar(barsOf(FILM)) + TAIL;
export const REEL_FRAMES = bar(barsOf(REEL)) + TAIL;

/* ------------------------------------------------------------------- piece */

/**
 * The cut. Frame 0 shows the poster frame (a settled shot) so every platform's
 * thumbnail is a real frame of the film; from frame 1 it plays normally, so
 * duration and audio sync are untouched.
 */
const Cut: React.FC<{ scenes: Scene[]; total: number; poster: number }> = ({ scenes, total, poster }) => {
  const frame = useCurrentFrame();
  let at = 0;
  const placed = scenes.map((s, i) => {
    const from = bar(at);
    at += s.bars;
    const d = bar(at) - from + (i === scenes.length - 1 ? TAIL : 0);
    return { s, from, d, i };
  });
  const pictures = placed.map(({ s, from, d, i }) => (
    <Sequence key={i} from={from} durationInFrames={d}>
      {s.el(d)}
    </Sequence>
  ));
  return (
    <AbsoluteFill style={{ background: '#09090B' }}>
      {frame === 0 ? <Freeze frame={poster}>{pictures}</Freeze> : pictures}
      {placed.map(({ s, from, d, i }) => (
        <Sequence key={i} from={from} durationInFrames={d} layout="none">
          {s.sfx?.(d).map((x, k) => (
            <Sequence key={k} from={x.at} layout="none">
              <Audio src={staticFile(`sfx/${x.name}.wav`)} volume={(x.volume ?? 1) * 0.55} />
            </Sequence>
          ))}
        </Sequence>
      ))}
      <Audio
        src={staticFile(MUSIC)}
        startFrom={MUSIC_FROM}
        volume={(f) => interpolate(f, [0, 12, total - 90, total], [0, 0.9, 0.9, 0], { extrapolateLeft: 'clamp', extrapolateRight: 'clamp' })}
      />
    </AbsoluteFill>
  );
};

// Posters: the chart board with its headline settled.
export const Film: React.FC = () => <Cut scenes={FILM} total={FILM_FRAMES} poster={bar(5) + 120} />;
export const Reel: React.FC = () => <Cut scenes={REEL} total={REEL_FRAMES} poster={bar(3) + 80} />;

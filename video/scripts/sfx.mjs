/**
 * The film's sound effects, synthesised so there is nothing to license.
 *
 * Kept deliberately quiet and short: soft UI taps, an airy swipe, a vault
 * latch, a low sub swell for the logo and a gentle riser into the drop.
 * Nothing tonal except the sub, so none of it fights the music's key.
 * Output: public/sfx/<name>.wav (48 kHz, 16-bit stereo).
 */
import { mkdir, writeFile } from 'node:fs/promises';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const OUT = resolve(dirname(fileURLToPath(import.meta.url)), '../public/sfx');
const SR = 48000;

// Seeded noise, so every build writes identical files.
let seed = 0x9e3779b9;
const noise = () => {
  seed ^= seed << 13; seed ^= seed >>> 17; seed ^= seed << 5;
  return ((seed >>> 0) / 0xffffffff) * 2 - 1;
};

/** One-pole low-pass, coefficient from a cutoff that may change per sample. */
function lowpass(x, cutoff) {
  const y = new Float32Array(x.length);
  let z = 0;
  for (let i = 0; i < x.length; i++) {
    const fc = typeof cutoff === 'function' ? cutoff(i / SR) : cutoff;
    const a = 1 - Math.exp((-2 * Math.PI * fc) / SR);
    z += a * (x[i] - z);
    y[i] = z;
  }
  return y;
}
const highpass = (x, fc) => {
  const lp = lowpass(x, fc);
  return x.map((v, i) => v - lp[i]);
};

function buffer(seconds, fn) {
  const n = Math.round(seconds * SR);
  const out = new Float32Array(n);
  for (let i = 0; i < n; i++) out[i] = fn(i / SR, i);
  return out;
}

/** Fades in over 2 ms so no effect ever starts with a click. */
const declick = (x) => x.map((v, i) => v * Math.min(1, i / (0.002 * SR)));

function wav(left, right = left) {
  const n = left.length;
  const b = Buffer.alloc(44 + n * 4);
  b.write('RIFF', 0); b.writeUInt32LE(36 + n * 4, 4); b.write('WAVE', 8);
  b.write('fmt ', 12); b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(2, 22);
  b.writeUInt32LE(SR, 24); b.writeUInt32LE(SR * 4, 28); b.writeUInt16LE(4, 32); b.writeUInt16LE(16, 34);
  b.write('data', 36); b.writeUInt32LE(n * 4, 40);
  for (let i = 0; i < n; i++) {
    b.writeInt16LE(Math.round(Math.max(-1, Math.min(1, left[i])) * 32767), 44 + i * 4);
    b.writeInt16LE(Math.round(Math.max(-1, Math.min(1, right[i])) * 32767), 46 + i * 4);
  }
  return b;
}

const normalise = (x, peak) => {
  const m = x.reduce((a, v) => Math.max(a, Math.abs(v)), 0) || 1;
  return x.map((v) => (v / m) * peak);
};

const FX = {
  // A fingertip on glass: a damped body thump plus a little filtered noise.
  tap: () => {
    const body = buffer(0.09, (t) => Math.sin(2 * Math.PI * (210 - 900 * t) * t) * Math.exp(-t * 70));
    const tick = lowpass(buffer(0.09, (t) => noise() * Math.exp(-t * 260)), 3800);
    return normalise(declick(body.map((v, i) => v * 0.8 + tick[i] * 0.5)), 0.5);
  },
  // Air past the ear: band-limited noise that opens and closes.
  swipe: () => {
    const d = 0.32;
    const x = buffer(d, () => noise());
    const y = highpass(lowpass(x, (t) => 600 + 3400 * Math.sin((Math.PI * t) / d)), 300);
    return normalise(declick(y.map((v, i) => v * Math.sin((Math.PI * i) / y.length) ** 2)), 0.32);
  },
  // Two short latches, the second lower: a vault door closing.
  latch: () => {
    const click = (f, d) => buffer(d, (t) => (Math.sin(2 * Math.PI * f * t) * 0.6 + noise() * 0.4) * Math.exp(-t * 120));
    const a = click(1100, 0.06);
    const b = click(620, 0.12);
    const gap = Math.round(0.07 * SR);
    const out = new Float32Array(gap + b.length);
    a.forEach((v, i) => (out[i] += v));
    b.forEach((v, i) => (out[gap + i] += v));
    return normalise(declick(lowpass(out, 5200)), 0.42);
  },
  // Sub swell under the logo: 48 Hz sine that blooms then falls away.
  sub: () => {
    const d = 1.8;
    return normalise(declick(buffer(d, (t) => Math.sin(2 * Math.PI * (52 - 6 * t) * t) * Math.min(1, t / 0.04) * Math.exp(-t * 2.4))), 0.7);
  },
  // Riser into the drop: filtered noise opening over 1.6 s, cut on the beat.
  riser: () => {
    const d = 1.6;
    const x = buffer(d, () => noise());
    const y = highpass(lowpass(x, (t) => 300 + 7000 * (t / d) ** 2.2), 180);
    return normalise(declick(y.map((v, i) => v * (i / y.length) ** 2.4)), 0.3);
  },
  // Soft shimmer for numbers settling: very quiet high noise, fast decay.
  glint: () => normalise(declick(highpass(buffer(0.25, (t) => noise() * Math.exp(-t * 26)), 5200)), 0.14),
};

await mkdir(OUT, { recursive: true });
for (const [name, make] of Object.entries(FX)) {
  const mono = make();
  // A touch of width: right channel delayed by 0.4 ms.
  const d = Math.round(0.0004 * SR);
  const right = mono.map((_, i) => (i >= d ? mono[i - d] : 0));
  await writeFile(`${OUT}/${name}.wav`, wav(mono, right));
  console.log(`  ${name}.wav ${(mono.length / SR).toFixed(2)}s`);
}

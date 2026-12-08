/**
 * Finishing pass for the launch film: loudness to -14 LUFS / -1 dBTP (what
 * Instagram and YouTube normalise to, so they leave the mix alone), the video
 * stream copied untouched, plus a poster JPEG from frame 0.
 *
 *   node scripts/finish.mjs out/launch/reel-raw.mp4 out/launch/khazana-reel-9x16.mp4
 */
import { spawnSync } from 'node:child_process';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const FFDIR = resolve(dirname(fileURLToPath(import.meta.url)), '../node_modules/@remotion/compositor-darwin-arm64');
const run = (args) => {
  const r = spawnSync(`${FFDIR}/ffmpeg`, ['-hide_banner', '-y', ...args], { env: { ...process.env, DYLD_LIBRARY_PATH: FFDIR }, encoding: 'utf8' });
  if (r.status !== 0) throw new Error(r.stderr);
  return r.stderr;
};

const [input, output] = process.argv.slice(2);
const TARGET = 'I=-14:TP=-1.5:LRA=11'; // TP -1.5 leaves room: linear loudnorm overshoots by ~0.05 dB

// Pass 1: measure.
const log = run(['-i', input, '-af', `loudnorm=${TARGET}:print_format=json`, '-vn', '-f', 'null', '-']);
const m = JSON.parse(log.slice(log.lastIndexOf('{'), log.lastIndexOf('}') + 1));
console.log(`  measured ${m.input_i} LUFS, ${m.input_tp} dBTP`);

// Pass 2: apply linearly with the measured values.
const af = `loudnorm=${TARGET}:measured_I=${m.input_i}:measured_TP=${m.input_tp}:measured_LRA=${m.input_lra}:measured_thresh=${m.input_thresh}:offset=${m.target_offset}:linear=true,aresample=48000`;
run(['-i', input, '-map', '0:v', '-map', '0:a', '-c:v', 'copy', '-af', af, '-c:a', 'aac', '-b:a', '320k', '-movflags', '+faststart', output]);

const check = run(['-i', output, '-af', `loudnorm=${TARGET}:print_format=json`, '-vn', '-f', 'null', '-']);
const c = JSON.parse(check.slice(check.lastIndexOf('{'), check.lastIndexOf('}') + 1));
console.log(`  wrote ${output}: ${c.input_i} LUFS, ${c.input_tp} dBTP`);

run(['-i', output, '-frames:v', '1', '-q:v', '2', output.replace(/\.mp4$/, '.jpg')]);

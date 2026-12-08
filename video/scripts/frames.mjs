/**
 * Unpacks the flow clips into JPEG frames (public/frames/<clip>/0001.jpg…) for
 * the 3D film, which maps them onto the phone screen one exact frame at a time.
 * Regenerable, so not committed.
 */
import { spawnSync } from 'node:child_process';
import { mkdir, readdir, rm } from 'node:fs/promises';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const FFDIR = `${ROOT}/node_modules/@remotion/compositor-darwin-arm64`;
const clips = (await readdir(`${ROOT}/public/flows`)).filter((f) => (f.startsWith('phone-') || f === 'desk-board.mp4') && f.endsWith('.mp4'));
for (const clip of clips) {
  const out = `${ROOT}/public/frames/${clip.replace('.mp4', '')}`;
  await rm(out, { recursive: true, force: true });
  await mkdir(out, { recursive: true });
  const r = spawnSync(`${FFDIR}/ffmpeg`, ['-loglevel', 'error', '-i', `${ROOT}/public/flows/${clip}`, '-q:v', '3', `${out}/%04d.jpg`], { env: { ...process.env, DYLD_LIBRARY_PATH: FFDIR }, stdio: 'inherit' });
  if (r.status !== 0) process.exit(1);
  console.log(`  ${clip}: ${(await readdir(out)).length} frames`);
}

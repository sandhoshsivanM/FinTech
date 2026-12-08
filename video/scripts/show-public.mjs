/**
 * A slim public folder for the showcase (public-show/), holding only what it
 * loads. Remotion copies the whole public dir into every bundle, and the full
 * one (Blender and animation frames) is ~7.6 GB. The files are APFS clones
 * (`cp -c`), so this takes no extra disk.
 *
 *   node scripts/show-public.mjs
 */
import { spawnSync } from 'node:child_process';
import { mkdir, rm } from 'node:fs/promises';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const OUT = `${ROOT}/public-show`;
const KEEP = ['cards', 'fonts', 'brand', 'music', 'sfx',
  'frames/phone-board', 'frames/phone-add', 'frames/phone-ghost', 'frames/phone-lock', 'frames/desk-board'];

await rm(OUT, { recursive: true, force: true });
for (const dir of KEEP) {
  await mkdir(dirname(`${OUT}/${dir}`), { recursive: true });
  const r = spawnSync('cp', ['-cR', `${ROOT}/public/${dir}`, `${OUT}/${dir}`], { stdio: 'inherit' });
  if (r.status !== 0) process.exit(1);
}
console.log(`  public-show/: ${KEEP.length} folders`);

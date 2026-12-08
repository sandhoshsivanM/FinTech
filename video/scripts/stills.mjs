/**
 * Review stills: bundles once, then renders the given frames of a composition
 * to out/stills/<id>-<frame>.jpg. Used to check every scene, and every
 * mid-transition, before a full render.
 *
 *   node scripts/stills.mjs Film16x9 0 130 260 …
 *   PUBLIC=public-show node scripts/stills.mjs ShowcaseReel 0 60 …
 */
import { bundle } from '@remotion/bundler';
import { renderStill, selectComposition } from '@remotion/renderer';
import { mkdir } from 'node:fs/promises';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const [id, ...frames] = process.argv.slice(2);
const serveUrl = await bundle({ entryPoint: `${ROOT}/src/index.ts`, publicDir: `${ROOT}/${process.env.PUBLIC ?? 'public'}` });
const composition = await selectComposition({ serveUrl, id });
await mkdir(`${ROOT}/out/stills`, { recursive: true });
for (const f of frames.map(Number)) {
  const output = `${ROOT}/out/stills/${id}-${String(f).padStart(4, '0')}.jpg`;
  await renderStill({ serveUrl, composition, frame: f, output, imageFormat: 'jpeg', jpegQuality: 85, chromiumOptions: { gl: 'angle' } });
  console.log(output);
}

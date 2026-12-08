/**
 * Type systems for the posters. Each one sets the @font-face rules and the
 * styles of the wordmark, eyebrow, headline, sub and CTA.
 *
 *   anek        the app font (Anek Latin), what the posters used first
 *   bricolage   Bricolage Grotesque: chunky, characterful grotesk (bold ad voice)
 *   fraunces    Fraunces display serif headline + Anek body (warm, premium)
 *   plex        IBM Plex Sans throughout: corporate, bank-like
 *   newsreader  Newsreader serif headline + IBM Plex body: financial-press voice (default)
 *   instrument  Instrument Serif italic eyebrow/headline accent + Instrument Sans
 *
 * Fonts are OFL, in posters/fonts/ (licences alongside) and assets/fonts/.
 * Default is newsreader (Newsreader headline + IBM Plex body). Pick another with POSTER_TYPE=<name> or `type` in
 * posters.config.mjs.
 */
import { existsSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';

const ROOT = resolve(import.meta.dirname, '../../..');
const asset = (p) => pathToFileURL(resolve(ROOT, p)).href;
const own = (f) => pathToFileURL(resolve(import.meta.dirname, '..', 'fonts', f)).href;
const has = (f) => existsSync(resolve(import.meta.dirname, '..', 'fonts', f));

const anekFaces = [[400, 'Regular'], [500, 'Medium'], [600, 'SemiBold'], [700, 'Bold']]
  .map(([w, f]) => `@font-face{font-family:Anek;font-weight:${w};src:url(${asset(`assets/fonts/AnekLatin-${f}.ttf`)});}`)
  .join('');

// One variable font for headline and body. `hw` = headline weight, `ls` = tracking.
const sans = (fam, file, { hw = 600, ls = '-.03em', min = 500, stretch = '' } = {}) => ({
  faces: `@font-face{font-family:${fam};font-weight:100 900;${stretch ? `font-stretch:${stretch};` : ''}src:url(${own(file)});}${anekFaces}`,
  body: fam,
  head: fam,
  word: `font-family:${fam};font-weight:700;letter-spacing:-.01em`,
  eb: `font-family:${fam};font-weight:500`,
  hl: `font-family:${fam};font-weight:${hw};letter-spacing:${ls};line-height:1.02`,
  hlScale: 1,
  headVar: `letter-spacing:${ls}`,
  accentItalic: false,
  minWeight: min,
});

export const TYPES = {
  anek: {
    faces: anekFaces,
    body: 'Anek',
    word: 'font-weight:700;letter-spacing:-.01em',
    eb: 'font-weight:500',
    hl: 'font-weight:700;letter-spacing:-.02em;line-height:1.02',
    hlScale: 1,
  },
  bricolage: {
    faces: `@font-face{font-family:Bricolage;font-weight:200 800;font-stretch:75% 100%;src:url(${own('BricolageGrotesque.ttf')});}${anekFaces}`,
    body: 'Bricolage',
    word: "font-weight:800;letter-spacing:-.03em;font-variation-settings:'opsz' 96",
    eb: "font-weight:600;letter-spacing:.01em;font-variation-settings:'opsz' 14",
    hl: "font-weight:800;letter-spacing:-.045em;line-height:.94;font-stretch:88%;font-variation-settings:'opsz' 96",
    hlScale: 1.12,
  },
  fraunces: {
    faces: `@font-face{font-family:Fraunces;font-weight:100 900;src:url(${own('Fraunces.ttf')});}${anekFaces}`,
    body: 'Anek',
    head: 'Fraunces',
    word: "font-family:Fraunces;font-weight:650;letter-spacing:-.02em;font-variation-settings:'opsz' 72,'SOFT' 100",
    eb: "font-family:Fraunces;font-style:italic;font-weight:400;font-variation-settings:'opsz' 36,'SOFT' 100,'WONK' 1",
    hl: "font-family:Fraunces;font-weight:600;letter-spacing:-.025em;line-height:1;font-variation-settings:'opsz' 144,'SOFT' 50",
    hlScale: 1.08,
    // For poster.mjs, which sets its own weights/sizes per poster.
    headVar: "font-variation-settings:'opsz' 144,'SOFT' 50;letter-spacing:-.025em",
    accentItalic: true,
  },
  // Inter, Schibsted, Mona Sans and Funnel were tried 2026-11-26; the sans ones still looked like Inter.
  plex: sans('Plex', 'PlexSans.ttf', { hw: 600, ls: '-.025em', min: 500, stretch: '85% 100%' }),
  newsreader: {
    ...sans('Plex', 'PlexSans.ttf', { stretch: '85% 100%' }),
    faces: `@font-face{font-family:Newsreader;font-weight:200 800;src:url(${own('Newsreader.ttf')});}@font-face{font-family:Plex;font-weight:100 900;font-stretch:85% 100%;src:url(${own('PlexSans.ttf')});}${anekFaces}`,
    head: 'Newsreader',
    hl: "font-family:Newsreader;font-weight:500;letter-spacing:-.02em;line-height:1;font-variation-settings:'opsz' 72",
    headVar: "letter-spacing:-.02em;font-variation-settings:'opsz' 72",
    hlScale: 1.1,
    accentItalic: true,
    minWeight: 400,
  },
  instrument: {
    faces: `@font-face{font-family:InstrSans;font-weight:400 700;font-stretch:75% 100%;src:url(${own('InstrumentSans.ttf')});}
@font-face{font-family:InstrSerif;font-style:normal;src:url(${own('InstrumentSerif.ttf')});}
@font-face{font-family:InstrSerif;font-style:italic;src:url(${own('InstrumentSerif-Italic.ttf')});}`,
    body: 'InstrSans',
    word: 'font-weight:700;letter-spacing:-.03em',
    eb: 'font-family:InstrSerif;font-style:italic;font-size:1.25em;letter-spacing:0',
    hl: 'font-family:InstrSerif;font-weight:400;letter-spacing:-.02em;line-height:.98',
    hlScale: 1.3,
  },
};

export function type(name) {
  // Newsreader + IBM Plex chosen 2026-11-26: Inter read as the default AI font, Fraunces as too decorative.
  const t = TYPES[name ?? process.env.POSTER_TYPE ?? 'newsreader'] ?? TYPES.anek;
  // Fall back to Anek if a downloaded font is missing.
  if (t !== TYPES.anek && !['BricolageGrotesque.ttf', 'Fraunces.ttf', 'InstrumentSans.ttf', 'PlexSans.ttf'].some(has)) return TYPES.anek;
  return t;
}

/**
 * One entry per poster. Hero images go in heroes/<id>.png (see concepts.md).
 * Text is placed in % of the photo band, so one setting serves both the 4:5
 * post and the 9:16 story. `\n` breaks a line. Optional `size` (px) per block.
 */
export const COMMON = {
  tags: ['Private', 'Offline', 'Free'],
  footer: [
    ['Designed', 'Khazana campaign'],
    ['Free', 'No ads, no paywall'],
    ['Get it', 'Google Play'],
    ['Save', 'For later'],
  ],
};

// Positions are % of the 4:5 photo band. anchor: start | end | center
// (which edge of the text sits on x). Tuned to the hero photos in heroes/.
export const POSTERS = [
  {
    id: '01', // safe on palm: object x 37–68 %, y 32–63 %
    text: [
      { t: 'Your money.', x: 30.5, y: 44, anchor: 'end', size: 52 },
      { t: 'Stays home.', x: 69.5, y: 44, size: 52 },
    ],
    sub: { t: 'No cloud. No server.\nEncrypted on your phone.', x: 69.8, y: 51.5 },
  },
  {
    id: '02', // piggy bank: object x 22–84 %, y 23–67 %
    text: [
      { t: 'Find the leak.', x: 6, y: 13 },
      { t: 'Fix it.', x: 6, y: 80 },
    ],
    sub: { t: 'Budgets that warn you\nbefore the month runs out.', x: 6.3, y: 86 },
  },
  {
    id: '03', // jar: object x 27–73 %
    text: [
      { t: 'Small\nsteps.', x: 25, y: 46, anchor: 'end', size: 60 },
      { t: 'Tall\ntree.', x: 75, y: 46, size: 60 },
    ],
    sub: { t: "Track every SIP and see where it's heading.", x: 50, y: 88, anchor: 'center' },
  },
  {
    id: '04', // dosa fills the frame, so shrink it and use the top band
    frame: { scale: 0.84, y: 15 },
    text: [
      { t: 'Split it.', x: 49, y: 11, anchor: 'end' },
      { t: 'Fairly.', x: 51, y: 11 },
    ],
    sub: { t: 'Who owes what, settled in one tap.', x: 50, y: 16.5, anchor: 'center' },
  },
  {
    id: '05', // lighthouse: x 28–52 %, beam to the right y 20–45 %, receipts from y 60 %
    text: [
      { t: 'Know\nyour', x: 26, y: 36, anchor: 'end' },
      { t: 'number.', x: 56, y: 50 },
    ],
    sub: { t: 'Everything you own and owe,\non one screen.', x: 56.3, y: 55.5 },
  },
];

// Series 2: lifestyle (people) posters. Copy is in concepts-lifestyle.md.
export const LIFESTYLE = [
  { id: '06', headline: "Nobody's peeking.", sub: 'Your money lives on your phone. Not on a server.', tagline: 'Private. Offline. Free.' },
  { id: '07', headline: 'Month-end. No panic?', sub: 'Budgets that see the end of the month coming.', tagline: 'Plan it. Keep it.' },
  { id: '08', headline: 'Who owes what?', sub: 'Split any bill and settle up in seconds.', tagline: 'Fair shares, no fights.' },
  { id: '09', headline: 'Started small. Look now.', sub: 'Track every SIP from the first ₹500.', tagline: 'Small steps add up.' },
  { id: '10', headline: 'Where do we stand?', sub: 'Everything you own and owe, on one screen.', tagline: 'Know your number.' },
];

// Series 3: problem → fix (Vaseline pattern). Prompts in concepts-fix.md.
// Same template as series 1: a question split around the machine, a bigger
// answer line lower right, and a sub. Positions are starting guesses; tune
// them once the photos are in.
// Photos are busy, so the question/answer sit in the top shade and the big
// line + sub in a deeper bottom shade.
const fix = (id, q, a, big, sub) => ({
  id, shade: [24, 52],
  text: [
    { t: q, x: 6, y: 13, size: 44 },
    { t: a, x: 94, y: 13, anchor: 'end', size: 44 },
    { t: big, x: 6, y: 77, size: 68 },
  ],
  sub: { t: sub, x: 6.2, y: 86, w: 640 },
});
// Plain emerald backdrop: everything fits in the empty top.
const plain = (id, q, a, big, sub) => ({
  id,
  text: [
    { t: q, x: 6, y: 13, size: 40 },
    { t: a, x: 94, y: 13, anchor: 'end', size: 40 },
    { t: big, x: 6, y: 25, size: 62 },
  ],
  sub: { t: sub, x: 6.2, y: 33, w: 640 },
});
// The AI drew a leaf on these badges; cover them with the real mark.
const BADGES = {
  '11': [{ x: 54, y: 31.9, w: 132, h: 50, r: 9, rot: -3 }],
  '12': [{ x: 44.5, y: 38.25, w: 102, h: 82, r: 38 }],
  '14': [{ x: 60.5, y: 27.8, w: 108, h: 66, r: 12, rot: -6 }],
  '15': [{ x: 85.4, y: 64.4, w: 92, h: 76, r: 20 }],
};
export const FIX = [
  fix('11', 'Messy spends?', 'Sorted.', 'Every rupee\nin its place.', 'Your spending, sorted on your phone.'),
  fix('12', 'Money slipping?', 'Stitched.', 'Budgets that\ncatch leaks.', 'Warns you before the month runs out.'),
  fix('13', 'Nothing growing?', 'Sow monthly.', 'Small sums.\nEvery month.', 'Track every SIP as it grows.'),
  fix('14', 'Who pays what?', 'Split. Done.', 'Fair to the\nlast rupee.', 'Settle any bill in one tap.'),
  fix('15', 'Foggy finances?', 'Clear view.', 'Know your\nnet worth.', 'Everything you own and owe, on one screen.'),
].map((p) => ({ ...p, badges: BADGES[p.id] }));

// Series 4: problem → fix on a plain emerald studio backdrop. Prompts in
// concepts-plain.md. Same layout as series 3.
export const PLAIN = [
  plain('16', 'Typing every\nspend?', 'Not anymore.', 'Captured\nfor you.', 'Spends picked up from your bank messages.'),
  plain('17', 'Forgotten\nsubscriptions?', 'Snip.', 'See every\nrepeat payment.', 'Know what renews, before it does.'),
  plain('18', 'Heavy EMIs?', 'Lighter\neach month.', 'See your\ndebt-free date.', 'Every loan and EMI, counting down.'),
  { ...plain('19', 'One bad month?', "You're covered.", 'Build your\nsafety net.', 'See how many months you could last.'),
    sub: { t: 'See how many months\nyou could last.', x: 6.2, y: 34, w: 400 } },
  plain('20', 'Dream too far?', 'Step by step.', 'Goals you\ncan climb.', 'Know how much to save each month.'),
];

// Series 5: "reach for it" (Yummy Milk pattern). Prompts in concepts-reach.md.
// screen.corners = the phone screen's corners in the photo (% of the 4:5
// band: tl, tr, br, bl), found with `node posters/find-screen.mjs <id>`.
// grow() pushes them out to undo the rounded-corner inset of that detection.
// Corners measured by find-screen.mjs (heroes/masks/corners.json).
import { readFileSync, existsSync } from 'node:fs';
const CJ = new URL('./heroes/masks/corners.json', import.meta.url);
const CORNERS = existsSync(CJ) ? JSON.parse(readFileSync(CJ, 'utf8')) : {};
const grow = (q, k = 0.045) => {
  const wpc = q[1][0] - q[0][0];
  const dx = wpc * k, dy = dx * 1122 / 1402;
  const s = [[-1, -1], [1, -1], [1, 1], [-1, 1]];
  return q.map(([x, y], i) => [+(x + s[i][0] * dx).toFixed(2), +(y + s[i][1] * dy).toFixed(2)]);
};
const r = (id, name, eyebrow, headline, sub, cta, corners, text, extra = {}) =>
  ({ id, screen: { name, theme: 'light', corners: CORNERS[id]?.q ?? CORNERS[id] ?? grow(corners), light: { ...CORNERS[id]?.light, ...extra.light }, mask: true, ...extra.screen }, eyebrow, headline, sub, cta, text, ink: extra.ink });
export const REACH = [
  r('21', 'dashboard', 'The first', 'Look of the day.', 'Your whole money picture, every morning.', 'Open Khazana',
    [[59, 27], [79.3, 26.8], [79.3, 64.7], [58.8, 64.7]], { x: 6, y: 28, w: 440 }),
  r('22', 'safety-net', 'Handed down', 'Saving runs in the family.', 'Months of safety, counted for you.', 'Start yours',
    [[37.3, 29], [57.1, 28.7], [57.6, 64.4], [37.4, 64.4]], { x: 6, y: 17, w: 700, size: 54 }),
  r('23', 'add', 'Festival season', 'Every spend, in the bag.', 'Add a spend in two taps.', 'Grab it free',
    [[40.9, 36], [59.4, 35.4], [61.6, 68.1], [41.9, 68.3]], { x: 94, y: 9.5, w: 620, anchor: 'end', size: 44 }),
  r('24', 'import', 'Pocket money', 'Tracked from day one.', 'Bring in your bank statement in one go.', 'Get Khazana',
    [[42.7, 38.6], [64.8, 40.2], [60.3, 78.5], [38.2, 76.9]], { x: 94, y: 12, w: 600, anchor: 'end', size: 50 },
    { ink: 'dark' }),
  r('25', 'score', 'Proud of you', 'Know your money score.', "One number for how you're doing.", 'Check yours',
    [[58.4, 22.3], [81.8, 23], [80.7, 65], [57.5, 65.1]], { x: 6, y: 18, w: 480, size: 52 }),
  r('26', 'import', 'All of it', 'In one place.', 'Banks, cards and investments, together.', 'Bring it in',
    [[71.1, 26.7], [93, 25.8], [89.6, 71.1], [70.9, 70.9]], { x: 6, y: 19, w: 560 }),
  r('27', 'dashboard', 'Airplane mode?', 'Still works.', 'No internet needed. Your data never leaves your phone.', 'Go offline',
    [[42.2, 22.9], [62.8, 22.9], [63.1, 61.6], [42.1, 61.7]], { x: 95, y: 36, w: 280, anchor: 'end', size: 50 }),
  r('28', 'safety-net', 'Rainy day?', 'Got you covered.', 'See how many months you could last.', 'Build your net',
    [[59, 34.2], [81.6, 34.3], [81.6, 78.6], [58.6, 78.5]], { x: 6, y: 18, w: 300, size: 46 }, { ink: 'dark' }),
];

// Series 6: tiny world, New Year 2027 (Winter-2026 pattern). Prompts in
// concepts-tiny.md. Headline upper-left with one *accent* word; on gold walls
// the type turns dark so it stays readable.
const DARK = { ink: '#111214', accent: '#0D3D2B', subColor: '#111214' };
const tiny = (id, wall, head, sub, extra = {}) => ({
  id, wall, weight: 500, flat: true, subColor: '#F5F5F7',
  text: [
    { t: 'NEW YEAR\n2027  //', x: 6, y: 13, size: 17 },
    { t: head, x: 6, y: 22, size: 64 },
  ],
  sub: { t: sub, x: 6.2, y: 29.5 },
  ...extra,
});
export const TINY = [
  tiny('29', '#1C6FFB', 'Sail Through\n*Month-End.*', 'Budgets that keep you afloat.'),
  tiny('30', '#1F5C46', 'Climb *Higher*\nEvery Month.', 'Small SIPs, steady steps.'),
  tiny('31', '#D5A94E', 'Fall-proof\nYour *2027.*', 'Build a safety net that holds.', DARK),
  tiny('32', '#1F5C46', 'Home Is Where\nYour Money *Stays.*', 'Offline. Encrypted. On your phone.'),
  tiny('33', '#D5A94E', 'Fair *Share.*\nEvery Time.', 'Split any bill to the last rupee.', DARK),
  tiny('34', '#1C6FFB', 'Know How *Tall*\nYou Stand.', 'Your net worth, in one view.', {
    // Stand-in corners until the photo is in.
    screen: { name: 'dashboard', theme: 'light', corners: [[50, 34], [80, 34], [80, 86], [50, 86]] },
  }),
];

// Series 7: "Tiny world on your phone" campaign (Pria + Tamzid references).
// Prompts in concepts-campaign.md. Photos go in heroes/41.png … 50.png; run
// `node posters/find-screen.mjs 41 …` once a photo is in so the real screen
// lands on the phone. `*word*` is the gold serif accent.
const c = (id, name, headline, sub, text = {}) => ({
  id, headline, sub, text,
  screen: CORNERS[id] ? { name, theme: 'light', corners: CORNERS[id].q ?? CORNERS[id], light: CORNERS[id].light, mask: true } : null,
});
export const CAMPAIGN = [
  c('41', 'transactions', 'Caught *every*\nspend.', 'Bank SMS turn into entries on their own.'),
  c('42', 'budget', 'Make it to\n*the 30th.*', 'Budgets that warn you before the month runs out.'),
  c('43', 'safety-net', '*Fall-proof*\nyour month.', 'See how many months you could last.'),
  c('44', 'sips', 'Small drops.\n*Big pot.*', 'Every SIP, tracked to the date.'),
  c('45', 'dashboard', 'Fair shares\n*only.*', 'Split any bill to the last rupee.'),
  c('46', 'score', 'Check-up\n*done.*', 'One score for your money, and why.'),
  c('47', 'import', 'Statements?\n*Slide right in.*', 'Import a PDF or CSV in one go.'),
  c('48', 'dashboard', 'Your money\n*stays home.*', 'Encrypted on your phone. No server.'),
  c('49', 'recurring', 'Snip\n*the renewals.*', 'See every repeat payment before it hits.'),
  c('50', 'dashboard', 'Know your\n*number.*', 'Everything you own and owe, on one screen.'),
];

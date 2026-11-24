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
    sub: { t: 'No cloud. No server.\nEncrypted on your phone.', x: 69.8, y: 50 },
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
const fix = (id, q, a, big, sub) => ({
  id,
  text: [
    { t: q, x: 6, y: 40, size: 46 },
    { t: a, x: 94, y: 40, anchor: 'end', size: 46 },
    { t: big, x: 94, y: 70, anchor: 'end', size: 76 },
  ],
  sub: { t: sub, x: 94, y: 81.5, anchor: 'end', w: 560 },
});
export const FIX = [
  fix('11', 'Messy spends?', 'Sorted.', 'Every rupee\nin its place.', 'Your spending, sorted on your phone.'),
  fix('12', 'Money slipping?', 'Stitched.', 'Budgets that\ncatch leaks.', 'Warns you before the month runs out.'),
  fix('13', 'Nothing growing?', 'Sow monthly.', 'Small sums.\nEvery month.', 'Track every SIP as it grows.'),
  fix('14', 'Who pays what?', 'Split. Done.', 'Fair to the\nlast rupee.', 'Settle any bill in one tap.'),
  fix('15', 'Foggy finances?', 'Clear view.', 'Know your\nnet worth.', 'Everything you own and owe, on one screen.'),
];

// Series 4: problem → fix on a plain emerald studio backdrop. Prompts in
// concepts-plain.md. Same layout as series 3.
export const PLAIN = [
  fix('16', 'Typing every\nspend?', 'Not anymore.', 'Captured\nfor you.', 'Spends picked up from your bank messages.'),
  fix('17', 'Forgotten\nsubscriptions?', 'Snip.', 'See every\nrepeat payment.', 'Know what renews, before it does.'),
  fix('18', 'Heavy EMIs?', 'Lighter\neach month.', 'See your\ndebt-free date.', 'Every loan and EMI, counting down.'),
  fix('19', 'One bad month?', "You're covered.", 'Build your\nsafety net.', 'See how many months you could last.'),
  fix('20', 'Dream too far?', 'Step by step.', 'Goals you\ncan climb.', 'Know how much to save each month.'),
];

// Series 5: "reach for it" (Yummy Milk pattern). Prompts in concepts-reach.md.
// screen.corners are the phone screen's four corners in the photo, in % of
// the 4:5 band: [top-left, top-right, bottom-right, bottom-left]. The values
// below are a tilted stand-in phone; set the real ones per photo.
const STANDIN = [[52, 30], [74, 32], [71, 78], [49, 76]];
const r = (id, name, theme, eyebrow, headline, sub, cta, text, ink) =>
  ({ id, screen: { name, theme, corners: STANDIN }, eyebrow, headline, sub, cta, text, ink });
const LEFT = { x: 6, y: 34, w: 400 };
export const REACH = [
  r('21', 'dashboard', 'light', 'The first', 'Look of the day.', 'Your whole money picture, every morning.', 'Open Khazana', LEFT),
  r('22', 'safety-net', 'light', 'Handed down', 'Saving runs in the family.', 'Months of safety, counted for you.', 'Start yours', LEFT),
  r('23', 'add', 'light', 'Festival season', 'Every spend, in the bag.', 'Add a spend in two taps.', 'Grab it free', LEFT),
  r('24', 'import', 'light', 'Pocket money', 'Tracked from day one.', 'Bring in your bank statement in one go.', 'Get Khazana', LEFT, 'dark'),
  r('25', 'score', 'light', 'Proud of you', 'Know your money score.', "One number for how you're doing.", 'Check yours', LEFT),
  r('26', 'import', 'dark', 'All of it', 'In one place.', 'Banks, cards and investments, together.', 'Bring it in', LEFT),
  r('27', 'dashboard', 'dark', 'Airplane mode?', 'Still works.', 'No internet needed. Your data never leaves your phone.', 'Go offline', LEFT),
  r('28', 'safety-net', 'dark', 'Rainy day?', 'Got you covered.', 'See how many months you could last.', 'Build your net', LEFT, 'dark'),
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

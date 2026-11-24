/**
 * One entry per poster. Hero images go in heroes/<id>.png (see concepts.md).
 *
 * Headline halves are placed in % of the canvas so the same config works for
 * the 4:5 post and the 9:16 story. `left` is anchored by its right edge
 * (it ends just before the object); `right` is anchored by its left edge.
 * Move them per poster once the real hero image is in.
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

export const POSTERS = [
  {
    id: '01',
    left: 'Your money.', right: 'Stays home.',
    sub: 'No cloud. No server. Encrypted on your phone.',
    leftAt: { x: 38, y: 47 }, rightAt: { x: 62, y: 47 },
  },
  {
    id: '02',
    left: 'Find the leak.', right: 'Fix it.',
    sub: 'Budgets that warn you before the month runs out.',
    leftAt: { x: 36, y: 44 }, rightAt: { x: 64, y: 44 },
  },
  {
    id: '03',
    left: 'Small steps.', right: 'Tall tree.',
    sub: "Track every SIP and see where it's heading.",
    leftAt: { x: 36, y: 56 }, rightAt: { x: 64, y: 56 },
  },
  {
    id: '04',
    left: 'Split it.', right: 'Fairly.',
    sub: 'Who owes what, settled in one tap.',
    leftAt: { x: 30, y: 50 }, rightAt: { x: 70, y: 50 },
  },
  {
    id: '05',
    left: 'Know your', right: 'number.',
    sub: 'Everything you own and owe, on one screen.',
    leftAt: { x: 38, y: 40 }, rightAt: { x: 62, y: 40 },
  },
];

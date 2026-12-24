// Twin of test/unit/bank_brand_test.dart. Both run the cases in
// __fixtures__/bank_brand_cases.json, a byte-identical copy of
// test/fixtures/bank_brand_cases.json (the Dart suite checks the copy).
import { readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { describe, expect, test } from 'vitest';
import { BANKS_WITH_LOGOS, LOGO_RATIO, bankForAccountName, cardLogoSize } from '@khazana/domain/bankBrand';
import { defaultBankProfiles } from '@khazana/domain/notificationParser';
import fixture from './__fixtures__/bank_brand_cases.json';

const REPO = resolve(__dirname, '../../..');

describe('bankForAccountName', () => {
  for (const c of fixture.cases) {
    test(c.name, () => expect(bankForAccountName(c.account)?.id ?? null).toBe(c.expect));
  }

  test('uses the same bank ids as the SMS parser', () => {
    const ids = new Set(defaultBankProfiles.map((p) => p.id));
    for (const id of BANKS_WITH_LOGOS) expect(ids.has(id)).toBe(true);
  });
});

describe('bundled bank logos', () => {
  // The master copy is assets/banks/; each web app serves its own copy from
  // public/banks/. A logo the code expects but no app ships would show as a
  // broken image, so every copy must exist and match the master byte for byte.
  for (const file of [...BANKS_WITH_LOGOS.flatMap((id) => [`${id}.png`, `${id}-card.png`]), 'CREDITS.txt']) {
    test(`${file} ships in both web apps`, () => {
      const master = readFileSync(resolve(REPO, 'assets/banks', file));
      for (const app of ['webapp', 'webapp-online']) {
        expect(readFileSync(resolve(REPO, app, 'public/banks', file)).equals(master)).toBe(true);
      }
    });
  }
});

describe('cardLogoSize', () => {
  // Same expectations as the Dart twin, so both apps size a logo alike.
  test.each([
    ['hdfc', 104, 17], ['boi', 55, 26], ['indusind', 120, 13], ['sbi', 73, 25], ['axis', 84, 21],
  ] as const)('%s is %ix%i', (id, width, height) => expect(cardLogoSize(id)).toEqual({ width, height }));

  test('banks without a logo get none', () => expect(cardLogoSize('kotak')).toBeNull());

  for (const id of BANKS_WITH_LOGOS) {
    test(`${id} ratio matches its PNG`, () => {
      // PNG header: width and height are big-endian at bytes 16 and 20.
      const png = readFileSync(resolve(REPO, 'assets/banks', `${id}-card.png`));
      expect(LOGO_RATIO[id]).toBeCloseTo(png.readUInt32BE(16) / png.readUInt32BE(20), 2);
    });
  }
});

// Twin of test/unit/card_art_test.dart. Both run the cases in
// __fixtures__/card_art_cases.json, a byte-identical copy of
// test/fixtures/card_art_cases.json (the Dart suite checks the copy).
import { describe, expect, test } from 'vitest';
import { BANK_BRANDS, bankForAccountName } from '@khazana/domain/bankBrand';
import { CARD_TINTS, cardTint, defaultCardArt, whiteContrast, type WalletKind } from '@khazana/domain/cardArt';
import fixture from './__fixtures__/card_art_cases.json';

describe('card design and colour', () => {
  for (const c of fixture.cases) {
    test(c.name, () => {
      const kind = c.kind as WalletKind;
      expect(defaultCardArt(kind)).toBe(c.art);
      expect(cardTint(kind, kind === 'cash' ? null : bankForAccountName(c.account))).toEqual(c.tint);
    });
  }
});

describe('white card text stays readable', () => {
  // The name and balance are white on the card; its lightest shade is `a`.
  for (const b of BANK_BRANDS) {
    test(`${b.id} colour`, () => expect(whiteContrast(cardTint('bank', b).a)).toBeGreaterThanOrEqual(4.5));
  }
  for (const [id, t] of Object.entries(CARD_TINTS)) {
    test(`${id} tint`, () => expect(whiteContrast(t.a)).toBeGreaterThanOrEqual(4.5));
  }
});

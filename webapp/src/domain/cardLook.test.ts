// Twin of test/unit/card_look_test.dart. Both run the cases in
// __fixtures__/card_look_cases.json, a byte-identical copy of
// test/fixtures/card_look_cases.json (the Dart suite checks the copy).
import { describe, expect, test } from 'vitest';
import { parseCardLooks, resolveCardLook, withCardLook, type CardLook } from '@khazana/domain/cardLook';
import type { WalletKind } from '@khazana/domain/cardArt';
import fixture from './__fixtures__/card_look_cases.json';

describe('resolveCardLook', () => {
  for (const c of fixture.resolve) {
    test(c.name, () => {
      const r = resolveCardLook(c.kind as WalletKind, c.account, c.look as CardLook);
      expect({ bank: r.bank?.id ?? null, art: r.art, tintA: r.tint.a }).toEqual(c.expect);
    });
  }
});

describe('parseCardLooks', () => {
  for (const c of fixture.parse) {
    test(c.name, () => expect(parseCardLooks(c.raw)).toEqual(c.expect));
  }

  test('a stored __proto__ key cannot reach the prototype', () => {
    const looks = parseCardLooks('{"__proto__":{"art":"metal"}}');
    expect(Object.getPrototypeOf(looks)).toBe(Object.prototype);
    expect(({} as Record<string, unknown>).art).toBeUndefined();
  });

  test('an oversized store is ignored', () => {
    expect(parseCardLooks(`{"a":{"art":"metal"},"pad":"${'x'.repeat(100_001)}"}`)).toEqual({});
  });
});

describe('withCardLook', () => {
  test('sets one card and leaves the others', () => {
    const next = withCardLook({ a: { art: 'metal' } }, 'b', { tint: 'teal' });
    expect(next).toEqual({ a: { art: 'metal' }, b: { tint: 'teal' } });
  });

  test('an empty look goes back to automatic', () => {
    expect(withCardLook({ a: { art: 'metal' } }, 'a', {})).toEqual({});
  });
});

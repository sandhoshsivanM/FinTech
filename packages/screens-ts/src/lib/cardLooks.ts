/**
 * The owner's card looks (bank, design, colour per account), kept through
 * lib/prefs like the other screen preferences. Never vault data: see
 * @khazana/domain/cardLook.
 *
 * One parsed copy is shared by every card on the page, and refreshed when this
 * tab saves a look or another tab does (the storage event).
 */
import { useSyncExternalStore } from 'react';
import { parseCardLooks, withCardLook, type CardLook } from '@khazana/domain/cardLook';
import { lsGet, lsSet } from './prefs';

export const CARD_LOOKS_KEY = 'khazana-card-looks';
const CHANGED = 'khazana-card-looks-changed';
const EMPTY: Record<string, CardLook> = {};

let cache: { raw: string | null; looks: Record<string, CardLook> } | null = null;

function snapshot(): Record<string, CardLook> {
  const raw = lsGet(CARD_LOOKS_KEY);
  if (!cache || cache.raw !== raw) cache = { raw, looks: parseCardLooks(raw) };
  return cache.looks;
}

function subscribe(onChange: () => void): () => void {
  if (typeof window === 'undefined') return () => {};
  const onStorage = (e: StorageEvent) => { if (e.key === CARD_LOOKS_KEY || e.key === null) onChange(); };
  window.addEventListener('storage', onStorage);
  window.addEventListener(CHANGED, onChange);
  return () => {
    window.removeEventListener('storage', onStorage);
    window.removeEventListener(CHANGED, onChange);
  };
}

/** Every saved look, keyed by account id. */
export function useCardLooks(): Record<string, CardLook> {
  return useSyncExternalStore(subscribe, snapshot, () => EMPTY);
}

/** Saves one card's look; an empty look goes back to automatic. */
export function saveCardLook(accountId: string, look: CardLook): void {
  lsSet(CARD_LOOKS_KEY, JSON.stringify(withCardLook(snapshot(), accountId, look)));
  if (typeof window !== 'undefined') window.dispatchEvent(new Event(CHANGED));
}

// Saved notification settings meeting a category that did not exist when they
// were saved. A new switch must start on, not silently off.
import { describe, test, expect, beforeEach } from 'vitest';
import { loadNotifyPrefs, saveNotifyPrefs, NOTIFY_PREFS_KEY } from './notifyPrefs';
import { DEFAULT_NOTIFY_PREFS } from '@khazana/domain/notificationScheduler';

beforeEach(() => localStorage.clear());

describe('notification prefs — categories added later', () => {
  test('prefs saved before "savings" existed get it switched on', () => {
    localStorage.setItem(NOTIFY_PREFS_KEY, JSON.stringify({ enabled: true, categories: ['budget', 'digest'] }));
    expect(loadNotifyPrefs().categories.sort()).toEqual(['budget', 'digest', 'savings']);
  });

  test('a category the user turned off stays off after a save', () => {
    saveNotifyPrefs({ ...DEFAULT_NOTIFY_PREFS, enabled: true, categories: ['budget'] });
    expect(loadNotifyPrefs().categories).toEqual(['budget']);
  });

  test('no saved prefs means the defaults, savings included', () => {
    expect(loadNotifyPrefs().categories).toContain('savings');
  });
});

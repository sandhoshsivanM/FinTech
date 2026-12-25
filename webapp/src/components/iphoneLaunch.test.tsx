import { describe, expect, it, vi, afterEach } from 'vitest';
import { isTyping, workerSettled } from './UpdateBanner';
import manifest from '@/app/manifest';

describe('reload on the PIN screen', () => {
  afterEach(() => { document.body.innerHTML = ''; vi.restoreAllMocks(); });

  it('counts a focused or filled field as typing', () => {
    document.body.innerHTML = '<input id="a" /><button id="b">x</button>';
    expect(isTyping()).toBe(false);
    (document.getElementById('a') as HTMLInputElement).focus();
    expect(isTyping()).toBe(true);
    (document.getElementById('b') as HTMLButtonElement).focus();
    (document.getElementById('a') as HTMLInputElement).value = '24';
    expect(isTyping()).toBe(true);
  });

  it('waits for a newer worker to finish installing before reloading', async () => {
    let listener: (() => void) | undefined;
    const w = { state: 'installing', addEventListener: (_: string, f: () => void) => { listener = f; } };
    vi.stubGlobal('navigator', { serviceWorker: { getRegistration: () => Promise.resolve({ installing: w }) } });
    let settled = false;
    const p = workerSettled(10_000).then(() => { settled = true; });
    await new Promise((r) => setTimeout(r, 0));
    expect(settled).toBe(false);
    w.state = 'activated';
    listener?.();
    await p;
    expect(settled).toBe(true);
    vi.unstubAllGlobals();
  });

  it('does not wait when no worker is installing', async () => {
    vi.stubGlobal('navigator', { serviceWorker: { getRegistration: () => Promise.resolve({}) } });
    await expect(workerSettled(10)).resolves.toBeUndefined();
    vi.unstubAllGlobals();
  });
});

describe('home-screen launch', () => {
  it('opens on the dashboard, not the blank hop at /', () => {
    expect(manifest().start_url).toBe('/dashboard/');
  });
});

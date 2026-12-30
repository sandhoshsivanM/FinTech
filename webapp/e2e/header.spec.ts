import { expect, test, type Page } from '@playwright/test';
import { createVaultWithSample, isolate, navigate, settle } from './support';

/**
 * The top bar must fit every phone, not only the 390px one the screenshots use.
 *
 * In a "Try demo" tab it also carried the Demo badge and Exit demo, and on
 * phones they printed over the bell, theme and privacy buttons. No screenshot
 * opens demo mode, so nothing caught it. This measures the boxes instead.
 */
const WIDTHS = [320, 360, 375, 390, 430, 479, 480, 768, 899, 900, 1024, 1440];
const PHONE_WIDTHS = [320, 360, 390];
const SCREENS = ['/dashboard/', '/transactions/', '/investments/', '/analytics/', '/reports/', '/settings/'];

async function openDemo(page: Page) {
  await page.goto('/demo/');
  await expect(page.getByRole('button', { name: 'Exit demo' }).filter({ visible: true })).toBeVisible({ timeout: 45_000 });
  await expect(page.getByRole('button', { name: 'Profile menu' })).toBeVisible();
}

/** Every pair of top-bar controls (or bare labels) that overlap, and any that leave the screen. */
const headerFaults = (page: Page) => page.evaluate(() => {
  const header = document.querySelector('header.sticky')!;
  const width = document.documentElement.clientWidth;
  const boxes = [...header.querySelectorAll<HTMLElement>('*')]
    .filter((el) => {
      const control = el.matches('button, a');
      const ownText = [...el.childNodes].some((n) => n.nodeType === Node.TEXT_NODE && n.textContent?.trim());
      const label = !el.closest('button, a') && ownText;
      const r = el.getBoundingClientRect();
      return (control || label) && !el.matches('.sr-only') && r.width > 0 && r.height > 0;
    })
    .map((el) => ({ name: (el.getAttribute('aria-label') ?? el.textContent ?? '').trim().slice(0, 24), r: el.getBoundingClientRect() }));
  const faults: string[] = [];
  boxes.forEach((a, i) => {
    if (a.r.left < -0.5 || a.r.right > width + 0.5) faults.push(`${a.name} is off screen`);
    for (const b of boxes.slice(i + 1)) {
      const x = Math.min(a.r.right, b.r.right) - Math.max(a.r.left, b.r.left);
      const y = Math.min(a.r.bottom, b.r.bottom) - Math.max(a.r.top, b.r.top);
      if (x > 1 && y > 1) faults.push(`${a.name} overlaps ${b.name} by ${Math.round(x)}px`);
    }
  });
  const bar = header.getBoundingClientRect();
  for (const b of boxes) if (b.r.top < bar.top - 0.5 || b.r.bottom > bar.bottom + 0.5) faults.push(`${b.name} is taller than the bar`);
  return faults;
});

const sidewaysScroll = (page: Page) =>
  page.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);

test.beforeEach(async ({ page, baseURL }, info) => {
  test.skip(info.project.name !== 'mobile-light', 'sets its own widths; once is enough');
  await isolate(page, baseURL!);
});

for (const mode of ['demo', 'normal'] as const) {
  for (const size of ['default', 'largest'] as const) {
    test(`${mode} vault, ${size} text: nothing overlaps at any width`, async ({ page }) => {
      test.setTimeout(120_000);
      if (size === 'largest') await page.addInitScript(() => localStorage.setItem('khazana-text-size', 'largest'));
      if (mode === 'demo') await openDemo(page);
      else await createVaultWithSample(page);
      await navigate(page, '/dashboard/');
      await settle(page);

      const faults: string[] = [];
      for (const width of WIDTHS) {
        await page.setViewportSize({ width, height: 800 });
        await settle(page);
        faults.push(...(await headerFaults(page)).map((f) => `${width}px: ${f}`));
        if (mode === 'demo') {
          // Exactly one copy of the way out, and all of it on screen.
          const exit = page.getByRole('button', { name: 'Exit demo' }).filter({ visible: true });
          await expect(exit).toHaveCount(1);
          await expect(exit).toBeInViewport({ ratio: 1 });
        }
      }
      for (const width of PHONE_WIDTHS) {
        await page.setViewportSize({ width, height: 800 });
        for (const path of SCREENS) {
          await navigate(page, path);
          await settle(page);
          const extra = await sidewaysScroll(page);
          if (extra > 0) faults.push(`${width}px: ${path} scrolls sideways by ${extra}px`);
        }
      }
      expect(faults).toEqual([]);
    });
  }
}

test('on a small phone the theme is changed from the profile menu', async ({ page }) => {
  await page.setViewportSize({ width: 360, height: 800 });
  await openDemo(page);
  const theme = page.getByRole('button', { name: /^Theme:/ }).filter({ visible: true });
  await expect(theme).toHaveCount(0);
  await page.getByRole('button', { name: 'Profile menu' }).click();
  await theme.click();
  await expect(page.locator('html')).toHaveAttribute('data-theme', 'light');
  await theme.click();
  await expect(page.locator('html')).toHaveAttribute('data-theme', 'dark');
});

test('Exit demo can be tapped on a small phone', async ({ page }) => {
  await page.setViewportSize({ width: 360, height: 800 });
  await openDemo(page);
  await page.getByRole('button', { name: 'Exit demo' }).filter({ visible: true }).click();
  await expect(page.getByPlaceholder('Create PIN')).toBeVisible({ timeout: 30_000 });
});

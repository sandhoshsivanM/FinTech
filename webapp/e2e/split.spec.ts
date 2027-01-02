import { expect, test } from '@playwright/test';
import { createVaultWithSample, isolate, navigate } from './support';

/** A split bill through the real app: encrypted vault, routing and all. */
test.beforeEach(async ({ page, baseURL }) => { await isolate(page, baseURL!); });

test('split a bill, get part of it back, then delete it', async ({ page }, info) => {
  test.skip(!/light/.test(info.project.name), 'behaviour does not depend on the theme');
  const shot = (name: string) => (process.env.SPLIT_SHOTS
    ? page.screenshot({ path: `${process.env.SPLIT_SHOTS}/${info.project.name}-${name}.png`, fullPage: true }) : null);
  await createVaultWithSample(page);
  await navigate(page, '/transactions/');
  await page.getByRole('link', { name: 'Split a bill' }).click();
  await page.getByLabel('Total you paid').fill('3000');
  await page.getByLabel('What for').fill('Dinner');
  for (const name of ['Ravi', 'Priya']) {
    await page.getByRole('button', { name: 'Add a person' }).click();
    await page.getByLabel('Name', { exact: true }).fill(name);
    await page.getByRole('button', { name: 'Add', exact: true }).click();
    await expect(page.getByRole('button', { name, exact: true })).toHaveAttribute('aria-pressed', 'true');
  }
  await page.getByLabel('Category of your share').selectOption({ label: 'Food' });
  await shot('form');
  await page.getByRole('button', { name: 'Save', exact: true }).click();

  await expect(page).toHaveURL(/transactions/);
  await navigate(page, '/accounts/');
  const owed = page.locator('section', { hasText: 'People who owe you' }).last();
  await expect(owed).toContainText('₹2,000');
  await expect(page.getByRole('link', { name: 'Split a bill' })).toHaveCount(0);
  await shot('accounts');

  await owed.getByRole('listitem').filter({ hasText: 'Ravi' }).getByRole('link', { name: 'Got back' }).click();
  await page.getByLabel('Amount', { exact: true }).fill('400');
  await page.getByLabel('To account').selectOption({ index: 1 });
  await page.getByRole('button', { name: 'Save Transfer' }).click();
  await expect(page).toHaveURL(/dashboard/);
  await navigate(page, '/accounts/');
  await expect(owed).toContainText('₹1,600');

  await navigate(page, '/transactions/');
  await page.getByPlaceholder(/Search merchant/).fill('Dinner');
  await expect(page.getByText('Dinner', { exact: true })).toBeVisible();
  await shot('activity');
  // On a phone a row is deleted by swiping; the confirmation is the same.
  if (info.project.name.startsWith('mobile')) return;
  await page.getByRole('button', { name: 'Delete transaction' }).first().click({ force: true });
  await page.getByRole('button', { name: 'Delete bill' }).click();
  await expect(page.getByText('No transactions found')).toBeVisible();
});

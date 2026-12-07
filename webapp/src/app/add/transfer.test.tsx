// Transfer mode on the add screen. The point of these is the boundary: a
// transfer must save as a Transfer record, never as a Txn, or every consumer
// that branches on income/expense will book it as spending.
import { describe, test, expect, beforeEach, vi } from 'vitest';
import { render, screen, cleanup } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { useApp } from '@/lib/store';
import type { Account } from '@khazana/domain/types';
import AddTransactionPage from '@khazana/screens/pages/add';
import { ConfirmProvider } from '@khazana/screens/components/Confirm';

/** The page asks for confirmation on high-impact edits, so it needs the host. */
const renderPage = () => render(<ConfirmProvider><AddTransactionPage /></ConfirmProvider>);

vi.mock('next/navigation', () => ({
  useRouter: () => ({ push: vi.fn(), back: vi.fn() }),
}));
vi.mock('next/link', () => ({
  default: ({ children, href }: { children: React.ReactNode; href: string }) => (
    <a href={typeof href === 'string' ? href : '#'}>{children}</a>
  ),
}));

const PROFILE = 'p1';
const acct = (id: string, name: string): Account => ({
  id, vaultId: 'v', profileId: PROFILE, name, type: 'asset', subtype: 'bank', openingBalance: '0',
});

let put: ReturnType<typeof vi.fn>;

function seed(accounts: Account[] = [acct('a1', 'HDFC Salary'), acct('a2', 'Emergency Fund')]) {
  put = vi.fn(async () => {});
  useApp.setState({
    activeProfileId: PROFILE,
    vaultId: 'v',
    accounts,
    categories: [{ id: 'c1', vaultId: 'v', name: 'Food', icon: 'Utensils' }],
    txns: [],
    transfers: [],
    ghost: false,
    currencyCode: 'INR',
    put: put as never,
  });
}

describe('add screen — transfers', () => {
  beforeEach(() => { cleanup(); seed(); });

  test('a transfer saves as a Transfer, not a transaction', async () => {
    const user = userEvent.setup();
    renderPage();

    await user.click(screen.getByRole('button', { name: 'Transfer' }));
    await user.type(screen.getByLabelText('Amount'), '25000');
    await user.selectOptions(screen.getByLabelText('From account'), 'a1');
    await user.selectOptions(screen.getByLabelText(/^To account/), 'a2');
    await user.click(screen.getByRole('button', { name: 'Save Transfer' }));

    expect(put).toHaveBeenCalledTimes(1);
    const [type, record] = put.mock.calls[0];
    expect(type).toBe('transfer');
    expect(record).toMatchObject({ amount: '25000.00', fromAccountId: 'a1', toAccountId: 'a2' });
    // No category, no type: the fields that would let it be read as spending.
    expect(record).not.toHaveProperty('categoryId');
    expect(record).not.toHaveProperty('type');
  });

  test('will not save a transfer to the same account', async () => {
    const user = userEvent.setup();
    renderPage();

    await user.click(screen.getByRole('button', { name: 'Transfer' }));
    await user.type(screen.getByLabelText('Amount'), '25000');
    await user.selectOptions(screen.getByLabelText('From account'), 'a1');
    await user.selectOptions(screen.getByLabelText(/^To account/), 'a1');

    expect(screen.getByRole('button', { name: 'Save Transfer' })).toBeDisabled();
    expect(screen.getByText('Pick a different account')).toBeInTheDocument();
  });

  test('a transfer needs both ends before it can be saved', async () => {
    const user = userEvent.setup();
    renderPage();
    await user.click(screen.getByRole('button', { name: 'Transfer' }));
    await user.type(screen.getByLabelText('Amount'), '500');
    expect(screen.getByRole('button', { name: 'Save Transfer' })).toBeDisabled();
  });

  test('an expense records the account it moved', async () => {
    const user = userEvent.setup();
    renderPage();

    await user.type(screen.getByLabelText('Amount'), '1200');
    await user.selectOptions(screen.getByLabelText(/^Account/), 'a2');
    await user.click(screen.getByRole('button', { name: 'Food' }));
    await user.click(screen.getByRole('button', { name: 'Save Transaction' }));

    const [type, record] = put.mock.calls[0];
    expect(type).toBe('txn');
    expect(record).toMatchObject({ type: 'expense', accountId: 'a2', categoryId: 'c1' });
  });

  test('with no accounts yet, a transaction still falls back to Cash', async () => {
    seed([]);
    const user = userEvent.setup();
    renderPage();

    await user.type(screen.getByLabelText('Amount'), '300');
    await user.click(screen.getByRole('button', { name: 'Food' }));
    await user.click(screen.getByRole('button', { name: 'Save Transaction' }));

    expect(put.mock.calls[0][1]).toMatchObject({ accountId: `acct-cash-${PROFILE}` });
  });
});

describe('add screen — money lent', () => {
  const person: Account = { ...acct('sar', 'Saravana'), subtype: 'receivable' };
  let del: ReturnType<typeof vi.fn>;

  beforeEach(() => {
    cleanup();
    seed([acct('a1', 'HDFC Salary'), acct('a2', 'Emergency Fund'), person]);
    del = vi.fn(async () => {});
    useApp.setState({ del: del as never });
  });

  test('people are offered as a separate group on both ends of a transfer', async () => {
    const user = userEvent.setup();
    renderPage();
    await user.click(screen.getByRole('button', { name: 'Transfer' }));
    const to = screen.getByLabelText(/^To account/);
    const group = to.querySelector('optgroup[label="People who owe you"]');
    expect(group?.textContent).toContain('Saravana');
    expect(screen.getByLabelText('From account').querySelector('optgroup')).not.toBeNull();
  });

  test('?to= presets the person, so Lend is one amount away', async () => {
    window.history.replaceState(null, '', '/add?mode=transfer&to=sar');
    try {
      const user = userEvent.setup();
      renderPage();
      expect(screen.getByLabelText(/^To account/)).toHaveValue('sar');
      await user.type(screen.getByLabelText('Amount'), '2700');
      await user.selectOptions(screen.getByLabelText('From account'), 'a1');
      await user.click(screen.getByRole('button', { name: 'Save Transfer' }));
      expect(put.mock.calls[0]).toEqual(['transfer', expect.objectContaining({ fromAccountId: 'a1', toAccountId: 'sar' })]);
    } finally {
      window.history.replaceState(null, '', '/');
    }
  });

  test('?from= presets the person as the source for Got back', () => {
    window.history.replaceState(null, '', '/add?mode=transfer&from=sar');
    try {
      renderPage();
      expect(screen.getByLabelText('From account')).toHaveValue('sar');
    } finally {
      window.history.replaceState(null, '', '/');
    }
  });

  test('an expense re-recorded as money lent becomes a transfer and the expense goes', async () => {
    useApp.setState({
      txns: [{
        id: 't1', vaultId: 'v', profileId: PROFILE, amount: '2700', type: 'expense',
        categoryId: 'c1', date: Date.UTC(2026, 10, 12), createdAt: 0, accountId: 'a1', merchant: 'Saravana kadan',
      }],
    });
    window.history.replaceState(null, '', '/add?id=t1');
    try {
      const user = userEvent.setup();
      renderPage();
      await user.click(screen.getByRole('button', { name: 'This was money I lent' }));
      expect(screen.getByRole('status')).toHaveTextContent(/money lent/);
      await user.selectOptions(screen.getByLabelText(/^To account/), 'sar');
      await user.click(screen.getByRole('button', { name: 'Save Transfer' }));

      const [type, record] = put.mock.calls[0];
      expect(type).toBe('transfer');
      expect(record).toMatchObject({ amount: '2700.00', fromAccountId: 'a1', toAccountId: 'sar' });
      expect(record.id).not.toBe('t1');
      expect(del).toHaveBeenCalledWith('txn', 't1');
    } finally {
      window.history.replaceState(null, '', '/');
    }
  });

  test('the convert offer is only on an expense being edited', () => {
    renderPage();
    expect(screen.queryByRole('button', { name: 'This was money I lent' })).toBeNull();
  });
});

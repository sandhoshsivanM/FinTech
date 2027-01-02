// Splitting a bill you paid, and the two places it changes: correcting an entry
// that is part of a bill, and paying back more than is owed.
import { beforeEach, describe, expect, test, vi } from 'vitest';
import { cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { useApp } from '@/lib/store';
import { ConfirmProvider } from '@khazana/screens/components/Confirm';
import type { Account, SplitBill, Transfer, Txn } from '@khazana/domain/types';
import SplitPage from '@khazana/screens/pages/split';
import AddPage from '@khazana/screens/pages/add';
import TransactionsPage from '@khazana/screens/pages/transactions';

const router = { push: vi.fn(), back: vi.fn(), replace: vi.fn() };
vi.mock('next/navigation', () => ({ useRouter: () => router }));
vi.mock('next/link', () => ({
  default: ({ children, href }: { children: React.ReactNode; href: string }) => <a href={href}>{children}</a>,
}));

type AppPatch = Partial<Parameters<typeof useApp.setState>[0]>;
const acct = (id: string, name: string, subtype: string): Account =>
  ({ id, vaultId: 'v', profileId: 'p', name, type: 'asset', subtype, openingBalance: '0' });
const accounts = [acct('bank', 'HDFC', 'bank'), acct('ravi', 'Ravi', 'receivable'), acct('priya', 'Priya', 'receivable')];
const DAY = new Date(2027, 0, 2, 20, 15).getTime();
const mine: Txn = { id: 't', vaultId: 'v', amount: '33.34', type: 'expense', categoryId: 'food', merchant: 'Tea', accountId: 'bank', date: DAY, createdAt: 1 };
const share = (id: string, to: string): Transfer =>
  ({ id, vaultId: 'v', amount: '33.33', fromAccountId: 'bank', toAccountId: to, note: 'Tea', date: DAY, createdAt: 1, splitBillId: 'b' });
const bill: SplitBill = { id: 'b', vaultId: 'v', title: 'Tea', amount: '100.00', accountId: 'bank', txnId: 't', date: DAY, createdAt: 1 };

const putMany = vi.fn<(p: { type: string; value: Record<string, unknown> }[], r: unknown[]) => Promise<void>>(async () => {});
const put = vi.fn(async () => {});
const del = vi.fn(async () => {});
const at = (query: string) => window.history.replaceState(null, '', `/${query}`);

beforeEach(() => {
  cleanup();
  vi.clearAllMocks();
  localStorage.clear();
  at('');
  useApp.setState({
    vaultId: 'v', activeProfileId: 'p', ghost: false, currencyCode: 'INR', accounts, postings: [], budgets: [], pendingCaptures: [],
    categories: [{ id: 'food', vaultId: 'v', name: 'Food' }], txns: [], transfers: [], splitBills: [], put, putMany, del,
  } as AppPatch);
});
const withBill = () => useApp.setState({ txns: [mine], transfers: [share('x', 'ravi'), share('y', 'priya')], splitBills: [bill] } as AppPatch);
const show = (page: React.ReactElement) => render(<ConfirmProvider>{page}</ConfirmProvider>);
const amounts = () => putMany.mock.calls[0][0].map((p) => [p.type, p.value.amount]);

describe('Split a bill', () => {
  test('splits equally, to the paisa', async () => {
    const user = userEvent.setup();
    show(<SplitPage />);
    await user.type(screen.getByLabelText('Total you paid'), '100');
    await user.type(screen.getByLabelText('What for'), 'Tea');
    await user.click(screen.getByRole('button', { name: 'Ravi' }));
    await user.click(screen.getByRole('button', { name: 'Priya' }));
    fireEvent.change(screen.getByLabelText('Category of your share'), { target: { value: 'food' } });
    await user.click(screen.getByRole('button', { name: 'Save' }));
    await waitFor(() => expect(putMany).toHaveBeenCalled());
    expect(amounts()).toEqual([['txn', '33.34'], ['transfer', '33.33'], ['transfer', '33.33'], ['splitBill', '100.00']]);
    expect(router.push).toHaveBeenCalledWith('/transactions');
  });

  test('amounts that do not add up say so and save nothing', async () => {
    const user = userEvent.setup();
    show(<SplitPage />);
    await user.type(screen.getByLabelText('Total you paid'), '100');
    await user.type(screen.getByLabelText('What for'), 'Tea');
    await user.click(screen.getByRole('button', { name: 'Ravi' }));
    await user.click(screen.getByText('By amount'));
    await user.clear(screen.getByLabelText("Ravi's share"));
    await user.type(screen.getByLabelText("Ravi's share"), '20');
    expect(screen.getByRole('status')).toHaveTextContent('30.00 still to share out');
    await user.click(screen.getByRole('button', { name: 'Save' }));
    expect(screen.getByRole('alert')).toHaveTextContent('do not add up');
    expect(putMany).not.toHaveBeenCalled();
  });

  test('adding someone who is already there reuses them', async () => {
    const user = userEvent.setup();
    show(<SplitPage />);
    await user.click(screen.getByRole('button', { name: 'Add a person' }));
    await user.type(screen.getByLabelText('Name'), 'ravi');
    await user.click(screen.getByRole('button', { name: 'Add' }));
    expect(screen.getByRole('button', { name: 'Ravi' })).toHaveAttribute('aria-pressed', 'true');
    expect(put).not.toHaveBeenCalled();
  });

  test('a corrected bill divides again and keeps its ids and time', async () => {
    withBill();
    at('?id=b');
    const user = userEvent.setup();
    show(<SplitPage />);
    const total = await screen.findByDisplayValue('100.00');
    await user.clear(total);
    await user.type(total, '300');
    await user.click(screen.getByRole('button', { name: 'Save' }));
    await waitFor(() => expect(putMany).toHaveBeenCalled());
    const puts = putMany.mock.calls[0][0];
    expect(puts.map((p) => [p.value.id, p.value.amount])).toEqual([['t', '100.00'], ['x', '100.00'], ['y', '100.00'], ['b', '300.00']]);
    expect(puts.every((p) => p.value.date === DAY)).toBe(true);
  });

  test('a recorded expense fills the form in', async () => {
    useApp.setState({ txns: [{ ...mine, amount: '3000' }] } as AppPatch);
    at('?from=t');
    show(<SplitPage />);
    expect(await screen.findByDisplayValue('3000')).toBeInTheDocument();
    expect(screen.getByLabelText('What for')).toHaveValue('Tea');
  });
});

describe('around a bill', () => {
  test('editing one part opens the bill instead', async () => {
    withBill();
    at('?id=x');
    show(<AddPage />);
    await waitFor(() => expect(router.replace).toHaveBeenCalledWith('/split?id=b'));
  });

  test('deleting one part warns that the bill goes', async () => {
    withBill();
    show(<TransactionsPage />);
    await userEvent.click(screen.getAllByRole('button', { name: 'Delete transaction' })[0]);
    expect(await screen.findByText('Delete the whole Tea bill?')).toBeInTheDocument();
    await userEvent.click(screen.getByRole('button', { name: 'Delete bill' }));
    await waitFor(() => expect(del).toHaveBeenCalledWith('txn', 't'));
  });

  test('a repayment above what is owed is refused', async () => {
    useApp.setState({ postings: [{ id: 'l:dr', vaultId: 'v', entryId: 'l', accountId: 'ravi', amount: '400' }] } as AppPatch);
    at('?mode=transfer&from=ravi&to=bank');
    show(<AddPage />);
    const amount = screen.getByLabelText('Amount');
    await userEvent.type(amount, '500');
    await userEvent.click(screen.getByRole('button', { name: 'Save Transfer' }));
    expect(await screen.findByRole('alert')).toHaveTextContent(/Ravi owes you ₹400/);
    expect(put).not.toHaveBeenCalled();
    await userEvent.clear(amount);
    await userEvent.type(amount, '400');
    await userEvent.click(screen.getByRole('button', { name: 'Save Transfer' }));
    await waitFor(() => expect(put).toHaveBeenCalled());
  });
});

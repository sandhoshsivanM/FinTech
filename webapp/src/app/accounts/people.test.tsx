// "People who owe you": money lent lives on a receivable account per person,
// so it is kept out of cash and never read as spending.
import { describe, test, expect, beforeEach, vi } from 'vitest';
import { render, screen, cleanup, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { useApp } from '@/lib/store';
import { ConfirmProvider } from '@khazana/screens/components/Confirm';
import type { Account, Posting } from '@khazana/domain/types';
import AccountsPage from '@khazana/screens/pages/accounts';

vi.mock('next/link', () => ({
  default: ({ children, href }: { children: React.ReactNode; href: string }) => (
    <a href={typeof href === 'string' ? href : '#'}>{children}</a>
  ),
}));

const PROFILE = 'p1';
const acct = (id: string, name: string, subtype = 'bank', opening = '0'): Account => ({
  id, vaultId: 'v', profileId: PROFILE, name, type: 'asset', subtype, openingBalance: opening,
});
const leg = (entryId: string, accountId: string, amount: string): Posting => ({
  id: `${entryId}:${amount.startsWith('-') ? 'cr' : 'dr'}`,
  vaultId: 'v', profileId: PROFILE, entryId, accountId, amount,
});

let put: ReturnType<typeof vi.fn>;
function seed(accounts: Account[], postings: Posting[] = []) {
  put = vi.fn(async () => {});
  useApp.setState({
    activeProfileId: PROFILE, vaultId: 'v', accounts, postings,
    txns: [], transfers: [], ghost: false, currencyCode: 'INR', put: put as never,
  });
}

const section = () => screen.getByText('People who owe you').closest('section') as HTMLElement;
const renderPage = () => render(<ConfirmProvider><AccountsPage /></ConfirmProvider>);

describe('Accounts — people who owe you', () => {
  beforeEach(() => { cleanup(); Element.prototype.scrollIntoView = vi.fn(); });

  test('a loan shows as money to get back, with lend and got-back links', () => {
    seed(
      [acct('bank', 'HDFC', 'bank', '50000'), acct('sar', 'Saravana', 'receivable')],
      [leg('l1', 'bank', '-2700'), leg('l1', 'sar', '2700')],
    );
    renderPage();
    const box = within(section());
    expect(box.getByText('Saravana')).toBeInTheDocument();
    expect(box.getByText('To get back')).toBeInTheDocument();
    expect(box.getAllByText(/2,700/).length).toBeGreaterThan(0);
    expect(box.getByRole('link', { name: 'Lend' })).toHaveAttribute('href', '/add?mode=transfer&to=sar');
    expect(box.getByRole('link', { name: 'Got back' })).toHaveAttribute('href', '/add?mode=transfer&from=sar');
  });

  test('splitting a bill is not offered here; it lives on Cash Flow', () => {
    seed([acct('bank', 'HDFC')]);
    renderPage();
    expect(screen.queryByRole('link', { name: /split a bill/i })).toBeNull();
  });

  test('a person is not listed among bank and cash accounts', () => {
    seed([acct('bank', 'HDFC'), acct('sar', 'Saravana', 'receivable')]);
    renderPage();
    expect(screen.getAllByText('Saravana')).toHaveLength(1);
  });

  test('once repaid there is nothing to get back', () => {
    seed(
      [acct('bank', 'HDFC'), acct('sar', 'Saravana', 'receivable')],
      [leg('l1', 'bank', '-2700'), leg('l1', 'sar', '2700'), leg('r1', 'sar', '-2700'), leg('r1', 'bank', '2700')],
    );
    renderPage();
    const box = within(section());
    expect(box.getByText('All settled')).toBeInTheDocument();
    expect(box.queryByRole('link', { name: 'Got back' })).toBeNull();
  });

  test('adding a person saves a receivable account', async () => {
    seed([acct('bank', 'HDFC')]);
    const user = userEvent.setup();
    renderPage();
    await user.click(screen.getByRole('button', { name: /Add a person/ }));
    await user.type(screen.getByLabelText('Who'), '  Saravana ');
    await user.click(screen.getByRole('button', { name: 'Add person' }));
    expect(put).toHaveBeenCalledWith('account', expect.objectContaining({
      name: 'Saravana', type: 'asset', subtype: 'receivable', openingBalance: '0',
    }));
  });
});

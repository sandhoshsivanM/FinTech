// The Budget page's "What counts as a want" section, and the dashboard card
// that reads it.
import { describe, test, expect, beforeEach, vi } from 'vitest';
import { render, screen, cleanup, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { useApp } from '@/lib/store';
import BudgetPage from '@khazana/screens/pages/budget';
import { SavingsGuardCard } from '@khazana/screens/components/home/SavingsGuardCard';
import { ConfirmProvider } from '@khazana/screens/components/Confirm';
import type { Category, Goal, Txn } from '@khazana/domain/types';

vi.mock('next/link', () => ({
  default: ({ children, href }: { children: React.ReactNode; href: string }) => <a href={href}>{children}</a>,
}));

const cat = (id: string, name: string, kind?: Category['kind']): Category => ({ id, vaultId: 'v', name, kind });
const DAY = 86_400_000;
const today = new Date();
const thisMonth = (d: number) => new Date(today.getFullYear(), today.getMonth(), d, 0, 0, 1).getTime();
const txn = (id: string, amount: string, type: Txn['type'], categoryId: string, date: number, accountId = 'bank'): Txn => ({
  id, vaultId: 'v', amount, type, categoryId, date, createdAt: date, accountId,
});

function seed(over: Partial<Parameters<typeof useApp.setState>[0]> = {}) {
  useApp.setState({
    txns: [], categories: [], budgets: [], goals: [], recurring: [],
    ghost: false, currencyCode: 'INR', vaultId: 'v',
    ...over,
  });
}

beforeEach(cleanup);

describe('Budget — what counts as a want', () => {
  test('built-in categories start with a label and the choice is saved', async () => {
    const put = vi.fn(async () => {});
    seed({ categories: [cat('c-food', 'Food'), cat('c-rent', 'Rent')], put } as never);
    const user = userEvent.setup();
    render(<ConfirmProvider><BudgetPage /></ConfirmProvider>);

    const row = screen.getByText('Food').closest('li')!;
    expect(within(row).getByRole('button', { name: 'Want' })).toHaveAttribute('aria-pressed', 'true');
    await user.click(within(row).getByRole('button', { name: 'Need' }));
    expect(put).toHaveBeenCalledWith('category', expect.objectContaining({ id: 'c-food', kind: 'need' }));
  });

  test('a want with no monthly limit is flagged', () => {
    seed({ categories: [cat('c-shop', 'Shopping'), cat('c-rent', 'Rent')] });
    render(<ConfirmProvider><BudgetPage /></ConfirmProvider>);
    expect(within(screen.getByText('Shopping').closest('li')!).getByText(/No limit yet/)).toBeInTheDocument();
    expect(within(screen.getByText('Rent').closest('li')!).queryByText(/No limit yet/)).toBeNull();
  });

  test('an income-only category is not offered a label', () => {
    seed({
      categories: [cat('c-sal', 'Salary'), cat('c-food', 'Food')],
      txns: [txn('s', '35000', 'income', 'c-sal', Date.now() - DAY)],
    });
    render(<ConfirmProvider><BudgetPage /></ConfirmProvider>);
    const section = screen.getByText('What counts as a want').closest('div')!.parentElement!;
    expect(within(section).queryByText('Salary')).toBeNull();
  });
});

describe('Savings this month card', () => {
  const ef: Goal = { id: 'g', vaultId: 'v', name: 'Emergency Fund', goalType: 'emergency_fund', targetAmount: '100000', currentAmount: '0', accountId: 'ef' };

  test('on track when spending fits inside income, with wants totalled', async () => {
    seed({
      categories: [cat('c-food', 'Food'), cat('c-rent', 'Rent')],
      txns: [
        txn('i', '35000', 'income', 'c-sal', thisMonth(1)),
        txn('a', '400', 'expense', 'c-food', thisMonth(1)),
        txn('b', '9000', 'expense', 'c-rent', thisMonth(1)),
      ],
    });
    render(<SavingsGuardCard />);
    expect(await screen.findByTestId('savings-guard-status')).toHaveAttribute('data-status', 'ok');
    expect(screen.getByText('Spent on wants').nextSibling).toHaveTextContent('400');
  });

  test('spending paid from the emergency fund turns it to "using savings"', async () => {
    seed({
      goals: [ef],
      categories: [cat('c-shop', 'Shopping')],
      txns: [
        txn('i', '35000', 'income', 'c-sal', thisMonth(1)),
        txn('r', '18000', 'expense', 'c-shop', thisMonth(1), 'ef'),
      ],
    });
    render(<SavingsGuardCard />);
    expect(await screen.findByTestId('savings-guard-status')).toHaveAttribute('data-status', 'drawing');
    expect(screen.getByText(/Paid from your Emergency Fund/)).toBeInTheDocument();
  });
});

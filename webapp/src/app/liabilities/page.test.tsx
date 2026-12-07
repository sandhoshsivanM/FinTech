// The Liabilities page with pay-later loans, due days and the cost panel.
// The clock is pinned (Date only; timers stay real) so due dates are stable.
import { describe, test, expect, beforeEach, afterEach, vi } from 'vitest';
import { render, screen, cleanup } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { useApp } from '@/lib/store';
import LiabilitiesPage from '@khazana/screens/pages/liabilities';
import { SavingsGuardCard } from '@khazana/screens/components/home/SavingsGuardCard';
import { ConfirmProvider } from '@khazana/screens/components/Confirm';
import type { Liability, RecurringRule, Txn } from '@khazana/domain/types';

vi.mock('next/link', () => ({
  default: ({ children, href }: { children: React.ReactNode; href: string }) => <a href={href}>{children}</a>,
}));

const NOW = new Date(2026, 11, 7, 10, 0, 0); // 7 Dec 2026, 10:00 local
const at = (d: number) => new Date(2026, 11, d, 9).getTime();
const L = (over: Partial<Liability>): Liability => ({
  id: 'l', vaultId: 'v', name: 'Loan', kind: 'loan', principal: '0', aprPct: '0', ...over,
});
const txn = (id: string, amount: string, type: Txn['type'], date: number): Txn => ({
  id, vaultId: 'v', amount, type, categoryId: 'c', date, createdAt: date, accountId: 'bank',
});

let put: ReturnType<typeof vi.fn>;
function seed(over: Partial<Parameters<typeof useApp.setState>[0]> = {}) {
  put = vi.fn(async () => {});
  useApp.setState({
    liabilities: [], txns: [], recurring: [], goals: [], categories: [], accounts: [], postings: [],
    ghost: false, currencyCode: 'INR', vaultId: 'v', put: put as never,
    ...over,
  });
}
const renderPage = () => render(<ConfirmProvider><LiabilitiesPage /></ConfirmProvider>);

beforeEach(() => {
  cleanup();
  vi.useFakeTimers({ toFake: ['Date'] });
  vi.setSystemTime(NOW);
});
afterEach(() => vi.useRealTimers());

describe('Liabilities — pay later and due dates', () => {
  test('rows say when the next payment is due; pay-later is totted up', async () => {
    seed({
      liabilities: [
        L({ id: 's', name: 'Phone', lender: 'Snapmint', kind: 'bnpl', principal: '2333', emiAmount: '1167', dueDay: 5, instalmentsLeft: 2 }),
        L({ id: 'a', name: 'Axio', kind: 'bnpl', principal: '1970', dueDay: 25, instalmentsLeft: 2 }),
        L({ id: 'c', name: 'Axis card', kind: 'credit_card', principal: '8000', aprPct: '42', dueDay: 20 }),
      ],
    });
    renderPage();
    const next = await screen.findAllByTestId('liability-next');
    expect(next.map((n) => n.textContent)).toEqual([
      'Next: ₹1,167.00 on 05/01/2027 · 2 left',
      'Next: ₹985.00 on 25/12/2026 · 2 left',
      'Pay ₹8,000.00 in full by 20/12/2026',
    ]);
    expect(screen.getByTestId('pay-later-open')).toHaveTextContent('Pay-later open · 2 · ₹4,303.00');
    expect(screen.getAllByText('Pay later')).toHaveLength(2);
    expect(screen.getByText(/Snapmint/)).toBeInTheDocument();
  });

  test('a new pay-later loan shows its cost before saving, then saves its due day', async () => {
    seed({ liabilities: [L({ id: 'a', name: 'Axio', kind: 'bnpl', principal: '1970', emiAmount: '985', instalmentsLeft: 2, dueDay: 25 })] });
    const user = userEvent.setup();
    renderPage();
    await user.click(screen.getAllByRole('button', { name: /Add Liability/ })[0]);
    await user.type(screen.getByLabelText('Name'), 'Earbuds');
    await user.click(screen.getByRole('button', { name: 'Pay later' }));
    await user.type(screen.getByLabelText('Outstanding Balance'), '3499');
    await user.type(screen.getByLabelText(/^Instalments left/), '3');
    await user.type(screen.getByLabelText(/^Due day/), '5');

    const panel = await screen.findByTestId('loan-impact');
    expect(panel).toHaveTextContent('₹1,166.33 a month for 3 months · no extra cost');
    expect(panel).toHaveTextContent('EMIs a month: ₹985.00 → ₹2,151.33');

    await user.click(screen.getByRole('button', { name: /Save/ }));
    expect(put).toHaveBeenCalledWith('liability', expect.objectContaining({
      name: 'Earbuds', kind: 'bnpl', principal: '3499', aprPct: '0', instalmentsLeft: 3, dueDay: 5,
    }));
  });

  test('a loan that would tip the month into savings says so', async () => {
    // ₹10,000 in, ₹9,500 already out: on track, until a ₹2,000 EMI on the 20th.
    seed({ txns: [txn('i', '10000', 'income', at(1)), txn('e', '9500', 'expense', at(2))] });
    const user = userEvent.setup();
    renderPage();
    await user.click(screen.getAllByRole('button', { name: /Add Liability/ })[0]);
    await user.type(screen.getByLabelText('Name'), 'TV');
    await user.click(screen.getByRole('button', { name: 'Pay later' }));
    await user.type(screen.getByLabelText('Outstanding Balance'), '6000');
    await user.type(screen.getByLabelText(/^EMI/), '2000');
    await user.type(screen.getByLabelText(/^Instalments left/), '3');
    await user.type(screen.getByLabelText(/^Due day/), '20');

    const panel = await screen.findByTestId('loan-impact');
    expect(panel).toHaveAttribute('data-turns', 'drawing');
    expect(panel).toHaveTextContent('This would push this month into your savings.');
  });

  test('an EMI a recurring rule already covers is named, not counted twice', async () => {
    const rule: RecurringRule = {
      id: 'r', vaultId: 'v', amount: '1167', type: 'expense', categoryId: 'c',
      frequency: 'monthly', nextRun: at(15), merchant: 'Snapmint EMI',
    };
    seed({ recurring: [rule] });
    const user = userEvent.setup();
    renderPage();
    await user.click(screen.getAllByRole('button', { name: /Add Liability/ })[0]);
    await user.type(screen.getByLabelText('Name'), 'Phone');
    await user.click(screen.getByRole('button', { name: 'Pay later' }));
    await user.type(screen.getByLabelText(/^Lender/), 'Snapmint');
    await user.type(screen.getByLabelText('Outstanding Balance'), '2333');
    await user.type(screen.getByLabelText(/^Instalments left/), '2');
    expect(await screen.findByTestId('loan-impact')).toHaveTextContent('Your recurring “Snapmint EMI” already covers this');
  });
});

describe('Savings card — EMIs still due', () => {
  test('lists loan EMIs due before month end, not card bills', async () => {
    seed({
      txns: [txn('i', '50000', 'income', at(1))],
      liabilities: [
        L({ id: 's', name: 'Snapmint', kind: 'bnpl', principal: '2333', emiAmount: '1167', dueDay: 15, instalmentsLeft: 2 }),
        L({ id: 'c', name: 'Card', kind: 'credit_card', principal: '8000', dueDay: 20 }),
      ],
    });
    render(<SavingsGuardCard />);
    // next/link is mocked to a bare <a>, so the row is found by its label.
    const row = (await screen.findByText('EMIs still due this month')).closest('a')!;
    expect(row).toHaveTextContent('EMIs still due this month₹1,167.00');
    expect(row).toHaveAttribute('href', '/liabilities');
  });
});

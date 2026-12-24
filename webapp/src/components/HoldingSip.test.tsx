// Adding a fund bought by SIP is one form: the units already owned and the
// plan for the months ahead, saved together.
import { test, expect, beforeEach, afterEach, vi } from 'vitest';
import { render, screen, cleanup, fireEvent } from '@testing-library/react';
import { useApp } from '@/lib/store';
import { ConfirmProvider } from '@khazana/screens/components/Confirm';
import { HoldingForm } from '@khazana/screens/components/HoldingEditor';

type AppPatch = Partial<Parameters<typeof useApp.setState>[0]>;

const saved: { type: string; value: Record<string, unknown> }[] = [];
const put = vi.fn(async (type: string, value: Record<string, unknown>) => { saved.push({ type, value }); });

beforeEach(() => {
  cleanup();
  saved.length = 0;
  put.mockClear();
  vi.useFakeTimers({ toFake: ['Date'] });
  vi.setSystemTime(new Date(2026, 11, 24, 10));
  useApp.setState({ vaultId: 'v', activeProfileId: 'p1', put, holdings: [] } as AppPatch);
});
afterEach(() => vi.useRealTimers());

const renderForm = () => render(<ConfirmProvider><HoldingForm onDone={() => {}} /></ConfirmProvider>);

const fillFund = () => {
  fireEvent.change(screen.getByPlaceholderText('RELIANCE'), { target: { value: 'PPFAS-FLEXI' } });
  fireEvent.change(screen.getByPlaceholderText('Reliance Industries'), { target: { value: 'Parag Parikh Flexi Cap Fund' } });
  fireEvent.change(screen.getByRole('combobox', { name: 'Asset type' }), { target: { value: 'equity_mf' } });
  fireEvent.change(screen.getByPlaceholderText('100'), { target: { value: '11.234' } });
  fireEvent.change(screen.getByPlaceholderText('2118.40'), { target: { value: '89.01' } });
};

test('a mutual fund can be added with its SIP and a quarterly step-up in one go', async () => {
  renderForm();
  fillFund();
  expect(screen.getByText('Units')).toBeInTheDocument();
  fireEvent.click(screen.getByRole('switch', { name: 'I invest in this by SIP' }));
  fireEvent.change(screen.getByPlaceholderText('5000'), { target: { value: '1000' } });
  fireEvent.click(screen.getByRole('switch', { name: 'Step-up' }));
  fireEvent.click(screen.getByRole('radio', { name: 'Every 3 months' }));
  fireEvent.click(screen.getByRole('button', { name: 'Add holding and SIP' }));
  await vi.waitFor(() => expect(put).toHaveBeenCalledTimes(2));

  const holding = saved.find((s) => s.type === 'holding')!.value;
  const plan = saved.find((s) => s.type === 'sipPlan')!.value;
  expect(holding).toMatchObject({ symbol: 'PPFAS-FLEXI', assetType: 'equity_mf', quantity: '11.234', avgCost: '89.01' });
  expect(plan).toMatchObject({
    holdingId: holding.id, name: 'Parag Parikh Flexi Cap Fund', assetType: 'equity_mf', vaultId: 'v', profileId: 'p1',
    amount: '1000', stepUpPct: 10, stepUpEvery: 3, active: true,
    // Bought today (the 24th), so the plan is due from tomorrow: next month's 24th.
    dayOfMonth: 24, startDate: '2026-12-25',
  });
});

test('without the SIP switch only the holding is saved', async () => {
  renderForm();
  fillFund();
  fireEvent.click(screen.getByRole('button', { name: 'Add holding' }));
  await vi.waitFor(() => expect(put).toHaveBeenCalledTimes(1));
  expect(saved[0].type).toBe('holding');
});

test('a stock is not offered a SIP here', () => {
  renderForm();
  fireEvent.change(screen.getByRole('combobox', { name: 'Asset type' }), { target: { value: 'equity_etf' } });
  expect(screen.queryByRole('switch', { name: 'I invest in this by SIP' })).toBeNull();
});

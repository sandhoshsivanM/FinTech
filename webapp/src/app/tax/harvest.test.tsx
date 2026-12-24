// Harvesting ideas on the Tax centre: the three hints, from real holdings.
import { describe, test, expect, beforeEach } from 'vitest';
import { render, screen, cleanup, within } from '@testing-library/react';
import type { Holding } from '@khazana/domain/types';
import { HarvestIdeas } from '@khazana/screens/components/HarvestIdeas';

const day = (y: number, m: number, d: number) => new Date(y, m - 1, d, 12).getTime();
const h = (id: string, avgCost: string, lastPrice: string, bought: number): Holding =>
  ({ id, vaultId: 'v', symbol: id, exchange: 'NSE', quantity: '1', avgCost, lastPrice, assetType: 'equity_mf', firstPurchaseDate: bought });

beforeEach(cleanup);

describe('HarvestIdeas', () => {
  test('a loss, a tax-free long-term gain and a gain about to turn long term', () => {
    render(<HarvestIdeas now={new Date(2026, 11, 24, 12)} holdings={[
      h('LOSER', '100000', '88000', day(2026, 3, 10)),
      h('OLDIE', '100000', '190000', day(2022, 1, 15)),
      h('SOON', '10000', '12000', day(2026, 1, 31)),
    ]} />);
    const card = screen.getByRole('region', { name: 'Harvesting ideas' });
    expect(within(card).getByText(/Book up to ₹90,000/)).toBeInTheDocument();
    expect(card.textContent).toMatch(/₹12,000(\.00)? short-term losses could be booked/);
    expect(within(card).getByText(/SOON · long term in 38 days/)).toBeInTheDocument();
    expect(within(card).getByText(/Ideas, not advice/)).toBeInTheDocument();
  });

  test('says so when there is nothing to suggest', () => {
    render(<HarvestIdeas now={new Date(2026, 11, 24, 12)} holdings={[h('FLAT', '100', '100', day(2025, 1, 1))]} />);
    expect(screen.getByText(/Nothing to suggest today/)).toBeInTheDocument();
  });
});

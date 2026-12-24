// Category rules: adding one, its reach before saving, and re-filing the past.
import { describe, test, expect, beforeEach, vi } from 'vitest';
import { render, screen, cleanup, fireEvent } from '@testing-library/react';
import { useApp } from '@/lib/store';
import { ConfirmProvider } from '@khazana/screens/components/Confirm';
import type { CategoryRule, Txn } from '@khazana/domain/types';
import RulesPage from '@khazana/screens/pages/rules';
import { suggestCategory } from '@khazana/domain/capture';

vi.mock('next/link', () => ({
  default: ({ children, href, className }: { children: React.ReactNode; href: string; className?: string }) => (
    <a href={href} className={className}>{children}</a>
  ),
}));

type AppPatch = Partial<Parameters<typeof useApp.setState>[0]>;

const categories = [
  { id: 'c-food', vaultId: 'v', name: 'Food' },
  { id: 'c-other', vaultId: 'v', name: 'Other' },
];
const txn = (id: string, merchant: string, categoryId: string): Txn =>
  ({ id, vaultId: 'v', amount: '100', type: 'expense', categoryId, merchant, date: 1, createdAt: 1 });
const txns = [txn('t1', 'Swiggy', 'c-other'), txn('t2', 'SWIGGY INSTAMART', 'c-food'), txn('t3', 'Zomato', 'c-other')];
const rule: CategoryRule = { id: 'r1', vaultId: 'v', pattern: 'swiggy', categoryId: 'c-food', appliesTo: null, createdAt: 1 };

const put = vi.fn(async () => {});
const putMany = vi.fn(async () => {});

beforeEach(() => {
  cleanup();
  put.mockClear();
  putMany.mockClear();
  useApp.setState({ categories, txns, categoryRules: [], vaultId: 'v', put, putMany } as AppPatch);
});

const renderPage = () => render(<ConfirmProvider><RulesPage /></ConfirmProvider>);

describe('Category rules', () => {
  test('shows a draft rule’s reach, then saves it cleaned', async () => {
    renderPage();
    fireEvent.change(screen.getByLabelText('Words to match'), { target: { value: '  Swiggy!! ' } });
    expect(screen.getByText(/2 past entries say it/)).toBeInTheDocument();
    fireEvent.change(screen.getByLabelText('Category'), { target: { value: 'c-food' } });
    fireEvent.click(screen.getByRole('button', { name: /Add rule/ }));
    await screen.findByRole('status');
    expect(put).toHaveBeenCalledWith('categoryRule', expect.objectContaining({ pattern: 'swiggy', categoryId: 'c-food', appliesTo: null }));
  });

  test('re-files only past entries in another category, after asking', async () => {
    useApp.setState({ categoryRules: [rule] } as AppPatch);
    renderPage();
    fireEvent.click(screen.getByRole('button', { name: 'Re-file 1 past' }));
    fireEvent.click(await screen.findByRole('button', { name: 'Re-file' }));
    await screen.findByText(/Re-filed 1 under Food/);
    expect(putMany).toHaveBeenCalledWith([expect.objectContaining({ type: 'txn', value: expect.objectContaining({ id: 't1', categoryId: 'c-food' }) })]);
  });

  test('a rule beats both history and the keyword guess for a new capture', () => {
    const fun: CategoryRule = { ...rule, id: 'r2', categoryId: 'c-other' };
    // History says Food (t2) and the keyword table says Food; the rule says Other.
    expect(suggestCategory('Swiggy Instamart', 'expense', txns, categories, [fun])).toBe('c-other');
    // A rule pointing at a deleted category is passed over.
    expect(suggestCategory('Swiggy Instamart', 'expense', txns, categories, [{ ...fun, categoryId: 'gone' }])).toBe('c-food');
  });
});

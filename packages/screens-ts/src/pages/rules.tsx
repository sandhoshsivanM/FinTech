'use client';
/**
 * Category rules: "anything that says Swiggy is Food".
 *
 * A rule files new captures and imports before the learned merchant and the
 * keyword guess. It never rewrites history by itself: re-filing past entries
 * is a separate, counted action the user asks for.
 */
import { useMemo, useState } from 'react';
import Link from 'next/link';
import { ArrowLeft, Plus, Trash2, Wand2 } from 'lucide-react';
import { useApp, uid } from '@khazana/screens/store';
import { STORE, type CategoryRule, type Txn } from '@khazana/domain/types';
import { cleanPattern, matchRule, retroMatches, MAX_PATTERN } from '@khazana/domain/categoryRules';
import { PageIntro, Button, Field, Input, Select, EmptyState, GlassCard, SectionHeader, buttonClass } from '@khazana/ui/ui';
import { useConfirm } from '@khazana/screens/components/Confirm';

const APPLIES: { value: '' | 'expense' | 'income'; label: string }[] = [
  { value: '', label: 'Spending and income' },
  { value: 'expense', label: 'Spending only' },
  { value: 'income', label: 'Income only' },
];

export default function RulesPage() {
  const rules = useApp((s) => s.categoryRules);
  const categories = useApp((s) => s.categories);
  const txns = useApp((s) => s.txns);
  const vaultId = useApp((s) => s.vaultId);
  const put = useApp((s) => s.put);
  const putMany = useApp((s) => s.putMany);
  const del = useApp((s) => s.del);
  const confirm = useConfirm();

  const [pattern, setPattern] = useState('');
  const [categoryId, setCategoryId] = useState('');
  const [appliesTo, setAppliesTo] = useState<'' | 'expense' | 'income'>('');
  const [note, setNote] = useState<string | null>(null);
  const [busy, setBusy] = useState(false);

  const nameOf = useMemo(() => new Map(categories.map((c) => [c.id, c.name])), [categories]);
  const sorted = useMemo(() => [...categories].sort((a, b) => a.name.localeCompare(b.name)), [categories]);
  const clean = cleanPattern(pattern);

  // What the draft would match today, so the user sees a rule's reach before
  // saving it: "matches 14 past entries" catches a pattern that is too broad.
  const draftHits = useMemo(() => {
    if (!clean) return 0;
    const draft: CategoryRule = { id: '__draft__', vaultId, pattern: clean, categoryId: '', appliesTo: appliesTo || null, createdAt: 0 };
    return txns.filter((t) => matchRule([draft], t)).length;
  }, [clean, appliesTo, txns, vaultId]);

  const pending = useMemo(
    () => new Map(rules.map((r) => [r.id, retroMatches(rules, r, txns)])),
    [rules, txns],
  );

  async function add() {
    if (!clean || !categoryId) return;
    const duplicate = rules.find((r) => cleanPattern(r.pattern) === clean && (r.appliesTo ?? '') === appliesTo);
    if (duplicate) {
      setNote(`There is already a rule for “${clean}”. Delete it first to change its category.`);
      return;
    }
    setBusy(true);
    try {
      const rule: CategoryRule = { id: `rule-${uid()}`, vaultId, pattern: clean, categoryId, appliesTo: appliesTo || null, createdAt: Date.now() };
      await put(STORE.categoryRule, rule as unknown as CategoryRule & Record<string, unknown>);
      setPattern('');
      setNote(`Saved. New entries mentioning “${clean}” will be filed under ${nameOf.get(categoryId) ?? 'that category'}.`);
    } finally {
      setBusy(false);
    }
  }

  async function applyToPast(rule: CategoryRule, hits: Txn[]) {
    const to = nameOf.get(rule.categoryId) ?? 'this category';
    if (!(await confirm({
      title: `Re-file ${hits.length} past ${hits.length === 1 ? 'entry' : 'entries'}?`,
      message: `They move to ${to}. Budgets and reports change to match. Each entry can still be edited one by one afterwards.`,
      confirmLabel: 'Re-file',
    }))) return;
    setBusy(true);
    try {
      const now = Date.now();
      await putMany(hits.map((t) => ({
        type: STORE.txn,
        value: { ...t, categoryId: rule.categoryId, updatedAt: now } as unknown as Txn & Record<string, unknown>,
      })));
      setNote(`Re-filed ${hits.length} under ${to}.`);
    } finally {
      setBusy(false);
    }
  }

  async function remove(rule: CategoryRule) {
    if (!(await confirm({
      title: `Delete the rule for “${rule.pattern}”?`,
      message: 'Entries already filed by it stay where they are.',
      confirmLabel: 'Delete', danger: true,
    }))) return;
    await del(STORE.categoryRule, rule.id);
  }

  return (
    <div className="space-y-4">
      <PageIntro
        title="Category rules"
        subtitle="Words that decide a category, for new captures and imports"
        action={<Link href="/transactions" className={buttonClass('ghost')}><ArrowLeft size={15} /> Cash Flow</Link>}
      />

      <GlassCard>
        <SectionHeader title="New rule" />
        <div className="grid gap-3 sm:grid-cols-[2fr_1.5fr_1.5fr_auto] sm:items-end">
          <Field label="When the merchant or note says" hint={pattern && !clean ? `2 to ${MAX_PATTERN} letters or digits` : undefined}>
            <Input
              value={pattern}
              maxLength={MAX_PATTERN * 2}
              placeholder="e.g. swiggy"
              aria-label="Words to match"
              onChange={(e) => { setPattern(e.target.value); setNote(null); }}
            />
          </Field>
          <Field label="File it under">
            <Select value={categoryId} aria-label="Category" onChange={(e) => setCategoryId(e.target.value)}>
              <option value="">Choose a category</option>
              {sorted.map((c) => <option key={c.id} value={c.id}>{c.name}</option>)}
            </Select>
          </Field>
          <Field label="For">
            <Select value={appliesTo} aria-label="Applies to" onChange={(e) => setAppliesTo(e.target.value as '' | 'expense' | 'income')}>
              {APPLIES.map((a) => <option key={a.value} value={a.value}>{a.label}</option>)}
            </Select>
          </Field>
          <Button onClick={() => void add()} disabled={busy || !clean || !categoryId}>
            <Plus size={15} /> Add rule
          </Button>
        </div>
        <p className="mt-2 fs-12.5 text-[var(--ink-soft)]">
          {clean
            ? <>Matches the whole words “{clean}” · {draftHits} past {draftHits === 1 ? 'entry says' : 'entries say'} it.</>
            : 'Whole words only: “ola” files Ola Cabs but not Coca Cola. When two rules match, the longer one wins.'}
        </p>
        {note && <p className="mt-2 fs-12.5 text-[var(--ink)]" role="status">{note}</p>}
      </GlassCard>

      <GlassCard>
        <SectionHeader title={`Your rules (${rules.length})`} />
        {rules.length === 0 ? (
          <EmptyState icon={<Wand2 size={22} />} title="No rules yet" hint="Add one above, and new entries that mention it file themselves." />
        ) : (
          <ul className="divide-y divide-[var(--line)]">
            {rules.map((r) => {
              const hits = pending.get(r.id) ?? [];
              const missing = !nameOf.has(r.categoryId);
              return (
                <li key={r.id} className="flex flex-wrap items-center gap-3 py-3">
                  <div className="min-w-0 flex-1">
                    <div className="font-semibold">“{r.pattern}” goes to {missing ? 'a deleted category' : nameOf.get(r.categoryId)}</div>
                    <div className="fs-12.5 text-[var(--ink-soft)]">
                      {APPLIES.find((a) => a.value === (r.appliesTo ?? ''))?.label}
                      {missing && ' · Not used until it points at a category that exists'}
                    </div>
                  </div>
                  {!missing && hits.length > 0 && (
                    <Button variant="soft" onClick={() => void applyToPast(r, hits)} disabled={busy}>
                      Re-file {hits.length} past
                    </Button>
                  )}
                  <Button variant="ghost" aria-label={`Delete the rule for ${r.pattern}`} onClick={() => void remove(r)}>
                    <Trash2 size={15} />
                  </Button>
                </li>
              );
            })}
          </ul>
        )}
      </GlassCard>
    </div>
  );
}

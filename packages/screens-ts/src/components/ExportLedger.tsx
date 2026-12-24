'use client';
/**
 * The whole ledger as a plain-text Beancount or hledger file, so a person can
 * check their own books in tools Khazana does not control.
 *
 * Unlike the encrypted backup this file is readable by anything that opens it,
 * so the user is told so and asked once before it is written.
 */
import { useState } from 'react';
import { FileText } from 'lucide-react';
import { useApp } from '@khazana/screens/store';
import type { LedgerFormat } from '@khazana/domain/ledgerExport';
import { ledgerFile } from '@khazana/screens/lib/ledgerFile';
import { saveFile } from '@khazana/screens/lib/saveFile';
import { useConfirm } from '@khazana/screens/components/Confirm';
import { Button } from '@khazana/ui/ui';

const LABEL: Record<LedgerFormat, string> = { beancount: 'Beancount', hledger: 'hledger' };

export function ExportLedger() {
  const accounts = useApp((s) => s.accounts);
  const postings = useApp((s) => s.postings);
  const txns = useApp((s) => s.txns);
  const transfers = useApp((s) => s.transfers);
  const categories = useApp((s) => s.categories);
  const currencyCode = useApp((s) => s.currencyCode);
  const ghost = useApp((s) => s.ghost);
  const confirm = useConfirm();

  const [busy, setBusy] = useState<LedgerFormat | null>(null);
  const [note, setNote] = useState<string | null>(null);

  const run = async (format: LedgerFormat) => {
    if (!(await confirm({
      title: `Export a ${LABEL[format]} file?`,
      message: 'The file is plain text and not encrypted: anyone who opens it can read every entry. Keep it somewhere private.',
      confirmLabel: 'Export',
    }))) return;
    setBusy(format);
    setNote(null);
    try {
      const { filename, text } = ledgerFile(
        { accounts, postings, txns, transfers, categories, currencyCode }, format, Date.now(),
      );
      const outcome = await saveFile({
        filename,
        data: text,
        mimeType: 'text/plain',
        filter: { name: `${LABEL[format]} ledger`, extensions: [filename.split('.').pop()!] },
      });
      if (outcome.status === 'cancelled') setNote('Cancelled — nothing was saved.');
      else if (outcome.status === 'failed') setNote(`Could not save: ${outcome.message}`);
      else if (outcome.path) setNote(`Saved to ${outcome.path}`);
      else setNote(`${LABEL[format]} file saved.`);
    } catch (e) {
      setNote(`Could not build the file: ${e instanceof Error ? e.message : String(e)}`);
    } finally {
      setBusy(null);
    }
  };

  return (
    <div className="grid gap-2">
      <div className="flex flex-wrap items-center gap-2">
        {(['beancount', 'hledger'] as const).map((f) => (
          <Button key={f} variant="soft" onClick={() => void run(f)} disabled={busy !== null || ghost}>
            <FileText className="mr-1.5 inline h-4 w-4 align-[-3px]" />
            {busy === f ? 'Writing…' : `Export ${LABEL[f]}`}
          </Button>
        ))}
      </div>

      {note && (
        <p className="fs-12.5 leading-snug text-[var(--ink)]" role="status">{note}</p>
      )}

      <p className="fs-12.5 leading-snug text-[var(--ink-soft)]">
        {ghost
          ? 'Turn off ghost mode to export — the file contains the balances it is hiding.'
          : <>Every entry and opening balance as double-entry plain text, for
            Beancount (Fava) or hledger. All dates, not just this period. <strong>Not
            encrypted.</strong></>}
      </p>
    </div>
  );
}

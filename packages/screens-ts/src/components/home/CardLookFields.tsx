'use client';
/**
 * The "Card" part of the account form: which bank, design and colour the
 * account's wallet card wears. Each starts on Automatic (worked out from the
 * name and kind, as before) and only a deliberate pick overrides it.
 */
import clsx from 'clsx';
import { Check } from 'lucide-react';
import { BANK_BRANDS, bankForAccountName, type BankId } from '@khazana/domain/bankBrand';
import { CARD_ARTS, CARD_TINTS, type CardTintId, type WalletKind } from '@khazana/domain/cardArt';
import { CARD_ART_LABELS, CARD_TINT_LABELS, resolveCardLook, type CardLook } from '@khazana/domain/cardLook';
import { defaultBankProfiles } from '@khazana/domain/notificationParser';
import { Field, Select } from '@khazana/ui/ui';
import { CardArt } from './CardArt';

const BANK_NAME = new Map(defaultBankProfiles.map((p) => [p.id, p.name]));
const BANKS = [...BANK_BRANDS].sort((x, y) => (BANK_NAME.get(x.id) ?? x.short).localeCompare(BANK_NAME.get(y.id) ?? y.short));

export function CardLookFields({ kind, name, look, onChange }: {
  kind: WalletKind; name: string; look: CardLook; onChange: (look: CardLook) => void;
}) {
  const guessed = kind === 'cash' ? null : bankForAccountName(name);
  const resolved = resolveCardLook(kind, name, look);
  const autoBank = guessed ? BANK_NAME.get(guessed.id) ?? guessed.short : 'none found';
  const set = (patch: Partial<CardLook>) => {
    const next = { ...look, ...patch };
    for (const k of Object.keys(patch) as (keyof CardLook)[]) if (patch[k] === undefined) delete next[k];
    onChange(next);
  };

  return (
    <div className="grid gap-4">
      <Field label="Bank" hint="Shows the bank's logo and colour on the card.">
        <Select
          value={look.bank ?? ''}
          onChange={(e) => set({ bank: (e.target.value || undefined) as BankId | 'none' | undefined })}
        >
          <option value="">Automatic, from the name ({autoBank})</option>
          <option value="none">No bank</option>
          {BANKS.map((b) => <option key={b.id} value={b.id}>{BANK_NAME.get(b.id) ?? b.short}</option>)}
        </Select>
      </Field>

      <div>
        <span id="card-design-label" className="fs-12.5 font-medium text-ink-soft">Design</span>
        <div role="radiogroup" aria-labelledby="card-design-label" className="mt-1.5 grid grid-cols-4 gap-2">
          {CARD_ARTS.map((id) => {
            const on = resolved.art === id;
            return (
              <button
                key={id}
                type="button"
                role="radio"
                aria-checked={on}
                onClick={() => set({ art: id })}
                className={clsx(
                  'focus-ring group grid gap-1 rounded-[12px] p-1 text-left transition-colors',
                  on ? 'bg-fill ring-2 ring-[var(--data-blue)]' : 'hover:bg-fill',
                )}
              >
                <span className="relative block aspect-[1.586/1] overflow-hidden rounded-[8px]">
                  <CardArt art={id} tint={resolved.tint} letter={resolved.bank?.short[0] ?? 'K'} />
                </span>
                <span className="fs-11.5 text-ink-soft truncate px-0.5">{CARD_ART_LABELS[id]}</span>
              </button>
            );
          })}
        </div>
        {look.art && (
          <button type="button" onClick={() => set({ art: undefined })} className="focus-ring mt-1.5 fs-12 text-[var(--data-blue)] rounded">
            Back to automatic
          </button>
        )}
      </div>

      <div>
        <span id="card-colour-label" className="fs-12.5 font-medium text-ink-soft">Colour</span>
        <div role="radiogroup" aria-labelledby="card-colour-label" className="mt-1.5 flex flex-wrap gap-2">
          <Swatch
            label={resolved.bank && kind !== 'cash' ? 'Bank colour' : 'Automatic'}
            on={!look.tint}
            from={resolveCardLook(kind, name, { ...look, tint: undefined }).tint.a}
            to={resolveCardLook(kind, name, { ...look, tint: undefined }).tint.c}
            onClick={() => set({ tint: undefined })}
          />
          {(Object.keys(CARD_TINTS) as CardTintId[]).map((id) => (
            <Swatch
              key={id}
              label={CARD_TINT_LABELS[id]}
              on={look.tint === id}
              from={CARD_TINTS[id].a}
              to={CARD_TINTS[id].c}
              onClick={() => set({ tint: id })}
            />
          ))}
        </div>
      </div>
    </div>
  );
}

function Swatch({ label, on, from, to, onClick }: {
  label: string; on: boolean; from: string; to: string; onClick: () => void;
}) {
  return (
    <button
      type="button"
      role="radio"
      aria-checked={on}
      aria-label={label}
      title={label}
      onClick={onClick}
      className={clsx(
        'focus-ring w-9 h-9 rounded-full grid place-items-center text-white transition-shadow',
        on ? 'ring-2 ring-offset-2 ring-offset-[var(--card)] ring-[var(--data-blue)]' : 'ring-1 ring-line',
      )}
      style={{ background: `linear-gradient(135deg, ${from}, ${to})` }}
    >
      {on && <Check size={16} aria-hidden />}
    </button>
  );
}

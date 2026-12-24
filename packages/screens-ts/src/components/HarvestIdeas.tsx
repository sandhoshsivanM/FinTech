'use client';
/**
 * Tax-harvesting ideas on the Tax centre: losses that could be booked, the
 * year's tax-free long-term equity gains, and gains about to turn long term.
 *
 * Ideas, not advice, and the card says so. Built from the same holdings and
 * holding views as the rest of the page, so its figures agree with the table.
 */
import { useMemo } from 'react';
import { Lightbulb } from 'lucide-react';
import type { Holding } from '@khazana/domain/types';
import { holdingView } from '@khazana/domain/portfolio';
import { rulesFor } from '@khazana/domain/tax';
import { harvestHints, type HarvestPosition } from '@khazana/domain/taxHarvest';
import { D } from '@khazana/domain/money';
import { useFmt } from '@khazana/screens/lib/useFmt';
import { CardTitle } from '@khazana/ui/Hint';

/** YYYY-MM-DD in the device's time zone. */
function localYmd(ms: number): string {
  const d = new Date(ms);
  const p = (n: number) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())}`;
}

export function HarvestIdeas({ holdings, now }: { holdings: Holding[]; now: Date }) {
  const fmt = useFmt();
  const hints = useMemo(() => {
    const positions: HarvestPosition[] = holdings
      .filter((h) => h.firstPurchaseDate != null && h.firstPurchaseDate > 0)
      .map((h) => {
        const v = holdingView(h);
        return {
          id: h.id, label: h.symbol, assetType: h.assetType, bought: localYmd(h.firstPurchaseDate!),
          invested: v.invested.toString(), current: v.current.toString(),
        };
      });
    return harvestHints(positions, localYmd(now.getTime()), rulesFor(now).rules);
  }, [holdings, now]);

  const money = (s: string) => fmt.money(D(s).toNumber());
  const st = D(hints.shortTermLoss);
  const lt = D(hints.longTermLoss);
  const empty = hints.losses.length === 0 && hints.exempt.length === 0 && hints.soon.length === 0;

  return (
    <section className="card p-5 grid gap-4" aria-label="Harvesting ideas">
      <div>
        <CardTitle className="fs-16 font-medium tracking-[-0.01em]">
          <span className="inline-flex items-center gap-2"><Lightbulb size={16} /> Harvesting ideas</span>
        </CardTitle>
        <p className="text-xs text-muted mt-0.5">What selling now, or a little later, would do to this year’s bill</p>
      </div>

      {empty && <p className="fs-13 text-ink-soft">Nothing to suggest today: no losses to book, no tax-free gains waiting and nothing about to turn long term.</p>}

      {hints.exempt.map((e) => (
        <div key={e.allowance} className="fs-13 leading-relaxed">
          <b className="text-ink font-semibold">Book up to {money(e.bookable)} of long-term gains tax-free.</b>{' '}
          <span className="text-ink-soft">
            The year’s {money(e.allowance)} exemption covers long-term equity gains. Selling and buying back resets your
            cost, so the same gain is not taxed later. {D(e.longTermGain).gt(D(e.allowance)) && <>You hold {money(e.longTermGain)} of them, more than the exemption. </>}
            Count any long-term gains you already booked this year against it first.
          </span>
        </div>
      ))}

      {hints.losses.length > 0 && (
        <div className="fs-13 leading-relaxed grid gap-2">
          <p>
            <b className="text-ink font-semibold">
              {st.gt(0) && <>{money(hints.shortTermLoss)} short-term</>}{st.gt(0) && lt.gt(0) && ' and '}{lt.gt(0) && <>{money(hints.longTermLoss)} long-term</>} losses could be booked.
            </b>{' '}
            <span className="text-ink-soft">
              A short-term loss offsets any capital gain; a long-term loss only long-term gains. Unused losses carry forward
              for eight years if you file your return on time.
            </span>
          </p>
          <ul className="grid gap-1">
            {hints.losses.slice(0, 5).map((l) => (
              <li key={l.id} className="flex justify-between gap-3 text-ink-soft">
                <span className="truncate">{l.label} · {l.term === 'short_term' ? 'short term' : 'long term'}</span>
                <span className="tnum text-danger">−{money(l.loss)}</span>
              </li>
            ))}
            {hints.losses.length > 5 && <li className="text-muted">and {hints.losses.length - 5} more</li>}
          </ul>
        </div>
      )}

      {hints.soon.length > 0 && (
        <div className="fs-13 leading-relaxed grid gap-2">
          <p>
            <b className="text-ink font-semibold">Waiting could lower the tax on {hints.soon.length} holding{hints.soon.length === 1 ? '' : 's'}.</b>{' '}
            <span className="text-ink-soft">These gains turn long term soon, and long-term gains are taxed at a lower rate.</span>
          </p>
          <ul className="grid gap-1">
            {hints.soon.map((s) => (
              <li key={s.id} className="flex justify-between gap-3 text-ink-soft">
                <span className="truncate">{s.label} · long term in {s.days} day{s.days === 1 ? '' : 's'}</span>
                <span className="tnum">
                  {s.taxNow === null ? 'slab rate now' : money(s.taxNow) + ' now'} · {s.taxLater === null ? 'slab rate' : money(s.taxLater)} later
                </span>
              </li>
            ))}
          </ul>
        </div>
      )}

      <p className="fs-11 text-muted">
        Ideas, not advice: estimates under the current rule set, before surcharge and cess, and ignoring gains you have
        already booked this year. Check with a tax adviser before you sell.
      </p>
    </section>
  );
}

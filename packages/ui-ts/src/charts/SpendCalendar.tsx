'use client';
/**
 * A month as a calendar, each day shaded by what was spent on it. Shows rhythm
 * — the rent day, the weekend spikes, the quiet stretch — that a total or a
 * line hides. Days still to come are outlined and empty; today is ringed.
 *
 * Shading is on a square-root scale of the month's busiest day, so one rent
 * payment does not wash every other day out to the palest step. The legend
 * says "Less / More" rather than printing thresholds that change every month.
 *
 * Days are buttons. The readout used to follow the mouse only, so on a phone a
 * tap did nothing at all. A tap now selects the day and shows its amount; a
 * second tap on the same day opens it (`onOpenDay`), e.g. in the Calendar.
 */
import clsx from 'clsx';
import { useState } from 'react';

export interface CalendarDay { date: number; value: number | null; note?: string }

const WEEKDAYS = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
const STEPS = [16, 30, 48, 72, 100];

export function SpendCalendar({ days, firstWeekday, today, format, monthLabel, color = 'var(--data-rose)', onOpenDay }: {
  days: CalendarDay[];
  /** 0 = Sunday, for the 1st of the month. */
  firstWeekday: number;
  /** Day of the month to ring, or null when the month is not the current one. */
  today: number | null;
  format: (n: number) => string;
  /** e.g. "Oct" — used in the readout. */
  monthLabel: string;
  color?: string;
  /** Called with the day of the month when an already-selected day is tapped again. */
  onOpenDay?: (date: number) => void;
}) {
  const [hover, setHover] = useState<number | null>(null);
  const [picked, setPicked] = useState<number | null>(null);
  const max = Math.max(...days.map((d) => d.value ?? 0), 0);
  const step = (v: number) => (max <= 0 || v <= 0 ? 0 : Math.min(STEPS.length - 1, Math.floor(Math.sqrt(v / max) * STEPS.length)));
  const shown = hover ?? picked;
  const h = shown != null ? days[shown] : null;
  const describe = (d: CalendarDay) =>
    d.value == null ? `${d.date} ${monthLabel} · still to come` : `${d.date} ${monthLabel} · ${format(d.value)}${d.note ? ` (${d.note})` : ''}`;

  return (
    <div>
      <div
        role="group"
        aria-label={`Spending per day in ${monthLabel}`}
        className="grid grid-cols-7 gap-1.5"
        onMouseLeave={() => setHover(null)}
      >
        {WEEKDAYS.map((w, i) => <span key={i} aria-hidden className="text-center fs-11 text-muted">{w}</span>)}
        {Array.from({ length: firstWeekday }, (_, i) => <span key={`pad-${i}`} aria-hidden />)}
        {days.map((d, i) => {
          const future = d.value == null;
          const s = future ? -1 : step(d.value!);
          return (
            <button
              type="button"
              key={d.date}
              aria-label={describe(d)}
              aria-pressed={picked === i}
              onMouseEnter={() => setHover(i)}
              onClick={() => {
                if (picked === i && onOpenDay) onOpenDay(d.date);
                else setPicked(i);
              }}
              className={clsx(
                'focus-ring h-10 rounded-[10px] px-[7px] py-1 fs-11 tnum text-left align-top touch-manipulation',
                onOpenDay ? 'cursor-pointer' : 'cursor-default',
                picked === i && d.date !== today && 'shadow-[0_0_0_2px_var(--ink-soft)]',
                future && 'border border-dashed border-line-strong text-muted',
                d.date === today && 'shadow-[0_0_0_2px_var(--ink)]',
                s >= 3 && 'text-white',
              )}
              style={future ? undefined : {
                background: d.value ? `color-mix(in srgb, ${color} ${STEPS[s]}%, transparent)` : 'var(--tray)',
              }}
            >
              {d.date}
            </button>
          );
        })}
      </div>
      <div className="mt-3 flex items-center gap-1 fs-11 text-muted">
        Less
        {STEPS.map((p) => <span key={p} aria-hidden className="w-3.5 h-3.5 rounded-[4px]" style={{ background: `color-mix(in srgb, ${color} ${p}%, transparent)` }} />)}
        More
        <span aria-live="polite" className="ml-auto fs-12 text-ink-soft tnum truncate">
          {h ? describe(h) : ''}
        </span>
      </div>
    </div>
  );
}

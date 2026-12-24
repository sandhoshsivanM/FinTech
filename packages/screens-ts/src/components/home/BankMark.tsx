import Image from 'next/image';
import { bankLogoPath, cardLogoSize, type BankBrand } from '@khazana/domain/bankBrand';

/**
 * A bank's logo printed straight on a wallet card, in its own colours, with
 * no white plate: the card copy (<id>-card.png) has the white background
 * around the logo made see-through, so the card's colour shows round it.
 *
 * The logo is a file bundled with the app (public/banks/), never a network
 * fetch: see bankBrand.ts. A bank with no bundled logo gets a drawn mark: its
 * initial in a square of the bank's colour, and its short name.
 *
 * Decorative: the account name beside it already says which bank it is.
 */
export function BankMark({ bank }: { bank: BankBrand }) {
  const size = bank.hasLogo ? cardLogoSize(bank.id) : null;
  return (
    <span
      aria-hidden
      data-testid="bank-mark"
      className="shrink-0 inline-flex items-center gap-1.5 h-[26px] max-w-[120px] drop-shadow-[0_1px_1px_rgba(0,0,0,0.3)]"
    >
      {size ? (
        <Image
          src={bankLogoPath(bank.id, 'card')}
          alt=""
          // Sized by area (cardLogoSize), so every bank's logo has the same
          // weight on the card. A fixed size, like the chip: a card is a
          // printed object, its text alone follows Text size.
          width={size.width}
          height={size.height}
          style={{ width: size.width, height: size.height }}
        />
      ) : (
        <>
          <span
            className="w-[20px] h-[20px] rounded-[5px] flex items-center justify-center fs-11 font-bold leading-none text-white"
            style={{ background: bank.color }}
          >
            {bank.short[0]}
          </span>
          <span className="fs-13 font-bold tracking-[0.02em] text-white whitespace-nowrap">{bank.short}</span>
        </>
      )}
    </span>
  );
}

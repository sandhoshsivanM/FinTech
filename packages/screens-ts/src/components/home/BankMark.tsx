import Image from 'next/image';
import { bankLogoPath, type BankBrand } from '@khazana/domain/bankBrand';

/**
 * A bank's logo on a white plate, for the corner of a wallet card. Logos are
 * drawn for light backgrounds, so the plate keeps them readable on every card
 * finish.
 *
 * The logo is a file bundled with the app (public/banks/), never a network
 * fetch: see bankBrand.ts. A bank with no bundled logo gets a drawn mark
 * instead: its brand colour, an initial and its short name.
 *
 * Decorative: the account name beside it already says which bank it is.
 */
export function BankMark({ bank }: { bank: BankBrand }) {
  return (
    <span
      aria-hidden
      data-testid="bank-mark"
      className="shrink-0 inline-flex items-center gap-1.5 h-[26px] max-w-[132px] rounded-[8px] bg-white/95 shadow-sm px-2"
    >
      {bank.hasLogo ? (
        <Image
          src={bankLogoPath(bank.id)}
          alt=""
          // Logos differ in width; the height is fixed and the width follows it.
          width={0}
          height={0}
          sizes="132px"
          style={{ height: 16, width: 'auto', maxWidth: 116, objectFit: 'contain' }}
        />
      ) : (
        <>
          <span
            className="-ml-1 w-[18px] h-[18px] rounded-[5px] flex items-center justify-center fs-11 font-bold leading-none text-white"
            style={{ background: bank.color }}
          >
            {bank.short[0]}
          </span>
          <span className="fs-12 font-bold text-[#111214] whitespace-nowrap">{bank.short}</span>
        </>
      )}
    </span>
  );
}

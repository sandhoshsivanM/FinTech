import Image from 'next/image';
import { bankLogoPath, type BankBrand } from '@khazana/domain/bankBrand';

/**
 * A bank's logo printed on a wallet card, the way banks print their own: one
 * colour, white, straight on the card, with the logo's light parts
 * see-through so the card's colour shows in them. (A full-colour logo needs a
 * white plate behind it, which looked stuck on.)
 *
 * The logo is a file bundled with the app (public/banks/), never a network
 * fetch: see bankBrand.ts. A bank with no bundled logo gets a drawn mark in
 * the same style: its initial in an outlined square and its short name.
 *
 * Decorative: the account name beside it already says which bank it is.
 */
export function BankMark({ bank }: { bank: BankBrand }) {
  return (
    <span
      aria-hidden
      data-testid="bank-mark"
      className="shrink-0 inline-flex items-center gap-1.5 h-[24px] max-w-[132px] opacity-95 drop-shadow-[0_1px_1px_rgba(0,0,0,0.35)]"
    >
      {bank.hasLogo ? (
        <Image
          src={bankLogoPath(bank.id, 'white')}
          alt=""
          // Logos differ in width; the height is fixed and the width follows it.
          width={0}
          height={0}
          sizes="132px"
          style={{ height: 20, width: 'auto', maxWidth: 132, objectFit: 'contain' }}
        />
      ) : (
        <>
          <span className="w-[20px] h-[20px] rounded-[5px] border-[1.5px] border-white flex items-center justify-center fs-11 font-bold leading-none text-white">
            {bank.short[0]}
          </span>
          <span className="fs-13 font-bold tracking-[0.02em] text-white whitespace-nowrap">{bank.short}</span>
        </>
      )}
    </span>
  );
}

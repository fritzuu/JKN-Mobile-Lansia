/**
 * Crisp inline vector brand logo and warm smiling grandparents hero illustration
 * modeled after the Mobile JKN "Mode Lansia" interface reference.
 */
export function MobileJknBrandLogo() {
  return (
    <div className="inline-flex items-center gap-2 rounded-2xl bg-white/95 px-2.5 py-1.5 shadow-sm border border-[#BFDBFE]">
      <img
        src="/images/logo-mobile-jkn.webp"
        alt="Logo Mobile JKN"
        className="w-8 h-8 rounded-lg object-contain shrink-0"
      />
      <div className="leading-none">
        <span className="block text-[11px] font-bold tracking-tight text-[#0A56B3]">
          mobile
        </span>
        <span className="block text-[15px] font-black tracking-tight text-[#0F172A]">
          JKN
        </span>
      </div>
    </div>
  );
}

export function GrandparentsHeroSvg({ compact = false }: { compact?: boolean }) {
  return (
    <img
      src="/images/lansia-hero.webp"
      alt=""
      aria-hidden="true"
      className={`${
        compact ? 'w-[132px] h-[106px]' : 'w-[156px] h-[125px]'
      } object-contain object-bottom shrink-0 select-none pointer-events-none drop-shadow-sm`}
    />
  );
}

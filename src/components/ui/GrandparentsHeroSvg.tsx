/**
 * Crisp inline vector brand logo and warm smiling grandparents hero illustration
 * modeled after the Mobile JKN "Mode Lansia" interface reference.
 */
export function MobileJknBrandLogo() {
  return (
    <div className="inline-flex items-center gap-2 rounded-2xl bg-white/95 px-3 py-1.5 shadow-sm border border-[#BFDBFE]">
      <svg
        width="30"
        height="30"
        viewBox="0 0 36 36"
        fill="none"
        aria-hidden="true"
        className="shrink-0"
      >
        <rect x="2" y="2" width="32" height="32" rx="9" fill="#0A56B3" />
        <path
          d="M7 22C7 17.5 10.5 14 15 14H21C25.5 14 29 17.5 29 22V25C29 26.6 27.6 28 26 28H10C8.4 28 7 26.6 7 25V22Z"
          fill="#38BDF8"
          fillOpacity="0.35"
        />
        <path
          d="M11 26V17.5C11 16.4 11.9 15.5 13 15.5C14.1 15.5 15 16.4 15 17.5V23M15 19.5C15 18.4 15.9 17.5 17 17.5C18.1 17.5 19 18.4 19 19.5V23M19 20.5C19 19.4 19.9 18.5 21 18.5C22.1 18.5 23 19.4 23 20.5V24"
          stroke="#FFFFFF"
          strokeWidth="2.3"
          strokeLinecap="round"
        />
        <circle cx="25" cy="11" r="3" fill="#22C55E" stroke="#FFFFFF" strokeWidth="1.5" />
      </svg>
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
      src="/images/lansia-hero.png"
      alt=""
      aria-hidden="true"
      className={`${
        compact ? 'w-[132px] h-[106px]' : 'w-[156px] h-[125px]'
      } object-contain object-bottom shrink-0 select-none pointer-events-none drop-shadow-sm`}
    />
  );
}

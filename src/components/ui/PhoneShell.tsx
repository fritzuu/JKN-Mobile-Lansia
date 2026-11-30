import { useEffect, useRef, type ReactNode } from 'react';
import { CreditCard, HelpCircle, Home, Ticket, Volume2, VolumeX } from 'lucide-react';
import type { TabRoute, TextScale } from '../../schemas/jknSchemas.ts';

interface PhoneShellProps {
  activeTab: TabRoute;
  textScale: TextScale;
  autoVoice: boolean;
  hasActiveTicket: boolean;
  isAuthenticated: boolean;
  scrollResetKey: string;
  onNavigateTab: (tab: TabRoute) => void;
  onToggleTextScale: () => void;
  onToggleVoice: () => void;
  children: ReactNode;
}

const NAV_ITEMS: readonly { id: TabRoute; label: string; Icon: typeof Home }[] = [
  { id: 'beranda', label: 'Beranda', Icon: Home },
  { id: 'tiket', label: 'Tiket', Icon: Ticket },
  { id: 'kartu', label: 'Kartu', Icon: CreditCard },
  { id: 'bantuan', label: 'Bantuan', Icon: HelpCircle },
];

export function PhoneShell({
  activeTab,
  textScale,
  autoVoice,
  hasActiveTicket,
  isAuthenticated,
  scrollResetKey,
  onNavigateTab,
  onToggleTextScale,
  onToggleVoice,
  children,
}: PhoneShellProps) {
  const isEkstra = textScale === 'ekstra';
  const mainRef = useRef<HTMLElement | null>(null);

  useEffect(() => {
    const el = mainRef.current;
    if (!el) return;
    if (typeof el.scrollTo === 'function') {
      el.scrollTo({ top: 0 });
    } else {
      el.scrollTop = 0;
    }
  }, [scrollResetKey]);

  return (
    <div
      data-testid="phone-shell"
      className="w-full max-w-[430px] h-dvh lg:h-[844px] lg:max-h-[92vh] bg-[#FAF9F2] text-[#0F172A] lg:rounded-[36px] lg:border-[6px] lg:border-[#1E293B] lg:shadow-2xl flex flex-col overflow-hidden relative"
    >
      {/* Permanent Accessibility Bar — text labels always visible on mobile */}
      <header className="bg-white border-b-2 border-[#CBD5E1] px-3.5 py-3 flex items-center justify-between gap-2 shrink-0">
        <div className="min-w-0">
          <span className="inline-block px-2.5 py-1 rounded-lg bg-[#03543F] text-white text-[13px] font-extrabold tracking-wide">
            JKN LANSIA
          </span>
          <p className="text-[13px] font-bold text-[#334155] mt-0.5 truncate">
            Tampilan Jelas
          </p>
        </div>

        <div className="flex items-center gap-2 shrink-0">
          <button
            type="button"
            onClick={onToggleTextScale}
            aria-label={`Ubah ukuran teks. Saat ini ${isEkstra ? 'Ekstra Besar' : 'Besar'}`}
            className="min-h-[56px] px-3 py-2 rounded-xl border-2 border-[#0F172A] bg-white hover:bg-[#F1F5F9] text-[#0F172A] font-extrabold text-[15px] flex items-center gap-1.5 cursor-pointer focus-visible:outline-4 focus-visible:outline-[#0A4D8C]"
          >
            <span aria-hidden="true">Aa</span>
            <span>{isEkstra ? 'Ekstra' : 'Besar'}</span>
          </button>

          <button
            type="button"
            onClick={onToggleVoice}
            aria-pressed={autoVoice}
            aria-label={autoVoice ? 'Matikan panduan suara' : 'Aktifkan panduan suara'}
            className={`min-h-[56px] px-3 py-2 rounded-xl border-2 font-extrabold text-[15px] flex items-center justify-center gap-1.5 cursor-pointer focus-visible:outline-4 focus-visible:outline-[#0A4D8C] ${
              autoVoice
                ? 'bg-[#0A4D8C] text-white border-[#073766]'
                : 'bg-white text-[#0F172A] border-[#0F172A] hover:bg-[#F1F5F9]'
            }`}
          >
            {autoVoice ? (
              <Volume2 className="w-5 h-5 shrink-0" aria-hidden="true" />
            ) : (
              <VolumeX className="w-5 h-5 shrink-0" aria-hidden="true" />
            )}
            <span>Suara</span>
          </button>
        </div>
      </header>

      {/* Scrollable Screen Body */}
      <main ref={mainRef} className="flex-1 overflow-y-auto px-4 py-5 space-y-5">
        {children}
      </main>

      {isAuthenticated ? (
        <nav
          aria-label="Navigasi Utama"
          className="bg-white border-t-2 border-[#CBD5E1] px-2 py-2 grid grid-cols-4 gap-2 shrink-0"
        >
          {NAV_ITEMS.map(({ id, label, Icon }) => {
            const isActive = activeTab === id;
            const showDot = id === 'tiket' && hasActiveTicket;
            return (
              <button
                key={id}
                type="button"
                onClick={() => {
                  onNavigateTab(id);
                }}
                aria-current={isActive ? 'page' : undefined}
                className={`min-h-[64px] rounded-2xl border-2 flex flex-col items-center justify-center gap-1 px-1 py-2 font-extrabold transition-colors cursor-pointer relative focus-visible:outline-4 focus-visible:outline-[#0A4D8C] ${
                  isActive
                    ? 'bg-[#03543F] text-white border-[#023E2E]'
                    : 'bg-[#FAF9F2] text-[#0F172A] border-[#CBD5E1] hover:bg-[#E2E8F0]'
                } ${isEkstra ? 'text-[17px]' : 'text-[15px]'}`}
              >
                <Icon className="w-6 h-6 shrink-0" aria-hidden="true" />
                <span>{label}</span>
                {showDot ? (
                  <span
                    aria-label="Ada tiket aktif"
                    className={`absolute top-1.5 right-2 w-3.5 h-3.5 rounded-full border-2 ${
                      isActive ? 'bg-[#FACC15] border-white' : 'bg-[#03543F] border-white'
                    }`}
                  />
                ) : null}
              </button>
            );
          })}
        </nav>
      ) : null}
    </div>
  );
}

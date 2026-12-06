import { useEffect, useRef, type ReactNode } from 'react';
import { ArrowLeft, Bell, Home, LayoutGrid, Square, User, Volume2 } from 'lucide-react';
import type {
  AccessibilityPreset,
  ElderPrefs,
  HapticStrength,
  TabRoute,
  TextScale,
} from '../../schemas/jknSchemas.ts';
import { ElderSettingsSheet } from './ElderSettingsSheet.tsx';

interface PhoneShellProps {
  activeTab: TabRoute;
  pageTitle?: string | null;
  prefs: ElderPrefs;
  notificationCount: number;
  isAuthenticated: boolean;
  showComfortDrawer: boolean;
  isSpeaking?: boolean;
  scrollResetKey: string;
  onNavigateTab: (tab: TabRoute) => void;
  onBackFromSubScreen?: () => void;
  onGoHome: () => void;
  onToggleVoiceGuide?: () => void;
  onSetTextScale: (scale: TextScale) => void;
  onApplyPreset: (preset: AccessibilityPreset) => void;
  onToggleWarmAntiGlare: () => void;
  onToggleHighContrastBorders: () => void;
  onToggleLargeTouchSpacing: () => void;
  onToggleReduceMotion: () => void;
  onToggleVoice: () => void;
  onToggleTactile: () => void;
  onSetHapticStrength?: (strength: HapticStrength) => void;
  onSpeakSettingsGuide: () => void;
  onTestQueueCall?: () => void;
  onCloseComfortDrawer: () => void;
  children: ReactNode;
}

const NAV_ITEMS: readonly { id: TabRoute; label: string; Icon: typeof Home }[] = [
  { id: 'beranda', label: 'Beranda', Icon: Home },
  { id: 'menu', label: 'Menu Lainnya', Icon: LayoutGrid },
  { id: 'notifikasi', label: 'Notifikasi', Icon: Bell },
  { id: 'profil', label: 'Profil', Icon: User },
];

export function PhoneShell({
  activeTab,
  pageTitle = null,
  prefs,
  notificationCount,
  isAuthenticated,
  showComfortDrawer,
  isSpeaking = false,
  scrollResetKey,
  onNavigateTab,
  onBackFromSubScreen,
  onGoHome,
  onToggleVoiceGuide,
  onSetTextScale,
  onApplyPreset,
  onToggleWarmAntiGlare,
  onToggleHighContrastBorders,
  onToggleLargeTouchSpacing,
  onToggleReduceMotion,
  onToggleVoice,
  onToggleTactile,
  onSetHapticStrength,
  onSpeakSettingsGuide,
  onTestQueueCall,
  onCloseComfortDrawer,
  children,
}: PhoneShellProps) {
  const isEkstra = prefs.textScale === 'ekstra' || prefs.textScale === 'jumbo';
  const isJumbo = prefs.textScale === 'jumbo';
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

  const showTopNavHeader = isAuthenticated && (pageTitle !== null || activeTab !== 'beranda');

  return (
    <div
      data-testid="phone-shell"
      data-text-scale={prefs.textScale}
      data-warm={String(prefs.warmAntiGlare)}
      data-contrast={String(prefs.highContrastBorders)}
      data-tremor={String(prefs.largeTouchSpacing)}
      data-reduce-motion={String(prefs.reduceMotion)}
      className="w-full max-w-[430px] h-dvh lg:h-[844px] lg:max-h-[92vh] bg-[#F2F6FC] text-[#0F172A] lg:rounded-[38px] lg:border-[6px] lg:border-[#1E293B] lg:shadow-2xl flex flex-col overflow-hidden relative"
    >
      {/* Clean Mobile JKN Sub-screen Header (< Title | Dengarkan + Home) */}
      {showTopNavHeader ? (
        <header className="bg-[#FFFFFF] border-b border-[#CBD5E1] px-3 py-2 flex flex-col gap-1.5 shrink-0">
          <div className="flex items-center justify-between gap-2">
            <button
              type="button"
              onClick={onBackFromSubScreen ?? onGoHome}
              aria-label="Kembali"
              className="min-h-[46px] min-w-[46px] px-3 rounded-2xl bg-[#F1F5F9] hover:bg-[#E2E8F0] text-[#0F172A] font-extrabold text-[14px] flex items-center justify-center gap-1.5 shrink-0 cursor-pointer focus-visible:outline-4 focus-visible:outline-[#0A56B3]"
            >
              <ArrowLeft className="w-5 h-5" aria-hidden="true" />
              <span>Kembali</span>
            </button>

            <button
              type="button"
              onClick={onGoHome}
              aria-label="Ke Beranda"
              className="min-h-[46px] min-w-[46px] px-3 rounded-2xl bg-[#EFF6FF] hover:bg-[#DBEAFE] text-[#0A56B3] font-extrabold text-[14px] flex items-center justify-center gap-1.5 shrink-0 cursor-pointer focus-visible:outline-4 focus-visible:outline-[#0A56B3]"
            >
              <Home className="w-5 h-5" aria-hidden="true" />
              <span>Beranda</span>
            </button>
          </div>

          <div className="flex items-center justify-between gap-2">
            <h1
              className={`${isJumbo ? 'text-[20px]' : 'text-[18px]'} font-extrabold text-[#0F172A] leading-tight break-words min-w-0`}
            >
              {pageTitle ??
                (activeTab === 'menu'
                  ? 'Menu Lainnya'
                  : activeTab === 'notifikasi'
                    ? 'Notifikasi'
                    : 'Profil Peserta')}
            </h1>

            {onToggleVoiceGuide ? (
              <button
                type="button"
                onClick={onToggleVoiceGuide}
                className={`min-h-[42px] px-3 py-1.5 rounded-full border font-extrabold text-[14px] inline-flex items-center gap-1.5 shrink-0 cursor-pointer focus-visible:outline-4 focus-visible:outline-[#0A56B3] ${
                  isSpeaking
                    ? 'bg-[#FEF3C7] border-[#B45309] text-[#92400E]'
                    : 'bg-[#EFF6FF] border-[#0A56B3] text-[#0A56B3] hover:bg-[#DBEAFE]'
                }`}
              >
                {isSpeaking ? (
                  <Square className="w-4 h-4 shrink-0" aria-hidden="true" />
                ) : (
                  <Volume2 className="w-4 h-4 shrink-0" aria-hidden="true" />
                )}
                <span>{isSpeaking ? 'Hentikan' : 'Dengarkan'}</span>
              </button>
            ) : null}
          </div>
        </header>
      ) : null}

      {/* Scrollable Screen Body */}
      <main
        ref={mainRef}
        className={`flex-1 overflow-y-auto overflow-x-hidden ${
          showTopNavHeader ? 'p-4' : 'pb-4'
        } space-y-4`}
      >
        {children}
      </main>

      {/* Senior-Adapted Accessibility & Special-Condition Settings Sheet */}
      <ElderSettingsSheet
        open={showComfortDrawer}
        prefs={prefs}
        onClose={onCloseComfortDrawer}
        onSetTextScale={onSetTextScale}
        onApplyPreset={onApplyPreset}
        onToggleWarmAntiGlare={onToggleWarmAntiGlare}
        onToggleHighContrastBorders={onToggleHighContrastBorders}
        onToggleLargeTouchSpacing={onToggleLargeTouchSpacing}
        onToggleReduceMotion={onToggleReduceMotion}
        onToggleVoice={onToggleVoice}
        onToggleTactile={onToggleTactile}
        onSetHapticStrength={onSetHapticStrength}
        onSpeakGuide={onSpeakSettingsGuide}
        onTestQueueCall={onTestQueueCall}
      />

      {/* Clean Adaptive Bottom Navigation (2x2 in Jumbo so zero text ever clips) */}
      {isAuthenticated ? (
        <nav
          aria-label="Menu Utama"
          className={`bg-[#FFFFFF] border-t border-[#CBD5E1] shrink-0 shadow-[0_-4px_12px_rgba(15,23,42,0.05)] ${
            isJumbo
              ? 'px-2.5 py-2 grid grid-cols-2 gap-1.5'
              : 'px-2 py-2 grid grid-cols-[0.92fr_1.28fr_1fr_0.8fr] gap-1'
          }`}
        >
          {NAV_ITEMS.map(({ id, label, Icon }) => {
            const active = activeTab === id;
            const showBadge = id === 'notifikasi' && notificationCount > 0;
            return (
              <button
                key={id}
                type="button"
                onClick={() => {
                  onNavigateTab(id);
                }}
                aria-current={active ? 'page' : undefined}
                className={`rounded-2xl font-extrabold relative cursor-pointer focus-visible:outline-4 focus-visible:outline-[#0A56B3] ${
                  isJumbo
                    ? 'min-h-[56px] px-3 py-2 flex flex-row items-center justify-center gap-2 text-[17px]'
                    : `min-h-[60px] px-1 py-1.5 flex flex-col items-center justify-center gap-1 ${
                        isEkstra ? 'text-[15px]' : 'text-[13.5px]'
                      }`
                } ${
                  active
                    ? 'text-[#0A56B3] bg-[#EFF6FF]'
                    : 'text-[#475569] bg-transparent hover:bg-[#F8FAFC]'
                }`}
              >
                <div className="relative shrink-0">
                  <Icon className="w-6 h-6" aria-hidden="true" />
                  {showBadge ? (
                    <span
                      aria-label={`${String(notificationCount)} notifikasi baru`}
                      className="absolute -top-1.5 -right-2.5 min-w-[18px] h-[18px] px-1 rounded-full bg-[#B91C1C] text-white text-[11px] font-black flex items-center justify-center"
                    >
                      {notificationCount}
                    </span>
                  ) : null}
                </div>
                <span className="leading-[1.15] text-center">{label}</span>
              </button>
            );
          })}
        </nav>
      ) : null}
    </div>
  );
}

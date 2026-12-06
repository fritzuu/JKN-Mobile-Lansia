import {
  ChevronRight,
  Info,
  Square,
  UserCheck,
  Volume2,
} from 'lucide-react';
import type {
  FollowUpSchedule,
  Patient,
  QueueTicket,
  ReferralRecord,
  VoicePrompt,
} from '../../schemas/jknSchemas.ts';
import { GrandparentsHeroSvg, MobileJknBrandLogo } from '../ui/GrandparentsHeroSvg.tsx';

export type HomeFeatureDestination =
  | 'kartu'
  | 'antre'
  | 'tiket'
  | 'obat'
  | 'bantuan-sos'
  | 'panduan';

interface HomeScreenProps {
  isEkstra: boolean;
  isJumbo: boolean;
  isCustomAccount: boolean;
  isSpeaking?: boolean;
  activeProfile: Patient;
  activeTicket: QueueTicket | null;
  activeReferral: ReferralRecord | null;
  activeFollowUp: FollowUpSchedule | null;
  pendingMedsCount: number;
  onNavigateFeature: (dest: HomeFeatureDestination) => void;
  onOpenComfortDrawer: () => void;
  onToggleVoiceGuide?: () => void;
  onSpeak: (prompt: VoicePrompt) => void;
}

export function HomeScreen({
  isEkstra,
  isJumbo,
  isCustomAccount,
  isSpeaking = false,
  activeProfile,
  activeTicket,
  activeReferral,
  activeFollowUp,
  pendingMedsCount,
  onNavigateFeature,
  onOpenComfortDrawer,
  onToggleVoiceGuide,
  onSpeak,
}: HomeScreenProps) {
  const heroTitleSize = isJumbo ? 'text-[28px]' : isEkstra ? 'text-[26px]' : 'text-[24px]';
  const cardTitleSize = isJumbo ? 'text-[24px]' : isEkstra ? 'text-[22px]' : 'text-[19px]';
  const subSize = isJumbo ? 'text-[18px]' : isEkstra ? 'text-[17px]' : 'text-[15px]';
  const tileTitleSize = isJumbo ? 'text-[22px]' : isEkstra ? 'text-[19px]' : 'text-[17px]';
  const tileSubSize = isJumbo ? 'text-[18px]' : isEkstra ? 'text-[16px]' : 'text-[14px]';

  const handleGreetingVoice = () => {
    if (activeTicket) {
      onSpeak({
        clipId: isCustomAccount
          ? undefined
          : activeTicket.jenis === 'fkrtl'
            ? 'home-ticket-rs'
            : 'home-ticket-klinik',
        text: `Selamat pagi ${activeProfile.sapaan}. Antrean nomor ${activeTicket.nomorAntrean} di ${activeTicket.namaFasilitas} siap.`,
      });
    } else {
      onSpeak({
        clipId: isCustomAccount ? undefined : 'home-no-ticket',
        text: `Selamat pagi ${activeProfile.sapaan}. Pilih Kartu Digital JKN atau Antrean Online untuk mendaftar berobat ke klinik atau rumah sakit.`,
      });
    }
  };

  return (
    <section aria-label="Beranda JKN Lansia" className="pb-2">
      {/* Sky-Blue Wave Hero matching Reference UI */}
      <div className="relative px-4 pt-3 pb-3 space-y-1.5 overflow-hidden">
        <div
          aria-hidden="true"
          className="hero-wave-surface pointer-events-none absolute inset-0 bg-cover bg-top bg-no-repeat"
          style={{ backgroundImage: "url('/images/hero-wave-bg.webp')" }}
        />
        <div
          aria-hidden="true"
          className="pointer-events-none absolute inset-x-0 bottom-0 h-12 bg-gradient-to-b from-transparent to-[#F2F6FC]"
        />
        <div className="relative flex flex-wrap items-center justify-between gap-2">
          <MobileJknBrandLogo />
          <button
            type="button"
            onClick={onOpenComfortDrawer}
            className={`min-h-[46px] px-3.5 py-1.5 rounded-full bg-white/95 border border-[#BFDBFE] text-[#0F172A] font-extrabold inline-flex items-center gap-1.5 shadow-sm cursor-pointer hover:bg-[#EFF6FF] ${
              isJumbo ? 'text-[17px]' : isEkstra ? 'text-[16px]' : 'text-[14px]'
            }`}
          >
            <UserCheck className="w-4 h-4 text-[#0A56B3] shrink-0" aria-hidden="true" />
            <span>Mode Lansia</span>
            <ChevronRight className="w-4 h-4 text-[#0A56B3] shrink-0" aria-hidden="true" />
          </button>
        </div>

        <div className="relative flex items-end justify-between gap-2 pt-1">
          <div className="space-y-2 min-w-0 flex-1">
            <div>
              <span
                className={`block font-bold text-[#0F172A] leading-snug ${
                  isJumbo ? 'text-[20px]' : 'text-[18px]'
                }`}
              >
                Selamat pagi,
              </span>
              <h1 className={`${heroTitleSize} font-black text-[#0F172A] leading-tight break-words`}>
                {activeProfile.sapaan}!
              </h1>
              <p className={`${subSize} font-semibold text-[#1E293B] mt-0.5`}>
                Sehat selalu bersama JKN
              </p>
            </div>

            <button
              type="button"
              onClick={onToggleVoiceGuide ?? handleGreetingVoice}
              className={`min-h-[46px] px-3.5 py-1.5 rounded-full font-extrabold inline-flex items-center gap-1.5 shadow-sm cursor-pointer border ${
                isSpeaking
                  ? 'bg-[#FEF3C7] border-[#B45309] text-[#92400E]'
                  : 'bg-white/95 border-[#0A56B3] text-[#0A56B3] hover:bg-[#EFF6FF]'
              } ${isJumbo ? 'text-[17px]' : isEkstra ? 'text-[16px]' : 'text-[14px]'}`}
            >
              {isSpeaking ? (
                <Square className="w-4 h-4 shrink-0" aria-hidden="true" />
              ) : (
                <Volume2 className="w-4 h-4 shrink-0" aria-hidden="true" />
              )}
              <span>{isSpeaking ? 'Hentikan Suara' : 'Dengarkan'}</span>
            </button>
          </div>
          <GrandparentsHeroSvg compact={isJumbo} />
        </div>
      </div>

      {/* 4 Essential Feature Cards (Slide 6 Paper: Maksimal 2-4 kartu fungsi esensial) */}
      <div className="px-4 space-y-3">
        {/* Card #1: Kartu Digital JKN */}
        <button
          type="button"
          onClick={() => {
            onNavigateFeature('kartu');
          }}
          className="w-full min-h-[88px] rounded-3xl bg-gradient-to-r from-[#0A56B3] to-[#0284C7] text-white p-4 flex items-center justify-between gap-3 text-left shadow-md cursor-pointer hover:brightness-105 active:translate-y-[1px] transition-all"
        >
          <div className="flex items-center gap-3.5 min-w-0">
            <div className="w-16 h-14 rounded-2xl bg-white/95 border border-white/60 p-1.5 flex items-center justify-center shrink-0 shadow-sm">
              <img
                src="/images/icon-kartu-jkn.webp"
                alt=""
                aria-hidden="true"
                className="w-full h-full object-contain"
              />
            </div>
            <div className="min-w-0">
              <span className={`block ${cardTitleSize} font-extrabold leading-snug break-words`}>
                Kartu Digital JKN
              </span>
              <span className={`block ${subSize} font-semibold text-white/95 leading-snug`}>
                Lihat kartu BPJS &amp; Mode Loket
              </span>
            </div>
          </div>
          <span className="w-9 h-9 rounded-full bg-white text-[#0A56B3] flex items-center justify-center shrink-0">
            <ChevronRight className="w-5 h-5" aria-hidden="true" />
          </span>
        </button>

        {/* Card #2: Antrean Online (or Active Queue Status) */}
        {activeTicket ? (
          <button
            type="button"
            onClick={() => {
              onNavigateFeature('tiket');
            }}
            className="w-full min-h-[88px] rounded-3xl bg-[#ECFDF5] border-2 border-[#03543F] p-4 flex items-center justify-between gap-3 text-left shadow-sm cursor-pointer hover:bg-[#DCFCE7]"
          >
            <div className="flex items-center gap-3.5 min-w-0">
              <div className="w-16 h-14 rounded-2xl bg-white border border-[#10B981] p-1.5 flex items-center justify-center shrink-0 shadow-sm">
                <img
                  src="/images/icon-antrean-rs.webp"
                  alt=""
                  aria-hidden="true"
                  className="w-full h-full object-contain"
                />
              </div>
              <div className="min-w-0">
                <span className="inline-block px-2.5 py-0.5 rounded-md bg-[#03543F] text-white text-[13px] font-black tracking-wide mb-0.5">
                  TIKET AKTIF • {activeTicket.nomorAntrean}
                </span>
                <span className={`block ${cardTitleSize} font-extrabold text-[#0F172A] break-words leading-snug`}>
                  {activeTicket.namaFasilitas}
                </span>
                <span className={`block ${subSize} font-semibold text-[#03543F] leading-snug`}>
                  {activeTicket.hariLabel} • Perkiraan {activeTicket.perkiraanDipanggil}
                </span>
              </div>
            </div>
            <span className="w-9 h-9 rounded-full bg-white border border-[#03543F] text-[#03543F] flex items-center justify-center shrink-0">
              <ChevronRight className="w-5 h-5" aria-hidden="true" />
            </span>
          </button>
        ) : (
          <button
            type="button"
            onClick={() => {
              onNavigateFeature('antre');
            }}
            className="w-full min-h-[88px] rounded-3xl bg-[#FFFFFF] border border-[#CBD5E1] p-4 flex items-center justify-between gap-3 text-left shadow-sm cursor-pointer hover:bg-[#F8FAFC] active:translate-y-[1px] transition-all"
          >
            <div className="flex items-center gap-3.5 min-w-0">
              <div className="w-16 h-14 rounded-2xl bg-[#EFF6FF] border border-[#BFDBFE] p-1.5 flex items-center justify-center shrink-0">
                <img
                  src="/images/icon-antrean-rs.webp"
                  alt=""
                  aria-hidden="true"
                  className="w-full h-full object-contain"
                />
              </div>
              <div className="min-w-0">
                <span className={`block ${cardTitleSize} font-extrabold text-[#0F172A] leading-snug break-words`}>
                  Antrean Online
                </span>
                <span
                  className={`block ${subSize} font-semibold leading-snug ${
                    activeFollowUp || activeReferral ? 'text-[#03543F] font-bold' : 'text-[#334155]'
                  }`}
                >
                  {activeFollowUp
                    ? `Kontrol Ulang: ${activeFollowUp.tanggalKontrolLabel}`
                    : activeReferral
                      ? `Rujukan Aktif ke ${activeReferral.rumahSakitTujuan}`
                      : 'Ambil Antrean Faskes 1 / Rujukan / Cabang'}
                </span>
              </div>
            </div>
            <span className="w-9 h-9 rounded-full bg-[#F1F5F9] border border-[#CBD5E1] text-[#0A56B3] flex items-center justify-center shrink-0">
              <ChevronRight className="w-5 h-5" aria-hidden="true" />
            </span>
          </button>
        )}

        {/* Cards #3 & #4: Automatically stacks cleanly to 1 column in Jumbo mode so zero text ever clips */}
        <div className={`grid gap-3 ${isJumbo ? 'grid-cols-1' : 'grid-cols-2'}`}>
          <button
            type="button"
            onClick={() => {
              onNavigateFeature('obat');
            }}
            className="min-h-[120px] rounded-3xl bg-[#EDE9FE] hover:bg-[#E4DDFF] border border-[#C4B5FD] p-3.5 flex flex-col justify-between text-left shadow-sm cursor-pointer"
          >
            <div className="flex items-start justify-between gap-2">
              <span className="w-14 h-14 rounded-2xl bg-white border border-[#C4B5FD] p-1.5 flex items-center justify-center shrink-0 shadow-sm">
                <img
                  src="/images/icon-obat-catatan.webp"
                  alt=""
                  aria-hidden="true"
                  className="w-full h-full object-contain"
                />
              </span>
              <span className="w-7 h-7 rounded-full bg-white text-[#0F172A] flex items-center justify-center shrink-0">
                <ChevronRight className="w-4 h-4" aria-hidden="true" />
              </span>
            </div>
            <div className="mt-2 space-y-0.5">
              <span className={`block ${tileTitleSize} font-extrabold text-[#0F172A] leading-tight break-words`}>
                Jadwal Obat &amp; Catatan
              </span>
              {pendingMedsCount > 0 ? (
                <span className="inline-block mt-1 px-2.5 py-0.5 rounded-full bg-[#B91C1C] text-white text-[13px] font-black">
                  {pendingMedsCount} belum diminum
                </span>
              ) : (
                <span className={`block ${tileSubSize} text-[#334155]`}>Semua obat aman</span>
              )}
            </div>
          </button>

          <button
            type="button"
            onClick={() => {
              onNavigateFeature('bantuan-sos');
            }}
            className="min-h-[120px] rounded-3xl bg-[#DCFCE7] hover:bg-[#D1FAE5] border border-[#86EFAC] p-3.5 flex flex-col justify-between text-left shadow-sm cursor-pointer"
          >
            <div className="flex items-start justify-between gap-2">
              <span className="w-14 h-14 rounded-2xl bg-white border border-[#86EFAC] p-1.5 flex items-center justify-center shrink-0 shadow-sm">
                <img
                  src="/images/icon-telepon-keluarga.webp"
                  alt=""
                  aria-hidden="true"
                  className="w-full h-full object-contain"
                />
              </span>
              <span className="w-7 h-7 rounded-full bg-white text-[#0F172A] flex items-center justify-center shrink-0">
                <ChevronRight className="w-4 h-4" aria-hidden="true" />
              </span>
            </div>
            <div className="mt-2 space-y-0.5">
              <span className={`block ${tileTitleSize} font-extrabold text-[#0F172A] leading-tight break-words`}>
                Bantuan &amp; Telepon Keluarga
              </span>
              <span className={`block ${tileSubSize} text-[#334155]`}>
                Keluarga, BPJS 165 &amp; 119
              </span>
            </div>
          </button>
        </div>

        {/* Bottom Plain-Language Guide Strip */}
        <button
          type="button"
          onClick={() => {
            onNavigateFeature('panduan');
          }}
          className="w-full min-h-[72px] rounded-3xl bg-[#FFFFFF] hover:bg-[#F8FAFC] border border-[#CBD5E1] px-4 py-3 flex items-center justify-between gap-3 text-left shadow-sm cursor-pointer"
        >
          <div className="flex items-center gap-3 min-w-0">
            <span className="w-10 h-10 rounded-full bg-[#0A56B3] text-white flex items-center justify-center shrink-0">
              <Info className="w-5 h-5" aria-hidden="true" />
            </span>
            <div className="min-w-0">
              <span className={`block ${isJumbo ? 'text-[21px]' : isEkstra ? 'text-[19px]' : 'text-[17px]'} font-extrabold text-[#0F172A]`}>
                Butuh bantuan?
              </span>
              <span className={`block ${subSize} font-medium text-[#334155] leading-snug`}>
                Ketuk di sini untuk panduan penggunaan
              </span>
            </div>
          </div>
          <ChevronRight className="w-5 h-5 text-[#0A56B3] shrink-0" aria-hidden="true" />
        </button>
      </div>
    </section>
  );
}

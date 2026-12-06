import { useState } from 'react';
import {
  BellRing,
  CheckCircle2,
  Contrast,
  Eye,
  Hand,
  RotateCcw,
  Sun,
  Volume2,
  VolumeX,
  X,
} from 'lucide-react';
import type {
  AccessibilityPreset,
  ElderPrefs,
  HapticStrength,
  TextScale,
} from '../../schemas/jknSchemas.ts';
import { AccessibleButton } from './AccessibleButton.tsx';

interface ElderSettingsSheetProps {
  open: boolean;
  prefs: ElderPrefs;
  onClose: () => void;
  onSetTextScale: (scale: TextScale) => void;
  onApplyPreset: (preset: AccessibilityPreset) => void;
  onToggleWarmAntiGlare: () => void;
  onToggleHighContrastBorders: () => void;
  onToggleLargeTouchSpacing: () => void;
  onToggleReduceMotion: () => void;
  onToggleVoice: () => void;
  onToggleTactile: () => void;
  onSetHapticStrength?: (strength: HapticStrength) => void;
  onSpeakGuide: () => void;
  onTestQueueCall?: () => void;
}

const SPECIAL_PRESETS: readonly {
  id: Exclude<AccessibilityPreset, 'standar'>;
  label: string;
  desc: string;
  Icon: typeof Eye;
}[] = [
  {
    id: 'buram',
    label: 'Mata Buram',
    desc: 'Huruf dibuat Jumbo & garis kotak diperjelas',
    Icon: Eye,
  },
  {
    id: 'silau',
    label: 'Silau / Katarak',
    desc: 'Layar jadi krem hangat & tidak bergerak',
    Icon: Sun,
  },
  {
    id: 'kontras',
    label: 'Susah Bedakan Warna',
    desc: 'Semua kotak & tulisan bergaris hitam tegas',
    Icon: Contrast,
  },
  {
    id: 'tremor',
    label: 'Tangan Gemetar',
    desc: 'Tombol dipertinggi & berjarak agar aman ditekan',
    Icon: Hand,
  },
];

const TEXT_SCALES: readonly { id: TextScale; label: string }[] = [
  { id: 'besar', label: 'Besar' },
  { id: 'ekstra', label: 'Ekstra' },
  { id: 'jumbo', label: 'Jumbo' },
];

export function ElderSettingsSheet({
  open,
  prefs,
  onClose,
  onSetTextScale,
  onApplyPreset,
  onToggleWarmAntiGlare,
  onToggleHighContrastBorders,
  onToggleLargeTouchSpacing,
  onToggleReduceMotion,
  onToggleVoice,
  onToggleTactile,
  onSetHapticStrength,
  onSpeakGuide,
  onTestQueueCall,
}: ElderSettingsSheetProps) {
  const [drawerTab, setDrawerTab] = useState<'kondisi' | 'manual'>('kondisi');

  if (!open) return null;

  const isEkstra = prefs.textScale === 'ekstra' || prefs.textScale === 'jumbo';
  const isJumbo = prefs.textScale === 'jumbo';

  const headingSize = isJumbo ? 'text-[25px]' : isEkstra ? 'text-[23px]' : 'text-[21px]';
  const titleSize = isJumbo ? 'text-[20px]' : isEkstra ? 'text-[18px]' : 'text-[17px]';
  const descSize = isJumbo ? 'text-[18px]' : isEkstra ? 'text-[16px]' : 'text-[15px]';

  const hasCustomAdjustments =
    prefs.activePreset !== 'standar' ||
    prefs.textScale !== 'besar' ||
    prefs.warmAntiGlare ||
    prefs.highContrastBorders ||
    prefs.largeTouchSpacing ||
    prefs.reduceMotion ||
    prefs.hapticStrength !== 'lembut';

  return (
    <div
      role="dialog"
      aria-modal="true"
      aria-label="Pengaturan Mode Lansia"
      className="absolute inset-0 z-50 bg-[#0F172A]/70 flex items-end justify-center p-2.5"
    >
      <div
        className={`w-full max-h-[93%] flex flex-col rounded-3xl border-2 border-[#0A56B3] shadow-2xl overflow-hidden ${
          prefs.warmAntiGlare ? 'bg-[#FFFDF7]' : 'bg-[#FFFFFF]'
        }`}
      >
        {/* Sticky Top Header */}
        <div className="px-5 pt-4 pb-3 border-b border-[#E2E8F0] space-y-2.5 shrink-0">
          <div className="flex items-start justify-between gap-2">
            <div>
              <h2 className={`${headingSize} font-extrabold text-[#0F172A] leading-tight`}>
                Pengaturan Mode Lansia
              </h2>
              <p className={`${descSize} text-[#334155] mt-0.5 leading-snug`}>
                Pilih kondisi mata atau tangan Anda di bawah ini.
              </p>
            </div>
            <button
              type="button"
              aria-label="Tutup pengaturan Mode Lansia"
              onClick={onClose}
              className="min-h-[52px] min-w-[52px] rounded-2xl border-2 border-[#CBD5E1] bg-[#F8FAFC] text-[#0F172A] flex items-center justify-center shrink-0 cursor-pointer"
            >
              <X className="w-6 h-6" aria-hidden="true" />
            </button>
          </div>
          <button
            type="button"
            onClick={onSpeakGuide}
            className="min-h-[48px] px-3.5 py-2 rounded-2xl border-2 border-[#0A56B3] bg-[#EFF6FF] text-[#0A56B3] font-extrabold text-[15px] inline-flex items-center gap-2 cursor-pointer"
          >
            <Volume2 className="w-5 h-5 shrink-0" aria-hidden="true" />
            <span>Bacakan Penjelasan</span>
          </button>
        </div>

        {/* Scrollable Senior-Friendly Body */}
        <div className="flex-1 overflow-y-auto p-5 space-y-5">
          {/* Permanent Font Size Picker + Live Preview */}
          <div className="rounded-2xl bg-[#EFF6FF] border border-[#BFDBFE] p-4 space-y-3">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <h3 className={`${titleSize} font-extrabold text-[#0F172A]`}>Ukuran Huruf</h3>
              {hasCustomAdjustments ? (
                <button
                  type="button"
                  onClick={() => {
                    onApplyPreset('standar');
                  }}
                  className="min-h-[44px] px-3 py-1.5 rounded-xl border-2 border-[#0A56B3] bg-[#FFFFFF] text-[#0A56B3] font-extrabold text-[15px] inline-flex items-center gap-1.5 cursor-pointer"
                >
                  <RotateCcw className="w-4 h-4 shrink-0" aria-hidden="true" />
                  <span>Kembalikan Standar</span>
                </button>
              ) : null}
            </div>

            <div className="grid grid-cols-3 gap-2" role="group" aria-label="Pilih ukuran huruf">
              {TEXT_SCALES.map(({ id, label }) => {
                const active = prefs.textScale === id;
                return (
                  <button
                    key={id}
                    type="button"
                    aria-pressed={active}
                    onClick={() => {
                      onSetTextScale(id);
                    }}
                    className={`min-h-[56px] rounded-2xl border-2 px-2 py-2 font-extrabold cursor-pointer ${
                      isJumbo ? 'text-[19px]' : isEkstra ? 'text-[18px]' : 'text-[17px]'
                    } ${
                      active
                        ? 'bg-[#0A56B3] text-white border-[#08428A]'
                        : 'bg-[#FFFFFF] text-[#0F172A] border-[#CBD5E1]'
                    }`}
                  >
                    {label}
                  </button>
                );
              })}
            </div>

            <div className="rounded-xl bg-[#FFFFFF] border border-[#CBD5E1] px-3.5 py-2.5">
              <span className="block text-[14px] font-bold text-[#334155]">
                Contoh besar tulisan sekarang:
              </span>
              <span className={`block ${headingSize} font-black text-[#0F172A] leading-tight mt-0.5`}>
                Selamat Pagi, Bapak/Ibu!
              </span>
            </div>
          </div>

          {/* 2 Uncluttered Mode Tabs */}
          <div className="grid grid-cols-2 gap-2" role="tablist" aria-label="Kategori Pengaturan">
            <button
              type="button"
              role="tab"
              aria-selected={drawerTab === 'kondisi'}
              onClick={() => {
                setDrawerTab('kondisi');
              }}
              className={`min-h-[54px] rounded-2xl border-2 px-3 py-2 font-extrabold cursor-pointer ${titleSize} ${
                drawerTab === 'kondisi'
                  ? 'bg-[#0A56B3] text-white border-[#08428A]'
                  : 'bg-[#F8FAFC] text-[#0F172A] border-[#CBD5E1]'
              }`}
            >
              Kondisi Saya
            </button>
            <button
              type="button"
              role="tab"
              aria-selected={drawerTab === 'manual'}
              onClick={() => {
                setDrawerTab('manual');
              }}
              className={`min-h-[54px] rounded-2xl border-2 px-3 py-2 font-extrabold cursor-pointer ${titleSize} ${
                drawerTab === 'manual'
                  ? 'bg-[#0A56B3] text-white border-[#08428A]'
                  : 'bg-[#F8FAFC] text-[#0F172A] border-[#CBD5E1]'
              }`}
            >
              Atur Sendiri
            </button>
          </div>

          {drawerTab === 'kondisi' ? (
            <div className="space-y-3">
              {SPECIAL_PRESETS.map(({ id, label, desc, Icon }) => {
                const selected = prefs.activePreset === id;
                return (
                  <button
                    key={id}
                    type="button"
                    aria-pressed={selected}
                    onClick={() => {
                      onApplyPreset(selected ? 'standar' : id);
                    }}
                    className={`w-full min-h-[78px] rounded-2xl border-2 p-4 text-left flex items-center justify-between gap-3 cursor-pointer ${
                      selected
                        ? 'bg-[#0A56B3] text-[#FFFFFF] border-[#08428A]'
                        : 'bg-[#F8FAFC] text-[#0F172A] border-[#CBD5E1] hover:bg-[#EFF6FF]'
                    }`}
                  >
                    <div className="flex items-start gap-3 min-w-0">
                      <span
                        className={`w-11 h-11 rounded-2xl flex items-center justify-center shrink-0 mt-0.5 ${
                          selected
                            ? 'bg-white/20 text-white'
                            : 'bg-[#FFFFFF] border border-[#CBD5E1] text-[#0A56B3]'
                        }`}
                      >
                        <Icon className="w-6 h-6" aria-hidden="true" />
                      </span>
                      <div className="min-w-0">
                        <span className={`block ${titleSize} font-extrabold leading-snug break-words`}>
                          {label}
                        </span>
                        <span
                          className={`block ${descSize} leading-snug mt-0.5 break-words ${
                            selected ? 'text-white/95' : 'text-[#334155]'
                          }`}
                        >
                          {desc}
                        </span>
                      </div>
                    </div>
                    {selected ? (
                      <CheckCircle2 className="w-7 h-7 text-white shrink-0" aria-hidden="true" />
                    ) : null}
                  </button>
                );
              })}
            </div>
          ) : (
            <div className="space-y-3">
              {(
                [
                  {
                    label: 'Warna Hangat (Tidak Silau)',
                    desc: 'Nyaman untuk mata perih atau katarak',
                    active: prefs.warmAntiGlare,
                    onClick: onToggleWarmAntiGlare,
                  },
                  {
                    label: 'Garis Kotak Lebih Tebal',
                    desc: 'Agar batas tombol tampak jelas',
                    active: prefs.highContrastBorders,
                    onClick: onToggleHighContrastBorders,
                  },
                  {
                    label: 'Tombol Tinggi & Berjarak',
                    desc: 'Mencegah salah tekan saat tangan gemetar',
                    active: prefs.largeTouchSpacing,
                    onClick: onToggleLargeTouchSpacing,
                  },
                  {
                    label: 'Layar Diam (Tidak Pusing)',
                    desc: 'Menghentikan gerakan animasi di layar',
                    active: prefs.reduceMotion,
                    onClick: onToggleReduceMotion,
                  },
                ] as const
              ).map(({ label, desc, active, onClick }) => (
                <button
                  key={label}
                  type="button"
                  onClick={onClick}
                  aria-pressed={active}
                  className="w-full min-h-[68px] rounded-2xl border-2 border-[#CBD5E1] bg-[#FFFFFF] p-4 flex items-center justify-between gap-3 cursor-pointer"
                >
                  <div className="text-left min-w-0">
                    <span className={`block ${titleSize} font-extrabold text-[#0F172A] leading-snug break-words`}>
                      {label}
                    </span>
                    <span className={`block ${descSize} text-[#334155] leading-snug mt-0.5 break-words`}>
                      {desc}
                    </span>
                  </div>
                  <span
                    className={`px-3.5 py-2 rounded-xl font-extrabold text-[15px] shrink-0 ${
                      active ? 'bg-[#03543F] text-white' : 'bg-[#E2E8F0] text-[#0F172A]'
                    }`}
                  >
                    {active ? 'Aktif' : 'Mati'}
                  </span>
                </button>
              ))}

              <button
                type="button"
                onClick={onToggleVoice}
                aria-pressed={prefs.autoVoice}
                className="w-full min-h-[68px] rounded-2xl border-2 border-[#CBD5E1] bg-[#FFFFFF] p-4 flex items-center justify-between gap-3 cursor-pointer"
              >
                <div className="flex items-start gap-3 text-left min-w-0">
                  {prefs.autoVoice ? (
                    <Volume2 className="w-6 h-6 text-[#0A56B3] shrink-0 mt-1" aria-hidden="true" />
                  ) : (
                    <VolumeX className="w-6 h-6 text-[#334155] shrink-0 mt-1" aria-hidden="true" />
                  )}
                  <div className="min-w-0">
                    <span className={`block ${titleSize} font-extrabold text-[#0F172A] leading-snug`}>
                      Bacakan Layar Otomatis
                    </span>
                    <span className={`block ${descSize} text-[#334155] leading-snug mt-0.5`}>
                      Langsung membacakan panduan tiap buka layar (tombol Dengarkan selalu tersedia)
                    </span>
                  </div>
                </div>
                <span
                  className={`px-3.5 py-2 rounded-xl font-extrabold text-[15px] shrink-0 ${
                    prefs.autoVoice ? 'bg-[#03543F] text-white' : 'bg-[#E2E8F0] text-[#0F172A]'
                  }`}
                >
                  {prefs.autoVoice ? 'Aktif' : 'Mati'}
                </span>
              </button>

              <div className="w-full rounded-2xl border-2 border-[#CBD5E1] bg-[#FFFFFF] p-4 space-y-3">
                <div>
                  <span className={`block ${titleSize} font-extrabold text-[#0F172A] leading-snug`}>
                    Getar &amp; Bunyi Ketuk
                  </span>
                  <span className={`block ${descSize} text-[#334155] leading-snug mt-0.5`}>
                    {prefs.hapticStrength === 'mati'
                      ? 'Tanpa getar & bunyi ketuk. Bel panggilan antrean tetap berbunyi.'
                      : prefs.hapticStrength === 'kuat'
                        ? 'Getar tegas agar jelas terasa di jari yang kurang peka.'
                        : 'Getar halus & nyaman untuk sehari-hari.'}
                  </span>
                </div>
                <div role="radiogroup" aria-label="Tingkat getar tombol" className="grid grid-cols-3 gap-2">
                  {(
                    [
                      { id: 'mati', label: 'Mati' },
                      { id: 'lembut', label: 'Lembut' },
                      { id: 'kuat', label: 'Kuat' },
                    ] as const
                  ).map((item) => {
                    const selected = prefs.hapticStrength === item.id;
                    return (
                      <button
                        key={item.id}
                        type="button"
                        aria-pressed={selected}
                        onClick={() => {
                          if (onSetHapticStrength) {
                            onSetHapticStrength(item.id);
                          } else if (
                            (item.id === 'mati' && prefs.tactileFeedback) ||
                            (item.id !== 'mati' && !prefs.tactileFeedback)
                          ) {
                            onToggleTactile();
                          }
                        }}
                        className={`min-h-[46px] rounded-xl border-2 font-extrabold text-[15px] cursor-pointer ${
                          selected
                            ? 'bg-[#03543F] text-white border-[#03543F]'
                            : 'bg-[#F8FAFC] text-[#0F172A] border-[#CBD5E1] hover:bg-[#EFF6FF]'
                        }`}
                      >
                        {item.label}
                      </button>
                    );
                  })}
                </div>
              </div>

              {onTestQueueCall ? (
                <AccessibleButton
                  variant="secondary"
                  size="lg"
                  isEkstra={isEkstra}
                  icon={<BellRing className="w-5 h-5 text-[#0A56B3]" />}
                  onClick={onTestQueueCall}
                >
                  Tes Bel Panggilan Antrean
                </AccessibleButton>
              ) : null}
            </div>
          )}
        </div>

        {/* Sticky Clear Primary Confirmation CTA */}
        <div className="p-4 border-t border-[#E2E8F0] bg-[#F8FAFC] shrink-0">
          <AccessibleButton
            variant="primary"
            size="xl"
            isEkstra={isEkstra}
            icon={<CheckCircle2 className="w-6 h-6" />}
            onClick={onClose}
          >
            Selesai &amp; Simpan Pengaturan
          </AccessibleButton>
        </div>
      </div>
    </div>
  );
}

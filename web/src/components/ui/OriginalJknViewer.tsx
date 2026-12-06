import { useState } from 'react';
import { ChevronLeft, ChevronRight, AlertTriangle, Layers, ZoomIn } from 'lucide-react';
import { ORIGINAL_JKN_SCREENS, type OriginalScreenInfo } from '../../data/originalScreensData.ts';

interface OriginalJknViewerProps {
  onSyncWithProto?: (category: string) => void;
}

const DEFAULT_SCREEN: OriginalScreenInfo = {
  id: 'default',
  title: 'Tampilan JKN Asli',
  category: 'beranda',
  image: '/original-jkn/media_1796008100574_212b4fc0.jpg',
  description: 'Tampilan antarmuka Mobile JKN eksisting',
  issues: ['Masalah visual dan target sentuh'],
};

export function OriginalJknViewer({ onSyncWithProto }: OriginalJknViewerProps) {
  const [currentIndex, setCurrentIndex] = useState(0);
  const [isZoomed, setIsZoomed] = useState(false);

  const currentScreen: OriginalScreenInfo = ORIGINAL_JKN_SCREENS[currentIndex] ?? DEFAULT_SCREEN;

  const handlePrev = () => {
    setCurrentIndex((prev) => (prev > 0 ? prev - 1 : ORIGINAL_JKN_SCREENS.length - 1));
  };

  const handleNext = () => {
    setCurrentIndex((prev) => (prev < ORIGINAL_JKN_SCREENS.length - 1 ? prev + 1 : 0));
  };

  return (
    <div
      data-testid="original-jkn-viewer"
      className="w-full max-w-[430px] h-dvh lg:h-[844px] lg:max-h-[92vh] bg-[#F1F5F9] text-[#0F172A] lg:rounded-[36px] lg:border-[6px] lg:border-[#64748B] lg:shadow-2xl flex flex-col overflow-hidden relative"
    >
      {/* Header Panel Original */}
      <header className="bg-white border-b-2 border-[#CBD5E1] px-4 py-3 flex items-center justify-between gap-2 shrink-0">
        <div>
          <div className="flex items-center gap-1.5">
            <span className="inline-block px-2 py-0.5 rounded-md bg-[#DC2626] text-white text-[11px] font-extrabold tracking-wider">
              ASLI EKSISTING
            </span>
            <span className="text-[12px] font-bold text-[#64748B]">
              v4.8.0
            </span>
          </div>
          <p className="text-[14px] font-extrabold text-[#0F172A] mt-0.5 truncate max-w-[240px]">
            {currentScreen.title}
          </p>
        </div>

        {/* Dropdown selector for rapid jump */}
        <select
          value={currentIndex}
          onChange={(e) => {
            const idx = Number(e.target.value);
            setCurrentIndex(idx);
            const selected = ORIGINAL_JKN_SCREENS[idx];
            if (onSyncWithProto && selected) {
              onSyncWithProto(selected.category);
            }
          }}
          aria-label="Pilih tangkapan layar asli JKN"
          className="text-[12px] font-bold border-2 border-[#CBD5E1] bg-[#F8FAFC] rounded-xl px-2 py-1.5 text-[#0F172A] max-w-[130px] cursor-pointer"
        >
          {ORIGINAL_JKN_SCREENS.map((s, idx) => (
            <option key={s.id} value={idx}>
              {idx + 1}. {s.title.split('(')[0]}
            </option>
          ))}
        </select>
      </header>

      {/* Main Content Area */}
      <main className="flex-1 overflow-y-auto px-4 py-4 space-y-4">
        {/* Phone Frame Simulator containing original Screenshot */}
        <div className="relative bg-black rounded-2xl overflow-hidden border-2 border-[#94A3B8] shadow-inner group">
          <div className="aspect-[9/19.5] w-full max-h-[460px] flex items-center justify-center bg-[#0F172A] relative overflow-hidden">
            <img
              src={currentScreen.image}
              alt={currentScreen.title}
              loading="lazy"
              decoding="async"
              className={`w-full h-full object-contain transition-transform duration-200 ${
                isZoomed ? 'scale-125 cursor-zoom-out' : 'cursor-zoom-in'
              }`}
              onClick={() => {
                setIsZoomed((prev) => !prev);
              }}
            />

            <button
              type="button"
              onClick={() => {
                setIsZoomed((prev) => !prev);
              }}
              className="absolute top-2 right-2 p-1.5 rounded-lg bg-black/60 text-white hover:bg-black/80 backdrop-blur-sm"
              title={isZoomed ? 'Perkecil' : 'Perbesar'}
            >
              <ZoomIn className="w-4 h-4" />
            </button>
          </div>

          {/* Quick Category Indicator Pill */}
          <div className="absolute bottom-2 left-2 px-2.5 py-1 rounded-md bg-black/75 backdrop-blur-sm text-white text-[11px] font-semibold flex items-center gap-1.5">
            <Layers className="w-3.5 h-3.5 text-[#38BDF8]" />
            <span>Kategori: {currentScreen.category.toUpperCase()}</span>
          </div>
        </div>

        {/* Evaluasi Masalah Eksisting / Pain Points */}
        <div className="bg-white rounded-2xl border-2 border-[#E2E8F0] p-4 shadow-sm space-y-2.5">
          <div className="flex items-center gap-1.5 text-[#B91C1C]">
            <AlertTriangle className="w-4 h-4 shrink-0" />
            <h4 className="text-[13px] font-black uppercase tracking-wider">
              Evaluasi Masalah Aksesibilitas
            </h4>
          </div>
          <p className="text-[13px] text-[#334155] leading-snug font-medium">
            {currentScreen.description}
          </p>
          <ul className="space-y-1.5 pt-1">
            {currentScreen.issues.map((issue, idx) => (
              <li key={idx} className="text-[12px] text-[#475569] flex items-start gap-1.5">
                <span className="text-[#DC2626] font-bold text-sm leading-none">•</span>
                <span>{issue}</span>
              </li>
            ))}
          </ul>
        </div>
      </main>

      {/* Navigation Footer for Original Screen carousel */}
      <footer className="bg-white border-t-2 border-[#CBD5E1] px-4 py-2.5 flex items-center justify-between gap-3 shrink-0">
        <button
          type="button"
          onClick={handlePrev}
          aria-label="Layar sebelumnya"
          className="min-h-[46px] px-3.5 py-2 rounded-xl border-2 border-[#CBD5E1] bg-[#F8FAFC] hover:bg-[#E2E8F0] text-[#0F172A] font-extrabold text-[13px] flex items-center gap-1 cursor-pointer"
        >
          <ChevronLeft className="w-4 h-4" />
          <span>Sebelumnya</span>
        </button>

        <span className="text-[13px] font-bold text-[#475569]">
          {currentIndex + 1} / {ORIGINAL_JKN_SCREENS.length}
        </span>

        <button
          type="button"
          onClick={handleNext}
          aria-label="Layar berikutnya"
          className="min-h-[46px] px-3.5 py-2 rounded-xl border-2 border-[#0F172A] bg-[#1E293B] hover:bg-[#0F172A] text-white font-extrabold text-[13px] flex items-center gap-1 cursor-pointer"
        >
          <span>Berikutnya</span>
          <ChevronRight className="w-4 h-4" />
        </button>
      </footer>
    </div>
  );
}
